import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# A tick never changes which cells are smelters. ks says for each place whether a
# smelter's cell stands there; keep_f says that f leaves it so, kind_f that the cell
# f returns is of the kind it got. keep_step at the end is about a tick.
# Written by explore/rename/make_kind.py from the keep laws of SwapStep.bend; what
# it adds by hand is in kind_head.bend.

def smelt(c: B.Cell) -> Bool:
  match c:
    case B.Smelt{a, b, m, p, t}:
      True{}
    case c:
      False{}

def same(a: Bool, b: Bool) -> Bool:
  match a b:
    case True{} True{}:
      True{}
    case False{} False{}:
      True{}
    case a b:
      False{}

# The kinds of the cells are ks.
def fitsL_Cell(ks: +List<Bool>, cells: +List<B.Cell>) -> Bool:
  match ks cells:
    case Nil{} Nil{}:
      True{}
    case Con{k, r} Con{c, s}:
      same(k, smelt(c)) && fitsL_Cell(r, s)
    case ks cells:
      False{}

# Place i, if there is one, is of kind b.
def at(ks: +List<Bool>, i: Nat, b: Bool) -> Bool:
  match ks i:
    case Nil{} i:
      True{}
    case Con{k, r} 0n:
      same(k, b)
    case Con{k, r} 1n+i:
      at(r, i, b)

def spot(ks: +List<Bool>, me: Maybe<&2, Nat>, b: Bool) -> Bool:
  match me:
    case None{}:
      True{}
    case Some{i}:
      at(ks, i, b)

def own(ks: +List<Bool>, me: Maybe<&2, Nat>, got: Maybe<&2, B.Cell>) -> Bool:
  match got:
    case None{}:
      True{}
    case Some{c}:
      spot(ks, me, smelt(c))

def off(m: Maybe<&2, Nat>, +ks: +List<Bool>) -> M.Yes(own(ks, m, None{})):
  {==}

def own_down(got: Maybe<&2, B.Cell>, +k: Bool, +r: +List<Bool>, +i: Nat, h: M.Yes(own(r, Some{i}, got))) -> M.Yes(own(k <> r, Some{1n+i}, got)):
  match got:
    case None{}:
      {==}
    case Some{c}:
      h

def own_get(ks: +List<Bool>, xs: +List<B.Cell>, i: Nat, h: M.Yes(fitsL_Cell(ks, xs))) -> M.Yes(own(ks, Some{i}, List.get(&2, B.Cell, xs, i))):
  match ks xs i:
    case Nil{} Nil{} 0n:
      {==}
    case Nil{} Nil{} 1n+i:
      {==}
    case Nil{} Con{+c, +s} +i:
      Empty.absurd(M.Yes(own(Nil{}, Some{i}, List.get(&2, B.Cell, c <> s, i))), M.clash(h))
    case Con{+k, +r} Nil{} +i:
      Empty.absurd(M.Yes(own(k <> r, Some{i}, List.get(&2, B.Cell, Nil{}, i))), M.clash(h))
    case Con{+k, +r} Con{+c, +s} 0n:
      M.left(same(k, smelt(c)), fitsL_Cell(r, s), h)
    case Con{+k, +r} Con{+c, +s} 1n++i:
      own_down(List.get(&2, B.Cell, s, i), k, r, i, own_get(r, s, i, M.right(same(k, smelt(c)), fitsL_Cell(r, s), h)))

def own_at(+ks: +List<Bool>, +xs: +List<B.Cell>, me: Maybe<&2, Nat>, +h: M.Yes(fitsL_Cell(ks, xs))) -> M.Yes(own(ks, me, B.cell_at(xs, me))):
  match me:
    case None{}:
      {==}
    case Some{i}:
      own_get(ks, xs, i, h)

def set_fits(ks: +List<Bool>, xs: +List<B.Cell>, i: Nat, +c: B.Cell, h: M.Yes(fitsL_Cell(ks, xs)), a: M.Yes(at(ks, i, smelt(c)))) -> M.Yes(fitsL_Cell(ks, List.set(&2, B.Cell, xs, i, c))):
  match ks xs i:
    case Nil{} Nil{} 0n:
      {==}
    case Nil{} Nil{} 1n+i:
      {==}
    case Nil{} Con{+d, +s} +i:
      Empty.absurd(M.Yes(fitsL_Cell(Nil{}, List.set(&2, B.Cell, d <> s, i, c))), M.clash(h))
    case Con{+k, +r} Nil{} +i:
      Empty.absurd(M.Yes(fitsL_Cell(k <> r, List.set(&2, B.Cell, Nil{}, i, c))), M.clash(h))
    case Con{+k, +r} Con{+d, +s} 0n:
      M.joined(same(k, smelt(c)), fitsL_Cell(r, s), a, M.right(same(k, smelt(d)), fitsL_Cell(r, s), h))
    case Con{+k, +r} Con{+d, +s} 1n++i:
      +g = {h : M.Yes(same(k, smelt(d)) && fitsL_Cell(r, s))}
      M.joined(same(k, smelt(d)), fitsL_Cell(r, List.set(&2, B.Cell, s, i, c)), M.left(same(k, smelt(d)), fitsL_Cell(r, s), g), set_fits(r, s, i, c, M.right(same(k, smelt(d)), fitsL_Cell(r, s), g), a))

# ---- The cells that take, less_one and toggle return ----

def is_kind(got: Maybe<&2, B.Cell>, b: Bool) -> Bool:
  match got:
    case None{}:
      True{}
    case Some{c}:
      same(smelt(c), b)

def same_true(a: Bool, b: Bool, h: M.Yes(same(a, b))) -> {a == b : Bool}:
  match a b:
    case True{} True{}:
      {==}
    case False{} False{}:
      {==}
    case True{} False{}:
      Empty.absurd({True{} == False{} : Bool}, M.clash(h))
    case False{} True{}:
      Empty.absurd({False{} == True{} : Bool}, M.clash(h))

def own_kind(got: Maybe<&2, B.Cell>, +b: Bool, +ks: +List<Bool>, +me: Maybe<&2, Nat>, k: M.Yes(is_kind(got, b)), a: M.Yes(spot(ks, me, b))) -> M.Yes(own(ks, me, got)):
  match got:
    case None{}:
      {==}
    case Some{+c}:
      %Equal.sym(Bool, smelt(c), b, same_true(smelt(c), b, k)) : M.Yes(spot(ks, me, _))
      a

def guard_kind(ok: Bool, +c: B.Cell, +b: Bool, h: M.Yes(same(smelt(c), b))) -> M.Yes(is_kind(B.guard(ok, c), b)):
  match ok:
    case True{}:
      h
    case False{}:
      {==}

def belted_kind(l: Maybe<&2, M.Load>, +low: U32) -> M.Yes(is_kind(B.belted(l, low), False{})):
  match l:
    case None{}:
      {==}
    case Some{v}:
      {==}

def belt_in_kind(free: Bool, +load: M.Load, +item: M.Item, +y: U32, +low: U32) -> M.Yes(is_kind(B.belt_in(free, load, item, y, low), False{})):
  match free:
    case False{}:
      {==}
    case True{}:
      belted_kind(M.push(load, item, y), low)

def belt_kind(e: M.Exit, +armored: Bool, +belt: Bool, +load: M.Load, +item: M.Item, +low: U32) -> M.Yes(is_kind(B.belt_take(e, armored, belt, load, item, low), False{})):
  match e:
    case M.Into{k, +side}:
      belt_in_kind(M.open(low, side) && (Bool.not(armored) || (belt || Bool.not(side))), load, item, M.entry(side), low)
    case M.Wall{}:
      {==}
    case M.Sink{}:
      {==}

def oven_kind(+coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat, item: M.Item) -> M.Yes(is_kind(B.oven_take(coal, sand, made, progress, turn, item), True{})):
  match item:
    case M.Coal{}:
      guard_kind(Nat.is_lt(coal, 10n), B.Smelt{1n+coal, sand, made, progress, turn}, True{}, {==})
    case M.Sand{}:
      guard_kind(Nat.is_lt(sand, 10n), B.Smelt{coal, 1n+sand, made, progress, turn}, True{}, {==})
    case M.Silicon{}:
      {==}

def hub_kind(held: Maybe<&2, M.Item>, +f: B.From, +item: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat) -> M.Yes(is_kind(B.hub_take(held, f, item, sand, coal, silicon), False{})):
  match held:
    case None{}:
      {==}
    case Some{i}:
      {==}

def cross_kind(+near: B.Four, +seen: Bool, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, dir: Game.Rot, +item: M.Item, +tock: Bool) ->
    M.Yes(is_kind(B.cross_take(near, seen, e, n, w, s, dir, item, tock), False{})):
  match dir:
    case Game.East{}:
      guard_kind(B.lane_ok(e, B.pick4(near, Game.East{})), B.Lanes{seen, B.add(e, item, B.fresh_age(seen, tock)), n, w, s}, False{}, {==})
    case Game.North{}:
      guard_kind(B.lane_ok(n, B.pick4(near, Game.North{})), B.Lanes{seen, e, B.add(n, item, B.fresh_age(seen, tock)), w, s}, False{}, {==})
    case Game.West{}:
      guard_kind(B.lane_ok(w, B.pick4(near, Game.West{})), B.Lanes{seen, e, n, B.add(w, item, B.fresh_age(seen, tock)), s}, False{}, {==})
    case Game.South{}:
      guard_kind(B.lane_ok(s, B.pick4(near, Game.South{})), B.Lanes{seen, e, n, w, B.add(s, item, B.fresh_age(seen, tock))}, False{}, {==})

def stock_kind(item: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +tk: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool) -> M.Yes(same(smelt(B.stock_add(item, sand, coal, silicon, tk, turn, buffer, count, had)), False{})):
  match item:
    case M.Sand{}:
      {==}
    case M.Coal{}:
      {==}
    case M.Silicon{}:
      {==}

def span_kind(+to: Maybe<&2, B.Way>, +sand: Nat, +coal: Nat, +silicon: Nat, +tk: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool, +dir: Game.Rot, +f: B.From, +item: M.Item) ->
    M.Yes(is_kind(B.span_take(to, sand, coal, silicon, tk, turn, buffer, count, had, dir, f, item), False{})):
  guard_kind(Nat.is_lt(Nat.add(sand, Nat.add(coal, silicon)), 10n) && (B.link_of(f) || B.not_ahead(to, dir)), B.stock_add(item, sand, coal, silicon, tk, turn, buffer, count, had), False{},
    stock_kind(item, sand, coal, silicon, tk, turn, buffer, count, had))

def tray_kind(ok: Bool, +item: M.Item, +count: Nat, +cool: Nat, +warm: Nat, +turn: Nat) -> M.Yes(is_kind(B.tray_in(ok, item, count, cool, warm, turn), False{})):
  match ok:
    case True{}:
      {==}
    case False{}:
      {==}

