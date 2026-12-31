import Base
import ./Arith.bend as A
import ./AutoDoor.bend as D
import ./AutoPlan.bend as Pl
import ./AutoSpot.bend as Sp
import ./AutoSums.bend as Su
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Timing.bend as T

# What a landing does to the block it goes to: a smelter has one more, a belt
# has the item at its start or its middle and wakes.

def yes_and(a: Bool) -> {(a && True{}) == a : Bool}:
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def way_belt(e: M.Exit, armored: Bool, belt: Bool, +side: Bool, +load: M.Load, +item: M.Item, +low: U32, +h: {D.way_in(e, armored, belt) == Some{side} : Maybe<&2, Bool>}) ->
    {B.belt_take(e, armored, belt, load, item, low) == B.belt_in(M.open(low, side), load, item, M.entry(side), low) : Maybe<&2, B.Cell>}:
  match e armored belt:
    case M.Into{+k, True{}} True{} True{}:
      %Su.some_is(~Bool, True{}, side, h) : {B.belt_take(M.Into{k, True{}}, True{}, True{}, load, item, low) == B.belt_in(M.open(low, _), load, item, M.entry(_), low) : Maybe<&2, B.Cell>}
      %Equal.sym(Bool, M.open(low, True{}) && True{}, M.open(low, True{}), yes_and(M.open(low, True{}))) : {B.belt_in(_, load, item, M.entry(True{}), low) == B.belt_in(M.open(low, True{}), load, item, M.entry(True{}), low) : Maybe<&2, B.Cell>}
      {==}
    case M.Into{+k, True{}} True{} False{}:
      Empty.absurd({B.belt_take(M.Into{k, True{}}, True{}, False{}, load, item, low) == B.belt_in(M.open(low, side), load, item, M.entry(side), low) : Maybe<&2, B.Cell>}, Su.none_no(~Bool, side, h))
    case M.Into{+k, True{}} False{} True{}:
      %Su.some_is(~Bool, True{}, side, h) : {B.belt_take(M.Into{k, True{}}, False{}, True{}, load, item, low) == B.belt_in(M.open(low, _), load, item, M.entry(_), low) : Maybe<&2, B.Cell>}
      %Equal.sym(Bool, M.open(low, True{}) && True{}, M.open(low, True{}), yes_and(M.open(low, True{}))) : {B.belt_in(_, load, item, M.entry(True{}), low) == B.belt_in(M.open(low, True{}), load, item, M.entry(True{}), low) : Maybe<&2, B.Cell>}
      {==}
    case M.Into{+k, True{}} False{} False{}:
      %Su.some_is(~Bool, True{}, side, h) : {B.belt_take(M.Into{k, True{}}, False{}, False{}, load, item, low) == B.belt_in(M.open(low, _), load, item, M.entry(_), low) : Maybe<&2, B.Cell>}
      %Equal.sym(Bool, M.open(low, True{}) && True{}, M.open(low, True{}), yes_and(M.open(low, True{}))) : {B.belt_in(_, load, item, M.entry(True{}), low) == B.belt_in(M.open(low, True{}), load, item, M.entry(True{}), low) : Maybe<&2, B.Cell>}
      {==}
    case M.Into{+k, False{}} True{} True{}:
      %Su.some_is(~Bool, False{}, side, h) : {B.belt_take(M.Into{k, False{}}, True{}, True{}, load, item, low) == B.belt_in(M.open(low, _), load, item, M.entry(_), low) : Maybe<&2, B.Cell>}
      %Equal.sym(Bool, M.open(low, False{}) && True{}, M.open(low, False{}), yes_and(M.open(low, False{}))) : {B.belt_in(_, load, item, M.entry(False{}), low) == B.belt_in(M.open(low, False{}), load, item, M.entry(False{}), low) : Maybe<&2, B.Cell>}
      {==}
    case M.Into{+k, False{}} True{} False{}:
      %Su.some_is(~Bool, False{}, side, h) : {B.belt_take(M.Into{k, False{}}, True{}, False{}, load, item, low) == B.belt_in(M.open(low, _), load, item, M.entry(_), low) : Maybe<&2, B.Cell>}
      %Equal.sym(Bool, M.open(low, False{}) && True{}, M.open(low, False{}), yes_and(M.open(low, False{}))) : {B.belt_in(_, load, item, M.entry(False{}), low) == B.belt_in(M.open(low, False{}), load, item, M.entry(False{}), low) : Maybe<&2, B.Cell>}
      {==}
    case M.Into{+k, False{}} False{} True{}:
      %Su.some_is(~Bool, False{}, side, h) : {B.belt_take(M.Into{k, False{}}, False{}, True{}, load, item, low) == B.belt_in(M.open(low, _), load, item, M.entry(_), low) : Maybe<&2, B.Cell>}
      %Equal.sym(Bool, M.open(low, False{}) && True{}, M.open(low, False{}), yes_and(M.open(low, False{}))) : {B.belt_in(_, load, item, M.entry(False{}), low) == B.belt_in(M.open(low, False{}), load, item, M.entry(False{}), low) : Maybe<&2, B.Cell>}
      {==}
    case M.Into{+k, False{}} False{} False{}:
      %Su.some_is(~Bool, False{}, side, h) : {B.belt_take(M.Into{k, False{}}, False{}, False{}, load, item, low) == B.belt_in(M.open(low, _), load, item, M.entry(_), low) : Maybe<&2, B.Cell>}
      %Equal.sym(Bool, M.open(low, False{}) && True{}, M.open(low, False{}), yes_and(M.open(low, False{}))) : {B.belt_in(_, load, item, M.entry(False{}), low) == B.belt_in(M.open(low, False{}), load, item, M.entry(False{}), low) : Maybe<&2, B.Cell>}
      {==}
    case M.Wall{} +armored +belt:
      Empty.absurd({B.belt_take(M.Wall{}, armored, belt, load, item, low) == B.belt_in(M.open(low, side), load, item, M.entry(side), low) : Maybe<&2, B.Cell>}, Su.none_no(~Bool, side, h))
    case M.Sink{} +armored +belt:
      Empty.absurd({B.belt_take(M.Sink{}, armored, belt, load, item, low) == B.belt_in(M.open(low, side), load, item, M.entry(side), low) : Maybe<&2, B.Cell>}, Su.none_no(~Bool, side, h))

