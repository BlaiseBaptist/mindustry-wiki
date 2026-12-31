import Base
import ../../model/FiveSilicon.bend as S
import ../../model/Machine.bend as M
import ../../model/Timing.bend as T

# From the start, A waits with three only at the edge of what the law allows, and four are too many.
def begins() -> S.Share(False{}, 0n, 0n, 0n, 0n, 0n, 0n, 1n, 1n, 0n, 0n):
  S.share_start(0n, 0n, 0n, {==})

def three_at_most(+m: Nat, +h: S.Share(True{}, 4n, 0n, m, 0n, 39n, 39n, 1n, 1n, 1n, 0n)) -> T.Le(m, 3n):
  S.share_most(True{}, 4n, 0n, m, 0n, 39n, 39n, 1n, 1n, 1n, 0n, h, ({==}, {==}), ({==}, {==}))