def own_take(part: Maybe<&2, B.Part>, cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item, +tock: Bool, +ks: +List<Bool>, +me: Maybe<&2, Nat>, +a: M.Yes(own(ks, me, cell))) ->
    M.Yes(own(ks, me, B.take(part, cell, dir, f, item, tock))):
  match part:
    case None{}:
      {==}
    case Some{B.Track{+p0, +p1, +p2, +p3, +p4}}:
      match cell:
        case None{}:
          {==}
        case Some{B.Belt{+c0, +c1, +c2}}:
          own_kind(B.take(Some{B.Track{p0, p1, p2, p3, p4}}, Some{B.Belt{c0, c1, c2}}, dir, f, item, tock), False{}, ks, me, belt_kind(M.meet(0n, dir, p2), p1, B.belt_of(f), c0, item, c1), a)
        case Some{B.Smelt{+c0, +c1, +c2, +c3, +c4}}:
          {==}
        case Some{B.Held{+c0, +c1, +c2, +c3, +c4, +c5, +c6}}:
          {==}
        case Some{B.Lanes{+c0, +c1, +c2, +c3, +c4}}:
          {==}
        case Some{B.Stock{+c0, +c1, +c2, +c3, +c4, +c5, +c6, +c7}}:
          {==}
        case Some{B.Flips{+c0, +c1, +c2, +c3}}:
          {==}
        case Some{B.Lift{+c0, +c1, +c2}}:
          {==}
        case Some{B.Tray{+c0, +c1, +c2, +c3, +c4, +c5}}:
          {==}
        case Some{B.Still{}}:
          {==}
    case Some{B.Oven{+p0, +p1, +p2, +p3}}:
      match cell:
        case None{}:
          {==}
        case Some{B.Belt{+c0, +c1, +c2}}:
          {==}
        case Some{B.Smelt{+c0, +c1, +c2, +c3, +c4}}:
          own_kind(B.take(Some{B.Oven{p0, p1, p2, p3}}, Some{B.Smelt{c0, c1, c2, c3, c4}}, dir, f, item, tock), True{}, ks, me, oven_kind(c0, c1, c2, c3, c4, item), a)
        case Some{B.Held{+c0, +c1, +c2, +c3, +c4, +c5, +c6}}:
          {==}
        case Some{B.Lanes{+c0, +c1, +c2, +c3, +c4}}:
          {==}
        case Some{B.Stock{+c0, +c1, +c2, +c3, +c4, +c5, +c6, +c7}}:
          {==}
        case Some{B.Flips{+c0, +c1, +c2, +c3}}:
          {==}
        case Some{B.Lift{+c0, +c1, +c2}}:
          {==}
        case Some{B.Tray{+c0, +c1, +c2, +c3, +c4, +c5}}:
          {==}
        case Some{B.Still{}}:
          {==}
    case Some{B.Hub{+p0}}:
      match cell:
        case None{}:
          {==}
        case Some{B.Belt{+c0, +c1, +c2}}:
          {==}
        case Some{B.Smelt{+c0, +c1, +c2, +c3, +c4}}:
          {==}
        case Some{B.Held{+c0, +c1, +c2, +c3, +c4, +c5, +c6}}:
          own_kind(B.take(Some{B.Hub{p0}}, Some{B.Held{c0, c1, c2, c3, c4, c5, c6}}, dir, f, item, tock), False{}, ks, me, hub_kind(c0, f, item, c4, c5, c6), a)
        case Some{B.Lanes{+c0, +c1, +c2, +c3, +c4}}:
          {==}
        case Some{B.Stock{+c0, +c1, +c2, +c3, +c4, +c5, +c6, +c7}}:
          {==}
        case Some{B.Flips{+c0, +c1, +c2, +c3}}:
          {==}
        case Some{B.Lift{+c0, +c1, +c2}}:
          {==}
        case Some{B.Tray{+c0, +c1, +c2, +c3, +c4, +c5}}:
          {==}
        case Some{B.Still{}}:
          {==}
    case Some{B.Cross{+p0}}:
      match cell:
        case None{}:
          {==}
        case Some{B.Belt{+c0, +c1, +c2}}:
          {==}
        case Some{B.Smelt{+c0, +c1, +c2, +c3, +c4}}:
          {==}
        case Some{B.Held{+c0, +c1, +c2, +c3, +c4, +c5, +c6}}:
          {==}
        case Some{B.Lanes{+c0, +c1, +c2, +c3, +c4}}:
          own_kind(B.take(Some{B.Cross{p0}}, Some{B.Lanes{c0, c1, c2, c3, c4}}, dir, f, item, tock), False{}, ks, me, cross_kind(p0, c0, c1, c2, c3, c4, dir, item, tock), a)
        case Some{B.Stock{+c0, +c1, +c2, +c3, +c4, +c5, +c6, +c7}}:
          {==}
        case Some{B.Flips{+c0, +c1, +c2, +c3}}:
          {==}
        case Some{B.Lift{+c0, +c1, +c2}}:
          {==}
        case Some{B.Tray{+c0, +c1, +c2, +c3, +c4, +c5}}:
          {==}
        case Some{B.Still{}}:
          {==}
    case Some{B.Span{+p0, +p1, +p2, +p3, +p4}}:
      match cell:
        case None{}:
          {==}
        case Some{B.Belt{+c0, +c1, +c2}}:
          {==}
        case Some{B.Smelt{+c0, +c1, +c2, +c3, +c4}}:
          {==}
        case Some{B.Held{+c0, +c1, +c2, +c3, +c4, +c5, +c6}}:
          {==}
        case Some{B.Lanes{+c0, +c1, +c2, +c3, +c4}}:
          {==}
        case Some{B.Stock{+c0, +c1, +c2, +c3, +c4, +c5, +c6, +c7}}:
          own_kind(B.take(Some{B.Span{p0, p1, p2, p3, p4}}, Some{B.Stock{c0, c1, c2, c3, c4, c5, c6, c7}}, dir, f, item, tock), False{}, ks, me, span_kind(p2, c0, c1, c2, c3, c4, c5, c6, c7, dir, f, item), a)
        case Some{B.Flips{+c0, +c1, +c2, +c3}}:
          {==}
        case Some{B.Lift{+c0, +c1, +c2}}:
          {==}
        case Some{B.Tray{+c0, +c1, +c2, +c3, +c4, +c5}}:
          {==}
        case Some{B.Still{}}:
          {==}
    case Some{B.Gate{+p0, +p1, +p2}}:
      {==}
    case Some{B.Lifter{+p0, +p1, +p2}}:
      {==}
    case Some{B.Stack{+p0, +p1, +p2}}:
      match cell:
        case None{}:
          {==}
        case Some{B.Belt{+c0, +c1, +c2}}:
          {==}
        case Some{B.Smelt{+c0, +c1, +c2, +c3, +c4}}:
          {==}
        case Some{B.Held{+c0, +c1, +c2, +c3, +c4, +c5, +c6}}:
          {==}
        case Some{B.Lanes{+c0, +c1, +c2, +c3, +c4}}:
          {==}
        case Some{B.Stock{+c0, +c1, +c2, +c3, +c4, +c5, +c6, +c7}}:
          {==}
        case Some{B.Flips{+c0, +c1, +c2, +c3}}:
          {==}
        case Some{B.Lift{+c0, +c1, +c2}}:
          {==}
        case Some{B.Tray{+c0, +c1, +c2, +c3, +c4, +c5}}:
          own_kind(B.take(Some{B.Stack{p0, p1, p2}}, Some{B.Tray{c0, c1, c2, c3, c4, c5}}, dir, f, item, tock), False{}, ks, me, tray_kind(B.loads(p0) && (Nat.is_eq(c4, 0n) && ((Nat.is_eq(c1, 0n) || B.is_item(c0, item)) && (Nat.is_lt(c1, 10n) && Bool.not(B.is_place(p1, B.index_of(f)))))), item, c1, c3, c4, c5), a)
        case Some{B.Still{}}:
          {==}
    case Some{B.Sink{}}:
      {==}
    case Some{B.Fixed{}}:
      {==}

def own_less(cell: Maybe<&2, B.Cell>, item: M.Item, +ks: +List<Bool>, +me: Maybe<&2, Nat>, +a: M.Yes(own(ks, me, cell))) -> M.Yes(own(ks, me, B.less_one(cell, item))):
  match cell:
    case None{}:
      {==}
    case Some{B.Belt{+c0, +c1, +c2}}:
      {==}
    case Some{B.Smelt{+c0, +c1, +c2, +c3, +c4}}:
      match item:
        case M.Coal{}:
          a
        case M.Sand{}:
          a
        case M.Silicon{}:
          a
    case Some{B.Held{+c0, +c1, +c2, +c3, +c4, +c5, +c6}}:
      {==}
    case Some{B.Lanes{+c0, +c1, +c2, +c3, +c4}}:
      {==}
    case Some{B.Stock{+c0, +c1, +c2, +c3, +c4, +c5, +c6, +c7}}:
      {==}
    case Some{B.Flips{+c0, +c1, +c2, +c3}}:
      {==}
    case Some{B.Lift{+c0, +c1, +c2}}:
      {==}
    case Some{B.Tray{+c0, +c1, +c2, +c3, +c4, +c5}}:
      a
    case Some{B.Still{}}:
      {==}

def toggle_kind(f: B.Sides, d: Game.Rot) -> {smelt(B.toggle(f, d)) == False{} : Bool}:
  match f d:
    case B.Sides{e, n, w, s} Game.East{}:
      {==}
    case B.Sides{e, n, w, s} Game.North{}:
      {==}
    case B.Sides{e, n, w, s} Game.West{}:
      {==}
    case B.Sides{e, n, w, s} Game.South{}:
      {==}

def emptied_kind(item: M.Item, +k: Nat, +sand: Nat, +coal: Nat, +silicon: Nat) -> {smelt(B.emptied(item, k, sand, coal, silicon)) == False{} : Bool}:
  match item:
    case M.Sand{}:
      {==}
    case M.Coal{}:
      {==}
    case M.Silicon{}:
      {==}

def less_kind(item: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +tk: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat) -> {smelt(B.stock_less(item, sand, coal, silicon, tk, turn, buffer, count)) == False{} : Bool}:
  match item:
    case M.Sand{}:
      {==}
    case M.Coal{}:
      {==}
    case M.Silicon{}:
      {==}

def moved(r: B.Moved) -> B.Cell:
  match r:
    case B.Moved{c, w}:
      c

def fits_Work(+ks: +List<Bool>, w: B.Work) -> Bool:
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      fitsL_Cell(ks, cells)

def fitsM_Work(+ks: +List<Bool>, w: Maybe<&2, B.Work>) -> Bool:
  match w:
    case None{}:
      True{}
    case Some{v}:
      fits_Work(ks, v)

def fits_Moved(+ks: +List<Bool>, r: B.Moved) -> Bool:
  match r:
    case B.Moved{c, w}:
      fits_Work(ks, w)

def fits_Passed(+ks: +List<Bool>, r: B.Passed) -> Bool:
  match r:
    case B.Passed{c, w}:
      fits_Work(ks, w)

def fits_Sent(+ks: +List<Bool>, r: B.Sent) -> Bool:
  match r:
    case B.Sent{k, i, w}:
      fits_Work(ks, w)

def fitsM_Sent(+ks: +List<Bool>, r: Maybe<&2, B.Sent>) -> Bool:
  match r:
    case None{}:
      True{}
    case Some{s}:
      fits_Sent(ks, s)

def fits_Fill(+ks: +List<Bool>, r: B.Fill) -> Bool:
  match r:
    case B.Fill{l, c, w}:
      fits_Work(ks, w)

def fits_Pour(+ks: +List<Bool>, r: B.Pour) -> Bool:
  match r:
    case B.Pour{l, c, s, w}:
      fits_Work(ks, w)

def fits_State(+ks: +List<Bool>, r: B.State) -> Bool:
  match r:
    case B.State{cells, order, levels, clock, warm, fault}:
      fitsL_Cell(ks, cells)

def fits_After(+ks: +List<Bool>, r: B.After) -> Bool:
  match r:
    case B.After{s, report}:
      fits_State(ks, s)

def keep_cells_of(+ks: +List<Bool>, +w: B.Work, +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fitsL_Cell(ks, B.cells_of(w))):
  match w:
    case B.Work{+cells_1, +done_2, +todo_3, +sold_4, +wrong_5, +lost_6}:
      h_w

def keep_lose(+ks: +List<Bool>, +w: B.Work, +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fits_Work(ks, B.lose(w))):
  match w:
    case B.Work{+cells_1, +done_2, +todo_3, +sold_4, +wrong_5, +lost_6}:
      h_w

def keep_put(+ks: +List<Bool>, +i: Nat, +c: B.Cell, +woke: Bool, +w: B.Work, +h_w: M.Yes(fits_Work(ks, w)), +own: M.Yes(at(ks, i, smelt(c)))) -> M.Yes(fits_Work(ks, B.put(i, c, woke, w))):
  match w:
    case B.Work{+cells_1, +done_2, +todo_3, +sold_4, +wrong_5, +lost_6}:
      set_fits(ks, cells_1, i, c, h_w, own)

def keep_stored(+ks: +List<Bool>, +got: Maybe<&2, B.Cell>, +woke: Bool, +me: Maybe<&2, Nat>, +w: B.Work, +h_w: M.Yes(fits_Work(ks, w)), +own: M.Yes(own(ks, me, got))) -> M.Yes(fits_Work(ks, B.stored(got, woke, me, w))):
  match got:
    case None{}:
      keep_lose(ks, w, h_w)
    case Some{+y_1}:
      match me:
        case None{}:
          keep_lose(ks, w, h_w)
        case Some{+y_2}:
          keep_put(ks, y_2, y_1, woke, w, h_w, own)

def keep_ship(+ks: +List<Bool>, +item: M.Item, +w: B.Work, +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fits_Work(ks, B.ship(item, w))):
  match item:
    case M.Coal{}:
      match w:
        case B.Work{+cells_1, +done_2, +todo_3, +sold_4, +wrong_5, +lost_6}:
          h_w
    case M.Sand{}:
      match w:
        case B.Work{+cells_7, +done_8, +todo_9, +sold_10, +wrong_11, +lost_12}:
          h_w
    case M.Silicon{}:
      match w:
        case B.Work{+cells_13, +done_14, +todo_15, +sold_16, +wrong_17, +lost_18}:
          h_w

def keep_flip(+ks: +List<Bool>, +me: Maybe<&2, Nat>, +p: B.Pick, +f: B.Sides, +w: B.Work, +h_w: M.Yes(fits_Work(ks, w)), +own: M.Yes(spot(ks, me, False{}))) -> M.Yes(fits_Work(ks, B.flip(me, p, f, w))):
  match p:
    case B.Stay{}:
      h_w
    case B.Go{+turn_1, +flip_2}:
      match flip_2:
        case None{}:
          h_w
        case Some{+y_3}:
          keep_stored(ks, Some{B.toggle(f, y_3)}, False{}, me, w, h_w, (%Equal.sym(Bool, smelt(B.toggle(f, y_3)), False{}, toggle_kind(f, y_3)) : M.Yes(spot(ks, me, _)); own))

