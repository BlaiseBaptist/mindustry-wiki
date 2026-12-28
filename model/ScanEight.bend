import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Final.bend as Fi
import ./Law.bend as L
import ./Machine.bend as M
import ./PortFacts.bend as PF
import ./Rate.bend as Rate
import ./ScanSize.bend as Z
import ./SharedSize.bend as S
import ./Slope.bend as Slope
import ./Yield.bend as Y

# Eight smelters take 40 tiles. Nothing is assumed.
# The laws behind the scans are in ScanSize.bend.

def seen_eight() -> Z.Free(19n, 8n, 5n):
  {==}

# A copy whose share needs eight smelters takes 40 tiles, however many smelters it holds. Nothing is assumed.
def room_eight() -> Z.Room(8n, 40n):
  +q => d => +n => want => pn => e => w => Z.free_works(q, d, n, 19n, 8n, 5n, seen_eight(), {==}, {==}, want, pn, Z.eq_le(Fi.share_needs(q, n), 8n, e), w)

# More than 10.5 silicon a second from one copy.
def from_eight() -> Z.From(71n, 40n):
  +q => d => +n => +want => pn => u => w =>
    Z.free_works(q, d, n, 19n, 8n, 5n, seen_eight(), {==}, {==}, want, pn, Z.units_need(M.split(q, Nat.sub(n, 1n)), 7n, Slope.split_wants(q, Nat.sub(n, 1n), want), u), w)