# What the belt holds next.
def Enters(+load: M.Load, +item: M.Item, +low: U32, +side: Bool, +got: Maybe<&2, B.Cell>) -> Data:
  Sigma<&2, &2, M.Load, +next => M.Both(M.Yes(M.open(low, side)), M.Both({M.push(load, item, M.entry(side)) == Some{next} : Maybe<&2, M.Load>}, {got == Some{B.Belt{next, low, 0n}} : Maybe<&2, B.Cell>}))>

def pushed(+load: M.Load, +item: M.Item, +low: U32, +side: Bool, got: Maybe<&2, M.Load>, +op: M.Yes(M.open(low, side)), +e: {M.push(load, item, M.entry(side)) == got : Maybe<&2, M.Load>}, +h: M.Yes(B.taken(B.belted(got, low)))) -> Enters(load, item, low, side, B.belted(got, low)):
  match got:
    case None{}:
      Empty.absurd(Enters(load, item, low, side, None{}), M.clash(h))
    case Some{+next}:
      (next, (op, (e, {==})))

def entered(o: Bool, +load: M.Load, +item: M.Item, +low: U32, +side: Bool, +e: {M.open(low, side) == o : Bool}, +h: M.Yes(B.taken(B.belt_in(o, load, item, M.entry(side), low)))) -> Enters(load, item, low, side, B.belt_in(o, load, item, M.entry(side), low)):
  match o:
    case False{}:
      Empty.absurd(Enters(load, item, low, side, None{}), M.clash(h))
    case True{}:
      pushed(load, item, low, side, M.push(load, item, M.entry(side)), e, {==}, h)

def load_full(load: M.Load) -> Bool:
  match load:
    case M.Three{a, p, b, q, c, r}:
      True{}
    case o:
      False{}

# It lets nothing in: there is no room, or it is full.
def Shut(+load: M.Load, +low: U32, +side: Bool) -> Data:
  Either<&2, &2, M.No(M.open(low, side)), {load_full(load) == True{} : Bool}>