def keep_hand(+ks: +List<Bool>, +fuel: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Maybe<&2, Nat>, +part: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work, +h_w: M.Yes(fits_Work(ks, w)), +own: M.Yes(own(ks, me, cell))) -> M.Yes(fits_Work(ks, B.hand(fuel, parts, t, me, part, cell, dir, f, item, w))):
  match fuel:
    case 0n:
      keep_lose(ks, w, h_w)
    case 1n++n_1:
      match part:
        case None{}:
          keep_stored(ks, B.take(None{}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w, h_w, own_take(None{}, cell, dir, f, item, B.tock_of(t), ks, me, own))
        case Some{+y_2}:
          match y_2:
            case B.Track{+speed_3, +armored_4, +rot_5, +front_6, +aligned_7}:
              keep_stored(ks, B.take(Some{B.Track{speed_3, armored_4, rot_5, front_6, aligned_7}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w, h_w, own_take(Some{B.Track{speed_3, armored_4, rot_5, front_6, aligned_7}}, cell, dir, f, item, B.tock_of(t), ks, me, own))
            case B.Oven{+powered_8, +gain_9, +full_10, +near_11}:
              keep_stored(ks, B.take(Some{B.Oven{powered_8, gain_9, full_10, near_11}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w, h_w, own_take(Some{B.Oven{powered_8, gain_9, full_10, near_11}}, cell, dir, f, item, B.tock_of(t), ks, me, own))
            case B.Hub{+near_12}:
              keep_stored(ks, B.take(Some{B.Hub{near_12}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w, h_w, own_take(Some{B.Hub{near_12}}, cell, dir, f, item, B.tock_of(t), ks, me, own))
            case B.Cross{+near_13}:
              keep_stored(ks, B.take(Some{B.Cross{near_13}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w, h_w, own_take(Some{B.Cross{near_13}}, cell, dir, f, item, B.tock_of(t), ks, me, own))
            case B.Span{+phase_14, +powered_15, +to_16, +open_17, +near_18}:
              keep_stored(ks, B.take(Some{B.Span{phase_14, powered_15, to_16, open_17, near_18}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w, h_w, own_take(Some{B.Span{phase_14, powered_15, to_16, open_17, near_18}}, cell, dir, f, item, B.tock_of(t), ks, me, own))
            case B.Gate{+kind_19, +item_20, +near_21}:
              match cell:
                case None{}:
                  keep_lose(ks, w, h_w)
                case Some{+y_22}:
                  match y_22:
                    case B.Belt{+load_23, +low_24, +nap_25}:
                      keep_lose(ks, w, h_w)
                    case B.Smelt{+coal_26, +sand_27, +made_28, +progress_29, +turn_30}:
                      keep_lose(ks, w, h_w)
                    case B.Held{+item_31, +from_32, +gate_33, +age_34, +sand_35, +coal_36, +silicon_37}:
                      keep_lose(ks, w, h_w)
                    case B.Lanes{+seen_38, +e_39, +n_40, +w_41, +s_42}:
                      keep_lose(ks, w, h_w)
                    case B.Stock{+sand_43, +coal_44, +silicon_45, +take_46, +turn_47, +buffer_48, +count_49, +had_50}:
                      keep_lose(ks, w, h_w)
                    case B.Flips{+e_51, +n_52, +w_53, +s_54}:
                      keep_hand(ks, n_1, parts, t, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})), B.part_at(parts, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))), B.cell_at(B.cells_of(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w)), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), dir), B.onward(me, kind_19, f), item, B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w), keep_flip(ks, me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w, h_w, own), own_at(ks, B.cells_of(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w)), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})), keep_cells_of(ks, B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w), keep_flip(ks, me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w, h_w, own))))
                    case B.Lift{+timer_55, +last_56, +partners_57}:
                      keep_lose(ks, w, h_w)
                    case B.Tray{+last_58, +count_59, +full_60, +cool_61, +warm_62, +turn_63}:
                      keep_lose(ks, w, h_w)
                    case B.Still{}:
                      keep_lose(ks, w, h_w)
            case B.Lifter{+item_64, +unit_65, +full_66}:
              keep_stored(ks, B.take(Some{B.Lifter{item_64, unit_65, full_66}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w, h_w, own_take(Some{B.Lifter{item_64, unit_65, full_66}}, cell, dir, f, item, B.tock_of(t), ks, me, own))
            case B.Stack{+dock_67, +front_68, +near_69}:
              keep_stored(ks, B.take(Some{B.Stack{dock_67, front_68, near_69}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w, h_w, own_take(Some{B.Stack{dock_67, front_68, near_69}}, cell, dir, f, item, B.tock_of(t), ks, me, own))
            case B.Sink{}:
              keep_ship(ks, item, w, h_w)
            case B.Fixed{}:
              keep_stored(ks, B.take(Some{B.Fixed{}}, cell, dir, f, item, B.tock_of(t)), B.asleep(cell), me, w, h_w, own_take(Some{B.Fixed{}}, cell, dir, f, item, B.tock_of(t), ks, me, own))

def keep_sent(+ks: +List<Bool>, +ok: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work, +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fitsM_Work(ks, B.sent(ok, parts, t, to, dir, f, item, w))):
  match ok:
    case True{}:
      keep_hand(ks, 3n, parts, t, to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item, w, h_w, own_at(ks, B.cells_of(w), to, keep_cells_of(ks, w, h_w)))
    case False{}:
      {==}

def keep_give(+ks: +List<Bool>, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work, +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fitsM_Work(ks, B.give(parts, t, to, dir, f, item, w))):
  keep_sent(ks, B.accepts(3n, parts, B.cells_of(w), to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item), parts, t, to, dir, f, item, w, h_w)

def keep_exits(+ks: +List<Bool>, +end: Bool, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +item: M.Item, +w: B.Work, +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fitsM_Work(ks, B.exits(end, parts, t, ln, item, w))):
  match end:
    case True{}:
      match ln:
        case B.Lane{+me_1, +front_2, +rot_3}:
          keep_give(ks, parts, t, front_2, rot_3, B.From{me_1, True{}, False{}, False{}, False{}, False{}}, item, w, h_w)
    case False{}:
      {==}

def keep_leave(+ks: +List<Bool>, +p: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +item: M.Item, +w: B.Work, +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fitsM_Work(ks, B.leave(p, parts, t, ln, item, w))):
  keep_exits(ks, U32.is_le(M.one(), p), parts, t, ln, item, w, h_w)

def keep_one.go(+ks: +List<Bool>, +gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +w: B.Work, +h_gone: M.Yes(fitsM_Work(ks, gone)), +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fits_Moved(ks, B.one.go(gone, a, p, w))):
  match gone:
    case None{}:
      h_w
    case Some{+y_1}:
      h_gone

def kind_one.go(+gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +w: B.Work) -> {smelt(moved(B.one.go(gone, a, p, w))) == False{} : Bool}:
  match gone:
    case None{}:
      {==}
    case Some{+y_1}:
      {==}

def keep_move1(+ks: +List<Bool>, +a: M.Item, +p: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work, +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fits_Moved(ks, B.move1(a, p, parts, t, ln, w))):
  keep_one.go(ks, B.leave(p, parts, t, ln, a, w), a, p, w, keep_leave(ks, p, parts, t, ln, a, w, h_w), h_w)

def kind_move1(+a: M.Item, +p: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work) -> {smelt(moved(B.move1(a, p, parts, t, ln, w))) == False{} : Bool}:
  kind_one.go(B.leave(p, parts, t, ln, a, w), a, p, w)

def keep_two.go(+ks: +List<Bool>, +gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work, +h_gone: M.Yes(fitsM_Work(ks, gone)), +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fits_Moved(ks, B.two.go(gone, a, p, b, q, speed, lim, parts, t, ln, w))):
  match gone:
    case None{}:
      h_w
    case Some{+y_1}:
      keep_move1(ks, b, M.lead(q, speed, lim), parts, t, ln, y_1, h_gone)

def kind_two.go(+gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work) -> {smelt(moved(B.two.go(gone, a, p, b, q, speed, lim, parts, t, ln, w))) == False{} : Bool}:
  match gone:
    case None{}:
      {==}
    case Some{+y_1}:
      kind_move1(b, M.lead(q, speed, lim), parts, t, ln, y_1)

def keep_move2(+ks: +List<Bool>, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work, +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fits_Moved(ks, B.move2(a, p, b, q, speed, lim, parts, t, ln, w))):
  keep_two.go(ks, B.leave(p, parts, t, ln, a, w), a, p, b, q, speed, lim, parts, t, ln, w, keep_leave(ks, p, parts, t, ln, a, w, h_w), h_w)

def kind_move2(+a: M.Item, +p: U32, +b: M.Item, +q: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work) -> {smelt(moved(B.move2(a, p, b, q, speed, lim, parts, t, ln, w))) == False{} : Bool}:
  kind_two.go(B.leave(p, parts, t, ln, a, w), a, p, b, q, speed, lim, parts, t, ln, w)

def keep_three.go(+ks: +List<Bool>, +gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work, +h_gone: M.Yes(fitsM_Work(ks, gone)), +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fits_Moved(ks, B.three.go(gone, a, p, b, q, c, r, speed, lim, parts, t, ln, w))):
  match gone:
    case None{}:
      h_w
    case Some{+y_1}:
      keep_move2(ks, b, M.lead(q, speed, lim), c, r, speed, lim, parts, t, ln, y_1, h_gone)

def kind_three.go(+gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work) -> {smelt(moved(B.three.go(gone, a, p, b, q, c, r, speed, lim, parts, t, ln, w))) == False{} : Bool}:
  match gone:
    case None{}:
      {==}
    case Some{+y_1}:
      kind_move2(b, M.lead(q, speed, lim), c, r, speed, lim, parts, t, ln, y_1)

def keep_move3(+ks: +List<Bool>, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work, +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fits_Moved(ks, B.move3(a, p, b, q, c, r, speed, lim, parts, t, ln, w))):
  keep_three.go(ks, B.leave(p, parts, t, ln, a, w), a, p, b, q, c, r, speed, lim, parts, t, ln, w, keep_leave(ks, p, parts, t, ln, a, w, h_w), h_w)

def kind_move3(+a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work) -> {smelt(moved(B.move3(a, p, b, q, c, r, speed, lim, parts, t, ln, w))) == False{} : Bool}:
  kind_three.go(B.leave(p, parts, t, ln, a, w), a, p, b, q, c, r, speed, lim, parts, t, ln, w)

def keep_roll(+ks: +List<Bool>, +load: M.Load, +nap: Nat, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work, +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fits_Moved(ks, B.roll(load, nap, speed, lim, parts, t, ln, w))):
  match load:
    case M.Empty{}:
      h_w
    case M.One{+a_1, +p_2}:
      keep_move1(ks, a_1, M.lead(p_2, speed, lim), parts, t, ln, w, h_w)
    case M.Two{+a_3, +p_4, +b_5, +q_6}:
      keep_move2(ks, a_3, M.lead(p_4, speed, lim), b_5, q_6, speed, lim, parts, t, ln, w, h_w)
    case M.Three{+a_7, +p_8, +b_9, +q_10, +c_11, +r_12}:
      keep_move3(ks, a_7, M.lead(p_8, speed, lim), b_9, q_10, c_11, r_12, speed, lim, parts, t, ln, w, h_w)

def kind_roll(+load: M.Load, +nap: Nat, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work) -> {smelt(moved(B.roll(load, nap, speed, lim, parts, t, ln, w))) == False{} : Bool}:
  match load:
    case M.Empty{}:
      {==}
    case M.One{+a_1, +p_2}:
      kind_move1(a_1, M.lead(p_2, speed, lim), parts, t, ln, w)
    case M.Two{+a_3, +p_4, +b_5, +q_6}:
      kind_move2(a_3, M.lead(p_4, speed, lim), b_5, q_6, speed, lim, parts, t, ln, w)
    case M.Three{+a_7, +p_8, +b_9, +q_10, +c_11, +r_12}:
      kind_move3(a_7, M.lead(p_8, speed, lim), b_9, q_10, c_11, r_12, speed, lim, parts, t, ln, w)

def keep_emit(+ks: +List<Bool>, +got: Maybe<&2, B.Found>, +parts: +List<B.Part>, +t: B.Tick, +f: B.From, +w: B.Work, +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fitsM_Sent(ks, B.emit(got, parts, t, f, w))):
  match got:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Found{+k_2, +to_3, +dir_4, +item_5}:
          keep_hand(ks, 3n, parts, t, Some{to_3}, List.get(&2, B.Part, parts, to_3), List.get(&2, B.Cell, B.cells_of(w), to_3), dir_4, f, item_5, w, h_w, own_at(ks, B.cells_of(w), Some{to_3}, keep_cells_of(ks, w, h_w)))

def keep_unload(+ks: +List<Bool>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +turn: Nat, +o: B.Offer, +w: B.Work, +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fitsM_Sent(ks, B.unload(parts, t, me, near, turn, o, w))):
  keep_emit(ks, B.scan(near, turn, parts, B.cells_of(w), B.plain(me), o), parts, t, B.plain(me), w, h_w)

def keep_crafted(+ks: +List<Bool>, +out: Maybe<&2, B.Sent>, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +w: B.Work, +h_out: M.Yes(fitsM_Sent(ks, out)), +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fits_Moved(ks, B.crafted(out, coal, sand, made, progress, turn, w))):
  match out:
    case None{}:
      h_w
    case Some{+y_1}:
      match y_1:
        case B.Sent{+turn_2, +item_3, +work_4}:
          h_out

def kind_crafted(+out: Maybe<&2, B.Sent>, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +w: B.Work) -> {smelt(moved(B.crafted(out, coal, sand, made, progress, turn, w))) == True{} : Bool}:
  match out:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Sent{+turn_2, +item_3, +work_4}:
          {==}

def keep_heat(+ks: +List<Bool>, +unfinished: Bool, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +full: U32, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work, +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fits_Moved(ks, B.heat(unfinished, coal, sand, made, progress, full, turn, parts, t, me, near, w))):
  match unfinished:
    case True{}:
      h_w
    case False{}:
      keep_crafted(ks, B.unload(parts, t, me, near, turn, B.silicon_only(), w), coal, sand, made, M.within((progress - full : U32)), turn, w, keep_unload(ks, parts, t, me, near, turn, B.silicon_only(), w, h_w), h_w)

def kind_heat(+unfinished: Bool, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +full: U32, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work) -> {smelt(moved(B.heat(unfinished, coal, sand, made, progress, full, turn, parts, t, me, near, w))) == True{} : Bool}:
  match unfinished:
    case True{}:
      {==}
    case False{}:
      kind_crafted(B.unload(parts, t, me, near, turn, B.silicon_only(), w), coal, sand, made, M.within((progress - full : U32)), turn, w)

def keep_cook(+ks: +List<Bool>, +ready: Bool, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +gain: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work, +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fits_Moved(ks, B.cook(ready, coal, sand, made, progress, turn, gain, full, parts, t, me, near, w))):
  match ready:
    case True{}:
      match coal:
        case 0n:
          h_w
        case 1n++n_1:
          match sand:
            case 0n:
              h_w
            case 1n++n_2:
              match n_2:
                case 0n:
                  h_w
                case 1n++n_4:
                  keep_heat(ks, U32.is_lt(M.rounded((progress + gain : U32)), full), n_1, n_4, made, M.rounded((progress + gain : U32)), full, turn, parts, t, me, near, w, h_w)
    case False{}:
      h_w

def kind_cook(+ready: Bool, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +gain: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work) -> {smelt(moved(B.cook(ready, coal, sand, made, progress, turn, gain, full, parts, t, me, near, w))) == True{} : Bool}:
  match ready:
    case True{}:
      match coal:
        case 0n:
          {==}
        case 1n++n_1:
          match sand:
            case 0n:
              {==}
            case 1n++n_2:
              match n_2:
                case 0n:
                  {==}
                case 1n++n_4:
                  kind_heat(U32.is_lt(M.rounded((progress + gain : U32)), full), n_1, n_4, made, M.rounded((progress + gain : U32)), full, turn, parts, t, me, near, w)
    case False{}:
      {==}

def keep_dumped(+ks: +List<Bool>, +out: Maybe<&2, B.Sent>, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +w: B.Work, +h_out: M.Yes(fitsM_Sent(ks, out)), +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fits_Moved(ks, B.dumped(out, coal, sand, made, progress, turn, w))):
  match out:
    case None{}:
      h_w
    case Some{+y_1}:
      match y_1:
        case B.Sent{+turn_2, +item_3, +work_4}:
          h_out

def kind_dumped(+out: Maybe<&2, B.Sent>, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +w: B.Work) -> {smelt(moved(B.dumped(out, coal, sand, made, progress, turn, w))) == True{} : Bool}:
  match out:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Sent{+turn_2, +item_3, +work_4}:
          {==}

def keep_dump(+ks: +List<Bool>, +fire: Bool, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +r: B.Moved, +h_r: M.Yes(fits_Moved(ks, r))) -> M.Yes(fits_Moved(ks, B.dump(fire, parts, t, me, near, r))):
  match fire:
    case True{}:
      match r:
        case B.Moved{+cell_1, +work_2}:
          match cell_1:
            case B.Belt{+load_3, +low_4, +nap_5}:
              h_r
            case B.Smelt{+coal_6, +sand_7, +made_8, +progress_9, +turn_10}:
              match made_8:
                case 0n:
                  h_r
                case 1n++n_11:
                  keep_dumped(ks, B.unload(parts, t, me, near, turn_10, B.silicon_only(), work_2), coal_6, sand_7, n_11, progress_9, turn_10, work_2, keep_unload(ks, parts, t, me, near, turn_10, B.silicon_only(), work_2, h_r), h_r)
            case B.Held{+item_12, +from_13, +gate_14, +age_15, +sand_16, +coal_17, +silicon_18}:
              h_r
            case B.Lanes{+seen_19, +e_20, +n_21, +w_22, +s_23}:
              h_r
            case B.Stock{+sand_24, +coal_25, +silicon_26, +take_27, +turn_28, +buffer_29, +count_30, +had_31}:
              h_r
            case B.Flips{+e_32, +n_33, +w_34, +s_35}:
              h_r
            case B.Lift{+timer_36, +last_37, +partners_38}:
              h_r
            case B.Tray{+last_39, +count_40, +full_41, +cool_42, +warm_43, +turn_44}:
              h_r
            case B.Still{}:
              h_r
    case False{}:
      h_r

def kind_dump(+fire: Bool, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +r: B.Moved) -> {smelt(moved(B.dump(fire, parts, t, me, near, r))) == smelt(moved(r)) : Bool}:
  match fire:
    case True{}:
      match r:
        case B.Moved{+cell_1, +work_2}:
          match cell_1:
            case B.Belt{+load_3, +low_4, +nap_5}:
              {==}
            case B.Smelt{+coal_6, +sand_7, +made_8, +progress_9, +turn_10}:
              match made_8:
                case 0n:
                  {==}
                case 1n++n_11:
                  kind_dumped(B.unload(parts, t, me, near, turn_10, B.silicon_only(), work_2), coal_6, sand_7, n_11, progress_9, turn_10, work_2)
            case B.Held{+item_12, +from_13, +gate_14, +age_15, +sand_16, +coal_17, +silicon_18}:
              {==}
            case B.Lanes{+seen_19, +e_20, +n_21, +w_22, +s_23}:
              {==}
            case B.Stock{+sand_24, +coal_25, +silicon_26, +take_27, +turn_28, +buffer_29, +count_30, +had_31}:
              {==}
            case B.Flips{+e_32, +n_33, +w_34, +s_35}:
              {==}
            case B.Lift{+timer_36, +last_37, +partners_38}:
              {==}
            case B.Tray{+last_39, +count_40, +full_41, +cool_42, +warm_43, +turn_44}:
              {==}
            case B.Still{}:
              {==}
    case False{}:
      {==}

def keep_hub_send(+ks: +List<Bool>, +go: Bool, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +k: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work, +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fits_Moved(ks, B.hub_send(go, parts, t, me, item, from, gate, age, sand, coal, silicon, k, to, dir, w))):
  match go:
    case True{}:
      keep_hand(ks, 3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, B.plain(me), item, w, h_w, own_at(ks, B.cells_of(w), Some{to}, keep_cells_of(ks, w, h_w)))
    case False{}:
      h_w

def kind_hub_send(+go: Bool, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +k: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work) -> {smelt(moved(B.hub_send(go, parts, t, me, item, from, gate, age, sand, coal, silicon, k, to, dir, w))) == False{} : Bool}:
  match go:
    case True{}:
      emptied_kind(item, 1n+k, sand, coal, silicon)
    case False{}:
      {==}

def keep_hub_go(+ks: +List<Bool>, +got: Maybe<&2, B.Found>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +w: B.Work, +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fits_Moved(ks, B.hub_go(got, parts, t, me, item, from, gate, age, sand, coal, silicon, w))):
  match got:
    case None{}:
      h_w
    case Some{+y_1}:
      match y_1:
        case B.Found{+k_2, +to_3, +dir_4, +item_5}:
          keep_hub_send(ks, (Nat.is_le(8n, age) || Bool.not(B.slow(List.get(&2, B.Part, parts, to_3)))), parts, t, me, item, from, gate, age, sand, coal, silicon, k_2, to_3, dir_4, w, h_w)

def kind_hub_go(+got: Maybe<&2, B.Found>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +w: B.Work) -> {smelt(moved(B.hub_go(got, parts, t, me, item, from, gate, age, sand, coal, silicon, w))) == False{} : Bool}:
  match got:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Found{+k_2, +to_3, +dir_4, +item_5}:
          kind_hub_send((Nat.is_le(8n, age) || Bool.not(B.slow(List.get(&2, B.Part, parts, to_3)))), parts, t, me, item, from, gate, age, sand, coal, silicon, k_2, to_3, dir_4, w)

def keep_hub(+ks: +List<Bool>, +held: Maybe<&2, M.Item>, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work, +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fits_Moved(ks, B.hub(held, from, gate, age, sand, coal, silicon, parts, t, me, near, w))):
  match held:
    case None{}:
      h_w
    case Some{+y_1}:
      keep_hub_go(ks, B.scan(near, B.cycle(y_1, sand, coal, silicon), parts, B.cells_of(w), B.plain(me), B.only(y_1, B.skip_if(gate, from))), parts, t, me, y_1, from, gate, Nat.min(8n, 1n+age), sand, coal, silicon, w, h_w)

def kind_hub(+held: Maybe<&2, M.Item>, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work) -> {smelt(moved(B.hub(held, from, gate, age, sand, coal, silicon, parts, t, me, near, w))) == False{} : Bool}:
  match held:
    case None{}:
      {==}
    case Some{+y_1}:
      kind_hub_go(B.scan(near, B.cycle(y_1, sand, coal, silicon), parts, B.cells_of(w), B.plain(me), B.only(y_1, B.skip_if(gate, from))), parts, t, me, y_1, from, gate, Nat.min(8n, 1n+age), sand, coal, silicon, w)

def keep_ripe_give(+ks: +List<Bool>, +ripe: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work, +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fitsM_Work(ks, B.ripe_give(ripe, parts, t, to, dir, f, item, w))):
  match ripe:
    case True{}:
      keep_give(ks, parts, t, to, dir, f, item, w, h_w)
    case False{}:
      {==}

def keep_lane_go(+ks: +List<Bool>, +got: Maybe<&2, B.Work>, +item: M.Item, +age: Nat, +rest: +List<B.Parcel>, +w: B.Work, +h_got: M.Yes(fitsM_Work(ks, got)), +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fits_Passed(ks, B.lane_go(got, item, age, rest, w))):
  match got:
    case None{}:
      h_w
    case Some{+y_1}:
      h_got

def keep_lane(+ks: +List<Bool>, +q: +List<B.Parcel>, +wait: Nat, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +w: B.Work, +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fits_Passed(ks, B.lane(q, wait, parts, t, to, dir, f, w))):
  match q:
    case Nil{}:
      h_w
    case Con{+x_1, +r_2}:
      match x_1:
        case B.Parcel{+item_3, +age_4}:
          keep_lane_go(ks, B.ripe_give(Nat.is_le(wait, age_4), parts, t, to, dir, f, item_3, w), item_3, age_4, r_2, w, keep_ripe_give(ks, Nat.is_le(wait, age_4), parts, t, to, dir, f, item_3, w, h_w), h_w)

def keep_cross_s(+ks: +List<Bool>, +ps: B.Passed, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +t: B.Tick, +h_ps: M.Yes(fits_Passed(ks, ps))) -> M.Yes(fits_Moved(ks, B.cross_s(ps, e, n, w, t))):
  match ps:
    case B.Passed{+rest_1, +work_2}:
      h_ps

def kind_cross_s(+ps: B.Passed, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +t: B.Tick) -> {smelt(moved(B.cross_s(ps, e, n, w, t))) == False{} : Bool}:
  match ps:
    case B.Passed{+rest_1, +work_2}:
      {==}

def keep_cross_w(+ks: +List<Bool>, +pw: B.Passed, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +s: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: B.Four, +h_pw: M.Yes(fits_Passed(ks, pw))) -> M.Yes(fits_Moved(ks, B.cross_w(pw, e, n, s, parts, t, me, near))):
  match pw:
    case B.Passed{+rest_1, +work_2}:
      keep_cross_s(ks, B.lane(s, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(me), work_2), e, n, rest_1, t, keep_lane(ks, s, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(me), work_2, h_pw))

def kind_cross_w(+pw: B.Passed, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +s: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: B.Four) -> {smelt(moved(B.cross_w(pw, e, n, s, parts, t, me, near))) == False{} : Bool}:
  match pw:
    case B.Passed{+rest_1, +work_2}:
      kind_cross_s(B.lane(s, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(me), work_2), e, n, rest_1, t)

def keep_cross_n(+ks: +List<Bool>, +pn: B.Passed, +e: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: B.Four, +h_pn: M.Yes(fits_Passed(ks, pn))) -> M.Yes(fits_Moved(ks, B.cross_n(pn, e, w, s, parts, t, me, near))):
  match pn:
    case B.Passed{+rest_1, +work_2}:
      keep_cross_w(ks, B.lane(w, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(me), work_2), e, rest_1, s, parts, t, me, near, keep_lane(ks, w, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(me), work_2, h_pn))

def kind_cross_n(+pn: B.Passed, +e: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: B.Four) -> {smelt(moved(B.cross_n(pn, e, w, s, parts, t, me, near))) == False{} : Bool}:
  match pn:
    case B.Passed{+rest_1, +work_2}:
      kind_cross_w(B.lane(w, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(me), work_2), e, rest_1, s, parts, t, me, near)

def keep_cross_e(+ks: +List<Bool>, +pe: B.Passed, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: B.Four, +h_pe: M.Yes(fits_Passed(ks, pe))) -> M.Yes(fits_Moved(ks, B.cross_e(pe, n, w, s, parts, t, me, near))):
  match pe:
    case B.Passed{+rest_1, +work_2}:
      keep_cross_n(ks, B.lane(n, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(me), work_2), rest_1, w, s, parts, t, me, near, keep_lane(ks, n, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(me), work_2, h_pe))

def kind_cross_e(+pe: B.Passed, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: B.Four) -> {smelt(moved(B.cross_e(pe, n, w, s, parts, t, me, near))) == False{} : Bool}:
  match pe:
    case B.Passed{+rest_1, +work_2}:
      kind_cross_n(B.lane(n, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(me), work_2), rest_1, w, s, parts, t, me, near)

def keep_cross(+ks: +List<Bool>, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: B.Four, +v: B.Work, +h_v: M.Yes(fits_Work(ks, v))) -> M.Yes(fits_Moved(ks, B.cross(e, n, w, s, parts, t, me, near, v))):
  keep_cross_e(ks, B.lane(e, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(me), v), n, w, s, parts, t, me, near, keep_lane(ks, e, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(me), v, h_v))

def kind_cross(+e: +List<B.Parcel>, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: B.Four, +v: B.Work) -> {smelt(moved(B.cross(e, n, w, s, parts, t, me, near, v))) == False{} : Bool}:
  kind_cross_e(B.lane(e, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(me), v), n, w, s, parts, t, me, near)

def keep_bridge_out(+ks: +List<Bool>, +beat: Bool, +q: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work, +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fits_Passed(ks, B.bridge_out(beat, q, parts, t, me, to, dir, w))):
  match beat:
    case True{}:
      keep_lane(ks, q, 74n, parts, t, Some{to}, dir, B.linked(me), w, h_w)
    case False{}:
      h_w

def keep_bridge_done(+ks: +List<Bool>, +ps: B.Passed, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +h_ps: M.Yes(fits_Passed(ks, ps))) -> M.Yes(fits_Moved(ks, B.bridge_done(ps, sand, coal, silicon, take, turn))):
  match ps:
    case B.Passed{+rest_1, +work_2}:
      h_ps

def kind_bridge_done(+ps: B.Passed, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat) -> {smelt(moved(B.bridge_done(ps, sand, coal, silicon, take, turn))) == False{} : Bool}:
  match ps:
    case B.Passed{+rest_1, +work_2}:
      {==}

def keep_bridge(+ks: +List<Bool>, +tk: B.Taken, +buffer: +List<B.Parcel>, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work, +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fits_Moved(ks, B.bridge(tk, buffer, turn, parts, t, me, to, dir, w))):
  match tk:
    case B.Taken{+item_1, +sand_2, +coal_3, +silicon_4, +take_5}:
      keep_bridge_done(ks, B.bridge_out(B.beat_of(t), B.pushed(item_1, buffer), parts, t, me, to, dir, w), sand_2, coal_3, silicon_4, take_5, turn, keep_bridge_out(ks, B.beat_of(t), B.pushed(item_1, buffer), parts, t, me, to, dir, w, h_w))

def kind_bridge(+tk: B.Taken, +buffer: +List<B.Parcel>, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work) -> {smelt(moved(B.bridge(tk, buffer, turn, parts, t, me, to, dir, w))) == False{} : Bool}:
  match tk:
    case B.Taken{+item_1, +sand_2, +coal_3, +silicon_4, +take_5}:
      kind_bridge_done(B.bridge_out(B.beat_of(t), B.pushed(item_1, buffer), parts, t, me, to, dir, w), sand_2, coal_3, silicon_4, take_5, turn)

def keep_phase_back(+ks: +List<Bool>, +got: Maybe<&2, B.Work>, +i: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +count: Nat, +w: B.Work, +h_got: M.Yes(fitsM_Work(ks, got)), +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fits_Moved(ks, B.phase_back(got, i, sand, coal, silicon, take, turn, count, w))):
  match got:
    case None{}:
      h_w
    case Some{+y_1}:
      h_got

def kind_phase_back(+got: Maybe<&2, B.Work>, +i: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +count: Nat, +w: B.Work) -> {smelt(moved(B.phase_back(got, i, sand, coal, silicon, take, turn, count, w))) == False{} : Bool}:
  match got:
    case None{}:
      same_true(smelt(B.stock_add(i, sand, coal, silicon, take, turn, Nil{}, count, True{})), False{}, stock_kind(i, sand, coal, silicon, take, turn, Nil{}, count, True{}))
    case Some{+y_1}:
      {==}

def keep_phase_sent(+ks: +List<Bool>, +tk: B.Taken, +count: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work, +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fits_Moved(ks, B.phase_sent(tk, count, turn, parts, t, me, to, dir, w))):
  match tk:
    case B.Taken{+item_1, +sand_2, +coal_3, +silicon_4, +take_5}:
      match item_1:
        case None{}:
          h_w
        case Some{+y_6}:
          keep_phase_back(ks, B.give(parts, t, Some{to}, dir, B.linked(me), y_6, w), y_6, sand_2, coal_3, silicon_4, take_5, turn, count, w, keep_give(ks, parts, t, Some{to}, dir, B.linked(me), y_6, w, h_w), h_w)

def kind_phase_sent(+tk: B.Taken, +count: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work) -> {smelt(moved(B.phase_sent(tk, count, turn, parts, t, me, to, dir, w))) == False{} : Bool}:
  match tk:
    case B.Taken{+item_1, +sand_2, +coal_3, +silicon_4, +take_5}:
      match item_1:
        case None{}:
          {==}
        case Some{+y_6}:
          kind_phase_back(B.give(parts, t, Some{to}, dir, B.linked(me), y_6, w), y_6, sand_2, coal_3, silicon_4, take_5, turn, count, w)

def keep_phase_go(+ks: +List<Bool>, +now: Bool, +count: Nat, +take: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work, +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fits_Moved(ks, B.phase_go(now, count, take, sand, coal, silicon, turn, parts, t, me, to, dir, w))):
  match now:
    case True{}:
      keep_phase_sent(ks, B.take3(take, sand, coal, silicon), Nat.sub(count, 2n), turn, parts, t, me, to, dir, w, h_w)
    case False{}:
      h_w

def kind_phase_go(+now: Bool, +count: Nat, +take: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work) -> {smelt(moved(B.phase_go(now, count, take, sand, coal, silicon, turn, parts, t, me, to, dir, w))) == False{} : Bool}:
  match now:
    case True{}:
      kind_phase_sent(B.take3(take, sand, coal, silicon), Nat.sub(count, 2n), turn, parts, t, me, to, dir, w)
    case False{}:
      {==}

def keep_out_go(+ks: +List<Bool>, +s: Maybe<&2, B.Sent>, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +w: B.Work, +h_s: M.Yes(fitsM_Sent(ks, s)), +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fits_Moved(ks, B.out_go(s, sand, coal, silicon, take, turn, buffer, count, w))):
  match s:
    case None{}:
      h_w
    case Some{+y_1}:
      match y_1:
        case B.Sent{+turn_2, +item_3, +work_4}:
          h_s

def kind_out_go(+s: Maybe<&2, B.Sent>, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +w: B.Work) -> {smelt(moved(B.out_go(s, sand, coal, silicon, take, turn, buffer, count, w))) == False{} : Bool}:
  match s:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Sent{+turn_2, +item_3, +work_4}:
          less_kind(item_3, sand, coal, silicon, take, turn_2, buffer, count)

def keep_hand_out(+ks: +List<Bool>, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +open: B.Sides, +near: +List<B.Way>, +w: B.Work, +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fits_Moved(ks, B.hand_out(sand, coal, silicon, take, turn, buffer, count, parts, t, me, open, near, w))):
  keep_out_go(ks, B.emit(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}), parts, t, B.plain(me), w), sand, coal, silicon, take, turn, buffer, count, w, keep_emit(ks, B.scan(near, turn, parts, B.cells_of(w), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}), parts, t, B.plain(me), w, h_w), h_w)

def kind_hand_out(+sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +open: B.Sides, +near: +List<B.Way>, +w: B.Work) -> {smelt(moved(B.hand_out(sand, coal, silicon, take, turn, buffer, count, parts, t, me, open, near, w))) == False{} : Bool}:
  kind_out_go(B.emit(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}), parts, t, B.plain(me), w), sand, coal, silicon, take, turn, buffer, count, w)

