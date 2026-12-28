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

# UNFINISHED: the kernel has not passed these scans yet (see REPORT.md). Eight smelters in 40 and 41 tiles.

# ---- 40 and 41 tiles ----

# What the settled condition leaves of eight smelters in 35 to 41 tiles, all in 40: eleven drawings in
# 10x4, nine in 8x5, and the same on their sides. Each names the lower left cells of its smelters.
def left_40() -> +List<S.Drawing>:
  [S.Drawing{[S.Cell{2n, 1n}, S.Cell{4n, 1n}, S.Cell{6n, 1n}, S.Cell{9n, 1n}, S.Cell{1n, 3n}, S.Cell{3n, 3n}, S.Cell{6n, 3n}, S.Cell{8n, 3n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{7n, 1n}, S.Cell{9n, 1n}, S.Cell{1n, 3n}, S.Cell{4n, 3n}, S.Cell{6n, 3n}, S.Cell{8n, 3n}]},
    S.Drawing{[S.Cell{2n, 1n}, S.Cell{4n, 1n}, S.Cell{7n, 1n}, S.Cell{9n, 1n}, S.Cell{1n, 3n}, S.Cell{4n, 3n}, S.Cell{6n, 3n}, S.Cell{8n, 3n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{7n, 1n}, S.Cell{9n, 1n}, S.Cell{2n, 3n}, S.Cell{4n, 3n}, S.Cell{6n, 3n}, S.Cell{8n, 3n}]},
    S.Drawing{[S.Cell{2n, 1n}, S.Cell{4n, 1n}, S.Cell{6n, 1n}, S.Cell{9n, 1n}, S.Cell{1n, 3n}, S.Cell{3n, 3n}, S.Cell{6n, 3n}, S.Cell{9n, 3n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{6n, 1n}, S.Cell{9n, 1n}, S.Cell{1n, 3n}, S.Cell{4n, 3n}, S.Cell{6n, 3n}, S.Cell{9n, 3n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{6n, 1n}, S.Cell{8n, 1n}, S.Cell{2n, 3n}, S.Cell{4n, 3n}, S.Cell{6n, 3n}, S.Cell{9n, 3n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{6n, 1n}, S.Cell{9n, 1n}, S.Cell{2n, 3n}, S.Cell{4n, 3n}, S.Cell{6n, 3n}, S.Cell{9n, 3n}]},
    S.Drawing{[S.Cell{2n, 1n}, S.Cell{4n, 1n}, S.Cell{6n, 1n}, S.Cell{8n, 1n}, S.Cell{1n, 3n}, S.Cell{3n, 3n}, S.Cell{7n, 3n}, S.Cell{9n, 3n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{6n, 1n}, S.Cell{8n, 1n}, S.Cell{1n, 3n}, S.Cell{4n, 3n}, S.Cell{7n, 3n}, S.Cell{9n, 3n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{6n, 1n}, S.Cell{8n, 1n}, S.Cell{2n, 3n}, S.Cell{4n, 3n}, S.Cell{7n, 3n}, S.Cell{9n, 3n}]},
    S.Drawing{[S.Cell{3n, 1n}, S.Cell{1n, 2n}, S.Cell{3n, 3n}, S.Cell{1n, 4n}, S.Cell{1n, 6n}, S.Cell{3n, 6n}, S.Cell{3n, 8n}, S.Cell{1n, 9n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 2n}, S.Cell{1n, 3n}, S.Cell{3n, 4n}, S.Cell{3n, 6n}, S.Cell{1n, 7n}, S.Cell{3n, 8n}, S.Cell{1n, 9n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{1n, 4n}, S.Cell{3n, 4n}, S.Cell{3n, 6n}, S.Cell{1n, 7n}, S.Cell{3n, 8n}, S.Cell{1n, 9n}]},
    S.Drawing{[S.Cell{3n, 1n}, S.Cell{1n, 2n}, S.Cell{1n, 4n}, S.Cell{3n, 4n}, S.Cell{3n, 6n}, S.Cell{1n, 7n}, S.Cell{3n, 8n}, S.Cell{1n, 9n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 2n}, S.Cell{1n, 3n}, S.Cell{3n, 4n}, S.Cell{1n, 6n}, S.Cell{3n, 6n}, S.Cell{1n, 8n}, S.Cell{3n, 9n}]},
    S.Drawing{[S.Cell{3n, 1n}, S.Cell{1n, 2n}, S.Cell{3n, 3n}, S.Cell{1n, 4n}, S.Cell{1n, 6n}, S.Cell{3n, 7n}, S.Cell{1n, 8n}, S.Cell{3n, 9n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{1n, 4n}, S.Cell{3n, 4n}, S.Cell{1n, 6n}, S.Cell{3n, 7n}, S.Cell{1n, 8n}, S.Cell{3n, 9n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 2n}, S.Cell{1n, 4n}, S.Cell{3n, 4n}, S.Cell{1n, 6n}, S.Cell{3n, 7n}, S.Cell{1n, 8n}, S.Cell{3n, 9n}]},
    S.Drawing{[S.Cell{3n, 1n}, S.Cell{1n, 2n}, S.Cell{3n, 3n}, S.Cell{1n, 4n}, S.Cell{1n, 6n}, S.Cell{3n, 6n}, S.Cell{1n, 9n}, S.Cell{3n, 9n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 2n}, S.Cell{1n, 3n}, S.Cell{3n, 4n}, S.Cell{1n, 6n}, S.Cell{3n, 6n}, S.Cell{1n, 9n}, S.Cell{3n, 9n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{1n, 4n}, S.Cell{3n, 4n}, S.Cell{1n, 6n}, S.Cell{3n, 6n}, S.Cell{1n, 9n}, S.Cell{3n, 9n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{7n, 1n}, S.Cell{5n, 2n}, S.Cell{3n, 3n}, S.Cell{7n, 3n}, S.Cell{1n, 4n}, S.Cell{5n, 4n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{7n, 1n}, S.Cell{5n, 2n}, S.Cell{7n, 3n}, S.Cell{1n, 4n}, S.Cell{3n, 4n}, S.Cell{5n, 4n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{5n, 1n}, S.Cell{7n, 1n}, S.Cell{3n, 2n}, S.Cell{1n, 3n}, S.Cell{5n, 3n}, S.Cell{3n, 4n}, S.Cell{7n, 4n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{5n, 1n}, S.Cell{7n, 2n}, S.Cell{5n, 3n}, S.Cell{1n, 4n}, S.Cell{3n, 4n}, S.Cell{7n, 4n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{5n, 1n}, S.Cell{3n, 2n}, S.Cell{7n, 2n}, S.Cell{5n, 3n}, S.Cell{1n, 4n}, S.Cell{3n, 4n}, S.Cell{7n, 4n}]},
    S.Drawing{[S.Cell{3n, 1n}, S.Cell{5n, 1n}, S.Cell{7n, 1n}, S.Cell{1n, 2n}, S.Cell{3n, 3n}, S.Cell{1n, 4n}, S.Cell{5n, 4n}, S.Cell{7n, 4n}]},
    S.Drawing{[S.Cell{3n, 1n}, S.Cell{7n, 1n}, S.Cell{1n, 2n}, S.Cell{5n, 2n}, S.Cell{3n, 3n}, S.Cell{1n, 4n}, S.Cell{5n, 4n}, S.Cell{7n, 4n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{5n, 1n}, S.Cell{7n, 1n}, S.Cell{3n, 2n}, S.Cell{1n, 3n}, S.Cell{3n, 4n}, S.Cell{5n, 4n}, S.Cell{7n, 4n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{5n, 1n}, S.Cell{7n, 1n}, S.Cell{1n, 4n}, S.Cell{3n, 4n}, S.Cell{5n, 4n}, S.Cell{7n, 4n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{1n, 3n}, S.Cell{3n, 3n}, S.Cell{2n, 5n}, S.Cell{4n, 5n}, S.Cell{1n, 7n}, S.Cell{3n, 7n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{1n, 3n}, S.Cell{4n, 3n}, S.Cell{2n, 5n}, S.Cell{4n, 5n}, S.Cell{1n, 7n}, S.Cell{3n, 7n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{2n, 3n}, S.Cell{4n, 3n}, S.Cell{1n, 5n}, S.Cell{3n, 5n}, S.Cell{1n, 7n}, S.Cell{4n, 7n}]},
    S.Drawing{[S.Cell{2n, 1n}, S.Cell{4n, 1n}, S.Cell{1n, 3n}, S.Cell{3n, 3n}, S.Cell{1n, 5n}, S.Cell{4n, 5n}, S.Cell{1n, 7n}, S.Cell{4n, 7n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{1n, 3n}, S.Cell{4n, 3n}, S.Cell{1n, 5n}, S.Cell{4n, 5n}, S.Cell{1n, 7n}, S.Cell{4n, 7n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{3n, 1n}, S.Cell{2n, 3n}, S.Cell{4n, 3n}, S.Cell{1n, 5n}, S.Cell{4n, 5n}, S.Cell{1n, 7n}, S.Cell{4n, 7n}]},
    S.Drawing{[S.Cell{2n, 1n}, S.Cell{4n, 1n}, S.Cell{1n, 3n}, S.Cell{3n, 3n}, S.Cell{2n, 5n}, S.Cell{4n, 5n}, S.Cell{1n, 7n}, S.Cell{4n, 7n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{1n, 3n}, S.Cell{4n, 3n}, S.Cell{1n, 5n}, S.Cell{3n, 5n}, S.Cell{2n, 7n}, S.Cell{4n, 7n}]},
    S.Drawing{[S.Cell{1n, 1n}, S.Cell{4n, 1n}, S.Cell{2n, 3n}, S.Cell{4n, 3n}, S.Cell{1n, 5n}, S.Cell{3n, 5n}, S.Cell{2n, 7n}, S.Cell{4n, 7n}]}]

# Nine smelters or more: no way has eight of them beside a free cell. So idle ones need no flow fact.
def seen_eight_more() -> Z.Clean(20n, 9n, Z.Need{False{}, 8n}, Z.span(8n, 7n), Nil{}):
  {==}

def seen_eight_left() -> Z.Clean(20n, 8n, Z.Need{True{}, 8n}, Z.span(8n, 7n), left_40()):
  {==}

# Open: no legal design stands as in these drawings. With it 42 tiles follow.
def Shut_40() -> Type:
  Z.Shut(20n, Z.span(8n, 7n), left_40())

def room_eight_42(touch: Z.Touching(8n), shut: Shut_40()) -> Z.Room(8n, 42n):
  +q => +d => +n => +want => +pn => +e => w => Z.bound_works(q, d, n, 20n, 8n, 7n, left_40(), touch, (seen_eight_left(), (seen_eight_more(), shut)), {==}, {==}, want, pn, Z.eq_le(Fi.share_needs(q, n), 8n, e), w)

def from_eight_42(touch: Z.Touching(8n), shut: Shut_40()) -> Z.From(71n, 42n):
  +q => +d => +n => +want => +pn => u => w => Z.bound_works(q, d, n, 20n, 8n, 7n, left_40(), touch, (seen_eight_left(), (seen_eight_more(), shut)), {==}, {==}, want, pn,
    Z.units_need(M.split(q, Nat.sub(n, 1n)), 7n, Slope.split_wants(q, Nat.sub(n, 1n), want), u), w)
