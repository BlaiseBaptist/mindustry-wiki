import Base
import ./Arith.bend as A
import ./AutoSums.bend as Su
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenAutoDoor.bend as D
import ./GenAutoSpot.bend as Sp
import ./GenBlocks.bend as G
import ./GenMoves.bend as Mo
import ./Machine.bend as M
import ./Timing.bend as T

# What a landing does to the block it goes to: a smelter has one more, a belt
# has the item at its start or its middle and wakes.

def yes_and(a: Bool) -> {(a && True{}) == a : Bool}:
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def way_belt(e: M.Exit, armored: Bool, belt: Bool, +side: Bool, +load: G.Load, +item: Nat, +low: U32, +h: {D.way_in(e, armored, belt) == Some{side} : Maybe<&2, Bool>}) ->
    {G.belt_take(e, armored, belt, load, item, low) == G.belt_in(M.open(low, side), load, item, M.entry(side), low) : Maybe<&2, G.Cell>}:
  match e armored belt:
    case M.Into{+k, True{}} True{} True{}:
      %Su.some_is(~Bool, True{}, side, h) : {G.belt_take(M.Into{k, True{}}, True{}, True{}, load, item, low) == G.belt_in(M.open(low, _), load, item, M.entry(_), low) : Maybe<&2, G.Cell>}
      %Equal.sym(Bool, M.open(low, True{}) && True{}, M.open(low, True{}), yes_and(M.open(low, True{}))) : {G.belt_in(_, load, item, M.entry(True{}), low) == G.belt_in(M.open(low, True{}), load, item, M.entry(True{}), low) : Maybe<&2, G.Cell>}
      {==}
    case M.Into{+k, True{}} True{} False{}:
      Empty.absurd({G.belt_take(M.Into{k, True{}}, True{}, False{}, load, item, low) == G.belt_in(M.open(low, side), load, item, M.entry(side), low) : Maybe<&2, G.Cell>}, Su.none_no(~Bool, side, h))
    case M.Into{+k, True{}} False{} True{}:
      %Su.some_is(~Bool, True{}, side, h) : {G.belt_take(M.Into{k, True{}}, False{}, True{}, load, item, low) == G.belt_in(M.open(low, _), load, item, M.entry(_), low) : Maybe<&2, G.Cell>}
      %Equal.sym(Bool, M.open(low, True{}) && True{}, M.open(low, True{}), yes_and(M.open(low, True{}))) : {G.belt_in(_, load, item, M.entry(True{}), low) == G.belt_in(M.open(low, True{}), load, item, M.entry(True{}), low) : Maybe<&2, G.Cell>}
      {==}
    case M.Into{+k, True{}} False{} False{}:
      %Su.some_is(~Bool, True{}, side, h) : {G.belt_take(M.Into{k, True{}}, False{}, False{}, load, item, low) == G.belt_in(M.open(low, _), load, item, M.entry(_), low) : Maybe<&2, G.Cell>}
      %Equal.sym(Bool, M.open(low, True{}) && True{}, M.open(low, True{}), yes_and(M.open(low, True{}))) : {G.belt_in(_, load, item, M.entry(True{}), low) == G.belt_in(M.open(low, True{}), load, item, M.entry(True{}), low) : Maybe<&2, G.Cell>}
      {==}
    case M.Into{+k, False{}} True{} True{}:
      %Su.some_is(~Bool, False{}, side, h) : {G.belt_take(M.Into{k, False{}}, True{}, True{}, load, item, low) == G.belt_in(M.open(low, _), load, item, M.entry(_), low) : Maybe<&2, G.Cell>}
      %Equal.sym(Bool, M.open(low, False{}) && True{}, M.open(low, False{}), yes_and(M.open(low, False{}))) : {G.belt_in(_, load, item, M.entry(False{}), low) == G.belt_in(M.open(low, False{}), load, item, M.entry(False{}), low) : Maybe<&2, G.Cell>}
      {==}
    case M.Into{+k, False{}} True{} False{}:
      %Su.some_is(~Bool, False{}, side, h) : {G.belt_take(M.Into{k, False{}}, True{}, False{}, load, item, low) == G.belt_in(M.open(low, _), load, item, M.entry(_), low) : Maybe<&2, G.Cell>}
      %Equal.sym(Bool, M.open(low, False{}) && True{}, M.open(low, False{}), yes_and(M.open(low, False{}))) : {G.belt_in(_, load, item, M.entry(False{}), low) == G.belt_in(M.open(low, False{}), load, item, M.entry(False{}), low) : Maybe<&2, G.Cell>}
      {==}
    case M.Into{+k, False{}} False{} True{}:
      %Su.some_is(~Bool, False{}, side, h) : {G.belt_take(M.Into{k, False{}}, False{}, True{}, load, item, low) == G.belt_in(M.open(low, _), load, item, M.entry(_), low) : Maybe<&2, G.Cell>}
      %Equal.sym(Bool, M.open(low, False{}) && True{}, M.open(low, False{}), yes_and(M.open(low, False{}))) : {G.belt_in(_, load, item, M.entry(False{}), low) == G.belt_in(M.open(low, False{}), load, item, M.entry(False{}), low) : Maybe<&2, G.Cell>}
      {==}
    case M.Into{+k, False{}} False{} False{}:
      %Su.some_is(~Bool, False{}, side, h) : {G.belt_take(M.Into{k, False{}}, False{}, False{}, load, item, low) == G.belt_in(M.open(low, _), load, item, M.entry(_), low) : Maybe<&2, G.Cell>}
      %Equal.sym(Bool, M.open(low, False{}) && True{}, M.open(low, False{}), yes_and(M.open(low, False{}))) : {G.belt_in(_, load, item, M.entry(False{}), low) == G.belt_in(M.open(low, False{}), load, item, M.entry(False{}), low) : Maybe<&2, G.Cell>}
      {==}
    case M.Wall{} +armored +belt:
      Empty.absurd({G.belt_take(M.Wall{}, armored, belt, load, item, low) == G.belt_in(M.open(low, side), load, item, M.entry(side), low) : Maybe<&2, G.Cell>}, Su.none_no(~Bool, side, h))
    case M.Sink{} +armored +belt:
      Empty.absurd({G.belt_take(M.Sink{}, armored, belt, load, item, low) == G.belt_in(M.open(low, side), load, item, M.entry(side), low) : Maybe<&2, G.Cell>}, Su.none_no(~Bool, side, h))