def keep_span(+ks: +List<Bool>, +to: Maybe<&2, B.Way>, +phase: Bool, +powered: Bool, +open: B.Sides, +near: +List<B.Way>, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fits_Moved(ks, B.span(to, phase, powered, open, near, sand, coal, silicon, take, turn, buffer, count, had, parts, t, me, w))):
  match to:
    case None{}:
      keep_hand_out(ks, sand, coal, silicon, take, turn, buffer, count, parts, t, me, open, near, w, h_w)
    case Some{+y_1}:
      match y_1:
        case B.Way{+to_2, +dir_3}:
          match phase:
            case True{}:
              keep_phase_go(ks, Nat.is_le(2n, Nat.add(count, M.ones((B.warm_of(t) && (powered && had))))), Nat.add(count, M.ones((B.warm_of(t) && (powered && had)))), take, sand, coal, silicon, turn, parts, t, me, to_2, dir_3, w, h_w)
            case False{}:
              keep_bridge(ks, B.room_take(Nat.is_lt(B.qlen(buffer), 14n), take, sand, coal, silicon), B.older(buffer, 74n), turn, parts, t, me, to_2, dir_3, w, h_w)

def kind_span(+to: Maybe<&2, B.Way>, +phase: Bool, +powered: Bool, +open: B.Sides, +near: +List<B.Way>, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work) -> {smelt(moved(B.span(to, phase, powered, open, near, sand, coal, silicon, take, turn, buffer, count, had, parts, t, me, w))) == False{} : Bool}:
  match to:
    case None{}:
      kind_hand_out(sand, coal, silicon, take, turn, buffer, count, parts, t, me, open, near, w)
    case Some{+y_1}:
      match y_1:
        case B.Way{+to_2, +dir_3}:
          match phase:
            case True{}:
              kind_phase_go(Nat.is_le(2n, Nat.add(count, M.ones((B.warm_of(t) && (powered && had))))), Nat.add(count, M.ones((B.warm_of(t) && (powered && had)))), take, sand, coal, silicon, turn, parts, t, me, to_2, dir_3, w)
            case False{}:
              kind_bridge(B.room_take(Nat.is_lt(B.qlen(buffer), 14n), take, sand, coal, silicon), B.older(buffer, 74n), turn, parts, t, me, to_2, dir_3, w)

