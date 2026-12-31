import Base
import ../../model/FiveSand.bend as S
import ../../model/FiveSandEight.bend as Eight
import ../../model/FiveSandEnd.bend as End
import ../../model/FiveSandIdle.bend as Idle
import ../../model/FiveSandSix.bend as Six
import ../../model/FiveSandTick.bend as Tick
import ../../model/Stock.bend as St
import ../../model/Timing.bend as T

# The laws of FiveSand in use, on numbers.

# The empty print, and then its smelter L is visited first and stands still.
def first() -> S.Inv(39n, 39n, 39n, 39n, 39n, 195n, 108n, 17n, 11n, 0n, 0n, 0n, 0n, 1n, 4n, 1n):
  S.start(108n, 17n, 11n, 1n, {==}, {==}, {==}, {==})

def no_sand() -> S.Stock(39n, 39n, 39n, 39n, 39n, 0n, 0n, 0n, 0n, 0n):
  ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, {==}))))))))))))))))

def then() -> S.Inv(40n, 39n, 39n, 39n, 39n, 196n, 108n, 17n, 11n, 0n, 0n, 0n, 0n, 1n, 4n, 1n):
  Idle.idle_l(39n, 39n, 39n, 39n, 39n, 195n, 108n, 17n, 11n, 0n, 0n, 0n, 0n, 1n, 4n, 1n, 40n, 196n, 0n, 0n, 0n, 0n, 0n, first(), no_sand(),
    ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, {==})))))))