def refused(o: Bool, load: M.Load, +item: M.Item, +low: U32, +side: Bool, +e: {M.open(low, side) == o : Bool}, +h: M.No(B.taken(B.belt_in(o, load, item, M.entry(side), low)))) -> Shut(load, low, side):
  match o load:
    case False{} +load:
      Inl{e}
    case True{} M.Empty{}:
      Empty.absurd(Shut(M.Empty{}, low, side), A.true_false(h))
    case True{} M.One{a, p}:
      Empty.absurd(Shut(M.One{a, p}, low, side), A.true_false(h))
    case True{} M.Two{a, p, b, q}:
      Empty.absurd(Shut(M.Two{a, p, b, q}, low, side), A.true_false(h))
    case True{} M.Three{+a, +p, +b, +q, +c, +r}:
      Inr{{==}}

# ---- The door leads on a belt ----

def Boards(+i: Nat, +dir: Game.Rot, +f: B.From, +p: B.Part, +c: B.Cell, +item: M.Item, +side: Bool, +t: B.Tick, +w: B.Work) -> Data:
  Sigma<&2, &2, M.Load, +next => M.Both(M.Yes(M.open(Sp.low_of(c), side)), M.Both({M.push(Sp.load_of(c), item, M.entry(side)) == Some{next} : Maybe<&2, M.Load>},
    {Mo.land(Mo.Door{Some{i}, dir, f, Some{p}}, item, t, w) == B.put(i, B.Belt{next, Sp.low_of(c), 0n}, B.cell_asleep(c), w) : B.Work}))>

def boards_go(+i: Nat, +dir: Game.Rot, +f: B.From, +speed: U32, +armored: Bool, +rot: Game.Rot, +front: Maybe<&2, Nat>, +aligned: Bool, +load: M.Load, +low: U32, +nap: Nat, +item: M.Item, +side: Bool, +t: B.Tick, +w: B.Work,
  +cell: {List.get(&2, B.Cell, B.cells_of(w), i) == Some{B.Belt{load, low, nap}} : Maybe<&2, B.Cell>}, +got: Maybe<&2, B.Cell>, +e: {B.belt_take(M.meet(0n, dir, rot), armored, B.belt_of(f), load, item, low) == got : Maybe<&2, B.Cell>}, n: Enters(load, item, low, side, got)) ->
    Boards(i, dir, f, B.Track{speed, armored, rot, front, aligned}, B.Belt{load, low, nap}, item, side, t, w):
  (+next, n1) = n
  (+op, +n2) = n1
  +pu = {M.fst({M.push(load, item, M.entry(side)) == Some{next} : Maybe<&2, M.Load>}, {got == Some{B.Belt{next, low, 0n}} : Maybe<&2, B.Cell>}, n2) : {M.push(load, item, M.entry(side)) == Some{next} : Maybe<&2, M.Load>}}
  +was = {M.snd({M.push(load, item, M.entry(side)) == Some{next} : Maybe<&2, M.Load>}, {got == Some{B.Belt{next, low, 0n}} : Maybe<&2, B.Cell>}, n2) : {got == Some{B.Belt{next, low, 0n}} : Maybe<&2, B.Cell>}}
  (next, (op, (pu, (%Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, B.cells_of(w), i), Some{B.Belt{load, low, nap}}, cell) : {B.stored(B.take(Some{B.Track{speed, armored, rot, front, aligned}}, _, dir, f, item, B.tock_of(t)), B.asleep(_), Some{i}, w) == B.put(i, B.Belt{next, low, 0n}, Nat.is_eq(nap, 60n), w) : B.Work}
    %Equal.sym(Maybe<&2, B.Cell>, B.belt_take(M.meet(0n, dir, rot), armored, B.belt_of(f), load, item, low), Some{B.Belt{next, low, 0n}}, Equal.trans(Maybe<&2, B.Cell>, B.belt_take(M.meet(0n, dir, rot), armored, B.belt_of(f), load, item, low), got, Some{B.Belt{next, low, 0n}}, e, was)) :
      {B.stored(_, Nat.is_eq(nap, 60n), Some{i}, w) == B.put(i, B.Belt{next, low, 0n}, Nat.is_eq(nap, 60n), w) : B.Work}
    {==}))))