def keep_lifted(+ks: +List<Bool>, +got: Maybe<&2, B.Work>, +from: Nat, +to: Nat, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32, +w: B.Work, +h_got: M.Yes(fitsM_Work(ks, got)), +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fits_Moved(ks, B.lifted(got, from, to, item, sorted, now, full, w))):
  match got:
    case None{}:
      keep_lose(ks, w, h_w)
    case Some{+y_1}:
      keep_stored(ks, B.less_one(B.cell_at(B.cells_of(y_1), Some{from}), item), False{}, Some{from}, y_1, h_got, own_less(B.cell_at(B.cells_of(y_1), Some{from}), item, ks, Some{from}, own_at(ks, B.cells_of(y_1), Some{from}, keep_cells_of(ks, y_1, h_got))))

def kind_lifted(+got: Maybe<&2, B.Work>, +from: Nat, +to: Nat, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32, +w: B.Work) -> {smelt(moved(B.lifted(got, from, to, item, sorted, now, full, w))) == False{} : Bool}:
  match got:
    case None{}:
      {==}
    case Some{+y_1}:
      {==}

def keep_moving(+ks: +List<Bool>, +yes: Bool, +to: Nat, +dir: Game.Rot, +from: Nat, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fits_Moved(ks, B.moving(yes, to, dir, from, item, sorted, now, full, parts, t, me, w))):
  match yes:
    case True{}:
      keep_lifted(ks, B.give(parts, t, Some{to}, dir, B.plain(me), item, w), from, to, item, sorted, now, full, w, keep_give(ks, parts, t, Some{to}, dir, B.plain(me), item, w, h_w), h_w)
    case False{}:
      h_w

def kind_moving(+yes: Bool, +to: Nat, +dir: Game.Rot, +from: Nat, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work) -> {smelt(moved(B.moving(yes, to, dir, from, item, sorted, now, full, parts, t, me, w))) == False{} : Bool}:
  match yes:
    case True{}:
      kind_lifted(B.give(parts, t, Some{to}, dir, B.plain(me), item, w), from, to, item, sorted, now, full, w)
    case False{}:
      {==}

def keep_move(+ks: +List<Bool>, +to: Maybe<&2, B.Stat>, +from: Maybe<&2, B.Stat>, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fits_Moved(ks, B.move(to, from, item, sorted, now, full, parts, t, me, w))):
  match to:
    case None{}:
      h_w
    case Some{+y_1}:
      match y_1:
        case B.Stat{+to_2, +dir_3, +used_4, +load_5, +gives_6, +takes_7}:
          match from:
            case None{}:
              h_w
            case Some{+y_8}:
              match y_8:
                case B.Stat{+to_9, +dir_10, +used_11, +load_12, +gives_13, +takes_14}:
                  keep_moving(ks, (Bool.not(Nat.is_eq(load_12, load_5)) || Bool.not(takes_14)), to_2, dir_3, to_9, item, sorted, now, full, parts, t, me, w, h_w)

def kind_move(+to: Maybe<&2, B.Stat>, +from: Maybe<&2, B.Stat>, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work) -> {smelt(moved(B.move(to, from, item, sorted, now, full, parts, t, me, w))) == False{} : Bool}:
  match to:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Stat{+to_2, +dir_3, +used_4, +load_5, +gives_6, +takes_7}:
          match from:
            case None{}:
              {==}
            case Some{+y_8}:
              match y_8:
                case B.Stat{+to_9, +dir_10, +used_11, +load_12, +gives_13, +takes_14}:
                  kind_moving((Bool.not(Nat.is_eq(load_12, load_5)) || Bool.not(takes_14)), to_2, dir_3, to_9, item, sorted, now, full, parts, t, me, w)

def keep_sorted_move(+ks: +List<Bool>, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fits_Moved(ks, B.sorted_move(item, sorted, now, full, parts, t, me, w))):
  keep_move(ks, B.first_taker(sorted), B.last_giver(sorted), item, sorted, now, full, parts, t, me, w, h_w)

def kind_sorted_move(+item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work) -> {smelt(moved(B.sorted_move(item, sorted, now, full, parts, t, me, w))) == False{} : Bool}:
  kind_move(B.first_taker(sorted), B.last_giver(sorted), item, sorted, now, full, parts, t, me, w)

def keep_act(+ks: +List<Bool>, +c: Maybe<&2, B.Chosen>, +now: U32, +full: U32, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fits_Moved(ks, B.act(c, now, full, last, ps, parts, t, me, w))):
  match c:
    case None{}:
      h_w
    case Some{+y_1}:
      match y_1:
        case B.Chosen{+item_2, +stats_3}:
          keep_sorted_move(ks, item_2, B.sort(B.bump(stats_3), Nil{}), now, full, parts, t, me, w, h_w)

def kind_act(+c: Maybe<&2, B.Chosen>, +now: U32, +full: U32, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work) -> {smelt(moved(B.act(c, now, full, last, ps, parts, t, me, w))) == False{} : Bool}:
  match c:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Chosen{+item_2, +stats_3}:
          kind_sorted_move(item_2, B.sort(B.bump(stats_3), Nil{}), now, full, parts, t, me, w)

def keep_lifting(+ks: +List<Bool>, +few: Bool, +wait: Bool, +set: Maybe<&2, M.Item>, +timer: U32, +now: U32, +full: U32, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fits_Moved(ks, B.lifting(few, wait, set, timer, now, full, last, ps, parts, t, me, w))):
  match few:
    case True{}:
      h_w
    case False{}:
      match wait:
        case True{}:
          h_w
        case False{}:
          keep_act(ks, B.choose(set, last, ps, parts, B.cells_of(w), me), now, full, last, ps, parts, t, me, w, h_w)

def kind_lifting(+few: Bool, +wait: Bool, +set: Maybe<&2, M.Item>, +timer: U32, +now: U32, +full: U32, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work) -> {smelt(moved(B.lifting(few, wait, set, timer, now, full, last, ps, parts, t, me, w))) == False{} : Bool}:
  match few:
    case True{}:
      {==}
    case False{}:
      match wait:
        case True{}:
          {==}
        case False{}:
          kind_act(B.choose(set, last, ps, parts, B.cells_of(w), me), now, full, last, ps, parts, t, me, w)

def keep_lifter(+ks: +List<Bool>, +set: Maybe<&2, M.Item>, +unit: U32, +full: U32, +timer: U32, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fits_Moved(ks, B.lifter(set, unit, full, timer, last, ps, parts, t, me, w))):
  keep_lifting(ks, Nat.is_lt(List.length(&2, B.Partner, ps), 2n), U32.is_lt((timer + unit : U32), full), set, timer, (timer + unit : U32), full, last, ps, parts, t, me, w, h_w)

