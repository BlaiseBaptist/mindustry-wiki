import Base
import ./Blocks.bend as B
import ./Cycle.bend as C
import ./Game.bend as Game
import ./LastSoak.bend as W
import ./LastTurn.bend as T
import ./Machine.bend as M

# LastTurn for a run that ends with coal or sand on the belt behind an outlet: it counts for the print after a quarter turn as well.

def raw_same(c: Maybe<&2, B.Cell>) -> {W.raw_cell(T.eM_Cell(c)) == W.raw_cell(c) : Bool}:
  match c:
    case None{}:
      {==}
    case Some{B.Belt{a0, a1, a2}}:
      {==}
    case Some{B.Smelt{a0, a1, a2, a3, a4}}:
      {==}
    case Some{B.Held{a0, a1, a2, a3, a4, a5, a6}}:
      {==}
    case Some{B.Lanes{a0, a1, a2, a3, a4}}:
      {==}
    case Some{B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}}:
      {==}
    case Some{B.Flips{a0, a1, a2, a3}}:
      {==}
    case Some{B.Lift{a0, a1, a2}}:
      {==}
    case Some{B.Tray{a0, a1, a2, a3, a4, a5}}:
      {==}
    case Some{B.Still{}}:
      {==}

def sink_same(p: Maybe<&2, B.Part>) -> {W.sink_at(T.eM_Part(p)) == W.sink_at(p) : Bool}:
  match p:
    case None{}:
      {==}
    case Some{B.Track{a0, a1, a2, a3, a4}}:
      {==}
    case Some{B.Oven{a0, a1, a2, a3}}:
      {==}
    case Some{B.Hub{a0}}:
      {==}
    case Some{B.Cross{a0}}:
      {==}
    case Some{B.Span{a0, a1, a2, a3, a4}}:
      {==}
    case Some{B.Gate{a0, a1, a2}}:
      {==}
    case Some{B.Lifter{a0, a1, a2}}:
      {==}
    case Some{B.Stack{a0, a1, a2}}:
      {==}
    case Some{B.Sink{}}:
      {==}
    case Some{B.Fixed{}}:
      {==}

def last_same(p: Maybe<&2, B.Part>, +parts: +List<B.Part>) -> {W.last_belt(T.eM_Part(p), T.eL_Part(parts)) == W.last_belt(p, parts) : Bool}:
  match p:
    case None{}:
      {==}
    case Some{B.Track{+speed, armored, rot, +front, +aligned}}:
      Equal.cong(Bool, Bool, z => U32.is_eq(speed, 18790482) && (Bool.not(aligned) && z), W.sink_at(B.part_at(T.eL_Part(parts), front)), W.sink_at(B.part_at(parts, front)),
        Equal.trans(Bool, W.sink_at(B.part_at(T.eL_Part(parts), front)), W.sink_at(T.eM_Part(B.part_at(parts, front))), W.sink_at(B.part_at(parts, front)),
          Equal.cong(Maybe<&2, B.Part>, Bool, z => W.sink_at(z), B.part_at(T.eL_Part(parts), front), T.eM_Part(B.part_at(parts, front)), T.same_part_at(parts, front)), sink_same(B.part_at(parts, front))))
    case Some{B.Oven{a0, a1, a2, a3}}:
      {==}
    case Some{B.Hub{a0}}:
      {==}
    case Some{B.Cross{a0}}:
      {==}
    case Some{B.Span{a0, a1, a2, a3, a4}}:
      {==}
    case Some{B.Gate{a0, a1, a2}}:
      {==}
    case Some{B.Lifter{a0, a1, a2}}:
      {==}
    case Some{B.Stack{a0, a1, a2}}:
      {==}
    case Some{B.Sink{}}:
      {==}
    case Some{B.Fixed{}}:
      {==}

def soaked_same(+o: Nat, x: B.Live) -> {W.soaked(o, T.e_Live(x)) == W.soaked(o, x) : Bool}:
  match x:
    case B.Live{B.Plant{+parts, feeds}, B.State{+cells, +order, levels, clock, warm, fault}}:
      +p = {List.get(&2, B.Part, parts, o) : Maybe<&2, B.Part>}
      +c = {List.get(&2, B.Cell, cells, o) : Maybe<&2, B.Cell>}
      +q = {B.has_nat(order, o) : Bool}
      +end = {W.last_belt(p, parts) && (W.raw_cell(c) && q) : Bool}
      %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, T.eL_Part(parts), o), T.eM_Part(p), T.get_Part(parts, o)) : {W.last_belt(_, T.eL_Part(parts)) && (W.raw_cell(List.get(&2, B.Cell, T.eL_Cell(cells), o)) && q) == end : Bool}
      %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, T.eL_Cell(cells), o), T.eM_Cell(c), T.get_Cell(cells, o)) : {W.last_belt(T.eM_Part(p), T.eL_Part(parts)) && (W.raw_cell(_) && q) == end : Bool}
      %Equal.sym(Bool, W.last_belt(T.eM_Part(p), T.eL_Part(parts)), W.last_belt(p, parts), last_same(p, parts)) : {_ && (W.raw_cell(T.eM_Cell(c)) && q) == end : Bool}
      %Equal.sym(Bool, W.raw_cell(T.eM_Cell(c)), W.raw_cell(c), raw_same(c)) : {W.last_belt(p, parts) && (_ && q) == end : Bool}
      {==}

law soaks_turned:
  for +x: B.Live
  for +flat: M.Yes(T.flat_live(x))
  for s: W.Soaks(x)
  W.Soaks(T.e_Live(x))

def soaks_turned(x, flat, s):
  (+n, t) = s
  (+o, h) = t
  +y = {C.run(~B.Live, ~B.step, n, x) : B.Live}
  (n, (o, (%Equal.sym(B.Live, C.run(~B.Live, ~B.step, n, T.e_Live(x)), T.e_Live(y), T.turn_run(n, x, flat)) : M.Yes(W.soaked(o, _))
    Equal.trans(Bool, W.soaked(o, T.e_Live(y)), W.soaked(o, y), True{}, soaked_same(o, y), h))))