law boards_is:
  for +i: Nat
  for +dir: Game.Rot
  for +f: B.From
  for p: B.Part
  for c: B.Cell
  for +item: M.Item
  for +side: Bool
  for +t: B.Tick
  for +w: B.Work
  for +way: {Pl.door_way(Mo.Door{Some{i}, dir, f, Some{p}}) == Some{side} : Maybe<&2, Bool>}
  for +cell: {List.get(&2, B.Cell, B.cells_of(w), i) == Some{c} : Maybe<&2, B.Cell>}
  for +go: M.Yes(Mo.taker(Some{p}, Some{c}, dir, f, item))
  Boards(i, dir, f, p, c, item, side, t, w)

def boards_is(i, dir, f, p, c, item, side, t, w, way, cell, go):
  match p c:
    case B.Track{+speed, +armored, +rot, +front, +aligned} B.Belt{+load, +low, +nap}:
      +wb = {way_belt(M.meet(0n, dir, rot), armored, B.belt_of(f), side, load, item, low, way) : {B.belt_take(M.meet(0n, dir, rot), armored, B.belt_of(f), load, item, low) == B.belt_in(M.open(low, side), load, item, M.entry(side), low) : Maybe<&2, B.Cell>}}
      boards_go(i, dir, f, speed, armored, rot, front, aligned, load, low, nap, item, side, t, w, cell, B.belt_in(M.open(low, side), load, item, M.entry(side), low), wb,
        entered(M.open(low, side), load, item, low, side, {==}, (%wb : M.Yes(B.taken(_))
          go)))
    case B.Track{+speed, +armored, +rot, +front, +aligned} B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      Empty.absurd(Boards(i, dir, f, B.Track{speed, armored, rot, front, aligned}, B.Smelt{z0, z1, z2, z3, z4}, item, side, t, w), M.clash(go))
    case B.Track{+speed, +armored, +rot, +front, +aligned} B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
      Empty.absurd(Boards(i, dir, f, B.Track{speed, armored, rot, front, aligned}, B.Held{z0, z1, z2, z3, z4, z5, z6}, item, side, t, w), M.clash(go))
    case B.Track{+speed, +armored, +rot, +front, +aligned} B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      Empty.absurd(Boards(i, dir, f, B.Track{speed, armored, rot, front, aligned}, B.Lanes{z0, z1, z2, z3, z4}, item, side, t, w), M.clash(go))
    case B.Track{+speed, +armored, +rot, +front, +aligned} B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
      Empty.absurd(Boards(i, dir, f, B.Track{speed, armored, rot, front, aligned}, B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}, item, side, t, w), M.clash(go))
    case B.Track{+speed, +armored, +rot, +front, +aligned} B.Flips{+z0, +z1, +z2, +z3}:
      Empty.absurd(Boards(i, dir, f, B.Track{speed, armored, rot, front, aligned}, B.Flips{z0, z1, z2, z3}, item, side, t, w), M.clash(go))
    case B.Track{+speed, +armored, +rot, +front, +aligned} B.Lift{+z0, +z1, +z2}:
      Empty.absurd(Boards(i, dir, f, B.Track{speed, armored, rot, front, aligned}, B.Lift{z0, z1, z2}, item, side, t, w), M.clash(go))
    case B.Track{+speed, +armored, +rot, +front, +aligned} B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      Empty.absurd(Boards(i, dir, f, B.Track{speed, armored, rot, front, aligned}, B.Tray{z0, z1, z2, z3, z4, z5}, item, side, t, w), M.clash(go))
    case B.Track{+speed, +armored, +rot, +front, +aligned} B.Still{}:
      Empty.absurd(Boards(i, dir, f, B.Track{speed, armored, rot, front, aligned}, B.Still{}, item, side, t, w), M.clash(go))
    case B.Sink{} +c:
      Empty.absurd(Boards(i, dir, f, B.Sink{}, c, item, side, t, w), Su.none_no(~Bool, side, way))
    case B.Oven{+y0, +y1, +y2, +y3} +c:
      Empty.absurd(Boards(i, dir, f, B.Oven{y0, y1, y2, y3}, c, item, side, t, w), Su.none_no(~Bool, side, way))
    case B.Hub{+y0} +c:
      Empty.absurd(Boards(i, dir, f, B.Hub{y0}, c, item, side, t, w), Su.none_no(~Bool, side, way))
    case B.Cross{+y0} +c:
      Empty.absurd(Boards(i, dir, f, B.Cross{y0}, c, item, side, t, w), Su.none_no(~Bool, side, way))
    case B.Span{+y0, +y1, +y2, +y3, +y4} +c:
      Empty.absurd(Boards(i, dir, f, B.Span{y0, y1, y2, y3, y4}, c, item, side, t, w), Su.none_no(~Bool, side, way))
    case B.Lifter{+y0, +y1, +y2} +c:
      Empty.absurd(Boards(i, dir, f, B.Lifter{y0, y1, y2}, c, item, side, t, w), Su.none_no(~Bool, side, way))
    case B.Stack{+y0, +y1, +y2} +c:
      Empty.absurd(Boards(i, dir, f, B.Stack{y0, y1, y2}, c, item, side, t, w), Su.none_no(~Bool, side, way))
    case B.Gate{+y0, +y1, +y2} +c:
      Empty.absurd(Boards(i, dir, f, B.Gate{y0, y1, y2}, c, item, side, t, w), Su.none_no(~Bool, side, way))
    case B.Fixed{} +c:
      Empty.absurd(Boards(i, dir, f, B.Fixed{}, c, item, side, t, w), Su.none_no(~Bool, side, way))