def kind_lifter(+set: Maybe<&2, M.Item>, +unit: U32, +full: U32, +timer: U32, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work) -> {smelt(moved(B.lifter(set, unit, full, timer, last, ps, parts, t, me, w))) == False{} : Bool}:
  kind_lifting(Nat.is_lt(List.length(&2, B.Partner, ps), 2n), U32.is_lt((timer + unit : U32), full), set, timer, (timer + unit : U32), full, last, ps, parts, t, me, w)

def keep_tray_done(done: Bool, +k: Nat, +v: B.Work, +p: Nat, +last: Maybe<&2, M.Item>, +c: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +ks: +List<Bool>,
  g: M.Yes(fits_Work(ks, v)), h: M.Yes(fits_Moved(ks, B.pour_out(p, last, c, k, parts, t, i, near, v)))) ->
    M.Yes(fits_Moved(ks, B.tray_done(done, k, v, n => w => B.pour_out(p, last, c, n, parts, t, i, near, w)))):
  match done:
    case True{}:
      g
    case False{}:
      h

def keep_poured(out: Maybe<&2, B.Sent>, +p: Nat, +last: Maybe<&2, M.Item>, +count: Nat, +turn: Nat, +w: B.Work, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +ks: +List<Bool>,
  +g: M.Yes(fitsM_Sent(ks, out)), +g2: M.Yes(fits_Work(ks, w)),
  h: @+k:Nat -> @+v:B.Work -> M.Yes(fits_Work(ks, v)) -> M.Yes(fits_Moved(ks, B.pour_out(p, last, Nat.sub(count, 1n), k, parts, t, i, near, v)))) ->
    M.Yes(fits_Moved(ks, B.poured(out, last, count, turn, w, n => x => B.pour_out(p, last, Nat.sub(count, 1n), n, parts, t, i, near, x)))):
  match out:
    case None{}:
      g2
    case Some{B.Sent{+k, item, +v}}:
      keep_tray_done(Nat.is_eq(count, 1n), k, v, p, last, Nat.sub(count, 1n), parts, t, i, near, ks, g, h(k, v, g))

def keep_pour_out(+ks: +List<Bool>, fuel: Nat, +last: Maybe<&2, M.Item>, +count: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: B.Work,
    +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fits_Moved(ks, B.pour_out(fuel, last, count, turn, parts, t, i, near, w))):
  match fuel:
    case 0n:
      h_w
    case 1n++p:
      keep_poured(B.unload(parts, t, i, near, turn, B.tray_offer(last), w), p, last, count, turn, w, parts, t, i, near, ks, keep_unload(ks, parts, t, i, near, turn, B.tray_offer(last), w, h_w), h_w,
        +k => +v => +g => keep_pour_out(ks, p, last, Nat.sub(count, 1n), k, parts, t, i, near, v, g))

def kind_tray_done(done: Bool, +k: Nat, +v: B.Work, +p: Nat, +last: Maybe<&2, M.Item>, +c: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>,
  h: {smelt(moved(B.pour_out(p, last, c, k, parts, t, i, near, v))) == False{} : Bool}) ->
    {smelt(moved(B.tray_done(done, k, v, n => w => B.pour_out(p, last, c, n, parts, t, i, near, w)))) == False{} : Bool}:
  match done:
    case True{}:
      {==}
    case False{}:
      h

def kind_poured(out: Maybe<&2, B.Sent>, +p: Nat, +last: Maybe<&2, M.Item>, +count: Nat, +turn: Nat, +w: B.Work, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>,
  h: @+k:Nat -> @+v:B.Work -> {smelt(moved(B.pour_out(p, last, Nat.sub(count, 1n), k, parts, t, i, near, v))) == False{} : Bool}) ->
    {smelt(moved(B.poured(out, last, count, turn, w, n => x => B.pour_out(p, last, Nat.sub(count, 1n), n, parts, t, i, near, x)))) == False{} : Bool}:
  match out:
    case None{}:
      {==}
    case Some{B.Sent{+k, item, +v}}:
      kind_tray_done(Nat.is_eq(count, 1n), k, v, p, last, Nat.sub(count, 1n), parts, t, i, near, h(k, v))

def kind_pour_out(fuel: Nat, +last: Maybe<&2, M.Item>, +count: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: B.Work) ->
    {smelt(moved(B.pour_out(fuel, last, count, turn, parts, t, i, near, w))) == False{} : Bool}:
  match fuel:
    case 0n:
      {==}
    case 1n++p:
      kind_poured(B.unload(parts, t, i, near, turn, B.tray_offer(last), w), p, last, count, turn, w, parts, t, i, near,
        +k => +v => kind_pour_out(p, last, Nat.sub(count, 1n), k, parts, t, i, near, v))

def keep_pass_to(+ks: +List<Bool>, +front: Maybe<&2, Nat>, +part: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>, +last: Maybe<&2, M.Item>, +count: Nat, +warm: Nat, +turn: Nat, +w: B.Work, +h_w: M.Yes(fits_Work(ks, w)), +own: M.Yes(own(ks, front, cell))) -> M.Yes(fits_Moved(ks, B.pass_to(front, part, cell, last, count, warm, turn, w))):
  match front:
    case None{}:
      h_w
    case Some{+y_1}:
      match part:
        case None{}:
          h_w
        case Some{+y_2}:
          match y_2:
            case B.Track{+speed_3, +armored_4, +rot_5, +front_6, +aligned_7}:
              h_w
            case B.Oven{+powered_8, +gain_9, +full_10, +near_11}:
              h_w
            case B.Hub{+near_12}:
              h_w
            case B.Cross{+near_13}:
              h_w
            case B.Span{+phase_14, +powered_15, +to_16, +open_17, +near_18}:
              h_w
            case B.Gate{+kind_19, +item_20, +near_21}:
              h_w
            case B.Lifter{+item_22, +unit_23, +full_24}:
              h_w
            case B.Stack{+dock_25, +front_26, +near_27}:
              match cell:
                case None{}:
                  h_w
                case Some{+y_28}:
                  match y_28:
                    case B.Belt{+load_29, +low_30, +nap_31}:
                      h_w
                    case B.Smelt{+coal_32, +sand_33, +made_34, +progress_35, +turn_36}:
                      h_w
                    case B.Held{+item_37, +from_38, +gate_39, +age_40, +sand_41, +coal_42, +silicon_43}:
                      h_w
                    case B.Lanes{+seen_44, +e_45, +n_46, +w_47, +s_48}:
                      h_w
                    case B.Stock{+sand_49, +coal_50, +silicon_51, +take_52, +turn_53, +buffer_54, +count_55, +had_56}:
                      h_w
                    case B.Flips{+e_57, +n_58, +w_59, +s_60}:
                      h_w
                    case B.Lift{+timer_61, +last_62, +partners_63}:
                      h_w
                    case B.Tray{+last_64, +count_65, +full_66, +cool_67, +warm_68, +turn_69}:
                      match full_66:
                        case True{}:
                          h_w
                        case False{}:
                          keep_put(ks, y_1, B.Tray{last, Nat.add(count_65, count), True{}, 16n, 0n, turn_69}, False{}, w, h_w, own)
                    case B.Still{}:
                      h_w
            case B.Sink{}:
              h_w
            case B.Fixed{}:
              h_w

def kind_pass_to(+front: Maybe<&2, Nat>, +part: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>, +last: Maybe<&2, M.Item>, +count: Nat, +warm: Nat, +turn: Nat, +w: B.Work) -> {smelt(moved(B.pass_to(front, part, cell, last, count, warm, turn, w))) == False{} : Bool}:
  match front:
    case None{}:
      {==}
    case Some{+y_1}:
      match part:
        case None{}:
          {==}
        case Some{+y_2}:
          match y_2:
            case B.Track{+speed_3, +armored_4, +rot_5, +front_6, +aligned_7}:
              {==}
            case B.Oven{+powered_8, +gain_9, +full_10, +near_11}:
              {==}
            case B.Hub{+near_12}:
              {==}
            case B.Cross{+near_13}:
              {==}
            case B.Span{+phase_14, +powered_15, +to_16, +open_17, +near_18}:
              {==}
            case B.Gate{+kind_19, +item_20, +near_21}:
              {==}
            case B.Lifter{+item_22, +unit_23, +full_24}:
              {==}
            case B.Stack{+dock_25, +front_26, +near_27}:
              match cell:
                case None{}:
                  {==}
                case Some{+y_28}:
                  match y_28:
                    case B.Belt{+load_29, +low_30, +nap_31}:
                      {==}
                    case B.Smelt{+coal_32, +sand_33, +made_34, +progress_35, +turn_36}:
                      {==}
                    case B.Held{+item_37, +from_38, +gate_39, +age_40, +sand_41, +coal_42, +silicon_43}:
                      {==}
                    case B.Lanes{+seen_44, +e_45, +n_46, +w_47, +s_48}:
                      {==}
                    case B.Stock{+sand_49, +coal_50, +silicon_51, +take_52, +turn_53, +buffer_54, +count_55, +had_56}:
                      {==}
                    case B.Flips{+e_57, +n_58, +w_59, +s_60}:
                      {==}
                    case B.Lift{+timer_61, +last_62, +partners_63}:
                      {==}
                    case B.Tray{+last_64, +count_65, +full_66, +cool_67, +warm_68, +turn_69}:
                      match full_66:
                        case True{}:
                          {==}
                        case False{}:
                          {==}
                    case B.Still{}:
                      {==}
            case B.Sink{}:
              {==}
            case B.Fixed{}:
              {==}

def keep_pass_on(+ks: +List<Bool>, +go: Bool, +front: Maybe<&2, Nat>, +last: Maybe<&2, M.Item>, +count: Nat, +warm: Nat, +turn: Nat, +parts: +List<B.Part>, +w: B.Work, +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fits_Moved(ks, B.pass_on(go, front, last, count, warm, turn, parts, w))):
  match go:
    case True{}:
      keep_pass_to(ks, front, B.part_at(parts, front), B.cell_at(B.cells_of(w), front), last, count, warm, turn, w, h_w, own_at(ks, B.cells_of(w), front, keep_cells_of(ks, w, h_w)))
    case False{}:
      h_w

def kind_pass_on(+go: Bool, +front: Maybe<&2, Nat>, +last: Maybe<&2, M.Item>, +count: Nat, +warm: Nat, +turn: Nat, +parts: +List<B.Part>, +w: B.Work) -> {smelt(moved(B.pass_on(go, front, last, count, warm, turn, parts, w))) == False{} : Bool}:
  match go:
    case True{}:
      kind_pass_to(front, B.part_at(parts, front), B.cell_at(B.cells_of(w), front), last, count, warm, turn, w)
    case False{}:
      {==}

def keep_hauling(+ks: +List<Bool>, +go: Bool, +dock: B.Dock, +front: Maybe<&2, Nat>, +near: +List<B.Way>, +last: Maybe<&2, M.Item>, +count: Nat, +full: Bool, +cool: Nat, +warm: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fits_Moved(ks, B.hauling(go, dock, front, near, last, count, full, cool, warm, turn, parts, t, i, w))):
  match go:
    case True{}:
      match dock:
        case B.Hauls{}:
          keep_pass_on(ks, True{}, front, last, count, warm, turn, parts, w, h_w)
        case B.Loads{}:
          keep_pass_on(ks, Nat.is_lt(9n, count), front, last, count, warm, turn, parts, w, h_w)
        case B.Unloads{}:
          keep_pour_out(ks, count, last, count, turn, parts, t, i, near, w, h_w)
    case False{}:
      h_w

def kind_hauling(+go: Bool, +dock: B.Dock, +front: Maybe<&2, Nat>, +near: +List<B.Way>, +last: Maybe<&2, M.Item>, +count: Nat, +full: Bool, +cool: Nat, +warm: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work) -> {smelt(moved(B.hauling(go, dock, front, near, last, count, full, cool, warm, turn, parts, t, i, w))) == False{} : Bool}:
  match go:
    case True{}:
      match dock:
        case B.Hauls{}:
          kind_pass_on(True{}, front, last, count, warm, turn, parts, w)
        case B.Loads{}:
          kind_pass_on(Nat.is_lt(9n, count), front, last, count, warm, turn, parts, w)
        case B.Unloads{}:
          kind_pour_out(count, last, count, turn, parts, t, i, near, w)
    case False{}:
      {==}

def keep_haul(+ks: +List<Bool>, +dock: B.Dock, +front: Maybe<&2, Nat>, +near: +List<B.Way>, +last: Maybe<&2, M.Item>, +count: Nat, +full: Bool, +cool: Nat, +warm: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fits_Moved(ks, B.haul(dock, front, near, last, count, full, cool, warm, turn, parts, t, i, w))):
  keep_hauling(ks, (full && Nat.is_eq(cool, 0n)), dock, front, near, last, count, full, cool, warm, turn, parts, t, i, w, h_w)

def kind_haul(+dock: B.Dock, +front: Maybe<&2, Nat>, +near: +List<B.Way>, +last: Maybe<&2, M.Item>, +count: Nat, +full: Bool, +cool: Nat, +warm: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work) -> {smelt(moved(B.haul(dock, front, near, last, count, full, cool, warm, turn, parts, t, i, w))) == False{} : Bool}:
  kind_hauling((full && Nat.is_eq(cool, 0n)), dock, front, near, last, count, full, cool, warm, turn, parts, t, i, w)