# What the belt holds next.
def Enters(+load: G.Load, +item: Nat, +low: U32, +side: Bool, +got: Maybe<&2, G.Cell>) -> Data:
  Sigma<&2, &2, G.Load, +next => M.Both(M.Yes(M.open(low, side)), M.Both({G.push(load, item, M.entry(side)) == Some{next} : Maybe<&2, G.Load>}, {got == Some{G.Belt{next, low, 0n}} : Maybe<&2, G.Cell>}))>

def pushed(+load: G.Load, +item: Nat, +low: U32, +side: Bool, got: Maybe<&2, G.Load>, +op: M.Yes(M.open(low, side)), +e: {G.push(load, item, M.entry(side)) == got : Maybe<&2, G.Load>}, +h: M.Yes(G.taken(G.belted(got, low)))) -> Enters(load, item, low, side, G.belted(got, low)):
  match got:
    case None{}:
      Empty.absurd(Enters(load, item, low, side, None{}), M.clash(h))
    case Some{+next}:
      (next, (op, (e, {==})))

def entered(o: Bool, +load: G.Load, +item: Nat, +low: U32, +side: Bool, +e: {M.open(low, side) == o : Bool}, +h: M.Yes(G.taken(G.belt_in(o, load, item, M.entry(side), low)))) -> Enters(load, item, low, side, G.belt_in(o, load, item, M.entry(side), low)):
  match o:
    case False{}:
      Empty.absurd(Enters(load, item, low, side, None{}), M.clash(h))
    case True{}:
      pushed(load, item, low, side, G.push(load, item, M.entry(side)), e, {==}, h)