def is_belt(c: B.Cell) -> Bool:
  match c:
    case B.Belt{load, low, nap}:
      True{}
    case o:
      False{}

law refuses_is:
  for +i: Nat
  for +dir: Game.Rot
  for +f: B.From
  for p: B.Part
  for c: B.Cell
  for +item: M.Item
  for +side: Bool
  for +way: {Pl.door_way(Mo.Door{Some{i}, dir, f, Some{p}}) == Some{side} : Maybe<&2, Bool>}
  for +shape: {c == Sp.belt_cell(c) : B.Cell}
  for +go: M.No(Mo.taker(Some{p}, Some{c}, dir, f, item))
  Shut(Sp.load_of(c), Sp.low_of(c), side)

def refuses_is(i, dir, f, p, c, item, side, way, shape, go):
  match p c:
    case B.Track{+speed, +armored, +rot, +front, +aligned} B.Belt{+load, +low, +nap}:
      refused(M.open(low, side), load, item, low, side, {==}, (%way_belt(M.meet(0n, dir, rot), armored, B.belt_of(f), side, load, item, low, way) : M.No(B.taken(_))
        go))
    case B.Track{+speed, +armored, +rot, +front, +aligned} B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      Empty.absurd(Shut(Sp.load_of(B.Smelt{z0, z1, z2, z3, z4}), Sp.low_of(B.Smelt{z0, z1, z2, z3, z4}), side), A.false_true(Equal.cong(B.Cell, Bool, x => is_belt(x), B.Smelt{z0, z1, z2, z3, z4}, Sp.belt_cell(B.Smelt{z0, z1, z2, z3, z4}), shape)))
    case B.Track{+speed, +armored, +rot, +front, +aligned} B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
      Empty.absurd(Shut(Sp.load_of(B.Held{z0, z1, z2, z3, z4, z5, z6}), Sp.low_of(B.Held{z0, z1, z2, z3, z4, z5, z6}), side), A.false_true(Equal.cong(B.Cell, Bool, x => is_belt(x), B.Held{z0, z1, z2, z3, z4, z5, z6}, Sp.belt_cell(B.Held{z0, z1, z2, z3, z4, z5, z6}), shape)))
    case B.Track{+speed, +armored, +rot, +front, +aligned} B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      Empty.absurd(Shut(Sp.load_of(B.Lanes{z0, z1, z2, z3, z4}), Sp.low_of(B.Lanes{z0, z1, z2, z3, z4}), side), A.false_true(Equal.cong(B.Cell, Bool, x => is_belt(x), B.Lanes{z0, z1, z2, z3, z4}, Sp.belt_cell(B.Lanes{z0, z1, z2, z3, z4}), shape)))
    case B.Track{+speed, +armored, +rot, +front, +aligned} B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
      Empty.absurd(Shut(Sp.load_of(B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}), Sp.low_of(B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}), side), A.false_true(Equal.cong(B.Cell, Bool, x => is_belt(x), B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}, Sp.belt_cell(B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}), shape)))
    case B.Track{+speed, +armored, +rot, +front, +aligned} B.Flips{+z0, +z1, +z2, +z3}:
      Empty.absurd(Shut(Sp.load_of(B.Flips{z0, z1, z2, z3}), Sp.low_of(B.Flips{z0, z1, z2, z3}), side), A.false_true(Equal.cong(B.Cell, Bool, x => is_belt(x), B.Flips{z0, z1, z2, z3}, Sp.belt_cell(B.Flips{z0, z1, z2, z3}), shape)))
    case B.Track{+speed, +armored, +rot, +front, +aligned} B.Lift{+z0, +z1, +z2}:
      Empty.absurd(Shut(Sp.load_of(B.Lift{z0, z1, z2}), Sp.low_of(B.Lift{z0, z1, z2}), side), A.false_true(Equal.cong(B.Cell, Bool, x => is_belt(x), B.Lift{z0, z1, z2}, Sp.belt_cell(B.Lift{z0, z1, z2}), shape)))
    case B.Track{+speed, +armored, +rot, +front, +aligned} B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      Empty.absurd(Shut(Sp.load_of(B.Tray{z0, z1, z2, z3, z4, z5}), Sp.low_of(B.Tray{z0, z1, z2, z3, z4, z5}), side), A.false_true(Equal.cong(B.Cell, Bool, x => is_belt(x), B.Tray{z0, z1, z2, z3, z4, z5}, Sp.belt_cell(B.Tray{z0, z1, z2, z3, z4, z5}), shape)))
    case B.Track{+speed, +armored, +rot, +front, +aligned} B.Still{}:
      Empty.absurd(Shut(Sp.load_of(B.Still{}), Sp.low_of(B.Still{}), side), A.false_true(Equal.cong(B.Cell, Bool, x => is_belt(x), B.Still{}, Sp.belt_cell(B.Still{}), shape)))
    case B.Sink{} +c:
      Empty.absurd(Shut(Sp.load_of(c), Sp.low_of(c), side), Su.none_no(~Bool, side, way))
    case B.Oven{+y0, +y1, +y2, +y3} +c:
      Empty.absurd(Shut(Sp.load_of(c), Sp.low_of(c), side), Su.none_no(~Bool, side, way))
    case B.Hub{+y0} +c:
      Empty.absurd(Shut(Sp.load_of(c), Sp.low_of(c), side), Su.none_no(~Bool, side, way))
    case B.Cross{+y0} +c:
      Empty.absurd(Shut(Sp.load_of(c), Sp.low_of(c), side), Su.none_no(~Bool, side, way))
    case B.Span{+y0, +y1, +y2, +y3, +y4} +c:
      Empty.absurd(Shut(Sp.load_of(c), Sp.low_of(c), side), Su.none_no(~Bool, side, way))
    case B.Lifter{+y0, +y1, +y2} +c:
      Empty.absurd(Shut(Sp.load_of(c), Sp.low_of(c), side), Su.none_no(~Bool, side, way))
    case B.Stack{+y0, +y1, +y2} +c:
      Empty.absurd(Shut(Sp.load_of(c), Sp.low_of(c), side), Su.none_no(~Bool, side, way))
    case B.Gate{+y0, +y1, +y2} +c:
      Empty.absurd(Shut(Sp.load_of(c), Sp.low_of(c), side), Su.none_no(~Bool, side, way))
    case B.Fixed{} +c:
      Empty.absurd(Shut(Sp.load_of(c), Sp.low_of(c), side), Su.none_no(~Bool, side, way))

