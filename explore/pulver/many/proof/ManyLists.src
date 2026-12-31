import Base
import ./Machine.bend as M
import ./PulvManyBelt.bend as Mb
import ./PyraBelt.bend as Be
import ./PyraSlow.bend as Sl

# The two belts of the prints for many pulverizers: titanium in, plain conveyors
# out. Written by explore/pulver/many/proof/pre.py from ManyLists.src.

def fast_road() -> Mb.Road(Be.ins(), 43003360, 15n, 5n):
  (Be.ins_closed(), {==})

def slow_road() -> Mb.Road(Sl.slow(), 18790482, 35n, 12n):
  (Sl.slow_closed(), {==})