def load_full(load: G.Load) -> Bool:
  match load:
    case G.Three{a, p, b, q, c, r}:
      True{}
    case o:
      False{}

# It lets nothing in: there is no room, or it is full.
def Shut(+load: G.Load, +low: U32, +side: Bool) -> Data:
  Either<&2, &2, M.No(M.open(low, side)), {load_full(load) == True{} : Bool}>

def refused(o: Bool, load: G.Load, +item: Nat, +low: U32, +side: Bool, +e: {M.open(low, side) == o : Bool}, +h: M.No(G.taken(G.belt_in(o, load, item, M.entry(side), low)))) -> Shut(load, low, side):
  match o load:
    case False{} +load:
      Inl{e}
    case True{} G.Empty{}:
      Empty.absurd(Shut(G.Empty{}, low, side), A.true_false(h))
    case True{} G.One{a, p}:
      Empty.absurd(Shut(G.One{a, p}, low, side), A.true_false(h))
    case True{} G.Two{a, p, b, q}:
      Empty.absurd(Shut(G.Two{a, p, b, q}, low, side), A.true_false(h))
    case True{} G.Three{+a, +p, +b, +q, +c, +r}:
      Inr{{==}}

# ---- The door leads on a belt ----

def Boards(+i: Nat, +dir: Game.Rot, +f: B.From, +p: G.Part, +c: G.Cell, +item: Nat, +side: Bool, +t: B.Tick, +w: G.Work) -> Data:
  Sigma<&2, &2, G.Load, +next => M.Both(M.Yes(M.open(Sp.low_of(c), side)), M.Both({G.push(Sp.load_of(c), item, M.entry(side)) == Some{next} : Maybe<&2, G.Load>},
    {Mo.land(Mo.Door{Some{i}, dir, f, Some{p}}, item, t, w) == G.put(i, G.Belt{next, Sp.low_of(c), 0n}, G.cell_asleep(c), w) : G.Work}))>

def boards_go(+i: Nat, +dir: Game.Rot, +f: B.From, +speed: U32, +armored: Bool, +rot: Game.Rot, +front: Maybe<&2, Nat>, +aligned: Bool, +load: G.Load, +low: U32, +nap: Nat, +item: Nat, +side: Bool, +t: B.Tick, +w: G.Work,
  +cell: {List.get(&2, G.Cell, G.cells_of(w), i) == Some{G.Belt{load, low, nap}} : Maybe<&2, G.Cell>}, +got: Maybe<&2, G.Cell>, +e: {G.belt_take(M.meet(0n, dir, rot), armored, B.belt_of(f), load, item, low) == got : Maybe<&2, G.Cell>}, n: Enters(load, item, low, side, got)) ->
    Boards(i, dir, f, G.Track{speed, armored, rot, front, aligned}, G.Belt{load, low, nap}, item, side, t, w):
  (+next, n1) = n
  (+op, +n2) = n1
  +pu = {M.fst({G.push(load, item, M.entry(side)) == Some{next} : Maybe<&2, G.Load>}, {got == Some{G.Belt{next, low, 0n}} : Maybe<&2, G.Cell>}, n2) : {G.push(load, item, M.entry(side)) == Some{next} : Maybe<&2, G.Load>}}
  +was = {M.snd({G.push(load, item, M.entry(side)) == Some{next} : Maybe<&2, G.Load>}, {got == Some{G.Belt{next, low, 0n}} : Maybe<&2, G.Cell>}, n2) : {got == Some{G.Belt{next, low, 0n}} : Maybe<&2, G.Cell>}}
  (next, (op, (pu, (%Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, G.cells_of(w), i), Some{G.Belt{load, low, nap}}, cell) : {G.stored(G.take(Some{G.Track{speed, armored, rot, front, aligned}}, _, dir, f, item, B.tock_of(t)), G.asleep(_), Some{i}, w) == G.put(i, G.Belt{next, low, 0n}, Nat.is_eq(nap, 60n), w) : G.Work}
    %Equal.sym(Maybe<&2, G.Cell>, G.belt_take(M.meet(0n, dir, rot), armored, B.belt_of(f), load, item, low), Some{G.Belt{next, low, 0n}}, Equal.trans(Maybe<&2, G.Cell>, G.belt_take(M.meet(0n, dir, rot), armored, B.belt_of(f), load, item, low), got, Some{G.Belt{next, low, 0n}}, e, was)) :
      {G.stored(_, Nat.is_eq(nap, 60n), Some{i}, w) == G.put(i, G.Belt{next, low, 0n}, Nat.is_eq(nap, 60n), w) : G.Work}
    {==}))))