# ---- The door leads into a smelter ----

def more_coal(item: M.Item, n: Nat) -> Nat:
  match item:
    case M.Coal{}:
      1n+n
    case o:
      n

def more_sand(item: M.Item, n: Nat) -> Nat:
  match item:
    case M.Sand{}:
      1n+n
    case o:
      n

# It had fewer than ten.
def Burns(+i: Nat, +dir: Game.Rot, +f: B.From, +p: B.Part, +item: M.Item, +coal: Nat, +sand: Nat, +made: Nat, +prog: U32, +turn: Nat, +t: B.Tick, +w: B.Work) -> Data:
  M.Both(M.Both(T.Le(more_coal(item, coal), 10n), T.Le(more_sand(item, sand), 10n)),
    {Mo.land(Mo.Door{Some{i}, dir, f, Some{p}}, item, t, w) == B.put(i, B.Smelt{more_coal(item, coal), more_sand(item, sand), made, prog, turn}, False{}, w) : B.Work})

def guarded(b: Bool, +c: B.Cell, +h: M.Yes(B.taken(B.guard(b, c)))) -> M.Both(M.Yes(b), {B.guard(b, c) == Some{c} : Maybe<&2, B.Cell>}):
  match b:
    case True{}:
      ({==}, {==})
    case False{}:
      Empty.absurd(M.Both(M.Yes(False{}), {None{} == Some{c} : Maybe<&2, B.Cell>}), M.clash(h))

