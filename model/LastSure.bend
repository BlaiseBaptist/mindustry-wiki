import Base
import ./Blocks.bend as B
import ./Cycle.bend as C
import ./LastBlank.bend as Blank
import ./LastBlankN.bend as BlankN
import ./LastCanon.bend as Canon
import ./LastOpen.bend as Open
import ./LastOpenT.bend as OpenT
import ./LastQuick.bend as Quick
import ./LastTurn.bend as Turn
import ./Machine.bend as M

# LastOpen.open_leaks and LastOpenT.turned_leaks from a start with the power given, so that nothing is asked of the print's own power
# (LastCanon.leaks_on goes from here to the print's own start).

law open_sure:
  for +d: B.Design
  for +on: +List<Bool>
  for +l: B.Luck
  for +k: Nat
  for +y: B.Live
  for +even: M.Yes(Blank.even_live(Canon.fresh(d, on, l)))
  for +e: {Blank.e_Live(Canon.fresh(d, on, l)) == y : B.Live}
  for +f: M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, k, y)))
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, k, Canon.fresh(d, on, l))))

def open_sure(d, on, l, k, y, even, e, f):
  +x = {Canon.fresh(d, on, l) : B.Live}
  %Open.fault_same(C.run(~B.Live, ~B.step, k, x)) : M.Yes(_)
  %Blank.forget_run(k, x, even) : M.Yes(Canon.faulted(_))
  %Equal.sym(B.Live, Blank.e_Live(x), y, e) : M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, k, _)))
  %Quick.steps_same(k, y) : M.Yes(Canon.faulted(_))
  f

law turned_sure:
  for +d: B.Design
  for +on: +List<Bool>
  for +l: B.Luck
  for +k: Nat
  for +y: B.Live
  for +even: M.Yes(BlankN.even_live(Canon.fresh(d, on, l)))
  for +flat: M.Yes(Turn.flat_live(y))
  for +e: {BlankN.e_Live(Canon.fresh(d, on, l)) == Turn.e_Live(y) : B.Live}
  for +f: M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, k, y)))
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, k, Canon.fresh(d, on, l))))

def turned_sure(d, on, l, k, y, even, flat, e, f):
  +x = {Canon.fresh(d, on, l) : B.Live}
  +z = {C.run(~B.Live, ~B.step, k, y) : B.Live}
  %OpenT.fault_same(C.run(~B.Live, ~B.step, k, x)) : M.Yes(_)
  %BlankN.forget_run(k, x, even) : M.Yes(Canon.faulted(_))
  %Equal.sym(B.Live, BlankN.e_Live(x), Turn.e_Live(y), e) : M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, k, _)))
  %Equal.sym(B.Live, C.run(~B.Live, ~B.step, k, Turn.e_Live(y)), Turn.e_Live(z), Turn.turn_run(k, y, flat)) : M.Yes(Canon.faulted(_))
  %Equal.sym(Bool, Canon.faulted(Turn.e_Live(z)), Canon.faulted(z), OpenT.turn_fault(z)) : M.Yes(_)
  %Quick.steps_same(k, y) : M.Yes(Canon.faulted(_))
  f