law boards_is:
  for +i: Nat
  for +dir: Game.Rot
  for +f: B.From
  for p: G.Part
  for c: G.Cell
  for +item: Nat
  for +side: Bool
  for +t: B.Tick
  for +w: G.Work
  for +way: {D.way_of(Mo.Door{Some{i}, dir, f, Some{p}}) == Some{side} : Maybe<&2, Bool>}
  for +cell: {List.get(&2, G.Cell, G.cells_of(w), i) == Some{c} : Maybe<&2, G.Cell>}
  for +go: M.Yes(Mo.taker(Some{p}, Some{c}, dir, f, item))
  Boards(i, dir, f, p, c, item, side, t, w)

def boards_is(i, dir, f, p, c, item, side, t, w, way, cell, go):
  match p c:
    case G.Track{+speed, +armored, +rot, +front, +aligned} G.Belt{+load, +low, +nap}:
      +wb = {way_belt(M.meet(0n, dir, rot), armored, B.belt_of(f), side, load, item, low, way) : {G.belt_take(M.meet(0n, dir, rot), armored, B.belt_of(f), load, item, low) == G.belt_in(M.open(low, side), load, item, M.entry(side), low) : Maybe<&2, G.Cell>}}
      boards_go(i, dir, f, speed, armored, rot, front, aligned, load, low, nap, item, side, t, w, cell, G.belt_in(M.open(low, side), load, item, M.entry(side), low), wb,
        entered(M.open(low, side), load, item, low, side, {==}, (%wb : M.Yes(G.taken(_))
          go)))
    case G.Track{+speed, +armored, +rot, +front, +aligned} G.Craft{+mk, +z0, +z3, +z4}:
      Empty.absurd(Boards(i, dir, f, G.Track{speed, armored, rot, front, aligned}, G.Craft{mk, z0, z3, z4}, item, side, t, w), M.clash(go))
    case G.Track{+speed, +armored, +rot, +front, +aligned} G.Held{+z0, +z1, +z2, +z3, +z4}:
      Empty.absurd(Boards(i, dir, f, G.Track{speed, armored, rot, front, aligned}, G.Held{z0, z1, z2, z3, z4}, item, side, t, w), M.clash(go))
    case G.Track{+speed, +armored, +rot, +front, +aligned} G.Lanes{+z0, +z1, +z2, +z3, +z4}:
      Empty.absurd(Boards(i, dir, f, G.Track{speed, armored, rot, front, aligned}, G.Lanes{z0, z1, z2, z3, z4}, item, side, t, w), M.clash(go))
    case G.Track{+speed, +armored, +rot, +front, +aligned} G.Stock{+z0, +z3, +z4, +z5, +z6, +z7}:
      Empty.absurd(Boards(i, dir, f, G.Track{speed, armored, rot, front, aligned}, G.Stock{z0, z3, z4, z5, z6, z7}, item, side, t, w), M.clash(go))
    case G.Track{+speed, +armored, +rot, +front, +aligned} G.Flips{+z0, +z1, +z2, +z3}:
      Empty.absurd(Boards(i, dir, f, G.Track{speed, armored, rot, front, aligned}, G.Flips{z0, z1, z2, z3}, item, side, t, w), M.clash(go))
    case G.Track{+speed, +armored, +rot, +front, +aligned} G.Lift{+z0, +z1, +z2}:
      Empty.absurd(Boards(i, dir, f, G.Track{speed, armored, rot, front, aligned}, G.Lift{z0, z1, z2}, item, side, t, w), M.clash(go))
    case G.Track{+speed, +armored, +rot, +front, +aligned} G.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      Empty.absurd(Boards(i, dir, f, G.Track{speed, armored, rot, front, aligned}, G.Tray{z0, z1, z2, z3, z4, z5}, item, side, t, w), M.clash(go))
    case G.Track{+speed, +armored, +rot, +front, +aligned} G.Still{}:
      Empty.absurd(Boards(i, dir, f, G.Track{speed, armored, rot, front, aligned}, G.Still{}, item, side, t, w), M.clash(go))
    case G.Sink{+goal} +c:
      Empty.absurd(Boards(i, dir, f, G.Sink{goal}, c, item, side, t, w), Su.none_no(~Bool, side, way))
    case G.Oven{+y0, +y1l, +y1, +y2, +y3} +c:
      Empty.absurd(Boards(i, dir, f, G.Oven{y0, y1l, y1, y2, y3}, c, item, side, t, w), Su.none_no(~Bool, side, way))
    case G.Hub{+y0} +c:
      Empty.absurd(Boards(i, dir, f, G.Hub{y0}, c, item, side, t, w), Su.none_no(~Bool, side, way))
    case G.Cross{+y0} +c:
      Empty.absurd(Boards(i, dir, f, G.Cross{y0}, c, item, side, t, w), Su.none_no(~Bool, side, way))
    case G.Span{+y0, +y1, +y2, +y3, +y4} +c:
      Empty.absurd(Boards(i, dir, f, G.Span{y0, y1, y2, y3, y4}, c, item, side, t, w), Su.none_no(~Bool, side, way))
    case G.Lifter{+y0, +y1k, +y1g, +y1, +y2} +c:
      Empty.absurd(Boards(i, dir, f, G.Lifter{y0, y1k, y1g, y1, y2}, c, item, side, t, w), Su.none_no(~Bool, side, way))
    case G.Stack{+y0, +y1, +y2} +c:
      Empty.absurd(Boards(i, dir, f, G.Stack{y0, y1, y2}, c, item, side, t, w), Su.none_no(~Bool, side, way))
    case G.Gate{+y0, +y1, +y2} +c:
      Empty.absurd(Boards(i, dir, f, G.Gate{y0, y1, y2}, c, item, side, t, w), Su.none_no(~Bool, side, way))
    case G.Fixed{} +c:
      Empty.absurd(Boards(i, dir, f, G.Fixed{}, c, item, side, t, w), Su.none_no(~Bool, side, way))