def keep_update(+ks: +List<Bool>, +part: Maybe<&2, B.Part>, +c: B.Cell, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fits_Moved(ks, B.update(part, c, parts, t, i, w))):
  match part:
    case None{}:
      h_w
    case Some{+y_1}:
      match y_1:
        case B.Track{+speed_2, +armored_3, +rot_4, +front_5, +aligned_6}:
          match c:
            case B.Belt{+load_7, +low_8, +nap_9}:
              keep_roll(ks, load_7, nap_9, speed_2, B.limit(aligned_6, front_5, B.cells_of(w)), parts, t, B.Lane{i, front_5, rot_4}, w, h_w)
            case B.Smelt{+coal_10, +sand_11, +made_12, +progress_13, +turn_14}:
              h_w
            case B.Held{+item_15, +from_16, +gate_17, +age_18, +sand_19, +coal_20, +silicon_21}:
              h_w
            case B.Lanes{+seen_22, +e_23, +n_24, +w_25, +s_26}:
              h_w
            case B.Stock{+sand_27, +coal_28, +silicon_29, +take_30, +turn_31, +buffer_32, +count_33, +had_34}:
              h_w
            case B.Flips{+e_35, +n_36, +w_37, +s_38}:
              h_w
            case B.Lift{+timer_39, +last_40, +partners_41}:
              h_w
            case B.Tray{+last_42, +count_43, +full_44, +cool_45, +warm_46, +turn_47}:
              h_w
            case B.Still{}:
              h_w
        case B.Oven{+powered_48, +gain_49, +full_50, +near_51}:
          match c:
            case B.Belt{+load_52, +low_53, +nap_54}:
              h_w
            case B.Smelt{+coal_55, +sand_56, +made_57, +progress_58, +turn_59}:
              keep_dump(ks, B.fire_of(t), parts, t, i, near_51, B.cook((powered_48 && (B.warm_of(t) && Nat.is_lt(made_57, 10n))), coal_55, sand_56, made_57, progress_58, turn_59, gain_49, full_50, parts, t, i, near_51, w), keep_cook(ks, (powered_48 && (B.warm_of(t) && Nat.is_lt(made_57, 10n))), coal_55, sand_56, made_57, progress_58, turn_59, gain_49, full_50, parts, t, i, near_51, w, h_w))
            case B.Held{+item_60, +from_61, +gate_62, +age_63, +sand_64, +coal_65, +silicon_66}:
              h_w
            case B.Lanes{+seen_67, +e_68, +n_69, +w_70, +s_71}:
              h_w
            case B.Stock{+sand_72, +coal_73, +silicon_74, +take_75, +turn_76, +buffer_77, +count_78, +had_79}:
              h_w
            case B.Flips{+e_80, +n_81, +w_82, +s_83}:
              h_w
            case B.Lift{+timer_84, +last_85, +partners_86}:
              h_w
            case B.Tray{+last_87, +count_88, +full_89, +cool_90, +warm_91, +turn_92}:
              h_w
            case B.Still{}:
              h_w
        case B.Hub{+near_93}:
          match c:
            case B.Belt{+load_94, +low_95, +nap_96}:
              h_w
            case B.Smelt{+coal_97, +sand_98, +made_99, +progress_100, +turn_101}:
              h_w
            case B.Held{+item_102, +from_103, +gate_104, +age_105, +sand_106, +coal_107, +silicon_108}:
              keep_hub(ks, item_102, from_103, gate_104, age_105, sand_106, coal_107, silicon_108, parts, t, i, near_93, w, h_w)
            case B.Lanes{+seen_109, +e_110, +n_111, +w_112, +s_113}:
              h_w
            case B.Stock{+sand_114, +coal_115, +silicon_116, +take_117, +turn_118, +buffer_119, +count_120, +had_121}:
              h_w
            case B.Flips{+e_122, +n_123, +w_124, +s_125}:
              h_w
            case B.Lift{+timer_126, +last_127, +partners_128}:
              h_w
            case B.Tray{+last_129, +count_130, +full_131, +cool_132, +warm_133, +turn_134}:
              h_w
            case B.Still{}:
              h_w
        case B.Cross{+near_135}:
          match c:
            case B.Belt{+load_136, +low_137, +nap_138}:
              h_w
            case B.Smelt{+coal_139, +sand_140, +made_141, +progress_142, +turn_143}:
              h_w
            case B.Held{+item_144, +from_145, +gate_146, +age_147, +sand_148, +coal_149, +silicon_150}:
              h_w
            case B.Lanes{+seen_151, +e_152, +n_153, +w_154, +s_155}:
              keep_cross(ks, e_152, n_153, w_154, s_155, parts, t, i, near_135, w, h_w)
            case B.Stock{+sand_156, +coal_157, +silicon_158, +take_159, +turn_160, +buffer_161, +count_162, +had_163}:
              h_w
            case B.Flips{+e_164, +n_165, +w_166, +s_167}:
              h_w
            case B.Lift{+timer_168, +last_169, +partners_170}:
              h_w
            case B.Tray{+last_171, +count_172, +full_173, +cool_174, +warm_175, +turn_176}:
              h_w
            case B.Still{}:
              h_w
        case B.Span{+phase_177, +powered_178, +to_179, +open_180, +near_181}:
          match c:
            case B.Belt{+load_182, +low_183, +nap_184}:
              h_w
            case B.Smelt{+coal_185, +sand_186, +made_187, +progress_188, +turn_189}:
              h_w
            case B.Held{+item_190, +from_191, +gate_192, +age_193, +sand_194, +coal_195, +silicon_196}:
              h_w
            case B.Lanes{+seen_197, +e_198, +n_199, +w_200, +s_201}:
              h_w
            case B.Stock{+sand_202, +coal_203, +silicon_204, +take_205, +turn_206, +buffer_207, +count_208, +had_209}:
              keep_span(ks, to_179, phase_177, powered_178, open_180, near_181, sand_202, coal_203, silicon_204, take_205, turn_206, buffer_207, count_208, had_209, parts, t, i, w, h_w)
            case B.Flips{+e_210, +n_211, +w_212, +s_213}:
              h_w
            case B.Lift{+timer_214, +last_215, +partners_216}:
              h_w
            case B.Tray{+last_217, +count_218, +full_219, +cool_220, +warm_221, +turn_222}:
              h_w
            case B.Still{}:
              h_w
        case B.Gate{+kind_223, +item_224, +near_225}:
          h_w
        case B.Lifter{+item_226, +unit_227, +full_228}:
          match c:
            case B.Belt{+load_229, +low_230, +nap_231}:
              h_w
            case B.Smelt{+coal_232, +sand_233, +made_234, +progress_235, +turn_236}:
              h_w
            case B.Held{+item_237, +from_238, +gate_239, +age_240, +sand_241, +coal_242, +silicon_243}:
              h_w
            case B.Lanes{+seen_244, +e_245, +n_246, +w_247, +s_248}:
              h_w
            case B.Stock{+sand_249, +coal_250, +silicon_251, +take_252, +turn_253, +buffer_254, +count_255, +had_256}:
              h_w
            case B.Flips{+e_257, +n_258, +w_259, +s_260}:
              h_w
            case B.Lift{+timer_261, +last_262, +partners_263}:
              keep_lifter(ks, item_226, unit_227, full_228, timer_261, last_262, partners_263, parts, t, i, w, h_w)
            case B.Tray{+last_264, +count_265, +full_266, +cool_267, +warm_268, +turn_269}:
              h_w
            case B.Still{}:
              h_w
        case B.Stack{+dock_270, +front_271, +near_272}:
          match c:
            case B.Belt{+load_273, +low_274, +nap_275}:
              h_w
            case B.Smelt{+coal_276, +sand_277, +made_278, +progress_279, +turn_280}:
              h_w
            case B.Held{+item_281, +from_282, +gate_283, +age_284, +sand_285, +coal_286, +silicon_287}:
              h_w
            case B.Lanes{+seen_288, +e_289, +n_290, +w_291, +s_292}:
              h_w
            case B.Stock{+sand_293, +coal_294, +silicon_295, +take_296, +turn_297, +buffer_298, +count_299, +had_300}:
              h_w
            case B.Flips{+e_301, +n_302, +w_303, +s_304}:
              h_w
            case B.Lift{+timer_305, +last_306, +partners_307}:
              h_w
            case B.Tray{+last_308, +count_309, +full_310, +cool_311, +warm_312, +turn_313}:
              keep_haul(ks, dock_270, front_271, near_272, last_308, count_309, full_310, Nat.sub(cool_311, 1n), Nat.sub(warm_312, 1n), turn_313, parts, t, i, w, h_w)
            case B.Still{}:
              h_w
        case B.Sink{}:
          h_w
        case B.Fixed{}:
          h_w

def kind_update(+part: Maybe<&2, B.Part>, +c: B.Cell, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work) -> {smelt(moved(B.update(part, c, parts, t, i, w))) == smelt(c) : Bool}:
  match part:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Track{+speed_2, +armored_3, +rot_4, +front_5, +aligned_6}:
          match c:
            case B.Belt{+load_7, +low_8, +nap_9}:
              kind_roll(load_7, nap_9, speed_2, B.limit(aligned_6, front_5, B.cells_of(w)), parts, t, B.Lane{i, front_5, rot_4}, w)
            case B.Smelt{+coal_10, +sand_11, +made_12, +progress_13, +turn_14}:
              {==}
            case B.Held{+item_15, +from_16, +gate_17, +age_18, +sand_19, +coal_20, +silicon_21}:
              {==}
            case B.Lanes{+seen_22, +e_23, +n_24, +w_25, +s_26}:
              {==}
            case B.Stock{+sand_27, +coal_28, +silicon_29, +take_30, +turn_31, +buffer_32, +count_33, +had_34}:
              {==}
            case B.Flips{+e_35, +n_36, +w_37, +s_38}:
              {==}
            case B.Lift{+timer_39, +last_40, +partners_41}:
              {==}
            case B.Tray{+last_42, +count_43, +full_44, +cool_45, +warm_46, +turn_47}:
              {==}
            case B.Still{}:
              {==}
        case B.Oven{+powered_48, +gain_49, +full_50, +near_51}:
          match c:
            case B.Belt{+load_52, +low_53, +nap_54}:
              {==}
            case B.Smelt{+coal_55, +sand_56, +made_57, +progress_58, +turn_59}:
              Equal.trans(Bool, smelt(moved(B.dump(B.fire_of(t), parts, t, i, near_51, B.cook((powered_48 && (B.warm_of(t) && Nat.is_lt(made_57, 10n))), coal_55, sand_56, made_57, progress_58, turn_59, gain_49, full_50, parts, t, i, near_51, w)))), smelt(moved(B.cook((powered_48 && (B.warm_of(t) && Nat.is_lt(made_57, 10n))), coal_55, sand_56, made_57, progress_58, turn_59, gain_49, full_50, parts, t, i, near_51, w))), True{}, kind_dump(B.fire_of(t), parts, t, i, near_51, B.cook((powered_48 && (B.warm_of(t) && Nat.is_lt(made_57, 10n))), coal_55, sand_56, made_57, progress_58, turn_59, gain_49, full_50, parts, t, i, near_51, w)), kind_cook((powered_48 && (B.warm_of(t) && Nat.is_lt(made_57, 10n))), coal_55, sand_56, made_57, progress_58, turn_59, gain_49, full_50, parts, t, i, near_51, w))
            case B.Held{+item_60, +from_61, +gate_62, +age_63, +sand_64, +coal_65, +silicon_66}:
              {==}
            case B.Lanes{+seen_67, +e_68, +n_69, +w_70, +s_71}:
              {==}
            case B.Stock{+sand_72, +coal_73, +silicon_74, +take_75, +turn_76, +buffer_77, +count_78, +had_79}:
              {==}
            case B.Flips{+e_80, +n_81, +w_82, +s_83}:
              {==}
            case B.Lift{+timer_84, +last_85, +partners_86}:
              {==}
            case B.Tray{+last_87, +count_88, +full_89, +cool_90, +warm_91, +turn_92}:
              {==}
            case B.Still{}:
              {==}
        case B.Hub{+near_93}:
          match c:
            case B.Belt{+load_94, +low_95, +nap_96}:
              {==}
            case B.Smelt{+coal_97, +sand_98, +made_99, +progress_100, +turn_101}:
              {==}
            case B.Held{+item_102, +from_103, +gate_104, +age_105, +sand_106, +coal_107, +silicon_108}:
              kind_hub(item_102, from_103, gate_104, age_105, sand_106, coal_107, silicon_108, parts, t, i, near_93, w)
            case B.Lanes{+seen_109, +e_110, +n_111, +w_112, +s_113}:
              {==}
            case B.Stock{+sand_114, +coal_115, +silicon_116, +take_117, +turn_118, +buffer_119, +count_120, +had_121}:
              {==}
            case B.Flips{+e_122, +n_123, +w_124, +s_125}:
              {==}
            case B.Lift{+timer_126, +last_127, +partners_128}:
              {==}
            case B.Tray{+last_129, +count_130, +full_131, +cool_132, +warm_133, +turn_134}:
              {==}
            case B.Still{}:
              {==}
        case B.Cross{+near_135}:
          match c:
            case B.Belt{+load_136, +low_137, +nap_138}:
              {==}
            case B.Smelt{+coal_139, +sand_140, +made_141, +progress_142, +turn_143}:
              {==}
            case B.Held{+item_144, +from_145, +gate_146, +age_147, +sand_148, +coal_149, +silicon_150}:
              {==}
            case B.Lanes{+seen_151, +e_152, +n_153, +w_154, +s_155}:
              kind_cross(e_152, n_153, w_154, s_155, parts, t, i, near_135, w)
            case B.Stock{+sand_156, +coal_157, +silicon_158, +take_159, +turn_160, +buffer_161, +count_162, +had_163}:
              {==}
            case B.Flips{+e_164, +n_165, +w_166, +s_167}:
              {==}
            case B.Lift{+timer_168, +last_169, +partners_170}:
              {==}
            case B.Tray{+last_171, +count_172, +full_173, +cool_174, +warm_175, +turn_176}:
              {==}
            case B.Still{}:
              {==}
        case B.Span{+phase_177, +powered_178, +to_179, +open_180, +near_181}:
          match c:
            case B.Belt{+load_182, +low_183, +nap_184}:
              {==}
            case B.Smelt{+coal_185, +sand_186, +made_187, +progress_188, +turn_189}:
              {==}
            case B.Held{+item_190, +from_191, +gate_192, +age_193, +sand_194, +coal_195, +silicon_196}:
              {==}
            case B.Lanes{+seen_197, +e_198, +n_199, +w_200, +s_201}:
              {==}
            case B.Stock{+sand_202, +coal_203, +silicon_204, +take_205, +turn_206, +buffer_207, +count_208, +had_209}:
              kind_span(to_179, phase_177, powered_178, open_180, near_181, sand_202, coal_203, silicon_204, take_205, turn_206, buffer_207, count_208, had_209, parts, t, i, w)
            case B.Flips{+e_210, +n_211, +w_212, +s_213}:
              {==}
            case B.Lift{+timer_214, +last_215, +partners_216}:
              {==}
            case B.Tray{+last_217, +count_218, +full_219, +cool_220, +warm_221, +turn_222}:
              {==}
            case B.Still{}:
              {==}
        case B.Gate{+kind_223, +item_224, +near_225}:
          {==}
        case B.Lifter{+item_226, +unit_227, +full_228}:
          match c:
            case B.Belt{+load_229, +low_230, +nap_231}:
              {==}
            case B.Smelt{+coal_232, +sand_233, +made_234, +progress_235, +turn_236}:
              {==}
            case B.Held{+item_237, +from_238, +gate_239, +age_240, +sand_241, +coal_242, +silicon_243}:
              {==}
            case B.Lanes{+seen_244, +e_245, +n_246, +w_247, +s_248}:
              {==}
            case B.Stock{+sand_249, +coal_250, +silicon_251, +take_252, +turn_253, +buffer_254, +count_255, +had_256}:
              {==}
            case B.Flips{+e_257, +n_258, +w_259, +s_260}:
              {==}
            case B.Lift{+timer_261, +last_262, +partners_263}:
              kind_lifter(item_226, unit_227, full_228, timer_261, last_262, partners_263, parts, t, i, w)
            case B.Tray{+last_264, +count_265, +full_266, +cool_267, +warm_268, +turn_269}:
              {==}
            case B.Still{}:
              {==}
        case B.Stack{+dock_270, +front_271, +near_272}:
          match c:
            case B.Belt{+load_273, +low_274, +nap_275}:
              {==}
            case B.Smelt{+coal_276, +sand_277, +made_278, +progress_279, +turn_280}:
              {==}
            case B.Held{+item_281, +from_282, +gate_283, +age_284, +sand_285, +coal_286, +silicon_287}:
              {==}
            case B.Lanes{+seen_288, +e_289, +n_290, +w_291, +s_292}:
              {==}
            case B.Stock{+sand_293, +coal_294, +silicon_295, +take_296, +turn_297, +buffer_298, +count_299, +had_300}:
              {==}
            case B.Flips{+e_301, +n_302, +w_303, +s_304}:
              {==}
            case B.Lift{+timer_305, +last_306, +partners_307}:
              {==}
            case B.Tray{+last_308, +count_309, +full_310, +cool_311, +warm_312, +turn_313}:
              kind_haul(dock_270, front_271, near_272, last_308, count_309, full_310, Nat.sub(cool_311, 1n), Nat.sub(warm_312, 1n), turn_313, parts, t, i, w)
            case B.Still{}:
              {==}
        case B.Sink{}:
          {==}
        case B.Fixed{}:
          {==}

