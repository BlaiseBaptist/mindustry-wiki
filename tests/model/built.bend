import Base
import ../../model/Blocks.bend as B
import ../../model/BuiltSmall.bend as Bs
import ../../model/BuiltUp.bend as Bd
import ../../model/Law.bend as L
import ../../model/Machine.bend as M
import ../../model/Rate.bend as R
import ../../model/Rule.bend as Rule
import ../../model/Table.bend as Tb

# BuiltUp.works_built used: exactly 1.5 silicon a second from exactly the coal
# and sand it takes, with the 4x2 built back to front, the belts outside last.

def full() -> R.Request:
  R.Request{R.Rate{3n, 1n}, R.Rate{3n, 1n}, R.Rate{3n, 0n}}

def the_4x2() -> B.Design:
  Tb.design_of(Tb.chosen(1n), full(), 1n)

def backwards() -> L.Order:
  L.Built{[3n, 2n, 1n, 0n, 7n, 6n, 5n]}

def is_another() -> {L.is_order(backwards(), B.job(the_4x2())) == True{} : Bool}:
  {==}

def runs_backwards() -> Rule.works_in(backwards(), full(), the_4x2(), 1n):
  Bs.one_any_order(full(), 1n, {==}, ({==}, {==}), {==})(backwards(), is_another())

# An order that leaves a block out or has one twice isn't one.
def left_out() -> {L.is_order(L.Built{[3n, 2n, 1n, 0n, 7n, 6n]}, B.job(the_4x2())) == False{} : Bool}:
  {==}

def twice() -> {L.is_order(L.Built{[3n, 2n, 1n, 0n, 7n, 6n, 5n, 5n]}, B.job(the_4x2())) == False{} : Bool}:
  {==}