def is_belt(c: G.Cell) -> Bool:
  match c:
    case G.Belt{load, low, nap}:
      True{}
    case o:
      False{}

law refuses_is:
  for +i: Nat
  for +dir: Game.Rot
  for +f: B.From
  for p: G.Part
  for c: G.Cell
  for +item: Nat
  for +side: Bool
  for +way: {D.way_of(Mo.Door{Some{i}, dir, f, Some{p}}) == Some{side} : Maybe<&2, Bool>}
  for +shape: {c == Sp.belt_cell(c) : G.Cell}
  for +go: M.No(Mo.taker(Some{p}, Some{c}, dir, f, item))
  Shut(Sp.load_of(c), Sp.low_of(c), side)

def refuses_is(i, dir, f, p, c, item, side, way, shape, go):
  match p c:
    case G.Track{+speed, +armored, +rot, +front, +aligned} G.Belt{+load, +low, +nap}:
      refused(M.open(low, side), load, item, low, side, {==}, (%way_belt(M.meet(0n, dir, rot), armored, B.belt_of(f), side, load, item, low, way) : M.No(G.taken(_))
        go))
    case G.Track{+speed, +armored, +rot, +front, +aligned} G.Craft{+mk, +z0, +z3, +z4}:
      Empty.absurd(Shut(Sp.load_of(G.Craft{mk, z0, z3, z4}), Sp.low_of(G.Craft{mk, z0, z3, z4}), side), A.false_true(Equal.cong(G.Cell, Bool, x => is_belt(x), G.Craft{mk, z0, z3, z4}, Sp.belt_cell(G.Craft{mk, z0, z3, z4}), shape)))
    case G.Track{+speed, +armored, +rot, +front, +aligned} G.Held{+z0, +z1, +z2, +z3, +z4}:
      Empty.absurd(Shut(Sp.load_of(G.Held{z0, z1, z2, z3, z4}), Sp.low_of(G.Held{z0, z1, z2, z3, z4}), side), A.false_true(Equal.cong(G.Cell, Bool, x => is_belt(x), G.Held{z0, z1, z2, z3, z4}, Sp.belt_cell(G.Held{z0, z1, z2, z3, z4}), shape)))
    case G.Track{+speed, +armored, +rot, +front, +aligned} G.Lanes{+z0, +z1, +z2, +z3, +z4}:
      Empty.absurd(Shut(Sp.load_of(G.Lanes{z0, z1, z2, z3, z4}), Sp.low_of(G.Lanes{z0, z1, z2, z3, z4}), side), A.false_true(Equal.cong(G.Cell, Bool, x => is_belt(x), G.Lanes{z0, z1, z2, z3, z4}, Sp.belt_cell(G.Lanes{z0, z1, z2, z3, z4}), shape)))
    case G.Track{+speed, +armored, +rot, +front, +aligned} G.Stock{+z0, +z3, +z4, +z5, +z6, +z7}:
      Empty.absurd(Shut(Sp.load_of(G.Stock{z0, z3, z4, z5, z6, z7}), Sp.low_of(G.Stock{z0, z3, z4, z5, z6, z7}), side), A.false_true(Equal.cong(G.Cell, Bool, x => is_belt(x), G.Stock{z0, z3, z4, z5, z6, z7}, Sp.belt_cell(G.Stock{z0, z3, z4, z5, z6, z7}), shape)))
    case G.Track{+speed, +armored, +rot, +front, +aligned} G.Flips{+z0, +z1, +z2, +z3}:
      Empty.absurd(Shut(Sp.load_of(G.Flips{z0, z1, z2, z3}), Sp.low_of(G.Flips{z0, z1, z2, z3}), side), A.false_true(Equal.cong(G.Cell, Bool, x => is_belt(x), G.Flips{z0, z1, z2, z3}, Sp.belt_cell(G.Flips{z0, z1, z2, z3}), shape)))
    case G.Track{+speed, +armored, +rot, +front, +aligned} G.Lift{+z0, +z1, +z2}:
      Empty.absurd(Shut(Sp.load_of(G.Lift{z0, z1, z2}), Sp.low_of(G.Lift{z0, z1, z2}), side), A.false_true(Equal.cong(G.Cell, Bool, x => is_belt(x), G.Lift{z0, z1, z2}, Sp.belt_cell(G.Lift{z0, z1, z2}), shape)))
    case G.Track{+speed, +armored, +rot, +front, +aligned} G.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      Empty.absurd(Shut(Sp.load_of(G.Tray{z0, z1, z2, z3, z4, z5}), Sp.low_of(G.Tray{z0, z1, z2, z3, z4, z5}), side), A.false_true(Equal.cong(G.Cell, Bool, x => is_belt(x), G.Tray{z0, z1, z2, z3, z4, z5}, Sp.belt_cell(G.Tray{z0, z1, z2, z3, z4, z5}), shape)))
    case G.Track{+speed, +armored, +rot, +front, +aligned} G.Still{}:
      Empty.absurd(Shut(Sp.load_of(G.Still{}), Sp.low_of(G.Still{}), side), A.false_true(Equal.cong(G.Cell, Bool, x => is_belt(x), G.Still{}, Sp.belt_cell(G.Still{}), shape)))
    case G.Sink{+goal} +c:
      Empty.absurd(Shut(Sp.load_of(c), Sp.low_of(c), side), Su.none_no(~Bool, side, way))
    case G.Oven{+y0, +y1l, +y1, +y2, +y3} +c:
      Empty.absurd(Shut(Sp.load_of(c), Sp.low_of(c), side), Su.none_no(~Bool, side, way))
    case G.Hub{+y0} +c:
      Empty.absurd(Shut(Sp.load_of(c), Sp.low_of(c), side), Su.none_no(~Bool, side, way))
    case G.Cross{+y0} +c:
      Empty.absurd(Shut(Sp.load_of(c), Sp.low_of(c), side), Su.none_no(~Bool, side, way))
    case G.Span{+y0, +y1, +y2, +y3, +y4} +c:
      Empty.absurd(Shut(Sp.load_of(c), Sp.low_of(c), side), Su.none_no(~Bool, side, way))
    case G.Lifter{+y0, +y1k, +y1g, +y1, +y2} +c:
      Empty.absurd(Shut(Sp.load_of(c), Sp.low_of(c), side), Su.none_no(~Bool, side, way))
    case G.Stack{+y0, +y1, +y2} +c:
      Empty.absurd(Shut(Sp.load_of(c), Sp.low_of(c), side), Su.none_no(~Bool, side, way))
    case G.Gate{+y0, +y1, +y2} +c:
      Empty.absurd(Shut(Sp.load_of(c), Sp.low_of(c), side), Su.none_no(~Bool, side, way))
    case G.Fixed{} +c:
      Empty.absurd(Shut(Sp.load_of(c), Sp.low_of(c), side), Su.none_no(~Bool, side, way))