def keep_requeue(+ks: +List<Bool>, +gone: Bool, +c: B.Cell, +i: Nat, +w: B.Work, +h_w: M.Yes(fits_Work(ks, w)), +own: M.Yes(at(ks, i, smelt(c)))) -> M.Yes(fits_Work(ks, B.requeue(gone, c, i, w))):
  match gone:
    case True{}:
      match w:
        case B.Work{+cells_1, +done_2, +todo_3, +sold_4, +wrong_5, +lost_6}:
          set_fits(ks, cells_1, i, c, h_w, own)
    case False{}:
      match w:
        case B.Work{+cells_7, +done_8, +todo_9, +sold_10, +wrong_11, +lost_12}:
          set_fits(ks, cells_7, i, c, h_w, own)

def keep_settle(+ks: +List<Bool>, +i: Nat, +r: B.Moved, +h_r: M.Yes(fits_Moved(ks, r)), +own: M.Yes(at(ks, i, smelt(moved(r))))) -> M.Yes(fits_Work(ks, B.settle(i, r))):
  match r:
    case B.Moved{+cell_1, +work_2}:
      keep_requeue(ks, B.cell_asleep(cell_1), cell_1, i, work_2, h_r, own)

def keep_visit(+ks: +List<Bool>, +cell: Maybe<&2, B.Cell>, +part: Maybe<&2, B.Part>, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +h_w: M.Yes(fits_Work(ks, w)), +own: M.Yes(own(ks, Some{i}, cell))) -> M.Yes(fits_Work(ks, B.visit(cell, part, parts, t, i, w))):
  match cell:
    case None{}:
      match w:
        case B.Work{+cells_1, +done_2, +todo_3, +sold_4, +wrong_5, +lost_6}:
          h_w
    case Some{+y_7}:
      keep_settle(ks, i, B.update(part, y_7, parts, t, i, w), keep_update(ks, part, y_7, parts, t, i, w, h_w), (%Equal.sym(Bool, smelt(moved(B.update(part, y_7, parts, t, i, w))), smelt(y_7), kind_update(part, y_7, parts, t, i, w)) : M.Yes(at(ks, i, _)); own))

def keep_run(+ks: +List<Bool>, +fuel: Nat, +parts: +List<B.Part>, +t: B.Tick, +w: B.Work, +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fits_Work(ks, B.run(fuel, parts, t, w))):
  match fuel:
    case 0n:
      match w:
        case B.Work{+cells_1, +done_2, +todo_3, +sold_4, +wrong_5, +lost_6}:
          match todo_3:
            case Nil{}:
              h_w
            case Con{+x_7, +r_8}:
              h_w
    case 1n++n_9:
      match w:
        case B.Work{+cells_10, +done_11, +todo_12, +sold_13, +wrong_14, +lost_15}:
          match todo_12:
            case Nil{}:
              h_w
            case Con{+x_16, +r_17}:
              keep_run(ks, n_9, parts, t, B.visit(List.get(&2, B.Cell, cells_10, x_16), List.get(&2, B.Part, parts, x_16), parts, t, x_16, B.Work{cells_10, done_11, r_17, sold_13, wrong_14, lost_15}), keep_visit(ks, List.get(&2, B.Cell, cells_10, x_16), List.get(&2, B.Part, parts, x_16), parts, t, x_16, B.Work{cells_10, done_11, r_17, sold_13, wrong_14, lost_15}, h_w, own_get(ks, cells_10, x_16, h_w)))

def keep_fed(+ks: +List<Bool>, +took: Maybe<&2, B.Work>, +level: Nat, +unit: Nat, +count: Nat, +w: B.Work, +h_took: M.Yes(fitsM_Work(ks, took)), +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fits_Fill(ks, B.fed(took, level, unit, count, w))):
  match took:
    case None{}:
      h_w
    case Some{+y_1}:
      h_took

def keep_fill.go(+ks: +List<Bool>, +n: Nat, +parts: +List<B.Part>, +t: B.Tick, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +unit: Nat, +item: M.Item, +f: B.Fill, +h_f: M.Yes(fits_Fill(ks, f))) -> M.Yes(fits_Fill(ks, B.fill.go(n, parts, t, entry, dir, back, unit, item, f))):
  match n:
    case 0n:
      h_f
    case 1n++n_1:
      match f:
        case B.Fill{+level_2, +count_3, +work_4}:
          keep_fill.go(ks, n_1, parts, t, entry, dir, back, unit, item, B.fed(B.ripe_give(Nat.is_le(unit, level_2), parts, t, entry, dir, B.supply(back), item, work_4), level_2, unit, count_3, work_4), keep_fed(ks, B.ripe_give(Nat.is_le(unit, level_2), parts, t, entry, dir, B.supply(back), item, work_4), level_2, unit, count_3, work_4, keep_ripe_give(ks, Nat.is_le(unit, level_2), parts, t, entry, dir, B.supply(back), item, work_4, h_f), h_f))

def keep_capped(+ks: +List<Bool>, +unit: Nat, +f: B.Fill, +h_f: M.Yes(fits_Fill(ks, f))) -> M.Yes(fits_Fill(ks, B.capped(unit, f))):
  match f:
    case B.Fill{+level_1, +count_2, +work_3}:
      h_f

def keep_fill(+ks: +List<Bool>, +f: B.Feed, +parts: +List<B.Part>, +t: B.Tick, +level: Nat, +w: B.Work, +h_w: M.Yes(fits_Work(ks, w))) -> M.Yes(fits_Fill(ks, B.fill(f, parts, t, level, w))):
  match f:
    case B.Feed{+entry_1, +dir_2, +back_3, +item_4, +rate_5}:
      keep_capped(ks, Rate.den(rate_5), B.fill.go(6n, parts, t, entry_1, dir_2, back_3, Rate.den(rate_5), item_4, B.Fill{Nat.add(Rate.num(rate_5), level), 0n, w}), keep_fill.go(ks, 6n, parts, t, entry_1, dir_2, back_3, Rate.den(rate_5), item_4, B.Fill{Nat.add(Rate.num(rate_5), level), 0n, w}, h_w))

def keep_absorb(+ks: +List<Bool>, +f: B.Fill, +acc: B.Pour, +item: M.Item, +h_f: M.Yes(fits_Fill(ks, f)), +h_acc: M.Yes(fits_Pour(ks, acc))) -> M.Yes(fits_Pour(ks, B.absorb(f, acc, item))):
  match f:
    case B.Fill{+level_1, +count_2, +work_3}:
      match acc:
        case B.Pour{+levels_4, +coal_5, +sand_6, +work_7}:
          match item:
            case M.Coal{}:
              h_f
            case M.Sand{}:
              h_f
            case M.Silicon{}:
              h_f

def keep_work_of(+ks: +List<Bool>, +p: B.Pour, +h_p: M.Yes(fits_Pour(ks, p))) -> M.Yes(fits_Work(ks, B.work_of(p))):
  match p:
    case B.Pour{+levels_1, +coal_2, +sand_3, +work_4}:
      h_p

def keep_pour(+ks: +List<Bool>, +feeds: +List<B.Feed>, +parts: +List<B.Part>, +t: B.Tick, +levels: +List<Nat>, +acc: B.Pour, +h_acc: M.Yes(fits_Pour(ks, acc))) -> M.Yes(fits_Pour(ks, B.pour(feeds, parts, t, levels, acc))):
  match feeds:
    case Nil{}:
      h_acc
    case Con{+x_1, +r_2}:
      keep_pour(ks, r_2, parts, t, P.tail0(levels), B.absorb(B.fill(x_1, parts, t, P.head0(levels), B.work_of(acc)), acc, B.item_of(x_1)), keep_absorb(ks, B.fill(x_1, parts, t, P.head0(levels), B.work_of(acc)), acc, B.item_of(x_1), keep_fill(ks, x_1, parts, t, P.head0(levels), B.work_of(acc), keep_work_of(ks, acc, h_acc)), h_acc))

def keep_finish(+ks: +List<Bool>, +fault: Bool, +cells: +List<B.Cell>, +order: +List<Nat>, +levels: +List<Nat>, +clock: Nat, +sold: Nat, +coal_in: Nat, +sand_in: Nat, +h_cells: M.Yes(fitsL_Cell(ks, cells))) -> M.Yes(fits_After(ks, B.finish(fault, cells, order, levels, clock, sold, coal_in, sand_in))):
  h_cells

def keep_close(+ks: +List<Bool>, +p: B.Pour, +clock: Nat, +fault: Bool, +h_p: M.Yes(fits_Pour(ks, p))) -> M.Yes(fits_After(ks, B.close(p, clock, fault))):
  match p:
    case B.Pour{+levels_1, +coal_2, +sand_3, +work_4}:
      match work_4:
        case B.Work{+cells_5, +done_6, +todo_7, +sold_8, +wrong_9, +lost_10}:
          keep_finish(ks, (fault || (lost_10 || wrong_9)), cells_5, List.reverse.go(&2, Nat, done_6, todo_7), levels_1, clock, sold_8, coal_2, sand_3, h_p)

def keep_ran(+ks: +List<Bool>, +parts: +List<B.Part>, +t: B.Tick, +p: B.Pour, +h_p: M.Yes(fits_Pour(ks, p))) -> M.Yes(fits_Pour(ks, B.ran(parts, t, p))):
  match p:
    case B.Pour{+levels_1, +coal_2, +sand_3, +work_4}:
      keep_run(ks, Nat.mul(4n, List.length(&2, B.Part, parts)), parts, t, work_4, h_p)

def keep_tick(+ks: +List<Bool>, +m: B.Plant, +s: B.State, +h_s: M.Yes(fits_State(ks, s))) -> M.Yes(fits_After(ks, B.tick(m, s))):
  match m:
    case B.Plant{+parts_1, +feeds_2}:
      match s:
        case B.State{+cells_3, +order_4, +levels_5, +clock_6, +warm_7, +fault_8}:
          keep_close(ks, B.ran(parts_1, B.tick_of(B.later(clock_6), warm_7), B.pour(feeds_2, parts_1, B.tick_of(B.later(clock_6), warm_7), levels_5, B.Pour{Nil{}, 0n, 0n, B.Work{cells_3, Nil{}, order_4, 0n, False{}, False{}}})), B.later(clock_6), fault_8, keep_ran(ks, parts_1, B.tick_of(B.later(clock_6), warm_7), B.pour(feeds_2, parts_1, B.tick_of(B.later(clock_6), warm_7), levels_5, B.Pour{Nil{}, 0n, 0n, B.Work{cells_3, Nil{}, order_4, 0n, False{}, False{}}}), keep_pour(ks, feeds_2, parts_1, B.tick_of(B.later(clock_6), warm_7), levels_5, B.Pour{Nil{}, 0n, 0n, B.Work{cells_3, Nil{}, order_4, 0n, False{}, False{}}}, h_s)))

def kinds(cells: +List<B.Cell>) -> +List<Bool>:
  match cells:
    case Nil{}:
      Nil{}
    case Con{c, r}:
      smelt(c) <> kinds(r)

def same_self(b: Bool) -> M.Yes(same(b, b)):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def kinds_self(cells: +List<B.Cell>) -> M.Yes(fitsL_Cell(kinds(cells), cells)):
  match cells:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      M.joined(same(smelt(c), smelt(c)), fitsL_Cell(kinds(r), r), same_self(smelt(c)), kinds_self(r))