def unguarded(b: Bool, +c: B.Cell, +h: M.No(B.taken(B.guard(b, c)))) -> M.No(b):
  match b:
    case True{}:
      Empty.absurd(M.No(True{}), A.true_false(h))
    case False{}:
      {==}

def burns_go(+i: Nat, +dir: Game.Rot, +f: B.From, +powered: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +item: M.Item, +coal: Nat, +sand: Nat, +made: Nat, +prog: U32, +turn: Nat, +t: B.Tick, +w: B.Work, +c: B.Cell,
  +cell: {List.get(&2, B.Cell, B.cells_of(w), i) == Some{B.Smelt{coal, sand, made, prog, turn}} : Maybe<&2, B.Cell>}, +e: {B.oven_take(coal, sand, made, prog, turn, item) == Some{c} : Maybe<&2, B.Cell>}) ->
    {Mo.land(Mo.Door{Some{i}, dir, f, Some{B.Oven{powered, gain, full, near}}}, item, t, w) == B.put(i, c, False{}, w) : B.Work}:
  %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, B.cells_of(w), i), Some{B.Smelt{coal, sand, made, prog, turn}}, cell) :
    {B.stored(B.take(Some{B.Oven{powered, gain, full, near}}, _, dir, f, item, B.tock_of(t)), B.asleep(_), Some{i}, w) == B.put(i, c, False{}, w) : B.Work}
  %Equal.sym(Maybe<&2, B.Cell>, B.oven_take(coal, sand, made, prog, turn, item), Some{c}, e) : {B.stored(_, False{}, Some{i}, w) == B.put(i, c, False{}, w) : B.Work}
  {==}

law burns_is:
  for +i: Nat
  for +dir: Game.Rot
  for +f: B.From
  for +powered: Bool
  for +gain: U32
  for +full: U32
  for +near: +List<B.Way>
  for item: M.Item
  for +coal: Nat
  for +sand: Nat
  for +made: Nat
  for +prog: U32
  for +turn: Nat
  for +t: B.Tick
  for +w: B.Work
  for +ten: M.Both(T.Le(coal, 10n), T.Le(sand, 10n))
  for +cell: {List.get(&2, B.Cell, B.cells_of(w), i) == Some{B.Smelt{coal, sand, made, prog, turn}} : Maybe<&2, B.Cell>}
  for +go: M.Yes(Mo.taker(Some{B.Oven{powered, gain, full, near}}, Some{B.Smelt{coal, sand, made, prog, turn}}, dir, f, item))
  Burns(i, dir, f, B.Oven{powered, gain, full, near}, item, coal, sand, made, prog, turn, t, w)