# ---- The door leads into a maker ----

# It had fewer than its cap, and it needs the item.
def Burns(+i: Nat, +dir: Game.Rot, +f: B.From, +p: G.Part, +item: Nat, +mk: G.Maker, +held: +List<Nat>, +prog: U32, +turn: Nat, +t: B.Tick, +w: G.Work) -> Data:
  M.Both(M.Both(M.Yes(G.needed(G.nth0(G.needs_of(mk), item))), T.Le(1n+G.nth0(held, item), G.cap_of(mk))),
    {Mo.land(Mo.Door{Some{i}, dir, f, Some{p}}, item, t, w) == G.put(i, G.Craft{mk, G.more_at(held, item), prog, turn}, False{}, w) : G.Work})

def guarded(b: Bool, +c: G.Cell, +h: M.Yes(G.taken(G.guard(b, c)))) -> M.Both(M.Yes(b), {G.guard(b, c) == Some{c} : Maybe<&2, G.Cell>}):
  match b:
    case True{}:
      ({==}, {==})
    case False{}:
      Empty.absurd(M.Both(M.Yes(False{}), {None{} == Some{c} : Maybe<&2, G.Cell>}), M.clash(h))

def unguarded(b: Bool, +c: G.Cell, +h: M.No(G.taken(G.guard(b, c)))) -> M.No(b):
  match b:
    case True{}:
      Empty.absurd(M.No(True{}), A.true_false(h))
    case False{}:
      {==}