def burns_is(i, dir, f, powered, gain, full, near, item, coal, sand, made, prog, turn, t, w, ten, cell, go):
  match item:
    case M.Coal{}:
      +g = {guarded(Nat.is_lt(coal, 10n), B.Smelt{1n+coal, sand, made, prog, turn}, go) : M.Both(M.Yes(Nat.is_lt(coal, 10n)), {B.guard(Nat.is_lt(coal, 10n), B.Smelt{1n+coal, sand, made, prog, turn}) == Some{B.Smelt{1n+coal, sand, made, prog, turn}} : Maybe<&2, B.Cell>})}
      ((A.succ_le_of_lt(coal, 10n, M.fst(M.Yes(Nat.is_lt(coal, 10n)), {B.guard(Nat.is_lt(coal, 10n), B.Smelt{1n+coal, sand, made, prog, turn}) == Some{B.Smelt{1n+coal, sand, made, prog, turn}} : Maybe<&2, B.Cell>}, g)), M.snd(T.Le(coal, 10n), T.Le(sand, 10n), ten)),
        burns_go(i, dir, f, powered, gain, full, near, M.Coal{}, coal, sand, made, prog, turn, t, w, B.Smelt{1n+coal, sand, made, prog, turn}, cell, M.snd(M.Yes(Nat.is_lt(coal, 10n)), {B.guard(Nat.is_lt(coal, 10n), B.Smelt{1n+coal, sand, made, prog, turn}) == Some{B.Smelt{1n+coal, sand, made, prog, turn}} : Maybe<&2, B.Cell>}, g)))
    case M.Sand{}:
      +g = {guarded(Nat.is_lt(sand, 10n), B.Smelt{coal, 1n+sand, made, prog, turn}, go) : M.Both(M.Yes(Nat.is_lt(sand, 10n)), {B.guard(Nat.is_lt(sand, 10n), B.Smelt{coal, 1n+sand, made, prog, turn}) == Some{B.Smelt{coal, 1n+sand, made, prog, turn}} : Maybe<&2, B.Cell>})}
      ((M.fst(T.Le(coal, 10n), T.Le(sand, 10n), ten), A.succ_le_of_lt(sand, 10n, M.fst(M.Yes(Nat.is_lt(sand, 10n)), {B.guard(Nat.is_lt(sand, 10n), B.Smelt{coal, 1n+sand, made, prog, turn}) == Some{B.Smelt{coal, 1n+sand, made, prog, turn}} : Maybe<&2, B.Cell>}, g))),
        burns_go(i, dir, f, powered, gain, full, near, M.Sand{}, coal, sand, made, prog, turn, t, w, B.Smelt{coal, 1n+sand, made, prog, turn}, cell, M.snd(M.Yes(Nat.is_lt(sand, 10n)), {B.guard(Nat.is_lt(sand, 10n), B.Smelt{coal, 1n+sand, made, prog, turn}) == Some{B.Smelt{coal, 1n+sand, made, prog, turn}} : Maybe<&2, B.Cell>}, g)))
    case M.Silicon{}:
      Empty.absurd(Burns(i, dir, f, B.Oven{powered, gain, full, near}, M.Silicon{}, coal, sand, made, prog, turn, t, w), M.clash(go))

# Silicon doesn't count: nothing brings it to a smelter.
def amount(item: M.Item, coal: Nat, sand: Nat) -> Nat:
  match item:
    case M.Coal{}:
      coal
    case M.Sand{}:
      sand
    case M.Silicon{}:
      10n

# A smelter that takes none has ten.
def brimful(item: M.Item, +coal: Nat, +sand: Nat, +made: Nat, +prog: U32, +turn: Nat, +no: M.No(B.taken(B.oven_take(coal, sand, made, prog, turn, item)))) -> T.Le(10n, amount(item, coal, sand)):
  match item:
    case M.Coal{}:
      A.le_of_lt_false(coal, 10n, unguarded(Nat.is_lt(coal, 10n), B.Smelt{1n+coal, sand, made, prog, turn}, no))
    case M.Sand{}:
      A.le_of_lt_false(sand, 10n, unguarded(Nat.is_lt(sand, 10n), B.Smelt{coal, 1n+sand, made, prog, turn}, no))
    case M.Silicon{}:
      {==}