def burns_go(+i: Nat, +dir: Game.Rot, +f: B.From, +powered: Bool, +late: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +item: Nat, +mk: G.Maker, +held: +List<Nat>, +prog: U32, +turn: Nat, +t: B.Tick, +w: G.Work, +c: G.Cell,
  +cell: {List.get(&2, G.Cell, G.cells_of(w), i) == Some{G.Craft{mk, held, prog, turn}} : Maybe<&2, G.Cell>}, +e: {G.oven_take(mk, held, prog, turn, item) == Some{c} : Maybe<&2, G.Cell>}) ->
    {Mo.land(Mo.Door{Some{i}, dir, f, Some{G.Oven{powered, late, gain, full, near}}}, item, t, w) == G.put(i, c, False{}, w) : G.Work}:
  %Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, G.cells_of(w), i), Some{G.Craft{mk, held, prog, turn}}, cell) :
    {G.stored(G.take(Some{G.Oven{powered, late, gain, full, near}}, _, dir, f, item, B.tock_of(t)), G.asleep(_), Some{i}, w) == G.put(i, c, False{}, w) : G.Work}
  %Equal.sym(Maybe<&2, G.Cell>, G.oven_take(mk, held, prog, turn, item), Some{c}, e) : {G.stored(_, False{}, Some{i}, w) == G.put(i, c, False{}, w) : G.Work}
  {==}

law burns_is:
  for +i: Nat
  for +dir: Game.Rot
  for +f: B.From
  for +powered: Bool
  for +late: Bool
  for +gain: U32
  for +full: U32
  for +near: +List<B.Way>
  for +item: Nat
  for +mk: G.Maker
  for +held: +List<Nat>
  for +prog: U32
  for +turn: Nat
  for +t: B.Tick
  for +w: G.Work
  for +cell: {List.get(&2, G.Cell, G.cells_of(w), i) == Some{G.Craft{mk, held, prog, turn}} : Maybe<&2, G.Cell>}
  for +go: M.Yes(Mo.taker(Some{G.Oven{powered, late, gain, full, near}}, Some{G.Craft{mk, held, prog, turn}}, dir, f, item))
  Burns(i, dir, f, G.Oven{powered, late, gain, full, near}, item, mk, held, prog, turn, t, w)

def burns_is(i, dir, f, powered, late, gain, full, near, item, mk, held, prog, turn, t, w, cell, go):
  +a = {G.needed(G.nth0(G.needs_of(mk), item)) : Bool}
  +b = {Nat.is_lt(G.nth0(held, item), G.cap_of(mk)) : Bool}
  +c = {G.Craft{mk, G.more_at(held, item), prog, turn} : G.Cell}
  +g = {guarded(a && b, c, go) : M.Both(M.Yes(a && b), {G.guard(a && b, c) == Some{c} : Maybe<&2, G.Cell>})}
  +h = {M.fst(M.Yes(a && b), {G.guard(a && b, c) == Some{c} : Maybe<&2, G.Cell>}, g) : M.Yes(a && b)}
  ((M.left(a, b, h), A.succ_le_of_lt(G.nth0(held, item), G.cap_of(mk), M.right(a, b, h))),
    burns_go(i, dir, f, powered, late, gain, full, near, item, mk, held, prog, turn, t, w, c, cell, M.snd(M.Yes(a && b), {G.guard(a && b, c) == Some{c} : Maybe<&2, G.Cell>}, g)))

def right_no(a: Bool, +b: Bool, +y: M.Yes(a), +h: M.No(a && b)) -> M.No(b):
  match a:
    case True{}:
      h
    case False{}:
      Empty.absurd(M.No(b), M.clash(y))

# A maker that needs the item and takes none has its cap of it.
def brimful(+item: Nat, +mk: G.Maker, +held: +List<Nat>, +prog: U32, +turn: Nat, +use: M.Yes(G.needed(G.nth0(G.needs_of(mk), item))), +no: M.No(G.taken(G.oven_take(mk, held, prog, turn, item)))) -> T.Le(G.cap_of(mk), G.nth0(held, item)):
  A.le_of_lt_false(G.nth0(held, item), G.cap_of(mk), right_no(G.needed(G.nth0(G.needs_of(mk), item)), Nat.is_lt(G.nth0(held, item), G.cap_of(mk)), use,
    unguarded(G.needed(G.nth0(G.needs_of(mk), item)) && Nat.is_lt(G.nth0(held, item), G.cap_of(mk)), G.Craft{mk, G.more_at(held, item), prog, turn}, no)))
