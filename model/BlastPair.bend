import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FourRuns.bend as F
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R
import ./Timing.bend as T
import ./TwoRuns.bend as Two

# The 2x6 print with two blast mixers (tests/fixtures/banks/blast/k2-2x6.json) as a
# short machine: a tick of GenBlocks on it is a tick of the short one (step_eq),
# for every luck, timing, supply and update order. Written by
# explore/blast/two/pair.py from TwoRuns.bend, the same layout with two smelters
# (after explore/metaglass/two of claude/bend2-metaglass, 58a1dcb8, which has it for
# kilns). A craft takes one spore pod and one pyratite, and 80 ticks.
#
#     B B      the second mixer
#     B B
#     I N      I  inverted sorter for pyratite: pyratite comes in here from the west
#     O C      O  sorter for pyratite: spore pods come in here; C  the outlet belt
#     A A      the first mixer
#     A A
#
# Where names say coal, read spore pods; sand, pyratite; silicon or glass, blast compound.

def sub_zero(m: Nat) -> {Nat.sub(m, 0n) == m : Nat}:
  match m:
    case 0n:
      {==}
    case 1n+k:
      {==}

def paid_eq(+a: Nat, +m: Nat, +s: Nat) -> {G.paid([1n+a, m, 1n+s], [1n, 0n, 1n]) == [a, m, s] : +List<Nat>}:
  %Equal.sym(Nat, Nat.sub(a, 0n), a, sub_zero(a)) : {[_, Nat.sub(m, 0n), Nat.sub(s, 0n)] == [a, m, s] : +List<Nat>}
  %Equal.sym(Nat, Nat.sub(m, 0n), m, sub_zero(m)) : {[a, _, Nat.sub(s, 0n)] == [a, m, s] : +List<Nat>}
  %Equal.sym(Nat, Nat.sub(s, 0n), s, sub_zero(s)) : {[a, m, _] == [a, m, s] : +List<Nat>}
  {==}

def affords_no(+c: Nat, +m: Nat) -> {G.affords([1n+c, m, 0n], [1n, 0n, 1n]) == False{} : Bool}:
  %Equal.sym(Bool, Nat.is_le(0n, c), True{}, A.zero_le(c)) : {_ && (Nat.is_le(0n, m) && False{}) == False{} : Bool}
  F.and_false(Nat.is_le(0n, m))

def affords_yes(+c: Nat, +m: Nat, +s: Nat) -> {G.affords([1n+c, m, 1n+s], [1n, 0n, 1n]) == True{} : Bool}:
  %Equal.sym(Bool, Nat.is_le(0n, c), True{}, A.zero_le(c)) : {_ && (Nat.is_le(0n, m) && (Nat.is_le(0n, s) && True{})) == True{} : Bool}
  %Equal.sym(Bool, Nat.is_le(0n, m), True{}, A.zero_le(m)) : {_ && (Nat.is_le(0n, s) && True{}) == True{} : Bool}
  %Equal.sym(Bool, Nat.is_le(0n, s), True{}, A.zero_le(s)) : {_ && True{} == True{} : Bool}
  {==}

def two_fed(+coal: R.Rate, +sand: R.Rate) -> G.Design:
  G.Design{G.Layout{2n, 6n, [
      G.Tile{G.Factory{Rs.blast_mixer()}, 0n, 0n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Factory{Rs.blast_mixer()}, 0n, 4n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Sorter{}, 0n, 2n, Game.East{}, Some{2n}, None{}, []},
      G.Tile{G.Conveyor{}, 1n, 2n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Inverted{}, 0n, 3n, Game.East{}, Some{2n}, None{}, []},
      G.Tile{G.Node{}, 1n, 3n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}]}]},
    [G.Inlet{0n, 2n, Game.West{}, 0n, coal},
     G.Inlet{0n, 3n, Game.West{}, 2n, sand}],
    [P.Outlet{1n, 2n, Game.East{}}],
    [Game.Link{1n, 3n}]}

def outside(b: G.Block, x: Nat, y: Nat) -> G.Tile:
  G.Tile{b, x, y, Game.East{}, None{}, None{}, []}

def places() -> +List<G.Tile>:
  [outside(G.Factory{Rs.blast_mixer()}, 4n, 4n), outside(G.Factory{Rs.blast_mixer()}, 4n, 8n),
   G.Tile{G.Sorter{}, 4n, 6n, Game.East{}, Some{2n}, None{}, []}, outside(G.Conveyor{}, 5n, 6n),
   G.Tile{G.Inverted{}, 4n, 7n, Game.East{}, Some{2n}, None{}, []},
   G.Tile{G.Node{}, 5n, 7n, Game.East{}, None{}, None{}, [Game.Link{4n, 4n}]},
   outside(G.Titanium{}, 3n, 6n), outside(G.Titanium{}, 3n, 7n), outside(G.Conveyor{}, 2n, 6n),
   outside(G.Conveyor{}, 2n, 7n), outside(G.Void{}, 6n, 6n)]

def feeds2(r1: R.Rate, r2: R.Rate) -> +List<G.Feed>:
  [G.Feed{Some{6n}, Game.East{}, 8n, 0n, r1}, G.Feed{Some{7n}, Game.East{}, 9n, 2n, r2}]

def belt(speed: U32, x: B.Four) -> G.Part:
  G.track(speed, False{}, Game.East{}, B.pick4(x, Game.East{}), places())

def raw(v1: G.Part, v2: G.Part, x2: B.Four, x3: B.Four, x4: B.Four, x6: B.Four, x7: B.Four, x8: B.Four, x9: B.Four,
  fs: +List<G.Feed>) -> G.Plant:
  G.Plant{[v1, v2, G.Gate{B.Sort{}, Some{2n}, x2}, belt(18790482, x3), G.Gate{B.Invert{}, Some{2n}, x4}, G.Fixed{},
    belt(43003360, x6), belt(43003360, x7), belt(18790482, x8), belt(18790482, x9), G.Sink{1n}], fs, 0n}

def parts(+g: U32, +fu: U32, e1: Bool, e2: Bool) -> +List<G.Part>:
  [G.Oven{True{}, True{}, g, fu, Two.near1(e1)}, G.Oven{True{}, True{}, g, fu, Two.near2(e2)},
   G.Gate{B.Sort{}, Some{2n}, B.Four{Some{3n}, Some{4n}, Some{6n}, Some{0n}}},
   G.Track{18790482, False{}, Game.East{}, Some{10n}, False{}},
   G.Gate{B.Invert{}, Some{2n}, B.Four{Some{5n}, Some{1n}, Some{7n}, Some{2n}}}, G.Fixed{},
   G.Track{43003360, False{}, Game.East{}, Some{2n}, False{}}, G.Track{43003360, False{}, Game.East{}, Some{4n}, False{}},
   G.Track{18790482, False{}, Game.East{}, Some{6n}, True{}}, G.Track{18790482, False{}, Game.East{}, Some{7n}, True{}},
   G.Sink{1n}]

def full_of(t: M.Timing) -> U32:
  match t:
    case M.Float{}:
      1073741824
    case M.Nominal{}:
      80

def ovens_same(t: M.Timing, e: Bool, +f: Bool, +r1: R.Rate, +r2: R.Rate) ->
    {raw(G.oven(t, Rs.blast_mixer(), True{}, Two.near1(e)), G.oven(t, Rs.blast_mixer(), True{}, Two.near2(f)), B.four([Two.way(0n, Game.South{}), Two.way(3n, Game.East{}), Two.way(4n, Game.North{}), Two.way(6n, Game.West{})]), B.four([Two.way(0n, Game.South{}), Two.way(2n, Game.West{}), Two.way(5n, Game.North{}), Two.way(10n, Game.East{})]), B.four([Two.way(1n, Game.North{}), Two.way(2n, Game.South{}), Two.way(5n, Game.East{}), Two.way(7n, Game.West{})]), B.four([Two.way(2n, Game.East{}), Two.way(7n, Game.North{}), Two.way(8n, Game.West{})]), B.four([Two.way(4n, Game.East{}), Two.way(6n, Game.South{}), Two.way(9n, Game.West{})]), B.four([Two.way(6n, Game.East{}), Two.way(9n, Game.North{})]), B.four([Two.way(7n, Game.East{}), Two.way(8n, Game.South{})]), feeds2(r1, r2)) ==
     G.Plant{parts(Two.gain_of(t), full_of(t), e, f), feeds2(r1, r2), 0n} : G.Plant}:
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

# compile, for every timing, luck and supply.
def compiled(+t: M.Timing, +l: B.Luck, +c: R.Rate, +s: R.Rate) ->
    {G.compile(G.Job{Rs.blast_compound(), two_fed(c, s), t, l}) ==
     G.Plant{parts(Two.gain_of(t), full_of(t), Two.turn1(l), Two.turn2(l)), feeds2(R.per_tick(c), R.per_tick(s)), 0n} : G.Plant}:
  match l:
    case B.Luck{+o, u}:
      %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 2n), [Two.way(0n, Game.South{}), Two.way(3n, Game.East{}), Two.way(4n, Game.North{}), Two.way(6n, Game.West{})])), B.four([Two.way(0n, Game.South{}), Two.way(3n, Game.East{}), Two.way(4n, Game.North{}), Two.way(6n, Game.West{})]), Two.sides_same(B.row_at(o, 2n), [Two.way(0n, Game.South{}), Two.way(3n, Game.East{}), Two.way(4n, Game.North{}), Two.way(6n, Game.West{})], {==})) :
        {raw(G.oven(t, Rs.blast_mixer(), True{}, B.permute(B.row_at(o, 0n), [Two.way(2n, Game.North{}), Two.way(3n, Game.North{})])), G.oven(t, Rs.blast_mixer(), True{}, B.permute(B.row_at(o, 1n), [Two.way(4n, Game.South{}), Two.way(5n, Game.South{})])), _, B.four(B.permute(B.row_at(o, 3n), [Two.way(0n, Game.South{}), Two.way(2n, Game.West{}), Two.way(5n, Game.North{}), Two.way(10n, Game.East{})])), B.four(B.permute(B.row_at(o, 4n), [Two.way(1n, Game.North{}), Two.way(2n, Game.South{}), Two.way(5n, Game.East{}), Two.way(7n, Game.West{})])), B.four(B.permute(B.row_at(o, 6n), [Two.way(2n, Game.East{}), Two.way(7n, Game.North{}), Two.way(8n, Game.West{})])), B.four(B.permute(B.row_at(o, 7n), [Two.way(4n, Game.East{}), Two.way(6n, Game.South{}), Two.way(9n, Game.West{})])), B.four(B.permute(B.row_at(o, 8n), [Two.way(6n, Game.East{}), Two.way(9n, Game.North{})])), B.four(B.permute(B.row_at(o, 9n), [Two.way(7n, Game.East{}), Two.way(8n, Game.South{})])), feeds2(R.per_tick(c), R.per_tick(s))) == G.Plant{parts(Two.gain_of(t), full_of(t), Two.turned(B.row_at(o, 0n)), Two.turned(B.row_at(o, 1n))), feeds2(R.per_tick(c), R.per_tick(s)), 0n} : G.Plant}
      %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 3n), [Two.way(0n, Game.South{}), Two.way(2n, Game.West{}), Two.way(5n, Game.North{}), Two.way(10n, Game.East{})])), B.four([Two.way(0n, Game.South{}), Two.way(2n, Game.West{}), Two.way(5n, Game.North{}), Two.way(10n, Game.East{})]), Two.sides_same(B.row_at(o, 3n), [Two.way(0n, Game.South{}), Two.way(2n, Game.West{}), Two.way(5n, Game.North{}), Two.way(10n, Game.East{})], {==})) :
        {raw(G.oven(t, Rs.blast_mixer(), True{}, B.permute(B.row_at(o, 0n), [Two.way(2n, Game.North{}), Two.way(3n, Game.North{})])), G.oven(t, Rs.blast_mixer(), True{}, B.permute(B.row_at(o, 1n), [Two.way(4n, Game.South{}), Two.way(5n, Game.South{})])), B.four([Two.way(0n, Game.South{}), Two.way(3n, Game.East{}), Two.way(4n, Game.North{}), Two.way(6n, Game.West{})]), _, B.four(B.permute(B.row_at(o, 4n), [Two.way(1n, Game.North{}), Two.way(2n, Game.South{}), Two.way(5n, Game.East{}), Two.way(7n, Game.West{})])), B.four(B.permute(B.row_at(o, 6n), [Two.way(2n, Game.East{}), Two.way(7n, Game.North{}), Two.way(8n, Game.West{})])), B.four(B.permute(B.row_at(o, 7n), [Two.way(4n, Game.East{}), Two.way(6n, Game.South{}), Two.way(9n, Game.West{})])), B.four(B.permute(B.row_at(o, 8n), [Two.way(6n, Game.East{}), Two.way(9n, Game.North{})])), B.four(B.permute(B.row_at(o, 9n), [Two.way(7n, Game.East{}), Two.way(8n, Game.South{})])), feeds2(R.per_tick(c), R.per_tick(s))) == G.Plant{parts(Two.gain_of(t), full_of(t), Two.turned(B.row_at(o, 0n)), Two.turned(B.row_at(o, 1n))), feeds2(R.per_tick(c), R.per_tick(s)), 0n} : G.Plant}
      %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 4n), [Two.way(1n, Game.North{}), Two.way(2n, Game.South{}), Two.way(5n, Game.East{}), Two.way(7n, Game.West{})])), B.four([Two.way(1n, Game.North{}), Two.way(2n, Game.South{}), Two.way(5n, Game.East{}), Two.way(7n, Game.West{})]), Two.sides_same(B.row_at(o, 4n), [Two.way(1n, Game.North{}), Two.way(2n, Game.South{}), Two.way(5n, Game.East{}), Two.way(7n, Game.West{})], {==})) :
        {raw(G.oven(t, Rs.blast_mixer(), True{}, B.permute(B.row_at(o, 0n), [Two.way(2n, Game.North{}), Two.way(3n, Game.North{})])), G.oven(t, Rs.blast_mixer(), True{}, B.permute(B.row_at(o, 1n), [Two.way(4n, Game.South{}), Two.way(5n, Game.South{})])), B.four([Two.way(0n, Game.South{}), Two.way(3n, Game.East{}), Two.way(4n, Game.North{}), Two.way(6n, Game.West{})]), B.four([Two.way(0n, Game.South{}), Two.way(2n, Game.West{}), Two.way(5n, Game.North{}), Two.way(10n, Game.East{})]), _, B.four(B.permute(B.row_at(o, 6n), [Two.way(2n, Game.East{}), Two.way(7n, Game.North{}), Two.way(8n, Game.West{})])), B.four(B.permute(B.row_at(o, 7n), [Two.way(4n, Game.East{}), Two.way(6n, Game.South{}), Two.way(9n, Game.West{})])), B.four(B.permute(B.row_at(o, 8n), [Two.way(6n, Game.East{}), Two.way(9n, Game.North{})])), B.four(B.permute(B.row_at(o, 9n), [Two.way(7n, Game.East{}), Two.way(8n, Game.South{})])), feeds2(R.per_tick(c), R.per_tick(s))) == G.Plant{parts(Two.gain_of(t), full_of(t), Two.turned(B.row_at(o, 0n)), Two.turned(B.row_at(o, 1n))), feeds2(R.per_tick(c), R.per_tick(s)), 0n} : G.Plant}
      %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 6n), [Two.way(2n, Game.East{}), Two.way(7n, Game.North{}), Two.way(8n, Game.West{})])), B.four([Two.way(2n, Game.East{}), Two.way(7n, Game.North{}), Two.way(8n, Game.West{})]), Two.sides_same(B.row_at(o, 6n), [Two.way(2n, Game.East{}), Two.way(7n, Game.North{}), Two.way(8n, Game.West{})], {==})) :
        {raw(G.oven(t, Rs.blast_mixer(), True{}, B.permute(B.row_at(o, 0n), [Two.way(2n, Game.North{}), Two.way(3n, Game.North{})])), G.oven(t, Rs.blast_mixer(), True{}, B.permute(B.row_at(o, 1n), [Two.way(4n, Game.South{}), Two.way(5n, Game.South{})])), B.four([Two.way(0n, Game.South{}), Two.way(3n, Game.East{}), Two.way(4n, Game.North{}), Two.way(6n, Game.West{})]), B.four([Two.way(0n, Game.South{}), Two.way(2n, Game.West{}), Two.way(5n, Game.North{}), Two.way(10n, Game.East{})]), B.four([Two.way(1n, Game.North{}), Two.way(2n, Game.South{}), Two.way(5n, Game.East{}), Two.way(7n, Game.West{})]), _, B.four(B.permute(B.row_at(o, 7n), [Two.way(4n, Game.East{}), Two.way(6n, Game.South{}), Two.way(9n, Game.West{})])), B.four(B.permute(B.row_at(o, 8n), [Two.way(6n, Game.East{}), Two.way(9n, Game.North{})])), B.four(B.permute(B.row_at(o, 9n), [Two.way(7n, Game.East{}), Two.way(8n, Game.South{})])), feeds2(R.per_tick(c), R.per_tick(s))) == G.Plant{parts(Two.gain_of(t), full_of(t), Two.turned(B.row_at(o, 0n)), Two.turned(B.row_at(o, 1n))), feeds2(R.per_tick(c), R.per_tick(s)), 0n} : G.Plant}
      %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 7n), [Two.way(4n, Game.East{}), Two.way(6n, Game.South{}), Two.way(9n, Game.West{})])), B.four([Two.way(4n, Game.East{}), Two.way(6n, Game.South{}), Two.way(9n, Game.West{})]), Two.sides_same(B.row_at(o, 7n), [Two.way(4n, Game.East{}), Two.way(6n, Game.South{}), Two.way(9n, Game.West{})], {==})) :
        {raw(G.oven(t, Rs.blast_mixer(), True{}, B.permute(B.row_at(o, 0n), [Two.way(2n, Game.North{}), Two.way(3n, Game.North{})])), G.oven(t, Rs.blast_mixer(), True{}, B.permute(B.row_at(o, 1n), [Two.way(4n, Game.South{}), Two.way(5n, Game.South{})])), B.four([Two.way(0n, Game.South{}), Two.way(3n, Game.East{}), Two.way(4n, Game.North{}), Two.way(6n, Game.West{})]), B.four([Two.way(0n, Game.South{}), Two.way(2n, Game.West{}), Two.way(5n, Game.North{}), Two.way(10n, Game.East{})]), B.four([Two.way(1n, Game.North{}), Two.way(2n, Game.South{}), Two.way(5n, Game.East{}), Two.way(7n, Game.West{})]), B.four([Two.way(2n, Game.East{}), Two.way(7n, Game.North{}), Two.way(8n, Game.West{})]), _, B.four(B.permute(B.row_at(o, 8n), [Two.way(6n, Game.East{}), Two.way(9n, Game.North{})])), B.four(B.permute(B.row_at(o, 9n), [Two.way(7n, Game.East{}), Two.way(8n, Game.South{})])), feeds2(R.per_tick(c), R.per_tick(s))) == G.Plant{parts(Two.gain_of(t), full_of(t), Two.turned(B.row_at(o, 0n)), Two.turned(B.row_at(o, 1n))), feeds2(R.per_tick(c), R.per_tick(s)), 0n} : G.Plant}
      %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 8n), [Two.way(6n, Game.East{}), Two.way(9n, Game.North{})])), B.four([Two.way(6n, Game.East{}), Two.way(9n, Game.North{})]), Two.sides_same(B.row_at(o, 8n), [Two.way(6n, Game.East{}), Two.way(9n, Game.North{})], {==})) :
        {raw(G.oven(t, Rs.blast_mixer(), True{}, B.permute(B.row_at(o, 0n), [Two.way(2n, Game.North{}), Two.way(3n, Game.North{})])), G.oven(t, Rs.blast_mixer(), True{}, B.permute(B.row_at(o, 1n), [Two.way(4n, Game.South{}), Two.way(5n, Game.South{})])), B.four([Two.way(0n, Game.South{}), Two.way(3n, Game.East{}), Two.way(4n, Game.North{}), Two.way(6n, Game.West{})]), B.four([Two.way(0n, Game.South{}), Two.way(2n, Game.West{}), Two.way(5n, Game.North{}), Two.way(10n, Game.East{})]), B.four([Two.way(1n, Game.North{}), Two.way(2n, Game.South{}), Two.way(5n, Game.East{}), Two.way(7n, Game.West{})]), B.four([Two.way(2n, Game.East{}), Two.way(7n, Game.North{}), Two.way(8n, Game.West{})]), B.four([Two.way(4n, Game.East{}), Two.way(6n, Game.South{}), Two.way(9n, Game.West{})]), _, B.four(B.permute(B.row_at(o, 9n), [Two.way(7n, Game.East{}), Two.way(8n, Game.South{})])), feeds2(R.per_tick(c), R.per_tick(s))) == G.Plant{parts(Two.gain_of(t), full_of(t), Two.turned(B.row_at(o, 0n)), Two.turned(B.row_at(o, 1n))), feeds2(R.per_tick(c), R.per_tick(s)), 0n} : G.Plant}
      %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 9n), [Two.way(7n, Game.East{}), Two.way(8n, Game.South{})])), B.four([Two.way(7n, Game.East{}), Two.way(8n, Game.South{})]), Two.sides_same(B.row_at(o, 9n), [Two.way(7n, Game.East{}), Two.way(8n, Game.South{})], {==})) :
        {raw(G.oven(t, Rs.blast_mixer(), True{}, B.permute(B.row_at(o, 0n), [Two.way(2n, Game.North{}), Two.way(3n, Game.North{})])), G.oven(t, Rs.blast_mixer(), True{}, B.permute(B.row_at(o, 1n), [Two.way(4n, Game.South{}), Two.way(5n, Game.South{})])), B.four([Two.way(0n, Game.South{}), Two.way(3n, Game.East{}), Two.way(4n, Game.North{}), Two.way(6n, Game.West{})]), B.four([Two.way(0n, Game.South{}), Two.way(2n, Game.West{}), Two.way(5n, Game.North{}), Two.way(10n, Game.East{})]), B.four([Two.way(1n, Game.North{}), Two.way(2n, Game.South{}), Two.way(5n, Game.East{}), Two.way(7n, Game.West{})]), B.four([Two.way(2n, Game.East{}), Two.way(7n, Game.North{}), Two.way(8n, Game.West{})]), B.four([Two.way(4n, Game.East{}), Two.way(6n, Game.South{}), Two.way(9n, Game.West{})]), B.four([Two.way(6n, Game.East{}), Two.way(9n, Game.North{})]), _, feeds2(R.per_tick(c), R.per_tick(s))) == G.Plant{parts(Two.gain_of(t), full_of(t), Two.turned(B.row_at(o, 0n)), Two.turned(B.row_at(o, 1n))), feeds2(R.per_tick(c), R.per_tick(s)), 0n} : G.Plant}
      %Equal.sym(+List<B.Way>, B.permute(B.row_at(o, 0n), [Two.way(2n, Game.North{}), Two.way(3n, Game.North{})]), Two.pair(Two.turned(B.row_at(o, 0n)), Two.way(2n, Game.North{}), Two.way(3n, Game.North{})), Two.permute_two(B.row_at(o, 0n), Two.way(2n, Game.North{}), Two.way(3n, Game.North{}))) :
        {raw(G.oven(t, Rs.blast_mixer(), True{}, _), G.oven(t, Rs.blast_mixer(), True{}, B.permute(B.row_at(o, 1n), [Two.way(4n, Game.South{}), Two.way(5n, Game.South{})])), B.four([Two.way(0n, Game.South{}), Two.way(3n, Game.East{}), Two.way(4n, Game.North{}), Two.way(6n, Game.West{})]), B.four([Two.way(0n, Game.South{}), Two.way(2n, Game.West{}), Two.way(5n, Game.North{}), Two.way(10n, Game.East{})]), B.four([Two.way(1n, Game.North{}), Two.way(2n, Game.South{}), Two.way(5n, Game.East{}), Two.way(7n, Game.West{})]), B.four([Two.way(2n, Game.East{}), Two.way(7n, Game.North{}), Two.way(8n, Game.West{})]), B.four([Two.way(4n, Game.East{}), Two.way(6n, Game.South{}), Two.way(9n, Game.West{})]), B.four([Two.way(6n, Game.East{}), Two.way(9n, Game.North{})]), B.four([Two.way(7n, Game.East{}), Two.way(8n, Game.South{})]), feeds2(R.per_tick(c), R.per_tick(s))) == G.Plant{parts(Two.gain_of(t), full_of(t), Two.turned(B.row_at(o, 0n)), Two.turned(B.row_at(o, 1n))), feeds2(R.per_tick(c), R.per_tick(s)), 0n} : G.Plant}
      %Equal.sym(+List<B.Way>, B.permute(B.row_at(o, 1n), [Two.way(4n, Game.South{}), Two.way(5n, Game.South{})]), Two.pair(Two.turned(B.row_at(o, 1n)), Two.way(4n, Game.South{}), Two.way(5n, Game.South{})), Two.permute_two(B.row_at(o, 1n), Two.way(4n, Game.South{}), Two.way(5n, Game.South{}))) :
        {raw(G.oven(t, Rs.blast_mixer(), True{}, Two.pair(Two.turned(B.row_at(o, 0n)), Two.way(2n, Game.North{}), Two.way(3n, Game.North{}))), G.oven(t, Rs.blast_mixer(), True{}, _), B.four([Two.way(0n, Game.South{}), Two.way(3n, Game.East{}), Two.way(4n, Game.North{}), Two.way(6n, Game.West{})]), B.four([Two.way(0n, Game.South{}), Two.way(2n, Game.West{}), Two.way(5n, Game.North{}), Two.way(10n, Game.East{})]), B.four([Two.way(1n, Game.North{}), Two.way(2n, Game.South{}), Two.way(5n, Game.East{}), Two.way(7n, Game.West{})]), B.four([Two.way(2n, Game.East{}), Two.way(7n, Game.North{}), Two.way(8n, Game.West{})]), B.four([Two.way(4n, Game.East{}), Two.way(6n, Game.South{}), Two.way(9n, Game.West{})]), B.four([Two.way(6n, Game.East{}), Two.way(9n, Game.North{})]), B.four([Two.way(7n, Game.East{}), Two.way(8n, Game.South{})]), feeds2(R.per_tick(c), R.per_tick(s))) == G.Plant{parts(Two.gain_of(t), full_of(t), Two.turned(B.row_at(o, 0n)), Two.turned(B.row_at(o, 1n))), feeds2(R.per_tick(c), R.per_tick(s)), 0n} : G.Plant}
      ovens_same(t, Two.turned(B.row_at(o, 0n)), Two.turned(B.row_at(o, 1n)), R.per_tick(c), R.per_tick(s))

def load(+i: Nat, b: Two.Pos) -> G.Load:
  match b:
    case Two.P0{}:
      G.Empty{}
    case Two.P1{p}:
      G.One{i, p}
    case Two.P2{p, q}:
      G.Two{i, p, i, q}
    case Two.P3{p, q, r}:
      G.Three{i, p, i, q, i, r}

def flips(f: Bool) -> G.Cell:
  G.Flips{f, False{}, False{}, False{}}

def cells(z: Two.Z) -> +List<G.Cell>:
  match z:
    case Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}:
      [G.Craft{Rs.blast_mixer(), [a1, m1, s1], p1, t1}, G.Craft{Rs.blast_mixer(), [a2, m2, s2], p2, t2}, flips(f), G.Belt{load(1n, bo), lo, no}, flips(h),
       G.Still{}, G.Belt{load(0n, bc), lc, nc}, G.Belt{load(2n, bs), ls, ns}, G.Belt{G.Empty{}, M.one(), n8},
       G.Belt{G.Empty{}, M.one(), n9}, G.Still{}]

# The work of a tick: no wrong item has left.
def work(z: Two.Z, done: +List<Nat>, todo: +List<Nat>, sold: Nat, lost: Bool) -> G.Work:
  G.Work{cells(z), done, todo, sold, False{}, lost}

def wk(x: Two.St) -> G.Work:
  match x:
    case Two.St{z, done, todo, sold, lost}:
      work(z, done, todo, sold, lost)

def gavec(m: Maybe<&2, Two.Sk>, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> Maybe<&2, G.Work>:
  match m:
    case Some{k}:
      Some{work(Two.Z{k, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)}
    case None{}:
      None{}

# What the gate does with an item once it has picked a side.
def handc(+k: B.Pick, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +w: G.Work, +f: Bool) -> G.Work:
  +v = G.flip(Some{2n}, k, B.Sides{f, False{}, False{}, False{}}, w)
  G.hand(2n, parts(g, fu, e1, e2), t, B.target(B.Four{Some{3n}, Some{4n}, Some{6n}, Some{0n}}, k), G.part_at(parts(g, fu, e1, e2), B.target(B.Four{Some{3n}, Some{4n}, Some{6n}, Some{0n}}, k)), G.cell_at(G.cells_of(v), B.target(B.Four{Some{3n}, Some{4n}, Some{6n}, Some{0n}}, k)),
    B.heading(k, Game.East{}), B.onward(Some{2n}, B.Sort{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}), 0n, v)

# The second gate hands it straight on.
def farc(+k: B.Pick, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +w: G.Work, +f: Bool) -> G.Work:
  +v = G.flip(Some{4n}, k, B.Sides{f, False{}, False{}, False{}}, w)
  G.hand(1n, parts(g, fu, e1, e2), t, B.target(B.Four{Some{5n}, Some{1n}, Some{7n}, Some{2n}}, k), G.part_at(parts(g, fu, e1, e2), B.target(B.Four{Some{5n}, Some{1n}, Some{7n}, Some{2n}}, k)), G.cell_at(G.cells_of(v), B.target(B.Four{Some{5n}, Some{1n}, Some{7n}, Some{2n}}, k)),
    B.heading(k, Game.North{}), B.onward(Some{4n}, B.Invert{}, B.onward(Some{2n}, B.Sort{}, B.From{6n, True{}, False{}, False{}, False{}, False{}})), 0n, v)

def gatec.TT(f: Bool, +a1: Nat, +a2: Nat, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er1: {Nat.is_lt(a1, 10n) == True{} : Bool}, +er2: {Nat.is_lt(a2, 10n) == True{} : Bool}, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.give(parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(Two.takes(True{}, True{}, Two.Sk{a1, a2, f}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}:
  match f:
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, er1) : {G.sent(B.going(B.split(Game.South{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [1n+a1, m1, s1], p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(Nat.is_lt(a2, 10n), G.Craft{Rs.blast_mixer(), [1n+a2, m2, s2], p2, t2})), Game.North{})), Game.East{}, False{})), parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Two.Z{Two.Sk{a1, a2, False{}}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(Two.takes(True{}, True{}, Two.Sk{a1, a2, False{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, er2) : {G.sent(B.going(B.split(Game.South{}, G.taken(G.guard(True{}, G.Craft{Rs.blast_mixer(), [1n+a1, m1, s1], p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [1n+a2, m2, s2], p2, t2})), Game.North{})), Game.East{}, False{})), parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Two.Z{Two.Sk{a1, a2, False{}}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(Two.takes(True{}, True{}, Two.Sk{a1, a2, False{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, er1) : {Some{handc(B.split(Game.South{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [1n+a1, m1, s1], p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(Nat.is_lt(a2, 10n), G.Craft{Rs.blast_mixer(), [1n+a2, m2, s2], p2, t2})), Game.North{})), Game.East{}, False{}), g, fu, e1, e2, t, work(Two.Z{Two.Sk{a1, a2, False{}}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), False{})} == gavec(Two.takes(True{}, True{}, Two.Sk{a1, a2, False{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, er2) : {Some{handc(B.split(Game.South{}, G.taken(G.guard(True{}, G.Craft{Rs.blast_mixer(), [1n+a1, m1, s1], p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [1n+a2, m2, s2], p2, t2})), Game.North{})), Game.East{}, False{}), g, fu, e1, e2, t, work(Two.Z{Two.Sk{a1, a2, False{}}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), False{})} == gavec(Two.takes(True{}, True{}, Two.Sk{a1, a2, False{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, er1) : {Some{G.stored(G.guard(_, G.Craft{Rs.blast_mixer(), [1n+a1, m1, s1], p1, t1}), False{}, Some{0n}, work(Two.Z{Two.Sk{a1, a2, True{}}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost))} == Some{work(Two.Z{Two.Sk{1n+a1, a2, True{}}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, er1) : {G.sent(B.going(B.split(Game.South{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [1n+a1, m1, s1], p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(Nat.is_lt(a2, 10n), G.Craft{Rs.blast_mixer(), [1n+a2, m2, s2], p2, t2})), Game.North{})), Game.East{}, True{})), parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Two.Z{Two.Sk{a1, a2, True{}}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(Two.takes(True{}, True{}, Two.Sk{a1, a2, True{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, er2) : {G.sent(B.going(B.split(Game.South{}, G.taken(G.guard(True{}, G.Craft{Rs.blast_mixer(), [1n+a1, m1, s1], p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [1n+a2, m2, s2], p2, t2})), Game.North{})), Game.East{}, True{})), parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Two.Z{Two.Sk{a1, a2, True{}}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(Two.takes(True{}, True{}, Two.Sk{a1, a2, True{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, er1) : {Some{handc(B.split(Game.South{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [1n+a1, m1, s1], p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(Nat.is_lt(a2, 10n), G.Craft{Rs.blast_mixer(), [1n+a2, m2, s2], p2, t2})), Game.North{})), Game.East{}, True{}), g, fu, e1, e2, t, work(Two.Z{Two.Sk{a1, a2, True{}}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), True{})} == gavec(Two.takes(True{}, True{}, Two.Sk{a1, a2, True{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, er2) : {Some{handc(B.split(Game.South{}, G.taken(G.guard(True{}, G.Craft{Rs.blast_mixer(), [1n+a1, m1, s1], p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [1n+a2, m2, s2], p2, t2})), Game.North{})), Game.East{}, True{}), g, fu, e1, e2, t, work(Two.Z{Two.Sk{a1, a2, True{}}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), True{})} == gavec(Two.takes(True{}, True{}, Two.Sk{a1, a2, True{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, er2) : {Some{farc(B.or_front(B.Stay{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [1n+a2, m2, s2], p2, t2})), Game.North{}), g, fu, e1, e2, t, work(Two.Z{Two.Sk{a1, a2, False{}}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), h)} == Some{work(Two.Z{Two.Sk{a1, 1n+a2, False{}}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)} : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, er2) : {Some{G.stored(G.guard(_, G.Craft{Rs.blast_mixer(), [1n+a2, m2, s2], p2, t2}), False{}, Some{1n}, work(Two.Z{Two.Sk{a1, a2, False{}}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost))} == Some{work(Two.Z{Two.Sk{a1, 1n+a2, False{}}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)} : Maybe<&2, G.Work>}
      {==}

def gatec.TF(f: Bool, +a1: Nat, +a2: Nat, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er1: {Nat.is_lt(a1, 10n) == True{} : Bool}, +er2: {Nat.is_lt(a2, 10n) == False{} : Bool}, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.give(parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(Two.takes(True{}, False{}, Two.Sk{a1, a2, f}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}:
  match f:
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, er1) : {G.sent(B.going(B.split(Game.South{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [1n+a1, m1, s1], p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(Nat.is_lt(a2, 10n), G.Craft{Rs.blast_mixer(), [1n+a2, m2, s2], p2, t2})), Game.North{})), Game.East{}, False{})), parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Two.Z{Two.Sk{a1, a2, False{}}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(Two.takes(True{}, False{}, Two.Sk{a1, a2, False{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), False{}, er2) : {G.sent(B.going(B.split(Game.South{}, G.taken(G.guard(True{}, G.Craft{Rs.blast_mixer(), [1n+a1, m1, s1], p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [1n+a2, m2, s2], p2, t2})), Game.North{})), Game.East{}, False{})), parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Two.Z{Two.Sk{a1, a2, False{}}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(Two.takes(True{}, False{}, Two.Sk{a1, a2, False{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, er1) : {Some{handc(B.split(Game.South{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [1n+a1, m1, s1], p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(Nat.is_lt(a2, 10n), G.Craft{Rs.blast_mixer(), [1n+a2, m2, s2], p2, t2})), Game.North{})), Game.East{}, False{}), g, fu, e1, e2, t, work(Two.Z{Two.Sk{a1, a2, False{}}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), False{})} == gavec(Two.takes(True{}, False{}, Two.Sk{a1, a2, False{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), False{}, er2) : {Some{handc(B.split(Game.South{}, G.taken(G.guard(True{}, G.Craft{Rs.blast_mixer(), [1n+a1, m1, s1], p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [1n+a2, m2, s2], p2, t2})), Game.North{})), Game.East{}, False{}), g, fu, e1, e2, t, work(Two.Z{Two.Sk{a1, a2, False{}}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), False{})} == gavec(Two.takes(True{}, False{}, Two.Sk{a1, a2, False{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, er1) : {Some{G.stored(G.guard(_, G.Craft{Rs.blast_mixer(), [1n+a1, m1, s1], p1, t1}), False{}, Some{0n}, work(Two.Z{Two.Sk{a1, a2, False{}}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost))} == Some{work(Two.Z{Two.Sk{1n+a1, a2, False{}}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, er1) : {G.sent(B.going(B.split(Game.South{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [1n+a1, m1, s1], p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(Nat.is_lt(a2, 10n), G.Craft{Rs.blast_mixer(), [1n+a2, m2, s2], p2, t2})), Game.North{})), Game.East{}, True{})), parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Two.Z{Two.Sk{a1, a2, True{}}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(Two.takes(True{}, False{}, Two.Sk{a1, a2, True{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), False{}, er2) : {G.sent(B.going(B.split(Game.South{}, G.taken(G.guard(True{}, G.Craft{Rs.blast_mixer(), [1n+a1, m1, s1], p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [1n+a2, m2, s2], p2, t2})), Game.North{})), Game.East{}, True{})), parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Two.Z{Two.Sk{a1, a2, True{}}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(Two.takes(True{}, False{}, Two.Sk{a1, a2, True{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, er1) : {Some{handc(B.split(Game.South{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [1n+a1, m1, s1], p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(Nat.is_lt(a2, 10n), G.Craft{Rs.blast_mixer(), [1n+a2, m2, s2], p2, t2})), Game.North{})), Game.East{}, True{}), g, fu, e1, e2, t, work(Two.Z{Two.Sk{a1, a2, True{}}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), True{})} == gavec(Two.takes(True{}, False{}, Two.Sk{a1, a2, True{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), False{}, er2) : {Some{handc(B.split(Game.South{}, G.taken(G.guard(True{}, G.Craft{Rs.blast_mixer(), [1n+a1, m1, s1], p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [1n+a2, m2, s2], p2, t2})), Game.North{})), Game.East{}, True{}), g, fu, e1, e2, t, work(Two.Z{Two.Sk{a1, a2, True{}}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), True{})} == gavec(Two.takes(True{}, False{}, Two.Sk{a1, a2, True{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, er1) : {Some{G.stored(G.guard(_, G.Craft{Rs.blast_mixer(), [1n+a1, m1, s1], p1, t1}), False{}, Some{0n}, work(Two.Z{Two.Sk{a1, a2, True{}}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost))} == Some{work(Two.Z{Two.Sk{1n+a1, a2, True{}}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)} : Maybe<&2, G.Work>}
      {==}

def gatec.FT(f: Bool, +a1: Nat, +a2: Nat, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er1: {Nat.is_lt(a1, 10n) == False{} : Bool}, +er2: {Nat.is_lt(a2, 10n) == True{} : Bool}, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.give(parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(Two.takes(False{}, True{}, Two.Sk{a1, a2, f}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}:
  match f:
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), False{}, er1) : {G.sent(B.going(B.split(Game.South{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [1n+a1, m1, s1], p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(Nat.is_lt(a2, 10n), G.Craft{Rs.blast_mixer(), [1n+a2, m2, s2], p2, t2})), Game.North{})), Game.East{}, False{})), parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Two.Z{Two.Sk{a1, a2, False{}}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(Two.takes(False{}, True{}, Two.Sk{a1, a2, False{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, er2) : {G.sent(B.going(B.split(Game.South{}, G.taken(G.guard(False{}, G.Craft{Rs.blast_mixer(), [1n+a1, m1, s1], p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [1n+a2, m2, s2], p2, t2})), Game.North{})), Game.East{}, False{})), parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Two.Z{Two.Sk{a1, a2, False{}}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(Two.takes(False{}, True{}, Two.Sk{a1, a2, False{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), False{}, er1) : {Some{handc(B.split(Game.South{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [1n+a1, m1, s1], p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(Nat.is_lt(a2, 10n), G.Craft{Rs.blast_mixer(), [1n+a2, m2, s2], p2, t2})), Game.North{})), Game.East{}, False{}), g, fu, e1, e2, t, work(Two.Z{Two.Sk{a1, a2, False{}}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), False{})} == gavec(Two.takes(False{}, True{}, Two.Sk{a1, a2, False{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, er2) : {Some{handc(B.split(Game.South{}, G.taken(G.guard(False{}, G.Craft{Rs.blast_mixer(), [1n+a1, m1, s1], p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [1n+a2, m2, s2], p2, t2})), Game.North{})), Game.East{}, False{}), g, fu, e1, e2, t, work(Two.Z{Two.Sk{a1, a2, False{}}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), False{})} == gavec(Two.takes(False{}, True{}, Two.Sk{a1, a2, False{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, er2) : {Some{farc(B.or_front(B.Stay{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [1n+a2, m2, s2], p2, t2})), Game.North{}), g, fu, e1, e2, t, work(Two.Z{Two.Sk{a1, a2, False{}}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), h)} == Some{work(Two.Z{Two.Sk{a1, 1n+a2, False{}}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)} : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, er2) : {Some{G.stored(G.guard(_, G.Craft{Rs.blast_mixer(), [1n+a2, m2, s2], p2, t2}), False{}, Some{1n}, work(Two.Z{Two.Sk{a1, a2, False{}}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost))} == Some{work(Two.Z{Two.Sk{a1, 1n+a2, False{}}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), False{}, er1) : {G.sent(B.going(B.split(Game.South{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [1n+a1, m1, s1], p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(Nat.is_lt(a2, 10n), G.Craft{Rs.blast_mixer(), [1n+a2, m2, s2], p2, t2})), Game.North{})), Game.East{}, True{})), parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Two.Z{Two.Sk{a1, a2, True{}}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(Two.takes(False{}, True{}, Two.Sk{a1, a2, True{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, er2) : {G.sent(B.going(B.split(Game.South{}, G.taken(G.guard(False{}, G.Craft{Rs.blast_mixer(), [1n+a1, m1, s1], p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [1n+a2, m2, s2], p2, t2})), Game.North{})), Game.East{}, True{})), parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Two.Z{Two.Sk{a1, a2, True{}}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(Two.takes(False{}, True{}, Two.Sk{a1, a2, True{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), False{}, er1) : {Some{handc(B.split(Game.South{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [1n+a1, m1, s1], p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(Nat.is_lt(a2, 10n), G.Craft{Rs.blast_mixer(), [1n+a2, m2, s2], p2, t2})), Game.North{})), Game.East{}, True{}), g, fu, e1, e2, t, work(Two.Z{Two.Sk{a1, a2, True{}}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), True{})} == gavec(Two.takes(False{}, True{}, Two.Sk{a1, a2, True{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, er2) : {Some{handc(B.split(Game.South{}, G.taken(G.guard(False{}, G.Craft{Rs.blast_mixer(), [1n+a1, m1, s1], p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [1n+a2, m2, s2], p2, t2})), Game.North{})), Game.East{}, True{}), g, fu, e1, e2, t, work(Two.Z{Two.Sk{a1, a2, True{}}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), True{})} == gavec(Two.takes(False{}, True{}, Two.Sk{a1, a2, True{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, er2) : {Some{farc(B.or_front(B.Stay{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [1n+a2, m2, s2], p2, t2})), Game.North{}), g, fu, e1, e2, t, work(Two.Z{Two.Sk{a1, a2, True{}}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), h)} == Some{work(Two.Z{Two.Sk{a1, 1n+a2, True{}}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)} : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, er2) : {Some{G.stored(G.guard(_, G.Craft{Rs.blast_mixer(), [1n+a2, m2, s2], p2, t2}), False{}, Some{1n}, work(Two.Z{Two.Sk{a1, a2, True{}}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost))} == Some{work(Two.Z{Two.Sk{a1, 1n+a2, True{}}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)} : Maybe<&2, G.Work>}
      {==}

def gatec.FF(f: Bool, +a1: Nat, +a2: Nat, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er1: {Nat.is_lt(a1, 10n) == False{} : Bool}, +er2: {Nat.is_lt(a2, 10n) == False{} : Bool}, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.give(parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(Two.takes(False{}, False{}, Two.Sk{a1, a2, f}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}:
  match f:
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), False{}, er1) : {G.sent(B.going(B.split(Game.South{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [1n+a1, m1, s1], p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(Nat.is_lt(a2, 10n), G.Craft{Rs.blast_mixer(), [1n+a2, m2, s2], p2, t2})), Game.North{})), Game.East{}, False{})), parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Two.Z{Two.Sk{a1, a2, False{}}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(Two.takes(False{}, False{}, Two.Sk{a1, a2, False{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), False{}, er2) : {G.sent(B.going(B.split(Game.South{}, G.taken(G.guard(False{}, G.Craft{Rs.blast_mixer(), [1n+a1, m1, s1], p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [1n+a2, m2, s2], p2, t2})), Game.North{})), Game.East{}, False{})), parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Two.Z{Two.Sk{a1, a2, False{}}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(Two.takes(False{}, False{}, Two.Sk{a1, a2, False{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), False{}, er1) : {G.sent(B.going(B.split(Game.South{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [1n+a1, m1, s1], p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(Nat.is_lt(a2, 10n), G.Craft{Rs.blast_mixer(), [1n+a2, m2, s2], p2, t2})), Game.North{})), Game.East{}, True{})), parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Two.Z{Two.Sk{a1, a2, True{}}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(Two.takes(False{}, False{}, Two.Sk{a1, a2, True{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), False{}, er2) : {G.sent(B.going(B.split(Game.South{}, G.taken(G.guard(False{}, G.Craft{Rs.blast_mixer(), [1n+a1, m1, s1], p1, t1})), Game.North{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [1n+a2, m2, s2], p2, t2})), Game.North{})), Game.East{}, True{})), parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Two.Z{Two.Sk{a1, a2, True{}}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(Two.takes(False{}, False{}, Two.Sk{a1, a2, True{}}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}

def givec.at(r1: Bool, r2: Bool, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er1: {Nat.is_lt(a1, 10n) == r1 : Bool}, +er2: {Nat.is_lt(a2, 10n) == r2 : Bool}, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.give(parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(Two.takes(r1, r2, Two.Sk{a1, a2, f}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}:
  match r1 r2:
    case True{} True{}:
      gatec.TT(f, a1, a2, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, er1, er2, g, fu, e1, e2, t, done, todo, sold, lost)
    case True{} False{}:
      gatec.TF(f, a1, a2, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, er1, er2, g, fu, e1, e2, t, done, todo, sold, lost)
    case False{} True{}:
      gatec.FT(f, a1, a2, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, er1, er2, g, fu, e1, e2, t, done, todo, sold, lost)
    case False{} False{}:
      gatec.FF(f, a1, a2, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, er1, er2, g, fu, e1, e2, t, done, todo, sold, lost)

# The item goes to S1 and S2 in turn, to the one with room, or stays.
def givec(+a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.give(parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(Two.through(Two.Sk{a1, a2, f}), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}:
  givec.at(Nat.is_lt(a1, 10n), Nat.is_lt(a2, 10n), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, {==}, {==}, g, fu, e1, e2, t, done, todo, sold, lost)

def givec.is(m: Maybe<&2, Two.Sk>, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, e: {Two.through(Two.Sk{a1, a2, f}) == m : Maybe<&2, Two.Sk>}, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.give(parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(m, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}:
  %e : {G.give(parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gavec(_, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
  givec(a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, done, todo, sold, lost)

def gaves(m: Maybe<&2, Two.Sk>, +a1: Nat, +a2: Nat, +f: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> Maybe<&2, G.Work>:
  match m:
    case Some{k}:
      Some{work(Two.Z{Two.Sk{a1, a2, f}, k, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)}
    case None{}:
      None{}

# What the gate does with an item once it has picked a side.
def hands(+k: B.Pick, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +w: G.Work, +f: Bool) -> G.Work:
  +v = G.flip(Some{4n}, k, B.Sides{f, False{}, False{}, False{}}, w)
  G.hand(2n, parts(g, fu, e1, e2), t, B.target(B.Four{Some{5n}, Some{1n}, Some{7n}, Some{2n}}, k), G.part_at(parts(g, fu, e1, e2), B.target(B.Four{Some{5n}, Some{1n}, Some{7n}, Some{2n}}, k)), G.cell_at(G.cells_of(v), B.target(B.Four{Some{5n}, Some{1n}, Some{7n}, Some{2n}}, k)),
    B.heading(k, Game.East{}), B.onward(Some{4n}, B.Invert{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}), 2n, v)

# The second gate hands it straight on.
def fars(+k: B.Pick, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +w: G.Work, +f: Bool) -> G.Work:
  +v = G.flip(Some{2n}, k, B.Sides{f, False{}, False{}, False{}}, w)
  G.hand(1n, parts(g, fu, e1, e2), t, B.target(B.Four{Some{3n}, Some{4n}, Some{6n}, Some{0n}}, k), G.part_at(parts(g, fu, e1, e2), B.target(B.Four{Some{3n}, Some{4n}, Some{6n}, Some{0n}}, k)), G.cell_at(G.cells_of(v), B.target(B.Four{Some{3n}, Some{4n}, Some{6n}, Some{0n}}, k)),
    B.heading(k, Game.South{}), B.onward(Some{2n}, B.Sort{}, B.onward(Some{4n}, B.Invert{}, B.From{7n, True{}, False{}, False{}, False{}, False{}})), 2n, v)

def gates.TT(h: Bool, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er1: {Nat.is_lt(s1, 10n) == True{} : Bool}, +er2: {Nat.is_lt(s2, 10n) == True{} : Bool}, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.give(parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(Two.takes(True{}, True{}, Two.Sk{s1, s2, h}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}:
  match h:
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), True{}, er1) : {G.sent(B.going(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [a1, m1, 1n+s1], p1, t1})), Game.South{})), Game.North{}, G.taken(G.guard(Nat.is_lt(s2, 10n), G.Craft{Rs.blast_mixer(), [a2, m2, 1n+s2], p2, t2})), Game.East{}, False{})), parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, False{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(Two.takes(True{}, True{}, Two.Sk{s1, s2, False{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), True{}, er2) : {G.sent(B.going(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(True{}, G.Craft{Rs.blast_mixer(), [a1, m1, 1n+s1], p1, t1})), Game.South{})), Game.North{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [a2, m2, 1n+s2], p2, t2})), Game.East{}, False{})), parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, False{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(Two.takes(True{}, True{}, Two.Sk{s1, s2, False{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), True{}, er1) : {Some{hands(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [a1, m1, 1n+s1], p1, t1})), Game.South{})), Game.North{}, G.taken(G.guard(Nat.is_lt(s2, 10n), G.Craft{Rs.blast_mixer(), [a2, m2, 1n+s2], p2, t2})), Game.East{}, False{}), g, fu, e1, e2, t, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, False{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), False{})} == gaves(Two.takes(True{}, True{}, Two.Sk{s1, s2, False{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), True{}, er2) : {Some{hands(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(True{}, G.Craft{Rs.blast_mixer(), [a1, m1, 1n+s1], p1, t1})), Game.South{})), Game.North{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [a2, m2, 1n+s2], p2, t2})), Game.East{}, False{}), g, fu, e1, e2, t, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, False{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), False{})} == gaves(Two.takes(True{}, True{}, Two.Sk{s1, s2, False{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), True{}, er1) : {Some{fars(B.or_front(B.Stay{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [a1, m1, 1n+s1], p1, t1})), Game.South{}), g, fu, e1, e2, t, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), f)} == Some{work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{1n+s1, s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)} : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), True{}, er1) : {Some{G.stored(G.guard(_, G.Craft{Rs.blast_mixer(), [a1, m1, 1n+s1], p1, t1}), False{}, Some{0n}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost))} == Some{work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{1n+s1, s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), True{}, er1) : {G.sent(B.going(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [a1, m1, 1n+s1], p1, t1})), Game.South{})), Game.North{}, G.taken(G.guard(Nat.is_lt(s2, 10n), G.Craft{Rs.blast_mixer(), [a2, m2, 1n+s2], p2, t2})), Game.East{}, True{})), parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(Two.takes(True{}, True{}, Two.Sk{s1, s2, True{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), True{}, er2) : {G.sent(B.going(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(True{}, G.Craft{Rs.blast_mixer(), [a1, m1, 1n+s1], p1, t1})), Game.South{})), Game.North{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [a2, m2, 1n+s2], p2, t2})), Game.East{}, True{})), parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(Two.takes(True{}, True{}, Two.Sk{s1, s2, True{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), True{}, er1) : {Some{hands(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [a1, m1, 1n+s1], p1, t1})), Game.South{})), Game.North{}, G.taken(G.guard(Nat.is_lt(s2, 10n), G.Craft{Rs.blast_mixer(), [a2, m2, 1n+s2], p2, t2})), Game.East{}, True{}), g, fu, e1, e2, t, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), True{})} == gaves(Two.takes(True{}, True{}, Two.Sk{s1, s2, True{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), True{}, er2) : {Some{hands(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(True{}, G.Craft{Rs.blast_mixer(), [a1, m1, 1n+s1], p1, t1})), Game.South{})), Game.North{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [a2, m2, 1n+s2], p2, t2})), Game.East{}, True{}), g, fu, e1, e2, t, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), True{})} == gaves(Two.takes(True{}, True{}, Two.Sk{s1, s2, True{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), True{}, er2) : {Some{G.stored(G.guard(_, G.Craft{Rs.blast_mixer(), [a2, m2, 1n+s2], p2, t2}), False{}, Some{1n}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, False{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost))} == Some{work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, 1n+s2, False{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)} : Maybe<&2, G.Work>}
      {==}

def gates.TF(h: Bool, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er1: {Nat.is_lt(s1, 10n) == True{} : Bool}, +er2: {Nat.is_lt(s2, 10n) == False{} : Bool}, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.give(parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(Two.takes(True{}, False{}, Two.Sk{s1, s2, h}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}:
  match h:
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), True{}, er1) : {G.sent(B.going(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [a1, m1, 1n+s1], p1, t1})), Game.South{})), Game.North{}, G.taken(G.guard(Nat.is_lt(s2, 10n), G.Craft{Rs.blast_mixer(), [a2, m2, 1n+s2], p2, t2})), Game.East{}, False{})), parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, False{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(Two.takes(True{}, False{}, Two.Sk{s1, s2, False{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), False{}, er2) : {G.sent(B.going(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(True{}, G.Craft{Rs.blast_mixer(), [a1, m1, 1n+s1], p1, t1})), Game.South{})), Game.North{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [a2, m2, 1n+s2], p2, t2})), Game.East{}, False{})), parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, False{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(Two.takes(True{}, False{}, Two.Sk{s1, s2, False{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), True{}, er1) : {Some{hands(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [a1, m1, 1n+s1], p1, t1})), Game.South{})), Game.North{}, G.taken(G.guard(Nat.is_lt(s2, 10n), G.Craft{Rs.blast_mixer(), [a2, m2, 1n+s2], p2, t2})), Game.East{}, False{}), g, fu, e1, e2, t, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, False{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), False{})} == gaves(Two.takes(True{}, False{}, Two.Sk{s1, s2, False{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), False{}, er2) : {Some{hands(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(True{}, G.Craft{Rs.blast_mixer(), [a1, m1, 1n+s1], p1, t1})), Game.South{})), Game.North{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [a2, m2, 1n+s2], p2, t2})), Game.East{}, False{}), g, fu, e1, e2, t, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, False{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), False{})} == gaves(Two.takes(True{}, False{}, Two.Sk{s1, s2, False{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), True{}, er1) : {Some{fars(B.or_front(B.Stay{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [a1, m1, 1n+s1], p1, t1})), Game.South{}), g, fu, e1, e2, t, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, False{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), f)} == Some{work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{1n+s1, s2, False{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)} : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), True{}, er1) : {Some{G.stored(G.guard(_, G.Craft{Rs.blast_mixer(), [a1, m1, 1n+s1], p1, t1}), False{}, Some{0n}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, False{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost))} == Some{work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{1n+s1, s2, False{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), True{}, er1) : {G.sent(B.going(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [a1, m1, 1n+s1], p1, t1})), Game.South{})), Game.North{}, G.taken(G.guard(Nat.is_lt(s2, 10n), G.Craft{Rs.blast_mixer(), [a2, m2, 1n+s2], p2, t2})), Game.East{}, True{})), parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(Two.takes(True{}, False{}, Two.Sk{s1, s2, True{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), False{}, er2) : {G.sent(B.going(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(True{}, G.Craft{Rs.blast_mixer(), [a1, m1, 1n+s1], p1, t1})), Game.South{})), Game.North{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [a2, m2, 1n+s2], p2, t2})), Game.East{}, True{})), parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(Two.takes(True{}, False{}, Two.Sk{s1, s2, True{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), True{}, er1) : {Some{hands(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [a1, m1, 1n+s1], p1, t1})), Game.South{})), Game.North{}, G.taken(G.guard(Nat.is_lt(s2, 10n), G.Craft{Rs.blast_mixer(), [a2, m2, 1n+s2], p2, t2})), Game.East{}, True{}), g, fu, e1, e2, t, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), True{})} == gaves(Two.takes(True{}, False{}, Two.Sk{s1, s2, True{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), False{}, er2) : {Some{hands(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(True{}, G.Craft{Rs.blast_mixer(), [a1, m1, 1n+s1], p1, t1})), Game.South{})), Game.North{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [a2, m2, 1n+s2], p2, t2})), Game.East{}, True{}), g, fu, e1, e2, t, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), True{})} == gaves(Two.takes(True{}, False{}, Two.Sk{s1, s2, True{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), True{}, er1) : {Some{fars(B.or_front(B.Stay{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [a1, m1, 1n+s1], p1, t1})), Game.South{}), g, fu, e1, e2, t, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), f)} == Some{work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{1n+s1, s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)} : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), True{}, er1) : {Some{G.stored(G.guard(_, G.Craft{Rs.blast_mixer(), [a1, m1, 1n+s1], p1, t1}), False{}, Some{0n}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost))} == Some{work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{1n+s1, s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)} : Maybe<&2, G.Work>}
      {==}

def gates.FT(h: Bool, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er1: {Nat.is_lt(s1, 10n) == False{} : Bool}, +er2: {Nat.is_lt(s2, 10n) == True{} : Bool}, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.give(parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(Two.takes(False{}, True{}, Two.Sk{s1, s2, h}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}:
  match h:
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), False{}, er1) : {G.sent(B.going(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [a1, m1, 1n+s1], p1, t1})), Game.South{})), Game.North{}, G.taken(G.guard(Nat.is_lt(s2, 10n), G.Craft{Rs.blast_mixer(), [a2, m2, 1n+s2], p2, t2})), Game.East{}, False{})), parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, False{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(Two.takes(False{}, True{}, Two.Sk{s1, s2, False{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), True{}, er2) : {G.sent(B.going(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(False{}, G.Craft{Rs.blast_mixer(), [a1, m1, 1n+s1], p1, t1})), Game.South{})), Game.North{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [a2, m2, 1n+s2], p2, t2})), Game.East{}, False{})), parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, False{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(Two.takes(False{}, True{}, Two.Sk{s1, s2, False{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), False{}, er1) : {Some{hands(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [a1, m1, 1n+s1], p1, t1})), Game.South{})), Game.North{}, G.taken(G.guard(Nat.is_lt(s2, 10n), G.Craft{Rs.blast_mixer(), [a2, m2, 1n+s2], p2, t2})), Game.East{}, False{}), g, fu, e1, e2, t, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, False{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), False{})} == gaves(Two.takes(False{}, True{}, Two.Sk{s1, s2, False{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), True{}, er2) : {Some{hands(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(False{}, G.Craft{Rs.blast_mixer(), [a1, m1, 1n+s1], p1, t1})), Game.South{})), Game.North{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [a2, m2, 1n+s2], p2, t2})), Game.East{}, False{}), g, fu, e1, e2, t, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, False{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), False{})} == gaves(Two.takes(False{}, True{}, Two.Sk{s1, s2, False{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), True{}, er2) : {Some{G.stored(G.guard(_, G.Craft{Rs.blast_mixer(), [a2, m2, 1n+s2], p2, t2}), False{}, Some{1n}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, False{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost))} == Some{work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, 1n+s2, False{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)} : Maybe<&2, G.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), False{}, er1) : {G.sent(B.going(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [a1, m1, 1n+s1], p1, t1})), Game.South{})), Game.North{}, G.taken(G.guard(Nat.is_lt(s2, 10n), G.Craft{Rs.blast_mixer(), [a2, m2, 1n+s2], p2, t2})), Game.East{}, True{})), parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(Two.takes(False{}, True{}, Two.Sk{s1, s2, True{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), True{}, er2) : {G.sent(B.going(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(False{}, G.Craft{Rs.blast_mixer(), [a1, m1, 1n+s1], p1, t1})), Game.South{})), Game.North{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [a2, m2, 1n+s2], p2, t2})), Game.East{}, True{})), parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(Two.takes(False{}, True{}, Two.Sk{s1, s2, True{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), False{}, er1) : {Some{hands(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [a1, m1, 1n+s1], p1, t1})), Game.South{})), Game.North{}, G.taken(G.guard(Nat.is_lt(s2, 10n), G.Craft{Rs.blast_mixer(), [a2, m2, 1n+s2], p2, t2})), Game.East{}, True{}), g, fu, e1, e2, t, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), True{})} == gaves(Two.takes(False{}, True{}, Two.Sk{s1, s2, True{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), True{}, er2) : {Some{hands(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(False{}, G.Craft{Rs.blast_mixer(), [a1, m1, 1n+s1], p1, t1})), Game.South{})), Game.North{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [a2, m2, 1n+s2], p2, t2})), Game.East{}, True{}), g, fu, e1, e2, t, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost), True{})} == gaves(Two.takes(False{}, True{}, Two.Sk{s1, s2, True{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), True{}, er2) : {Some{G.stored(G.guard(_, G.Craft{Rs.blast_mixer(), [a2, m2, 1n+s2], p2, t2}), False{}, Some{1n}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost))} == Some{work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, 1n+s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)} : Maybe<&2, G.Work>}
      {==}

def gates.FF(h: Bool, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er1: {Nat.is_lt(s1, 10n) == False{} : Bool}, +er2: {Nat.is_lt(s2, 10n) == False{} : Bool}, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.give(parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(Two.takes(False{}, False{}, Two.Sk{s1, s2, h}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}:
  match h:
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), False{}, er1) : {G.sent(B.going(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [a1, m1, 1n+s1], p1, t1})), Game.South{})), Game.North{}, G.taken(G.guard(Nat.is_lt(s2, 10n), G.Craft{Rs.blast_mixer(), [a2, m2, 1n+s2], p2, t2})), Game.East{}, False{})), parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, False{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(Two.takes(False{}, False{}, Two.Sk{s1, s2, False{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), False{}, er2) : {G.sent(B.going(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(False{}, G.Craft{Rs.blast_mixer(), [a1, m1, 1n+s1], p1, t1})), Game.South{})), Game.North{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [a2, m2, 1n+s2], p2, t2})), Game.East{}, False{})), parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, False{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(Two.takes(False{}, False{}, Two.Sk{s1, s2, False{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), False{}, er1) : {G.sent(B.going(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [a1, m1, 1n+s1], p1, t1})), Game.South{})), Game.North{}, G.taken(G.guard(Nat.is_lt(s2, 10n), G.Craft{Rs.blast_mixer(), [a2, m2, 1n+s2], p2, t2})), Game.East{}, True{})), parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(Two.takes(False{}, False{}, Two.Sk{s1, s2, True{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), False{}, er2) : {G.sent(B.going(B.split(Game.South{}, B.going(B.or_front(B.Stay{}, G.taken(G.guard(False{}, G.Craft{Rs.blast_mixer(), [a1, m1, 1n+s1], p1, t1})), Game.South{})), Game.North{}, G.taken(G.guard(_, G.Craft{Rs.blast_mixer(), [a2, m2, 1n+s2], p2, t2})), Game.East{}, True{})), parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, True{}}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(Two.takes(False{}, False{}, Two.Sk{s1, s2, True{}}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}

def gives.at(r1: Bool, r2: Bool, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er1: {Nat.is_lt(s1, 10n) == r1 : Bool}, +er2: {Nat.is_lt(s2, 10n) == r2 : Bool}, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.give(parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(Two.takes(r1, r2, Two.Sk{s1, s2, h}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}:
  match r1 r2:
    case True{} True{}:
      gates.TT(h, a1, a2, f, s1, s2, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, er1, er2, g, fu, e1, e2, t, done, todo, sold, lost)
    case True{} False{}:
      gates.TF(h, a1, a2, f, s1, s2, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, er1, er2, g, fu, e1, e2, t, done, todo, sold, lost)
    case False{} True{}:
      gates.FT(h, a1, a2, f, s1, s2, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, er1, er2, g, fu, e1, e2, t, done, todo, sold, lost)
    case False{} False{}:
      gates.FF(h, a1, a2, f, s1, s2, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, er1, er2, g, fu, e1, e2, t, done, todo, sold, lost)

# The item goes to S1 and S2 in turn, to the one with room, or stays.
def gives(+a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.give(parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(Two.through(Two.Sk{s1, s2, h}), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}:
  gives.at(Nat.is_lt(s1, 10n), Nat.is_lt(s2, 10n), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, {==}, {==}, g, fu, e1, e2, t, done, todo, sold, lost)

def gives.is(m: Maybe<&2, Two.Sk>, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, e: {Two.through(Two.Sk{s1, s2, h}) == m : Maybe<&2, Two.Sk>}, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.give(parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(m, a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}:
  %e : {G.give(parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == gaves(_, a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
  gives(a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, done, todo, sold, lost)

# ---- Belt 6 ----

# After its update, before it is put back: the work still holds its old cell.
def movedc(o: Two.Out, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> G.Moved:
  match o:
    case Two.Out{k, b, low}:
      G.Moved{G.Belt{load(0n, b), low, 0n}, work(Two.Z{k, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)}

def settledc(o: Two.Out, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {G.settle(6n, movedc(o, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost)) == wk(Two.putc(o, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bs, ls, ns, n8, n9, done, todo, sold, lost)) : G.Work}:
  match o:
    case Two.Out{Two.Sk{x, y, g}, b, low}:
      {==}

def go1c(end: Bool, m: Maybe<&2, Two.Sk>, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er: {Two.through(Two.Sk{a1, a2, f}) == m : Maybe<&2, Two.Sk>}, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +p: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.one.go(G.exits(end, parts(g, fu, e1, e2), t, B.Lane{6n, Some{2n}, Game.East{}}, 0n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), 0n, p, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedc(Two.at1(end, m, Two.Sk{a1, a2, f}, p), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : G.Moved}:
  match end m:
    case False{} v:
      {==}
    case True{} Some{Two.Sk{+x, +y, +j}}:
      %Equal.sym(Maybe<&2, G.Work>, G.give(parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), gavec(Some{Two.Sk{x, y, j}}, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), givec.is(Some{Two.Sk{x, y, j}}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, er, g, fu, e1, e2, t, done, todo, sold, lost)) :
        {G.one.go(_, 0n, p, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedc(Two.at1(True{}, Some{Two.Sk{x, y, j}}, Two.Sk{a1, a2, f}, p), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : G.Moved}
      {==}
    case True{} None{}:
      %Equal.sym(Maybe<&2, G.Work>, G.give(parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), gavec(None{}, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), givec.is(None{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, er, g, fu, e1, e2, t, done, todo, sold, lost)) :
        {G.one.go(_, 0n, p, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedc(Two.at1(True{}, None{}, Two.Sk{a1, a2, f}, p), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : G.Moved}
      {==}

def move1c(+a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +p: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {G.move1(0n, p, parts(g, fu, e1, e2), t, B.Lane{6n, Some{2n}, Game.East{}}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedc(Two.mv1(Two.Sk{a1, a2, f}, p), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : G.Moved}:
  go1c(U32.is_le(M.one(), p), Two.through(Two.Sk{a1, a2, f}), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, {==}, g, fu, e1, e2, t, p, done, todo, sold, lost)

def go2c(end: Bool, m: Maybe<&2, Two.Sk>, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er: {Two.through(Two.Sk{a1, a2, f}) == m : Maybe<&2, Two.Sk>}, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +p: U32, +q: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.two.go(G.exits(end, parts(g, fu, e1, e2), t, B.Lane{6n, Some{2n}, Game.East{}}, 0n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), 0n, p, 0n, q, Two.fast(), M.one(), parts(g, fu, e1, e2), t, B.Lane{6n, Some{2n}, Game.East{}}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedc(Two.at2(end, m, Two.Sk{a1, a2, f}, p, q), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : G.Moved}:
  match end m:
    case False{} v:
      {==}
    case True{} Some{Two.Sk{+x, +y, +j}}:
      %Equal.sym(Maybe<&2, G.Work>, G.give(parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), gavec(Some{Two.Sk{x, y, j}}, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), givec.is(Some{Two.Sk{x, y, j}}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, er, g, fu, e1, e2, t, done, todo, sold, lost)) :
        {G.two.go(_, 0n, p, 0n, q, Two.fast(), M.one(), parts(g, fu, e1, e2), t, B.Lane{6n, Some{2n}, Game.East{}}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedc(Two.at2(True{}, Some{Two.Sk{x, y, j}}, Two.Sk{a1, a2, f}, p, q), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : G.Moved}
      move1c(x, y, j, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, M.lead(q, Two.fast(), M.one()), done, todo, sold, lost)
    case True{} None{}:
      %Equal.sym(Maybe<&2, G.Work>, G.give(parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), gavec(None{}, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), givec.is(None{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, er, g, fu, e1, e2, t, done, todo, sold, lost)) :
        {G.two.go(_, 0n, p, 0n, q, Two.fast(), M.one(), parts(g, fu, e1, e2), t, B.Lane{6n, Some{2n}, Game.East{}}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedc(Two.at2(True{}, None{}, Two.Sk{a1, a2, f}, p, q), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : G.Moved}
      {==}

def move2c(+a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +p: U32, +q: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {G.move2(0n, p, 0n, q, Two.fast(), M.one(), parts(g, fu, e1, e2), t, B.Lane{6n, Some{2n}, Game.East{}}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedc(Two.mv2(Two.Sk{a1, a2, f}, p, q), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : G.Moved}:
  go2c(U32.is_le(M.one(), p), Two.through(Two.Sk{a1, a2, f}), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, {==}, g, fu, e1, e2, t, p, q, done, todo, sold, lost)

def go3c(end: Bool, m: Maybe<&2, Two.Sk>, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er: {Two.through(Two.Sk{a1, a2, f}) == m : Maybe<&2, Two.Sk>}, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +p: U32, +q: U32, +r: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.three.go(G.exits(end, parts(g, fu, e1, e2), t, B.Lane{6n, Some{2n}, Game.East{}}, 0n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), 0n, p, 0n, q, 0n, r, Two.fast(), M.one(), parts(g, fu, e1, e2), t, B.Lane{6n, Some{2n}, Game.East{}}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedc(Two.at3(end, m, Two.Sk{a1, a2, f}, p, q, r), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : G.Moved}:
  match end m:
    case False{} v:
      {==}
    case True{} Some{Two.Sk{+x, +y, +j}}:
      %Equal.sym(Maybe<&2, G.Work>, G.give(parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), gavec(Some{Two.Sk{x, y, j}}, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), givec.is(Some{Two.Sk{x, y, j}}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, er, g, fu, e1, e2, t, done, todo, sold, lost)) :
        {G.three.go(_, 0n, p, 0n, q, 0n, r, Two.fast(), M.one(), parts(g, fu, e1, e2), t, B.Lane{6n, Some{2n}, Game.East{}}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedc(Two.at3(True{}, Some{Two.Sk{x, y, j}}, Two.Sk{a1, a2, f}, p, q, r), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : G.Moved}
      move2c(x, y, j, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, M.lead(q, Two.fast(), M.one()), r, done, todo, sold, lost)
    case True{} None{}:
      %Equal.sym(Maybe<&2, G.Work>, G.give(parts(g, fu, e1, e2), t, Some{2n}, Game.East{}, B.From{6n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), gavec(None{}, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), givec.is(None{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, er, g, fu, e1, e2, t, done, todo, sold, lost)) :
        {G.three.go(_, 0n, p, 0n, q, 0n, r, Two.fast(), M.one(), parts(g, fu, e1, e2), t, B.Lane{6n, Some{2n}, Game.East{}}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedc(Two.at3(True{}, None{}, Two.Sk{a1, a2, f}, p, q, r), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : G.Moved}
      {==}

def move3c(+a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +p: U32, +q: U32, +r: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {G.move3(0n, p, 0n, q, 0n, r, Two.fast(), M.one(), parts(g, fu, e1, e2), t, B.Lane{6n, Some{2n}, Game.East{}}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedc(Two.mv3(Two.Sk{a1, a2, f}, p, q, r), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : G.Moved}:
  go3c(U32.is_le(M.one(), p), Two.through(Two.Sk{a1, a2, f}), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, {==}, g, fu, e1, e2, t, p, q, r, done, todo, sold, lost)

def idle6(gone: Bool, +d: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.requeue(gone, G.Belt{G.Empty{}, M.one(), d}, 6n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, Two.P0{}, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) ==
     wk(Two.rest(gone, Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, Two.P0{}, M.one(), d, bs, ls, ns, n8, n9}, 6n, done, todo, sold, lost)) : G.Work}:
  match gone:
    case True{}:
      {==}
    case False{}:
      {==}

def visit6(bc: Two.Pos, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.visit(Some{G.Belt{load(0n, bc), lc, nc}}, Some{G.Track{43003360, False{}, Game.East{}, Some{2n}, False{}}}, parts(g, fu, e1, e2), t, 6n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) ==
     wk(Two.vis6(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) : G.Work}:
  match bc:
    case Two.P0{}:
      idle6(Nat.is_eq(Two.nap(nc), 60n), Two.nap(nc), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost)
    case Two.P1{+p}:
      %Equal.sym(G.Moved, G.move1(0n, M.lead(p, Two.fast(), M.one()), parts(g, fu, e1, e2), t, B.Lane{6n, Some{2n}, Game.East{}}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, Two.P1{p}, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), movedc(Two.mv1(Two.Sk{a1, a2, f}, M.lead(p, Two.fast(), M.one())), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, Two.P1{p}, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), move1c(a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, Two.P1{p}, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, M.lead(p, Two.fast(), M.one()), done, todo, sold, lost)) :
        {G.settle(6n, _) == wk(Two.putc(Two.mv1(Two.Sk{a1, a2, f}, M.lead(p, Two.fast(), M.one())), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bs, ls, ns, n8, n9, done, todo, sold, lost)) : G.Work}
      settledc(Two.mv1(Two.Sk{a1, a2, f}, M.lead(p, Two.fast(), M.one())), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, Two.P1{p}, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost)
    case Two.P2{+p, +q}:
      %Equal.sym(G.Moved, G.move2(0n, M.lead(p, Two.fast(), M.one()), 0n, q, Two.fast(), M.one(), parts(g, fu, e1, e2), t, B.Lane{6n, Some{2n}, Game.East{}}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, Two.P2{p, q}, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), movedc(Two.mv2(Two.Sk{a1, a2, f}, M.lead(p, Two.fast(), M.one()), q), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, Two.P2{p, q}, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), move2c(a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, Two.P2{p, q}, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, M.lead(p, Two.fast(), M.one()), q, done, todo, sold, lost)) :
        {G.settle(6n, _) == wk(Two.putc(Two.mv2(Two.Sk{a1, a2, f}, M.lead(p, Two.fast(), M.one()), q), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bs, ls, ns, n8, n9, done, todo, sold, lost)) : G.Work}
      settledc(Two.mv2(Two.Sk{a1, a2, f}, M.lead(p, Two.fast(), M.one()), q), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, Two.P2{p, q}, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost)
    case Two.P3{+p, +q, +r}:
      %Equal.sym(G.Moved, G.move3(0n, M.lead(p, Two.fast(), M.one()), 0n, q, 0n, r, Two.fast(), M.one(), parts(g, fu, e1, e2), t, B.Lane{6n, Some{2n}, Game.East{}}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, Two.P3{p, q, r}, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), movedc(Two.mv3(Two.Sk{a1, a2, f}, M.lead(p, Two.fast(), M.one()), q, r), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, Two.P3{p, q, r}, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), move3c(a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, Two.P3{p, q, r}, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, M.lead(p, Two.fast(), M.one()), q, r, done, todo, sold, lost)) :
        {G.settle(6n, _) == wk(Two.putc(Two.mv3(Two.Sk{a1, a2, f}, M.lead(p, Two.fast(), M.one()), q, r), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bs, ls, ns, n8, n9, done, todo, sold, lost)) : G.Work}
      settledc(Two.mv3(Two.Sk{a1, a2, f}, M.lead(p, Two.fast(), M.one()), q, r), s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, Two.P3{p, q, r}, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost)

# ---- Belt 7 ----

# After its update, before it is put back: the work still holds its old cell.
def moveds(o: Two.Out, +a1: Nat, +a2: Nat, +f: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> G.Moved:
  match o:
    case Two.Out{k, b, low}:
      G.Moved{G.Belt{load(2n, b), low, 0n}, work(Two.Z{Two.Sk{a1, a2, f}, k, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)}

def settleds(o: Two.Out, +a1: Nat, +a2: Nat, +f: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {G.settle(7n, moveds(o, a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost)) == wk(Two.puts(o, a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, n8, n9, done, todo, sold, lost)) : G.Work}:
  match o:
    case Two.Out{Two.Sk{x, y, g}, b, low}:
      {==}

def go1s(end: Bool, m: Maybe<&2, Two.Sk>, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er: {Two.through(Two.Sk{s1, s2, h}) == m : Maybe<&2, Two.Sk>}, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +p: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.one.go(G.exits(end, parts(g, fu, e1, e2), t, B.Lane{7n, Some{4n}, Game.East{}}, 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), 2n, p, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == moveds(Two.at1(end, m, Two.Sk{s1, s2, h}, p), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : G.Moved}:
  match end m:
    case False{} v:
      {==}
    case True{} Some{Two.Sk{+x, +y, +j}}:
      %Equal.sym(Maybe<&2, G.Work>, G.give(parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), gaves(Some{Two.Sk{x, y, j}}, a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), gives.is(Some{Two.Sk{x, y, j}}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, er, g, fu, e1, e2, t, done, todo, sold, lost)) :
        {G.one.go(_, 2n, p, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == moveds(Two.at1(True{}, Some{Two.Sk{x, y, j}}, Two.Sk{s1, s2, h}, p), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : G.Moved}
      {==}
    case True{} None{}:
      %Equal.sym(Maybe<&2, G.Work>, G.give(parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), gaves(None{}, a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), gives.is(None{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, er, g, fu, e1, e2, t, done, todo, sold, lost)) :
        {G.one.go(_, 2n, p, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == moveds(Two.at1(True{}, None{}, Two.Sk{s1, s2, h}, p), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : G.Moved}
      {==}

def move1s(+a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +p: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {G.move1(2n, p, parts(g, fu, e1, e2), t, B.Lane{7n, Some{4n}, Game.East{}}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == moveds(Two.mv1(Two.Sk{s1, s2, h}, p), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : G.Moved}:
  go1s(U32.is_le(M.one(), p), Two.through(Two.Sk{s1, s2, h}), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, {==}, g, fu, e1, e2, t, p, done, todo, sold, lost)

def go2s(end: Bool, m: Maybe<&2, Two.Sk>, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er: {Two.through(Two.Sk{s1, s2, h}) == m : Maybe<&2, Two.Sk>}, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +p: U32, +q: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.two.go(G.exits(end, parts(g, fu, e1, e2), t, B.Lane{7n, Some{4n}, Game.East{}}, 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), 2n, p, 2n, q, Two.fast(), M.one(), parts(g, fu, e1, e2), t, B.Lane{7n, Some{4n}, Game.East{}}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == moveds(Two.at2(end, m, Two.Sk{s1, s2, h}, p, q), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : G.Moved}:
  match end m:
    case False{} v:
      {==}
    case True{} Some{Two.Sk{+x, +y, +j}}:
      %Equal.sym(Maybe<&2, G.Work>, G.give(parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), gaves(Some{Two.Sk{x, y, j}}, a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), gives.is(Some{Two.Sk{x, y, j}}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, er, g, fu, e1, e2, t, done, todo, sold, lost)) :
        {G.two.go(_, 2n, p, 2n, q, Two.fast(), M.one(), parts(g, fu, e1, e2), t, B.Lane{7n, Some{4n}, Game.East{}}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == moveds(Two.at2(True{}, Some{Two.Sk{x, y, j}}, Two.Sk{s1, s2, h}, p, q), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : G.Moved}
      move1s(a1, a2, f, x, y, j, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, M.lead(q, Two.fast(), M.one()), done, todo, sold, lost)
    case True{} None{}:
      %Equal.sym(Maybe<&2, G.Work>, G.give(parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), gaves(None{}, a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), gives.is(None{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, er, g, fu, e1, e2, t, done, todo, sold, lost)) :
        {G.two.go(_, 2n, p, 2n, q, Two.fast(), M.one(), parts(g, fu, e1, e2), t, B.Lane{7n, Some{4n}, Game.East{}}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == moveds(Two.at2(True{}, None{}, Two.Sk{s1, s2, h}, p, q), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : G.Moved}
      {==}

def move2s(+a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +p: U32, +q: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {G.move2(2n, p, 2n, q, Two.fast(), M.one(), parts(g, fu, e1, e2), t, B.Lane{7n, Some{4n}, Game.East{}}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == moveds(Two.mv2(Two.Sk{s1, s2, h}, p, q), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : G.Moved}:
  go2s(U32.is_le(M.one(), p), Two.through(Two.Sk{s1, s2, h}), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, {==}, g, fu, e1, e2, t, p, q, done, todo, sold, lost)

def go3s(end: Bool, m: Maybe<&2, Two.Sk>, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er: {Two.through(Two.Sk{s1, s2, h}) == m : Maybe<&2, Two.Sk>}, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +p: U32, +q: U32, +r: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.three.go(G.exits(end, parts(g, fu, e1, e2), t, B.Lane{7n, Some{4n}, Game.East{}}, 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), 2n, p, 2n, q, 2n, r, Two.fast(), M.one(), parts(g, fu, e1, e2), t, B.Lane{7n, Some{4n}, Game.East{}}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == moveds(Two.at3(end, m, Two.Sk{s1, s2, h}, p, q, r), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : G.Moved}:
  match end m:
    case False{} v:
      {==}
    case True{} Some{Two.Sk{+x, +y, +j}}:
      %Equal.sym(Maybe<&2, G.Work>, G.give(parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), gaves(Some{Two.Sk{x, y, j}}, a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), gives.is(Some{Two.Sk{x, y, j}}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, er, g, fu, e1, e2, t, done, todo, sold, lost)) :
        {G.three.go(_, 2n, p, 2n, q, 2n, r, Two.fast(), M.one(), parts(g, fu, e1, e2), t, B.Lane{7n, Some{4n}, Game.East{}}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == moveds(Two.at3(True{}, Some{Two.Sk{x, y, j}}, Two.Sk{s1, s2, h}, p, q, r), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : G.Moved}
      move2s(a1, a2, f, x, y, j, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, M.lead(q, Two.fast(), M.one()), r, done, todo, sold, lost)
    case True{} None{}:
      %Equal.sym(Maybe<&2, G.Work>, G.give(parts(g, fu, e1, e2), t, Some{4n}, Game.East{}, B.From{7n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), gaves(None{}, a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), gives.is(None{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, er, g, fu, e1, e2, t, done, todo, sold, lost)) :
        {G.three.go(_, 2n, p, 2n, q, 2n, r, Two.fast(), M.one(), parts(g, fu, e1, e2), t, B.Lane{7n, Some{4n}, Game.East{}}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == moveds(Two.at3(True{}, None{}, Two.Sk{s1, s2, h}, p, q, r), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : G.Moved}
      {==}

def move3s(+a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +p: U32, +q: U32, +r: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {G.move3(2n, p, 2n, q, 2n, r, Two.fast(), M.one(), parts(g, fu, e1, e2), t, B.Lane{7n, Some{4n}, Game.East{}}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == moveds(Two.mv3(Two.Sk{s1, s2, h}, p, q, r), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : G.Moved}:
  go3s(U32.is_le(M.one(), p), Two.through(Two.Sk{s1, s2, h}), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, {==}, g, fu, e1, e2, t, p, q, r, done, todo, sold, lost)

def idle7(gone: Bool, +d: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.requeue(gone, G.Belt{G.Empty{}, M.one(), d}, 7n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, Two.P0{}, ls, ns, n8, n9}, done, todo, sold, lost)) ==
     wk(Two.rest(gone, Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, Two.P0{}, M.one(), d, n8, n9}, 7n, done, todo, sold, lost)) : G.Work}:
  match gone:
    case True{}:
      {==}
    case False{}:
      {==}

def visit7(bs: Two.Pos, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.visit(Some{G.Belt{load(2n, bs), ls, ns}}, Some{G.Track{43003360, False{}, Game.East{}, Some{4n}, False{}}}, parts(g, fu, e1, e2), t, 7n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) ==
     wk(Two.vis7(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) : G.Work}:
  match bs:
    case Two.P0{}:
      idle7(Nat.is_eq(Two.nap(ns), 60n), Two.nap(ns), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, ns, n8, n9, done, todo, sold, lost)
    case Two.P1{+p}:
      %Equal.sym(G.Moved, G.move1(2n, M.lead(p, Two.fast(), M.one()), parts(g, fu, e1, e2), t, B.Lane{7n, Some{4n}, Game.East{}}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, Two.P1{p}, ls, ns, n8, n9}, done, todo, sold, lost)), moveds(Two.mv1(Two.Sk{s1, s2, h}, M.lead(p, Two.fast(), M.one())), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, Two.P1{p}, ls, ns, n8, n9, done, todo, sold, lost), move1s(a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, Two.P1{p}, ls, ns, n8, n9, g, fu, e1, e2, t, M.lead(p, Two.fast(), M.one()), done, todo, sold, lost)) :
        {G.settle(7n, _) == wk(Two.puts(Two.mv1(Two.Sk{s1, s2, h}, M.lead(p, Two.fast(), M.one())), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, n8, n9, done, todo, sold, lost)) : G.Work}
      settleds(Two.mv1(Two.Sk{s1, s2, h}, M.lead(p, Two.fast(), M.one())), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, Two.P1{p}, ls, ns, n8, n9, done, todo, sold, lost)
    case Two.P2{+p, +q}:
      %Equal.sym(G.Moved, G.move2(2n, M.lead(p, Two.fast(), M.one()), 2n, q, Two.fast(), M.one(), parts(g, fu, e1, e2), t, B.Lane{7n, Some{4n}, Game.East{}}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, Two.P2{p, q}, ls, ns, n8, n9}, done, todo, sold, lost)), moveds(Two.mv2(Two.Sk{s1, s2, h}, M.lead(p, Two.fast(), M.one()), q), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, Two.P2{p, q}, ls, ns, n8, n9, done, todo, sold, lost), move2s(a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, Two.P2{p, q}, ls, ns, n8, n9, g, fu, e1, e2, t, M.lead(p, Two.fast(), M.one()), q, done, todo, sold, lost)) :
        {G.settle(7n, _) == wk(Two.puts(Two.mv2(Two.Sk{s1, s2, h}, M.lead(p, Two.fast(), M.one()), q), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, n8, n9, done, todo, sold, lost)) : G.Work}
      settleds(Two.mv2(Two.Sk{s1, s2, h}, M.lead(p, Two.fast(), M.one()), q), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, Two.P2{p, q}, ls, ns, n8, n9, done, todo, sold, lost)
    case Two.P3{+p, +q, +r}:
      %Equal.sym(G.Moved, G.move3(2n, M.lead(p, Two.fast(), M.one()), 2n, q, 2n, r, Two.fast(), M.one(), parts(g, fu, e1, e2), t, B.Lane{7n, Some{4n}, Game.East{}}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, Two.P3{p, q, r}, ls, ns, n8, n9}, done, todo, sold, lost)), moveds(Two.mv3(Two.Sk{s1, s2, h}, M.lead(p, Two.fast(), M.one()), q, r), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, Two.P3{p, q, r}, ls, ns, n8, n9, done, todo, sold, lost), move3s(a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, Two.P3{p, q, r}, ls, ns, n8, n9, g, fu, e1, e2, t, M.lead(p, Two.fast(), M.one()), q, r, done, todo, sold, lost)) :
        {G.settle(7n, _) == wk(Two.puts(Two.mv3(Two.Sk{s1, s2, h}, M.lead(p, Two.fast(), M.one()), q, r), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, n8, n9, done, todo, sold, lost)) : G.Work}
      settleds(Two.mv3(Two.Sk{s1, s2, h}, M.lead(p, Two.fast(), M.one()), q, r), a1, a2, f, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, Two.P3{p, q, r}, ls, ns, n8, n9, done, todo, sold, lost)

def movedo(o: Two.Sold, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +todo: +List<Nat>, +lost: Bool) -> G.Moved:
  match o:
    case Two.Sold{x, b, low}:
      G.Moved{G.Belt{load(1n, b), low, 0n}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, x, lost)}

def settledo(o: Two.Sold, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +todo: +List<Nat>, +lost: Bool) -> {G.settle(3n, movedo(o, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, lost)) == wk(Two.puto(o, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, lost)) : G.Work}:
  match o:
    case Two.Sold{x, b, low}:
      {==}

def go1o(end: Bool, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +p: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {G.one.go(G.exits(end, parts(g, fu, e1, e2), t, B.Lane{3n, Some{10n}, Game.East{}}, 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), 1n, p, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedo(Two.o1(end, sold, p), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, lost) : G.Moved}:
  match end:
    case False{}:
      {==}
    case True{}:
      {==}

def move1o(+a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +p: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {G.move1(1n, p, parts(g, fu, e1, e2), t, B.Lane{3n, Some{10n}, Game.East{}}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedo(Two.ov1(sold, p), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, lost) : G.Moved}:
  go1o(U32.is_le(M.one(), p), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, p, done, todo, sold, lost)

def go2o(end: Bool, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +p: U32, +q: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {G.two.go(G.exits(end, parts(g, fu, e1, e2), t, B.Lane{3n, Some{10n}, Game.East{}}, 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), 1n, p, 1n, q, Two.slow(), M.one(), parts(g, fu, e1, e2), t, B.Lane{3n, Some{10n}, Game.East{}}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedo(Two.o2(end, sold, p, q), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, lost) : G.Moved}:
  match end:
    case False{}:
      {==}
    case True{}:
      move1o(a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, M.lead(q, Two.slow(), M.one()), done, todo, 1n+sold, lost)

def move2o(+a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +p: U32, +q: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {G.move2(1n, p, 1n, q, Two.slow(), M.one(), parts(g, fu, e1, e2), t, B.Lane{3n, Some{10n}, Game.East{}}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedo(Two.ov2(sold, p, q), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, lost) : G.Moved}:
  go2o(U32.is_le(M.one(), p), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, p, q, done, todo, sold, lost)

def go3o(end: Bool, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +p: U32, +q: U32, +r: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {G.three.go(G.exits(end, parts(g, fu, e1, e2), t, B.Lane{3n, Some{10n}, Game.East{}}, 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), 1n, p, 1n, q, 1n, r, Two.slow(), M.one(), parts(g, fu, e1, e2), t, B.Lane{3n, Some{10n}, Game.East{}}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedo(Two.o3(end, sold, p, q, r), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, lost) : G.Moved}:
  match end:
    case False{}:
      {==}
    case True{}:
      move2o(a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, M.lead(q, Two.slow(), M.one()), r, done, todo, 1n+sold, lost)

def move3o(+a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +p: U32, +q: U32, +r: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {G.move3(1n, p, 1n, q, 1n, r, Two.slow(), M.one(), parts(g, fu, e1, e2), t, B.Lane{3n, Some{10n}, Game.East{}}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedo(Two.ov3(sold, p, q, r), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, lost) : G.Moved}:
  go3o(U32.is_le(M.one(), p), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, p, q, r, done, todo, sold, lost)

def idle3(gone: Bool, +d: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.requeue(gone, G.Belt{G.Empty{}, M.one(), d}, 3n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P0{}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == wk(Two.rest(gone, Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P0{}, M.one(), d, bc, lc, nc, bs, ls, ns, n8, n9}, 3n, done, todo, sold, lost)) : G.Work}:
  match gone:
    case True{}:
      {==}
    case False{}:
      {==}

def visit3(bo: Two.Pos, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.visit(Some{G.Belt{load(1n, bo), lo, no}}, Some{G.Track{18790482, False{}, Game.East{}, Some{10n}, False{}}}, parts(g, fu, e1, e2), t, 3n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) ==
     wk(Two.vis3(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) : G.Work}:
  match bo:
    case Two.P0{}:
      idle3(Nat.is_eq(Two.nap(no), 60n), Two.nap(no), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost)
    case Two.P1{+p}:
      %Equal.sym(G.Moved, G.move1(1n, M.lead(p, Two.slow(), M.one()), parts(g, fu, e1, e2), t, B.Lane{3n, Some{10n}, Game.East{}}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P1{p}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), movedo(Two.ov1(sold, M.lead(p, Two.slow(), M.one())), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, Two.P1{p}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, lost), move1o(a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, Two.P1{p}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, M.lead(p, Two.slow(), M.one()), done, todo, sold, lost)) :
        {G.settle(3n, _) == wk(Two.puto(Two.ov1(sold, M.lead(p, Two.slow(), M.one())), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, lost)) : G.Work}
      settledo(Two.ov1(sold, M.lead(p, Two.slow(), M.one())), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, Two.P1{p}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, lost)
    case Two.P2{+p, +q}:
      %Equal.sym(G.Moved, G.move2(1n, M.lead(p, Two.slow(), M.one()), 1n, q, Two.slow(), M.one(), parts(g, fu, e1, e2), t, B.Lane{3n, Some{10n}, Game.East{}}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P2{p, q}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), movedo(Two.ov2(sold, M.lead(p, Two.slow(), M.one()), q), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, Two.P2{p, q}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, lost), move2o(a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, Two.P2{p, q}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, M.lead(p, Two.slow(), M.one()), q, done, todo, sold, lost)) :
        {G.settle(3n, _) == wk(Two.puto(Two.ov2(sold, M.lead(p, Two.slow(), M.one()), q), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, lost)) : G.Work}
      settledo(Two.ov2(sold, M.lead(p, Two.slow(), M.one()), q), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, Two.P2{p, q}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, lost)
    case Two.P3{+p, +q, +r}:
      %Equal.sym(G.Moved, G.move3(1n, M.lead(p, Two.slow(), M.one()), 1n, q, 1n, r, Two.slow(), M.one(), parts(g, fu, e1, e2), t, B.Lane{3n, Some{10n}, Game.East{}}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P3{p, q, r}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), movedo(Two.ov3(sold, M.lead(p, Two.slow(), M.one()), q, r), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, Two.P3{p, q, r}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, lost), move3o(a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, Two.P3{p, q, r}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, M.lead(p, Two.slow(), M.one()), q, r, done, todo, sold, lost)) :
        {G.settle(3n, _) == wk(Two.puto(Two.ov3(sold, M.lead(p, Two.slow(), M.one()), q, r), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, lost)) : G.Work}
      settledo(Two.ov3(sold, M.lead(p, Two.slow(), M.one()), q, r), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, Two.P3{p, q, r}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, lost)

def idle8(gone: Bool, +d: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.requeue(gone, G.Belt{G.Empty{}, M.one(), d}, 8n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == wk(Two.rest(gone, Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, d, n9}, 8n, done, todo, sold, lost)) : G.Work}:
  match gone:
    case True{}:
      {==}
    case False{}:
      {==}

def visit8(+a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.visit(Some{G.Belt{G.Empty{}, M.one(), n8}}, Some{G.Track{18790482, False{}, Game.East{}, Some{6n}, True{}}}, parts(g, fu, e1, e2), t, 8n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == wk(Two.vis8(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) : G.Work}:
  idle8(Nat.is_eq(Two.nap(n8), 60n), Two.nap(n8), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost)

def idle9(gone: Bool, +d: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.requeue(gone, G.Belt{G.Empty{}, M.one(), d}, 9n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == wk(Two.rest(gone, Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, d}, 9n, done, todo, sold, lost)) : G.Work}:
  match gone:
    case True{}:
      {==}
    case False{}:
      {==}

def visit9(+a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.visit(Some{G.Belt{G.Empty{}, M.one(), n9}}, Some{G.Track{18790482, False{}, Game.East{}, Some{7n}, True{}}}, parts(g, fu, e1, e2), t, 9n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == wk(Two.vis9(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) : G.Work}:
  idle9(Nat.is_eq(Two.nap(n9), 60n), Two.nap(n9), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost)

def visit2(+a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.visit(Some{flips(f)}, Some{G.Gate{B.Sort{}, Some{2n}, B.Four{Some{3n}, Some{4n}, Some{6n}, Some{0n}}}}, parts(g, fu, e1, e2), t, 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == wk(Two.St{Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, 2n <> done, todo, sold, lost}) : G.Work}:
  {==}

def visit4(+a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.visit(Some{flips(h)}, Some{G.Gate{B.Invert{}, Some{2n}, B.Four{Some{5n}, Some{1n}, Some{7n}, Some{2n}}}}, parts(g, fu, e1, e2), t, 4n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == wk(Two.St{Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, 4n <> done, todo, sold, lost}) : G.Work}:
  {==}

def visit5(+a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.visit(Some{G.Still{}}, Some{G.Fixed{}}, parts(g, fu, e1, e2), t, 5n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == wk(Two.St{Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, 5n <> done, todo, sold, lost}) : G.Work}:
  {==}

def visit10(+a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.visit(Some{G.Still{}}, Some{G.Sink{1n}}, parts(g, fu, e1, e2), t, 10n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == wk(Two.St{Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, 10n <> done, todo, sold, lost}) : G.Work}:
  {==}

# An index past the last block: the update loop is lost.
def visit11(+i: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.visit(None{}, None{}, parts(g, fu, e1, e2), t, (11n+i), work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == wk(Two.St{Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, (11n+i) <> done, todo, sold, True{}}) : G.Work}:
  {==}

def wanted(h: Bool) -> Maybe<&2, Nat>:
  match h:
    case True{}:
      Some{1n}
    case False{}:
      None{}

def takes_it(+ps: +List<G.Part>, +cs: +List<G.Cell>, +me: Nat, +i: Nat, +d: Game.Rot) -> Bool:
  G.accepts(3n, ps, cs, Some{i}, List.get(&2, G.Part, ps, i), List.get(&2, G.Cell, cs, i), d, B.plain(me), 1n)

def first_w(ok: Bool) -> {G.first_taken(ok, 1n, u => None{}) == wanted(ok) : Maybe<&2, Nat>}:
  match ok:
    case True{}:
      {==}
    case False{}:
      {==}

def wants_eq(+ps: +List<G.Part>, +cs: +List<G.Cell>, +me: Nat, +i: Nat, d: Game.Rot, +ok: Bool,
  +e: {takes_it(ps, cs, me, i, d) == ok : Bool}) ->
    {G.wants(ps, cs, B.plain(me), G.only(1n, None{}), B.Way{i, d}) == wanted(ok) : Maybe<&2, Nat>}:
  match d:
    case Game.East{}:
      %Equal.sym(Bool, takes_it(ps, cs, me, i, Game.East{}), ok, e) : {G.first_taken(_, 1n, u => None{}) == wanted(ok) : Maybe<&2, Nat>}
      first_w(ok)
    case Game.North{}:
      %Equal.sym(Bool, takes_it(ps, cs, me, i, Game.North{}), ok, e) : {G.first_taken(_, 1n, u => None{}) == wanted(ok) : Maybe<&2, Nat>}
      first_w(ok)
    case Game.West{}:
      %Equal.sym(Bool, takes_it(ps, cs, me, i, Game.West{}), ok, e) : {G.first_taken(_, 1n, u => None{}) == wanted(ok) : Maybe<&2, Nat>}
      first_w(ok)
    case Game.South{}:
      %Equal.sym(Bool, takes_it(ps, cs, me, i, Game.South{}), ok, e) : {G.first_taken(_, 1n, u => None{}) == wanted(ok) : Maybe<&2, Nat>}
      first_w(ok)

def due_eq(now: Bool, +ps: +List<G.Part>, +cs: +List<G.Cell>, +me: Nat, +i: Nat, +d: Game.Rot, +ok: Bool,
  +e: {takes_it(ps, cs, me, i, d) == ok : Bool}) ->
    {G.due(now, ps, cs, B.plain(me), G.only(1n, None{}), B.Way{i, d}) == wanted(now && ok) : Maybe<&2, Nat>}:
  match now:
    case True{}:
      wants_eq(ps, cs, me, i, d, ok, e)
    case False{}:
      {==}

def spot(+k: Nat, +i: Nat, +d: Game.Rot) -> G.Found:
  G.Found{k, i, d, 1n}

def found_eq(h: Bool, +k: Nat, +i: Nat, +d: Game.Rot, later: Unit -> Maybe<&2, G.Found>) ->
    {G.found(wanted(h), B.Way{i, d}, k, later) == Two.pick1(~G.Found, h, spot(k, i, d), later(Unit{})) : Maybe<&2, G.Found>}:
  match h:
    case True{}:
      {==}
    case False{}:
      {==}

def cong_pick(h: Bool, +x: G.Found, a: Maybe<&2, G.Found>, b: Maybe<&2, G.Found>, e: {a == b : Maybe<&2, G.Found>}) ->
    {Two.pick1(~G.Found, h, x, a) == Two.pick1(~G.Found, h, x, b) : Maybe<&2, G.Found>}:
  match h:
    case True{}:
      {==}
    case False{}:
      e

def seek2(+l0: Bool, +l1: Bool, +late: Bool, +turn: Nat, +ps: +List<G.Part>, +cs: +List<G.Cell>, +me: Nat, +i: Nat, +d: Game.Rot, +j: Nat, +c: Game.Rot,
  +o0: Bool, +o1: Bool, +e0: {takes_it(ps, cs, me, i, d) == o0 : Bool}, +e1: {takes_it(ps, cs, me, j, c) == o1 : Bool},
  +q0: {Nat.is_le(turn, 0n) == l0 : Bool}, +q1: {Nat.is_le(turn, 1n) == l1 : Bool}) ->
    {G.seek([B.Way{i, d}, B.Way{j, c}], 0n, turn, late, ps, cs, B.plain(me), G.only(1n, None{})) ==
     Two.pick1(~G.Found, Two.now(l0, late) && o0, spot(0n, i, d), Two.pick1(~G.Found, Two.now(l1, late) && o1, spot(1n, j, c), None{})) : Maybe<&2, G.Found>}:
  %q0 : {G.seek([B.Way{i, d}, B.Way{j, c}], 0n, turn, late, ps, cs, B.plain(me), G.only(1n, None{})) ==
     Two.pick1(~G.Found, Two.now(_, late) && o0, spot(0n, i, d), Two.pick1(~G.Found, Two.now(l1, late) && o1, spot(1n, j, c), None{})) : Maybe<&2, G.Found>}
  %q1 : {G.seek([B.Way{i, d}, B.Way{j, c}], 0n, turn, late, ps, cs, B.plain(me), G.only(1n, None{})) ==
     Two.pick1(~G.Found, Two.now(Nat.is_le(turn, 0n), late) && o0, spot(0n, i, d), Two.pick1(~G.Found, Two.now(_, late) && o1, spot(1n, j, c), None{})) : Maybe<&2, G.Found>}
  %Equal.sym(Maybe<&2, Nat>, G.due(Two.now(Nat.is_le(turn, 0n), late), ps, cs, B.plain(me), G.only(1n, None{}), B.Way{i, d}), wanted(Two.now(Nat.is_le(turn, 0n), late) && o0),
      due_eq(Two.now(Nat.is_le(turn, 0n), late), ps, cs, me, i, d, o0, e0)) :
    {G.found(_, B.Way{i, d}, 0n, u => G.seek([B.Way{j, c}], 1n, turn, late, ps, cs, B.plain(me), G.only(1n, None{}))) ==
     Two.pick1(~G.Found, Two.now(Nat.is_le(turn, 0n), late) && o0, spot(0n, i, d), Two.pick1(~G.Found, Two.now(Nat.is_le(turn, 1n), late) && o1, spot(1n, j, c), None{})) : Maybe<&2, G.Found>}
  Equal.trans(Maybe<&2, G.Found>,
    G.found(wanted(Two.now(Nat.is_le(turn, 0n), late) && o0), B.Way{i, d}, 0n, u => G.seek([B.Way{j, c}], 1n, turn, late, ps, cs, B.plain(me), G.only(1n, None{}))),
    Two.pick1(~G.Found, Two.now(Nat.is_le(turn, 0n), late) && o0, spot(0n, i, d), G.seek([B.Way{j, c}], 1n, turn, late, ps, cs, B.plain(me), G.only(1n, None{}))),
    Two.pick1(~G.Found, Two.now(Nat.is_le(turn, 0n), late) && o0, spot(0n, i, d), Two.pick1(~G.Found, Two.now(Nat.is_le(turn, 1n), late) && o1, spot(1n, j, c), None{})),
    found_eq(Two.now(Nat.is_le(turn, 0n), late) && o0, 0n, i, d, u => G.seek([B.Way{j, c}], 1n, turn, late, ps, cs, B.plain(me), G.only(1n, None{}))),
    cong_pick(Two.now(Nat.is_le(turn, 0n), late) && o0, spot(0n, i, d), G.seek([B.Way{j, c}], 1n, turn, late, ps, cs, B.plain(me), G.only(1n, None{})),
      Two.pick1(~G.Found, Two.now(Nat.is_le(turn, 1n), late) && o1, spot(1n, j, c), None{}),
      (%Equal.sym(Maybe<&2, Nat>, G.due(Two.now(Nat.is_le(turn, 1n), late), ps, cs, B.plain(me), G.only(1n, None{}), B.Way{j, c}), wanted(Two.now(Nat.is_le(turn, 1n), late) && o1),
          due_eq(Two.now(Nat.is_le(turn, 1n), late), ps, cs, me, j, c, o1, e1)) :
        {G.found(_, B.Way{j, c}, 1n, u => None{}) == Two.pick1(~G.Found, Two.now(Nat.is_le(turn, 1n), late) && o1, spot(1n, j, c), None{}) : Maybe<&2, G.Found>}
       found_eq(Two.now(Nat.is_le(turn, 1n), late) && o1, 1n, j, c, u => None{}))))

def early2(a: Bool, b: Bool, +turn: Nat, +ps: +List<G.Part>, +cs: +List<G.Cell>, +me: Nat, +i: Nat, +d: Game.Rot, +j: Nat, +c: Game.Rot, +x: G.Found, +y: G.Found) ->
    {G.or_early(Two.pick1(~G.Found, a, x, Two.pick1(~G.Found, b, y, None{})), [B.Way{i, d}, B.Way{j, c}], turn, ps, cs, B.plain(me), G.only(1n, None{})) ==
     Two.pick1(~G.Found, a, x, Two.pick1(~G.Found, b, y, G.seek([B.Way{i, d}, B.Way{j, c}], 0n, turn, False{}, ps, cs, B.plain(me), G.only(1n, None{})))) : Maybe<&2, G.Found>}:
  match a b:
    case True{} v:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

# The whole search over two neighbours, for any print whose answers are known.
def scan2(+turn: Nat, +ps: +List<G.Part>, +cs: +List<G.Cell>, +me: Nat, +i: Nat, +d: Game.Rot, +j: Nat, +c: Game.Rot,
  +o0: Bool, +o1: Bool, +e0: {takes_it(ps, cs, me, i, d) == o0 : Bool}, +e1: {takes_it(ps, cs, me, j, c) == o1 : Bool}) ->
    {G.scan([B.Way{i, d}, B.Way{j, c}], turn, ps, cs, B.plain(me), G.only(1n, None{})) ==
     Two.pick2(~G.Found, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), o0, o1, spot(0n, i, d), spot(1n, j, c)) : Maybe<&2, G.Found>}:
  +l0 = {Nat.is_le(turn, 0n) : Bool}
  +l1 = {Nat.is_le(turn, 1n) : Bool}
  +x = {spot(0n, i, d) : G.Found}
  +y = {spot(1n, j, c) : G.Found}
  %Equal.sym(Maybe<&2, G.Found>, G.seek([B.Way{i, d}, B.Way{j, c}], 0n, turn, True{}, ps, cs, B.plain(me), G.only(1n, None{})),
      Two.pick1(~G.Found, Two.now(l0, True{}) && o0, x, Two.pick1(~G.Found, Two.now(l1, True{}) && o1, y, None{})),
      seek2(l0, l1, True{}, turn, ps, cs, me, i, d, j, c, o0, o1, e0, e1, {==}, {==})) :
    {G.or_early(_, [B.Way{i, d}, B.Way{j, c}], turn, ps, cs, B.plain(me), G.only(1n, None{})) == Two.pick2(~G.Found, l0, l1, o0, o1, x, y) : Maybe<&2, G.Found>}
  %seek2(l0, l1, False{}, turn, ps, cs, me, i, d, j, c, o0, o1, e0, e1, {==}, {==}) :
    {G.or_early(Two.pick1(~G.Found, Two.now(l0, True{}) && o0, x, Two.pick1(~G.Found, Two.now(l1, True{}) && o1, y, None{})), [B.Way{i, d}, B.Way{j, c}], turn, ps, cs, B.plain(me), G.only(1n, None{})) ==
     Two.pick1(~G.Found, Two.now(l0, True{}) && o0, x, Two.pick1(~G.Found, Two.now(l1, True{}) && o1, y, _)) : Maybe<&2, G.Found>}
  early2(Two.now(l0, True{}) && o0, Two.now(l1, True{}) && o1, turn, ps, cs, me, i, d, j, c, x, y)

# Handing over at the place found: h0 and h1 say what happens at each of them.
def emit_pick(l0: Bool, l1: Bool, o0: Bool, o1: Bool, +x: G.Found, +y: G.Found, +a: G.Sent, +b: G.Sent,
  +ps: +List<G.Part>, +t: B.Tick, +me: Nat, +w: G.Work,
  h0: M.Yes(o0) -> {G.emit(Some{x}, ps, t, B.plain(me), w) == Some{a} : Maybe<&2, G.Sent>},
  h1: M.Yes(o1) -> {G.emit(Some{y}, ps, t, B.plain(me), w) == Some{b} : Maybe<&2, G.Sent>}) ->
    {G.emit(Two.pick2(~G.Found, l0, l1, o0, o1, x, y), ps, t, B.plain(me), w) ==
     Two.pick2(~G.Sent, l0, l1, o0, o1, a, b) : Maybe<&2, G.Sent>}:
  match l0 l1 o0 o1:
    case True{} True{} True{} True{}:
      h0({==})
    case True{} True{} True{} False{}:
      h0({==})
    case True{} True{} False{} True{}:
      h1({==})
    case True{} True{} False{} False{}:
      {==}
    case True{} False{} True{} True{}:
      h0({==})
    case True{} False{} True{} False{}:
      h0({==})
    case True{} False{} False{} True{}:
      h1({==})
    case True{} False{} False{} False{}:
      {==}
    case False{} True{} True{} True{}:
      h1({==})
    case False{} True{} True{} False{}:
      h0({==})
    case False{} True{} False{} True{}:
      h1({==})
    case False{} True{} False{} False{}:
      {==}
    case False{} False{} True{} True{}:
      h0({==})
    case False{} False{} True{} False{}:
      h0({==})
    case False{} False{} False{} True{}:
      h1({==})
    case False{} False{} False{} False{}:
      {==}

def ok_sorter(open: Bool, bo: Two.Pos, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er: {U32.is_le(M.gap(), lo) == open : Bool}, +g: U32, +fu: U32, +e1: Bool, +e2: Bool) ->
    {takes_it(parts(g, fu, e1, e2), cells(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), 0n, 2n, Game.North{}) == Two.can(open, bo) : Bool}:
  match open bo:
    case True{} Two.P0{}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {B.going(B.split(Game.East{}, G.taken(G.belt_in(_ && True{}, load(1n, Two.P0{}), 1n, 0, lo)), Game.West{}, False{}, Game.North{}, False{})) == True{} : Bool}
      {==}
    case True{} Two.P1{+p}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {B.going(B.split(Game.East{}, G.taken(G.belt_in(_ && True{}, load(1n, Two.P1{p}), 1n, 0, lo)), Game.West{}, False{}, Game.North{}, False{})) == True{} : Bool}
      {==}
    case True{} Two.P2{+p, +q}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {B.going(B.split(Game.East{}, G.taken(G.belt_in(_ && True{}, load(1n, Two.P2{p, q}), 1n, 0, lo)), Game.West{}, False{}, Game.North{}, False{})) == True{} : Bool}
      {==}
    case True{} Two.P3{+p, +q, +r}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {B.going(B.split(Game.East{}, G.taken(G.belt_in(_ && True{}, load(1n, Two.P3{p, q, r}), 1n, 0, lo)), Game.West{}, False{}, Game.North{}, False{})) == False{} : Bool}
      {==}
    case False{} Two.P0{}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), False{}, er) : {B.going(B.split(Game.East{}, G.taken(G.belt_in(_ && True{}, load(1n, Two.P0{}), 1n, 0, lo)), Game.West{}, False{}, Game.North{}, False{})) == False{} : Bool}
      {==}
    case False{} Two.P1{+p}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), False{}, er) : {B.going(B.split(Game.East{}, G.taken(G.belt_in(_ && True{}, load(1n, Two.P1{p}), 1n, 0, lo)), Game.West{}, False{}, Game.North{}, False{})) == False{} : Bool}
      {==}
    case False{} Two.P2{+p, +q}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), False{}, er) : {B.going(B.split(Game.East{}, G.taken(G.belt_in(_ && True{}, load(1n, Two.P2{p, q}), 1n, 0, lo)), Game.West{}, False{}, Game.North{}, False{})) == False{} : Bool}
      {==}
    case False{} Two.P3{+p, +q, +r}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), False{}, er) : {B.going(B.split(Game.East{}, G.taken(G.belt_in(_ && True{}, load(1n, Two.P3{p, q, r}), 1n, 0, lo)), Game.West{}, False{}, Game.North{}, False{})) == False{} : Bool}
      {==}

# The sorter hands a silicon on (n: what is left of the model's fuel).
def exit_sorter(+k: B.Pick, +n: Nat, +from: B.From, +dir: Game.Rot, +f: Bool, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +w: G.Work) -> G.Work:
  +v = G.flip(Some{2n}, k, B.Sides{f, False{}, False{}, False{}}, w)
  G.hand(n, parts(g, fu, e1, e2), t, B.target(B.Four{Some{3n}, Some{4n}, Some{6n}, Some{0n}}, k), G.part_at(parts(g, fu, e1, e2), B.target(B.Four{Some{3n}, Some{4n}, Some{6n}, Some{0n}}, k)), G.cell_at(G.cells_of(v), B.target(B.Four{Some{3n}, Some{4n}, Some{6n}, Some{0n}}, k)),
    B.heading(k, dir), from, 1n, v)

def go_sorter(open: Bool, bo: Two.Pos, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er: {U32.is_le(M.gap(), lo) == open : Bool}, yes: M.Yes(Two.can(open, bo)), +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.hand(3n, parts(g, fu, e1, e2), t, Some{2n}, G.part_at(parts(g, fu, e1, e2), Some{2n}), G.cell_at(cells(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{2n}), Game.North{}, B.plain(0n), 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) ==
     work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : G.Work}:
  match open bo:
    case True{} Two.P0{}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {exit_sorter(B.split(Game.East{}, G.taken(G.belt_in(_ && True{}, load(1n, Two.P0{}), 1n, 0, lo)), Game.West{}, False{}, Game.North{}, False{}), 2n, B.onward(Some{2n}, B.Sort{}, B.plain(0n)), Game.North{}, f, g, fu, e1, e2, t, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P0{}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(Two.P0{}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : G.Work}
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {G.stored(G.belt_in(_ && True{}, load(1n, Two.P0{}), 1n, 0, lo), Nat.is_eq(no, 60n), Some{3n}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P0{}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(Two.P0{}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : G.Work}
      {==}
    case True{} Two.P1{+p}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {exit_sorter(B.split(Game.East{}, G.taken(G.belt_in(_ && True{}, load(1n, Two.P1{p}), 1n, 0, lo)), Game.West{}, False{}, Game.North{}, False{}), 2n, B.onward(Some{2n}, B.Sort{}, B.plain(0n)), Game.North{}, f, g, fu, e1, e2, t, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P1{p}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(Two.P1{p}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : G.Work}
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {G.stored(G.belt_in(_ && True{}, load(1n, Two.P1{p}), 1n, 0, lo), Nat.is_eq(no, 60n), Some{3n}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P1{p}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(Two.P1{p}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : G.Work}
      {==}
    case True{} Two.P2{+p, +q}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {exit_sorter(B.split(Game.East{}, G.taken(G.belt_in(_ && True{}, load(1n, Two.P2{p, q}), 1n, 0, lo)), Game.West{}, False{}, Game.North{}, False{}), 2n, B.onward(Some{2n}, B.Sort{}, B.plain(0n)), Game.North{}, f, g, fu, e1, e2, t, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P2{p, q}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(Two.P2{p, q}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : G.Work}
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {G.stored(G.belt_in(_ && True{}, load(1n, Two.P2{p, q}), 1n, 0, lo), Nat.is_eq(no, 60n), Some{3n}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P2{p, q}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(Two.P2{p, q}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : G.Work}
      {==}
    case True{} Two.P3{+p, +q, +r}:
      Empty.absurd({G.hand(3n, parts(g, fu, e1, e2), t, Some{2n}, G.part_at(parts(g, fu, e1, e2), Some{2n}), G.cell_at(cells(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P3{p, q, r}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{2n}), Game.North{}, B.plain(0n), 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P3{p, q, r}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(Two.P3{p, q, r}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : G.Work}, M.clash(yes))
    case False{} Two.P0{}:
      Empty.absurd({G.hand(3n, parts(g, fu, e1, e2), t, Some{2n}, G.part_at(parts(g, fu, e1, e2), Some{2n}), G.cell_at(cells(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P0{}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{2n}), Game.North{}, B.plain(0n), 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P0{}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(Two.P0{}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : G.Work}, M.clash(yes))
    case False{} Two.P1{+p}:
      Empty.absurd({G.hand(3n, parts(g, fu, e1, e2), t, Some{2n}, G.part_at(parts(g, fu, e1, e2), Some{2n}), G.cell_at(cells(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P1{p}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{2n}), Game.North{}, B.plain(0n), 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P1{p}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(Two.P1{p}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : G.Work}, M.clash(yes))
    case False{} Two.P2{+p, +q}:
      Empty.absurd({G.hand(3n, parts(g, fu, e1, e2), t, Some{2n}, G.part_at(parts(g, fu, e1, e2), Some{2n}), G.cell_at(cells(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P2{p, q}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{2n}), Game.North{}, B.plain(0n), 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P2{p, q}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(Two.P2{p, q}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : G.Work}, M.clash(yes))
    case False{} Two.P3{+p, +q, +r}:
      Empty.absurd({G.hand(3n, parts(g, fu, e1, e2), t, Some{2n}, G.part_at(parts(g, fu, e1, e2), Some{2n}), G.cell_at(cells(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P3{p, q, r}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{2n}), Game.North{}, B.plain(0n), 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P3{p, q, r}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(Two.P3{p, q, r}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : G.Work}, M.clash(yes))

def ok_side(open: Bool, bo: Two.Pos, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er: {U32.is_lt(M.side_gap(), lo) == open : Bool}, +g: U32, +fu: U32, +e1: Bool, +e2: Bool) ->
    {takes_it(parts(g, fu, e1, e2), cells(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), 0n, 3n, Game.North{}) == Two.can(open, bo) : Bool}:
  match open bo:
    case True{} Two.P0{}:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), lo), True{}, er) : {G.taken(G.belt_in(_ && True{}, load(1n, Two.P0{}), 1n, M.middle(), lo)) == True{} : Bool}
      {==}
    case True{} Two.P1{+p}:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), lo), True{}, er) : {G.taken(G.belt_in(_ && True{}, load(1n, Two.P1{p}), 1n, M.middle(), lo)) == True{} : Bool}
      {==}
    case True{} Two.P2{+p, +q}:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), lo), True{}, er) : {G.taken(G.belt_in(_ && True{}, load(1n, Two.P2{p, q}), 1n, M.middle(), lo)) == True{} : Bool}
      {==}
    case True{} Two.P3{+p, +q, +r}:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), lo), True{}, er) : {G.taken(G.belt_in(_ && True{}, load(1n, Two.P3{p, q, r}), 1n, M.middle(), lo)) == False{} : Bool}
      {==}
    case False{} Two.P0{}:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), lo), False{}, er) : {G.taken(G.belt_in(_ && True{}, load(1n, Two.P0{}), 1n, M.middle(), lo)) == False{} : Bool}
      {==}
    case False{} Two.P1{+p}:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), lo), False{}, er) : {G.taken(G.belt_in(_ && True{}, load(1n, Two.P1{p}), 1n, M.middle(), lo)) == False{} : Bool}
      {==}
    case False{} Two.P2{+p, +q}:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), lo), False{}, er) : {G.taken(G.belt_in(_ && True{}, load(1n, Two.P2{p, q}), 1n, M.middle(), lo)) == False{} : Bool}
      {==}
    case False{} Two.P3{+p, +q, +r}:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), lo), False{}, er) : {G.taken(G.belt_in(_ && True{}, load(1n, Two.P3{p, q, r}), 1n, M.middle(), lo)) == False{} : Bool}
      {==}

def go_side(open: Bool, bo: Two.Pos, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er: {U32.is_lt(M.side_gap(), lo) == open : Bool}, yes: M.Yes(Two.can(open, bo)), +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.hand(3n, parts(g, fu, e1, e2), t, Some{3n}, G.part_at(parts(g, fu, e1, e2), Some{3n}), G.cell_at(cells(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{3n}), Game.North{}, B.plain(0n), 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) ==
     work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(bo, M.middle()), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : G.Work}:
  match open bo:
    case True{} Two.P0{}:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), lo), True{}, er) : {G.stored(G.belt_in(_ && True{}, load(1n, Two.P0{}), 1n, M.middle(), lo), Nat.is_eq(no, 60n), Some{3n}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P0{}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(Two.P0{}, M.middle()), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : G.Work}
      {==}
    case True{} Two.P1{+p}:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), lo), True{}, er) : {G.stored(G.belt_in(_ && True{}, load(1n, Two.P1{p}), 1n, M.middle(), lo), Nat.is_eq(no, 60n), Some{3n}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P1{p}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(Two.P1{p}, M.middle()), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : G.Work}
      {==}
    case True{} Two.P2{+p, +q}:
      %Equal.sym(Bool, U32.is_lt(M.side_gap(), lo), True{}, er) : {G.stored(G.belt_in(_ && True{}, load(1n, Two.P2{p, q}), 1n, M.middle(), lo), Nat.is_eq(no, 60n), Some{3n}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P2{p, q}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(Two.P2{p, q}, M.middle()), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : G.Work}
      {==}
    case True{} Two.P3{+p, +q, +r}:
      Empty.absurd({G.hand(3n, parts(g, fu, e1, e2), t, Some{3n}, G.part_at(parts(g, fu, e1, e2), Some{3n}), G.cell_at(cells(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P3{p, q, r}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{3n}), Game.North{}, B.plain(0n), 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P3{p, q, r}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(Two.P3{p, q, r}, M.middle()), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : G.Work}, M.clash(yes))
    case False{} Two.P0{}:
      Empty.absurd({G.hand(3n, parts(g, fu, e1, e2), t, Some{3n}, G.part_at(parts(g, fu, e1, e2), Some{3n}), G.cell_at(cells(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P0{}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{3n}), Game.North{}, B.plain(0n), 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P0{}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(Two.P0{}, M.middle()), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : G.Work}, M.clash(yes))
    case False{} Two.P1{+p}:
      Empty.absurd({G.hand(3n, parts(g, fu, e1, e2), t, Some{3n}, G.part_at(parts(g, fu, e1, e2), Some{3n}), G.cell_at(cells(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P1{p}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{3n}), Game.North{}, B.plain(0n), 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P1{p}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(Two.P1{p}, M.middle()), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : G.Work}, M.clash(yes))
    case False{} Two.P2{+p, +q}:
      Empty.absurd({G.hand(3n, parts(g, fu, e1, e2), t, Some{3n}, G.part_at(parts(g, fu, e1, e2), Some{3n}), G.cell_at(cells(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P2{p, q}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{3n}), Game.North{}, B.plain(0n), 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P2{p, q}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(Two.P2{p, q}, M.middle()), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : G.Work}, M.clash(yes))
    case False{} Two.P3{+p, +q, +r}:
      Empty.absurd({G.hand(3n, parts(g, fu, e1, e2), t, Some{3n}, G.part_at(parts(g, fu, e1, e2), Some{3n}), G.cell_at(cells(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P3{p, q, r}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{3n}), Game.North{}, B.plain(0n), 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P3{p, q, r}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(Two.P3{p, q, r}, M.middle()), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : G.Work}, M.clash(yes))

def ok_both(open: Bool, bo: Two.Pos, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er: {U32.is_le(M.gap(), lo) == open : Bool}, +g: U32, +fu: U32, +e1: Bool, +e2: Bool) ->
    {takes_it(parts(g, fu, e1, e2), cells(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), 1n, 4n, Game.South{}) == Two.can(open, bo) : Bool}:
  match open bo:
    case True{} Two.P0{}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {B.going(B.or_front(B.Stay{}, B.going(B.split(Game.West{}, False{}, Game.East{}, G.taken(G.belt_in(_ && True{}, load(1n, Two.P0{}), 1n, 0, lo)), Game.South{}, False{})), Game.South{})) == True{} : Bool}
      {==}
    case True{} Two.P1{+p}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {B.going(B.or_front(B.Stay{}, B.going(B.split(Game.West{}, False{}, Game.East{}, G.taken(G.belt_in(_ && True{}, load(1n, Two.P1{p}), 1n, 0, lo)), Game.South{}, False{})), Game.South{})) == True{} : Bool}
      {==}
    case True{} Two.P2{+p, +q}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {B.going(B.or_front(B.Stay{}, B.going(B.split(Game.West{}, False{}, Game.East{}, G.taken(G.belt_in(_ && True{}, load(1n, Two.P2{p, q}), 1n, 0, lo)), Game.South{}, False{})), Game.South{})) == True{} : Bool}
      {==}
    case True{} Two.P3{+p, +q, +r}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {B.going(B.or_front(B.Stay{}, B.going(B.split(Game.West{}, False{}, Game.East{}, G.taken(G.belt_in(_ && True{}, load(1n, Two.P3{p, q, r}), 1n, 0, lo)), Game.South{}, False{})), Game.South{})) == False{} : Bool}
      {==}
    case False{} Two.P0{}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), False{}, er) : {B.going(B.or_front(B.Stay{}, B.going(B.split(Game.West{}, False{}, Game.East{}, G.taken(G.belt_in(_ && True{}, load(1n, Two.P0{}), 1n, 0, lo)), Game.South{}, False{})), Game.South{})) == False{} : Bool}
      {==}
    case False{} Two.P1{+p}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), False{}, er) : {B.going(B.or_front(B.Stay{}, B.going(B.split(Game.West{}, False{}, Game.East{}, G.taken(G.belt_in(_ && True{}, load(1n, Two.P1{p}), 1n, 0, lo)), Game.South{}, False{})), Game.South{})) == False{} : Bool}
      {==}
    case False{} Two.P2{+p, +q}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), False{}, er) : {B.going(B.or_front(B.Stay{}, B.going(B.split(Game.West{}, False{}, Game.East{}, G.taken(G.belt_in(_ && True{}, load(1n, Two.P2{p, q}), 1n, 0, lo)), Game.South{}, False{})), Game.South{})) == False{} : Bool}
      {==}
    case False{} Two.P3{+p, +q, +r}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), False{}, er) : {B.going(B.or_front(B.Stay{}, B.going(B.split(Game.West{}, False{}, Game.East{}, G.taken(G.belt_in(_ && True{}, load(1n, Two.P3{p, q, r}), 1n, 0, lo)), Game.South{}, False{})), Game.South{})) == False{} : Bool}
      {==}

# The inverted sorter hands a silicon on to the sorter.
def exit_both(+k: B.Pick, +h: Bool, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +w: G.Work) -> G.Work:
  +v = G.flip(Some{4n}, k, B.Sides{h, False{}, False{}, False{}}, w)
  G.hand(2n, parts(g, fu, e1, e2), t, B.target(B.Four{Some{5n}, Some{1n}, Some{7n}, Some{2n}}, k), G.part_at(parts(g, fu, e1, e2), B.target(B.Four{Some{5n}, Some{1n}, Some{7n}, Some{2n}}, k)), G.cell_at(G.cells_of(v), B.target(B.Four{Some{5n}, Some{1n}, Some{7n}, Some{2n}}, k)),
    B.heading(k, Game.South{}), B.onward(Some{4n}, B.Invert{}, B.plain(1n)), 1n, v)

def go_both(open: Bool, bo: Two.Pos, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er: {U32.is_le(M.gap(), lo) == open : Bool}, yes: M.Yes(Two.can(open, bo)), +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.hand(3n, parts(g, fu, e1, e2), t, Some{4n}, G.part_at(parts(g, fu, e1, e2), Some{4n}), G.cell_at(cells(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{4n}), Game.South{}, B.plain(1n), 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) ==
     work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : G.Work}:
  match open bo:
    case True{} Two.P0{}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {exit_both(B.or_front(B.Stay{}, B.going(B.split(Game.West{}, False{}, Game.East{}, G.taken(G.belt_in(_ && True{}, load(1n, Two.P0{}), 1n, 0, lo)), Game.South{}, False{})), Game.South{}), h, g, fu, e1, e2, t, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P0{}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(Two.P0{}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : G.Work}
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {exit_sorter(B.split(Game.West{}, False{}, Game.East{}, G.taken(G.belt_in(_ && True{}, load(1n, Two.P0{}), 1n, 0, lo)), Game.South{}, False{}), 1n, B.onward(Some{2n}, B.Sort{}, B.onward(Some{4n}, B.Invert{}, B.plain(1n))), Game.South{}, f, g, fu, e1, e2, t, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P0{}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(Two.P0{}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : G.Work}
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {G.stored(G.belt_in(_ && True{}, load(1n, Two.P0{}), 1n, 0, lo), Nat.is_eq(no, 60n), Some{3n}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P0{}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(Two.P0{}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : G.Work}
      {==}
    case True{} Two.P1{+p}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {exit_both(B.or_front(B.Stay{}, B.going(B.split(Game.West{}, False{}, Game.East{}, G.taken(G.belt_in(_ && True{}, load(1n, Two.P1{p}), 1n, 0, lo)), Game.South{}, False{})), Game.South{}), h, g, fu, e1, e2, t, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P1{p}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(Two.P1{p}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : G.Work}
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {exit_sorter(B.split(Game.West{}, False{}, Game.East{}, G.taken(G.belt_in(_ && True{}, load(1n, Two.P1{p}), 1n, 0, lo)), Game.South{}, False{}), 1n, B.onward(Some{2n}, B.Sort{}, B.onward(Some{4n}, B.Invert{}, B.plain(1n))), Game.South{}, f, g, fu, e1, e2, t, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P1{p}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(Two.P1{p}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : G.Work}
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {G.stored(G.belt_in(_ && True{}, load(1n, Two.P1{p}), 1n, 0, lo), Nat.is_eq(no, 60n), Some{3n}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P1{p}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(Two.P1{p}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : G.Work}
      {==}
    case True{} Two.P2{+p, +q}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {exit_both(B.or_front(B.Stay{}, B.going(B.split(Game.West{}, False{}, Game.East{}, G.taken(G.belt_in(_ && True{}, load(1n, Two.P2{p, q}), 1n, 0, lo)), Game.South{}, False{})), Game.South{}), h, g, fu, e1, e2, t, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P2{p, q}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(Two.P2{p, q}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : G.Work}
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {exit_sorter(B.split(Game.West{}, False{}, Game.East{}, G.taken(G.belt_in(_ && True{}, load(1n, Two.P2{p, q}), 1n, 0, lo)), Game.South{}, False{}), 1n, B.onward(Some{2n}, B.Sort{}, B.onward(Some{4n}, B.Invert{}, B.plain(1n))), Game.South{}, f, g, fu, e1, e2, t, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P2{p, q}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(Two.P2{p, q}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : G.Work}
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {G.stored(G.belt_in(_ && True{}, load(1n, Two.P2{p, q}), 1n, 0, lo), Nat.is_eq(no, 60n), Some{3n}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P2{p, q}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(Two.P2{p, q}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : G.Work}
      {==}
    case True{} Two.P3{+p, +q, +r}:
      Empty.absurd({G.hand(3n, parts(g, fu, e1, e2), t, Some{4n}, G.part_at(parts(g, fu, e1, e2), Some{4n}), G.cell_at(cells(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P3{p, q, r}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{4n}), Game.South{}, B.plain(1n), 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P3{p, q, r}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(Two.P3{p, q, r}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : G.Work}, M.clash(yes))
    case False{} Two.P0{}:
      Empty.absurd({G.hand(3n, parts(g, fu, e1, e2), t, Some{4n}, G.part_at(parts(g, fu, e1, e2), Some{4n}), G.cell_at(cells(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P0{}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{4n}), Game.South{}, B.plain(1n), 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P0{}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(Two.P0{}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : G.Work}, M.clash(yes))
    case False{} Two.P1{+p}:
      Empty.absurd({G.hand(3n, parts(g, fu, e1, e2), t, Some{4n}, G.part_at(parts(g, fu, e1, e2), Some{4n}), G.cell_at(cells(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P1{p}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{4n}), Game.South{}, B.plain(1n), 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P1{p}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(Two.P1{p}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : G.Work}, M.clash(yes))
    case False{} Two.P2{+p, +q}:
      Empty.absurd({G.hand(3n, parts(g, fu, e1, e2), t, Some{4n}, G.part_at(parts(g, fu, e1, e2), Some{4n}), G.cell_at(cells(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P2{p, q}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{4n}), Game.South{}, B.plain(1n), 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P2{p, q}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(Two.P2{p, q}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : G.Work}, M.clash(yes))
    case False{} Two.P3{+p, +q, +r}:
      Empty.absurd({G.hand(3n, parts(g, fu, e1, e2), t, Some{4n}, G.part_at(parts(g, fu, e1, e2), Some{4n}), G.cell_at(cells(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P3{p, q, r}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{4n}), Game.South{}, B.plain(1n), 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.P3{p, q, r}, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(Two.P3{p, q, r}, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost) : G.Work}, M.clash(yes))

# ---- A smelter offers a silicon ----

def sentm(x: Maybe<&2, Two.Hit>, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> Maybe<&2, G.Sent>:
  match x:
    case None{}:
      None{}
    case Some{Two.Hit{k, y}}:
      Some{G.Sent{k, 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(bo, y), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}}

def sent_pick(l0: Bool, l1: Bool, o0: Bool, o1: Bool, +y0: U32, +y1: U32, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {Two.pick2(~G.Sent, l0, l1, o0, o1, G.Sent{1n, 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(bo, y0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}, G.Sent{2n, 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(bo, y1), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}) ==
     sentm(Two.pick2(~Two.Hit, l0, l1, o0, o1, Two.Hit{1n, y0}, Two.Hit{2n, y1}), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Sent>}:
  match l0 l1 o0 o1:
    case True{} True{} True{} True{}:
      {==}
    case True{} True{} True{} False{}:
      {==}
    case True{} True{} False{} True{}:
      {==}
    case True{} True{} False{} False{}:
      {==}
    case True{} False{} True{} True{}:
      {==}
    case True{} False{} True{} False{}:
      {==}
    case True{} False{} False{} True{}:
      {==}
    case True{} False{} False{} False{}:
      {==}
    case False{} True{} True{} True{}:
      {==}
    case False{} True{} True{} False{}:
      {==}
    case False{} True{} False{} True{}:
      {==}
    case False{} True{} False{} False{}:
      {==}
    case False{} False{} True{} True{}:
      {==}
    case False{} False{} True{} False{}:
      {==}
    case False{} False{} False{} True{}:
      {==}
    case False{} False{} False{} False{}:
      {==}

def unload1(e1: Bool, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +turn: Nat, +g: U32, +fu: U32, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.unload(parts(g, fu, e1, e2), t, 0n, Two.near1(e1), turn, G.only(1n, None{}), work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) ==
     sentm(Two.choose(False{}, e1, turn, Two.can(U32.is_le(M.gap(), lo), bo), Two.can(U32.is_lt(M.side_gap(), lo), bo)), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Sent>}:
  match e1:
    case False{}:
      %Equal.sym(Maybe<&2, G.Found>, G.scan([B.Way{2n, Game.North{}}, B.Way{3n, Game.North{}}], turn, parts(g, fu, False{}, e2), cells(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), B.plain(0n), G.only(1n, None{})), Two.pick2(~G.Found, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), Two.can(U32.is_le(M.gap(), lo), bo), Two.can(U32.is_lt(M.side_gap(), lo), bo), spot(0n, 2n, Game.North{}), spot(1n, 3n, Game.North{})),
          scan2(turn, parts(g, fu, False{}, e2), cells(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), 0n, 2n, Game.North{}, 3n, Game.North{}, Two.can(U32.is_le(M.gap(), lo), bo), Two.can(U32.is_lt(M.side_gap(), lo), bo), ok_sorter(U32.is_le(M.gap(), lo), bo, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, {==}, g, fu, False{}, e2), ok_side(U32.is_lt(M.side_gap(), lo), bo, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, {==}, g, fu, False{}, e2))) :
        {G.emit(_, parts(g, fu, False{}, e2), t, B.plain(0n), work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == sentm(Two.pick2(~Two.Hit, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), Two.can(U32.is_le(M.gap(), lo), bo), Two.can(U32.is_lt(M.side_gap(), lo), bo), Two.Hit{1n, 0}, Two.Hit{2n, M.middle()}), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Sent>}
      %Equal.sym(Maybe<&2, G.Sent>, G.emit(Two.pick2(~G.Found, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), Two.can(U32.is_le(M.gap(), lo), bo), Two.can(U32.is_lt(M.side_gap(), lo), bo), spot(0n, 2n, Game.North{}), spot(1n, 3n, Game.North{})), parts(g, fu, False{}, e2), t, B.plain(0n), work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), Two.pick2(~G.Sent, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), Two.can(U32.is_le(M.gap(), lo), bo), Two.can(U32.is_lt(M.side_gap(), lo), bo), G.Sent{1n, 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}, G.Sent{2n, 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(bo, M.middle()), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}),
          emit_pick(Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), Two.can(U32.is_le(M.gap(), lo), bo), Two.can(U32.is_lt(M.side_gap(), lo), bo), spot(0n, 2n, Game.North{}), spot(1n, 3n, Game.North{}), G.Sent{1n, 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}, G.Sent{2n, 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(bo, M.middle()), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}, parts(g, fu, False{}, e2), t, 0n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost),
          yes => (%Equal.sym(G.Work, G.hand(3n, parts(g, fu, False{}, e2), t, Some{2n}, G.part_at(parts(g, fu, False{}, e2), Some{2n}), G.cell_at(cells(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{2n}), Game.North{}, B.plain(0n), 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost), go_sorter(U32.is_le(M.gap(), lo), bo, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, {==}, yes, g, fu, False{}, e2, t, done, todo, sold, lost)) :
           {Some{G.Sent{1n, 1n, _}} == Some{G.Sent{1n, 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}} : Maybe<&2, G.Sent>} {==}),
          yes => (%Equal.sym(G.Work, G.hand(3n, parts(g, fu, False{}, e2), t, Some{3n}, G.part_at(parts(g, fu, False{}, e2), Some{3n}), G.cell_at(cells(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{3n}), Game.North{}, B.plain(0n), 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(bo, M.middle()), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost), go_side(U32.is_lt(M.side_gap(), lo), bo, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, {==}, yes, g, fu, False{}, e2, t, done, todo, sold, lost)) :
           {Some{G.Sent{2n, 1n, _}} == Some{G.Sent{2n, 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(bo, M.middle()), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}} : Maybe<&2, G.Sent>} {==}))) :
        {_ == sentm(Two.pick2(~Two.Hit, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), Two.can(U32.is_le(M.gap(), lo), bo), Two.can(U32.is_lt(M.side_gap(), lo), bo), Two.Hit{1n, 0}, Two.Hit{2n, M.middle()}), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Sent>}
      sent_pick(Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), Two.can(U32.is_le(M.gap(), lo), bo), Two.can(U32.is_lt(M.side_gap(), lo), bo), 0, M.middle(), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost)
    case True{}:
      %Equal.sym(Maybe<&2, G.Found>, G.scan([B.Way{3n, Game.North{}}, B.Way{2n, Game.North{}}], turn, parts(g, fu, True{}, e2), cells(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), B.plain(0n), G.only(1n, None{})), Two.pick2(~G.Found, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), Two.can(U32.is_lt(M.side_gap(), lo), bo), Two.can(U32.is_le(M.gap(), lo), bo), spot(0n, 3n, Game.North{}), spot(1n, 2n, Game.North{})),
          scan2(turn, parts(g, fu, True{}, e2), cells(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), 0n, 3n, Game.North{}, 2n, Game.North{}, Two.can(U32.is_lt(M.side_gap(), lo), bo), Two.can(U32.is_le(M.gap(), lo), bo), ok_side(U32.is_lt(M.side_gap(), lo), bo, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, {==}, g, fu, True{}, e2), ok_sorter(U32.is_le(M.gap(), lo), bo, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, {==}, g, fu, True{}, e2))) :
        {G.emit(_, parts(g, fu, True{}, e2), t, B.plain(0n), work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == sentm(Two.pick2(~Two.Hit, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), Two.can(U32.is_lt(M.side_gap(), lo), bo), Two.can(U32.is_le(M.gap(), lo), bo), Two.Hit{1n, M.middle()}, Two.Hit{2n, 0}), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Sent>}
      %Equal.sym(Maybe<&2, G.Sent>, G.emit(Two.pick2(~G.Found, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), Two.can(U32.is_lt(M.side_gap(), lo), bo), Two.can(U32.is_le(M.gap(), lo), bo), spot(0n, 3n, Game.North{}), spot(1n, 2n, Game.North{})), parts(g, fu, True{}, e2), t, B.plain(0n), work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), Two.pick2(~G.Sent, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), Two.can(U32.is_lt(M.side_gap(), lo), bo), Two.can(U32.is_le(M.gap(), lo), bo), G.Sent{1n, 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(bo, M.middle()), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}, G.Sent{2n, 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}),
          emit_pick(Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), Two.can(U32.is_lt(M.side_gap(), lo), bo), Two.can(U32.is_le(M.gap(), lo), bo), spot(0n, 3n, Game.North{}), spot(1n, 2n, Game.North{}), G.Sent{1n, 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(bo, M.middle()), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}, G.Sent{2n, 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}, parts(g, fu, True{}, e2), t, 0n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost),
          yes => (%Equal.sym(G.Work, G.hand(3n, parts(g, fu, True{}, e2), t, Some{3n}, G.part_at(parts(g, fu, True{}, e2), Some{3n}), G.cell_at(cells(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{3n}), Game.North{}, B.plain(0n), 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(bo, M.middle()), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost), go_side(U32.is_lt(M.side_gap(), lo), bo, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, {==}, yes, g, fu, True{}, e2, t, done, todo, sold, lost)) :
           {Some{G.Sent{1n, 1n, _}} == Some{G.Sent{1n, 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(bo, M.middle()), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}} : Maybe<&2, G.Sent>} {==}),
          yes => (%Equal.sym(G.Work, G.hand(3n, parts(g, fu, True{}, e2), t, Some{2n}, G.part_at(parts(g, fu, True{}, e2), Some{2n}), G.cell_at(cells(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{2n}), Game.North{}, B.plain(0n), 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost), go_sorter(U32.is_le(M.gap(), lo), bo, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, {==}, yes, g, fu, True{}, e2, t, done, todo, sold, lost)) :
           {Some{G.Sent{2n, 1n, _}} == Some{G.Sent{2n, 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}} : Maybe<&2, G.Sent>} {==}))) :
        {_ == sentm(Two.pick2(~Two.Hit, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), Two.can(U32.is_lt(M.side_gap(), lo), bo), Two.can(U32.is_le(M.gap(), lo), bo), Two.Hit{1n, M.middle()}, Two.Hit{2n, 0}), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Sent>}
      sent_pick(Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), Two.can(U32.is_lt(M.side_gap(), lo), bo), Two.can(U32.is_le(M.gap(), lo), bo), M.middle(), 0, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost)

def unload2(e2: Bool, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +turn: Nat, +g: U32, +fu: U32, +e1: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.unload(parts(g, fu, e1, e2), t, 1n, Two.near2(e2), turn, G.only(1n, None{}), work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) ==
     sentm(Two.choose(True{}, e2, turn, Two.can(U32.is_le(M.gap(), lo), bo), Two.can(U32.is_lt(M.side_gap(), lo), bo)), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Sent>}:
  match e2:
    case False{}:
      %Equal.sym(Maybe<&2, G.Found>, G.scan([B.Way{4n, Game.South{}}, B.Way{5n, Game.South{}}], turn, parts(g, fu, e1, False{}), cells(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), B.plain(1n), G.only(1n, None{})), Two.pick2(~G.Found, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), Two.can(U32.is_le(M.gap(), lo), bo), False{}, spot(0n, 4n, Game.South{}), spot(1n, 5n, Game.South{})),
          scan2(turn, parts(g, fu, e1, False{}), cells(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), 1n, 4n, Game.South{}, 5n, Game.South{}, Two.can(U32.is_le(M.gap(), lo), bo), False{}, ok_both(U32.is_le(M.gap(), lo), bo, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, {==}, g, fu, e1, False{}), {==})) :
        {G.emit(_, parts(g, fu, e1, False{}), t, B.plain(1n), work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == sentm(Two.pick2(~Two.Hit, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), Two.can(U32.is_le(M.gap(), lo), bo), False{}, Two.Hit{1n, 0}, Two.Hit{2n, 0}), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Sent>}
      %Equal.sym(Maybe<&2, G.Sent>, G.emit(Two.pick2(~G.Found, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), Two.can(U32.is_le(M.gap(), lo), bo), False{}, spot(0n, 4n, Game.South{}), spot(1n, 5n, Game.South{})), parts(g, fu, e1, False{}), t, B.plain(1n), work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), Two.pick2(~G.Sent, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), Two.can(U32.is_le(M.gap(), lo), bo), False{}, G.Sent{1n, 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}, G.Sent{2n, 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}),
          emit_pick(Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), Two.can(U32.is_le(M.gap(), lo), bo), False{}, spot(0n, 4n, Game.South{}), spot(1n, 5n, Game.South{}), G.Sent{1n, 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}, G.Sent{2n, 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}, parts(g, fu, e1, False{}), t, 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost),
          yes => (%Equal.sym(G.Work, G.hand(3n, parts(g, fu, e1, False{}), t, Some{4n}, G.part_at(parts(g, fu, e1, False{}), Some{4n}), G.cell_at(cells(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{4n}), Game.South{}, B.plain(1n), 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost), go_both(U32.is_le(M.gap(), lo), bo, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, {==}, yes, g, fu, e1, False{}, t, done, todo, sold, lost)) :
           {Some{G.Sent{1n, 1n, _}} == Some{G.Sent{1n, 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}} : Maybe<&2, G.Sent>} {==}),
          yes => Empty.absurd({G.emit(Some{spot(1n, 5n, Game.South{})}, parts(g, fu, e1, False{}), t, B.plain(1n), work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == Some{G.Sent{2n, 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}} : Maybe<&2, G.Sent>}, M.clash(yes)))) :
        {_ == sentm(Two.pick2(~Two.Hit, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), Two.can(U32.is_le(M.gap(), lo), bo), False{}, Two.Hit{1n, 0}, Two.Hit{2n, 0}), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Sent>}
      sent_pick(Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), Two.can(U32.is_le(M.gap(), lo), bo), False{}, 0, 0, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost)
    case True{}:
      %Equal.sym(Maybe<&2, G.Found>, G.scan([B.Way{5n, Game.South{}}, B.Way{4n, Game.South{}}], turn, parts(g, fu, e1, True{}), cells(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), B.plain(1n), G.only(1n, None{})), Two.pick2(~G.Found, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), False{}, Two.can(U32.is_le(M.gap(), lo), bo), spot(0n, 5n, Game.South{}), spot(1n, 4n, Game.South{})),
          scan2(turn, parts(g, fu, e1, True{}), cells(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), 1n, 5n, Game.South{}, 4n, Game.South{}, False{}, Two.can(U32.is_le(M.gap(), lo), bo), {==}, ok_both(U32.is_le(M.gap(), lo), bo, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, {==}, g, fu, e1, True{}))) :
        {G.emit(_, parts(g, fu, e1, True{}), t, B.plain(1n), work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == sentm(Two.pick2(~Two.Hit, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), False{}, Two.can(U32.is_le(M.gap(), lo), bo), Two.Hit{1n, 0}, Two.Hit{2n, 0}), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Sent>}
      %Equal.sym(Maybe<&2, G.Sent>, G.emit(Two.pick2(~G.Found, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), False{}, Two.can(U32.is_le(M.gap(), lo), bo), spot(0n, 5n, Game.South{}), spot(1n, 4n, Game.South{})), parts(g, fu, e1, True{}), t, B.plain(1n), work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), Two.pick2(~G.Sent, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), False{}, Two.can(U32.is_le(M.gap(), lo), bo), G.Sent{1n, 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}, G.Sent{2n, 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}),
          emit_pick(Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), False{}, Two.can(U32.is_le(M.gap(), lo), bo), spot(0n, 5n, Game.South{}), spot(1n, 4n, Game.South{}), G.Sent{1n, 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}, G.Sent{2n, 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}, parts(g, fu, e1, True{}), t, 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost),
          yes => Empty.absurd({G.emit(Some{spot(0n, 5n, Game.South{})}, parts(g, fu, e1, True{}), t, B.plain(1n), work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == Some{G.Sent{1n, 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}} : Maybe<&2, G.Sent>}, M.clash(yes)),
          yes => (%Equal.sym(G.Work, G.hand(3n, parts(g, fu, e1, True{}), t, Some{4n}, G.part_at(parts(g, fu, e1, True{}), Some{4n}), G.cell_at(cells(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), Some{4n}), Game.South{}, B.plain(1n), 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost), go_both(U32.is_le(M.gap(), lo), bo, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, {==}, yes, g, fu, e1, True{}, t, done, todo, sold, lost)) :
           {Some{G.Sent{2n, 1n, _}} == Some{G.Sent{2n, 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, Two.pushed(bo, 0), lo, 0n, bc, lc, nc, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(no, 60n), 3n, todo), sold, lost)}} : Maybe<&2, G.Sent>} {==}))) :
        {_ == sentm(Two.pick2(~Two.Hit, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), False{}, Two.can(U32.is_le(M.gap(), lo), bo), Two.Hit{1n, 0}, Two.Hit{2n, 0}), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Sent>}
      sent_pick(Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), False{}, Two.can(U32.is_le(M.gap(), lo), bo), 0, 0, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost)

def mheat(unfinished: Bool, c: Nat, s2: Nat, m: Nat, +p: U32, fu: U32, +tn: Nat, +two: Bool, +e: Bool, +back: Bool, +side: Bool, +bo: Two.Pos, +no: Nat, todo: +List<Nat>) -> Two.Ov:
  match unfinished:
    case True{}:
      Two.Ov{1n+c, 1n+s2, m, M.lower(p, 1073741824), tn, bo, no, todo}
    case False{}:
      Two.mcrafted(Two.offered(two, e, back, side, tn, bo), c, s2, m, M.lower((p - fu : U32), 1073741824), tn, bo, no, todo)

def mcook(ready: Bool, a: Nat, s: Nat, m: Nat, +pr: U32, +tn: Nat, +g: U32, +fu: U32, +two: Bool, +e: Bool, +back: Bool, +side: Bool, +bo: Two.Pos, +no: Nat, todo: +List<Nat>) -> Two.Ov:
  match ready a s:
    case True{} 1n+c 1n+s2:
      mheat(U32.is_lt(M.rounded((pr + g : U32)), fu), c, s2, m, M.rounded((pr + g : U32)), fu, tn, two, e, back, side, bo, no, todo)
    case _ c s2:
      Two.Ov{c, s2, m, pr, tn, bo, no, todo}

def msmelt(+t: B.Tick, a: Nat, s: Nat, +m: Nat, +pr: U32, +tn: Nat, +g: U32, +fu: U32, +two: Bool, +e: Bool, +back: Bool, +side: Bool, +bo: Two.Pos, +no: Nat, todo: +List<Nat>) -> Two.Ov:
  Two.mdump(B.fire_of(t), mcook(Two.ready(t, m), a, s, m, pr, tn, g, fu, two, e, back, side, bo, no, todo), two, e, back, side)

# ---- S1 ----

# After its update, before it is put back: the work still holds its old cell.
def movedh1(o: Two.Ov, +x1: Nat, +x2: Nat, +x3: Nat, +x4: U32, +x5: Nat, +a2: Nat, +f: Bool, +s2: Nat, +h: Bool, +m2: Nat, +p2: U32, +t2: Nat, +lo: U32, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) -> G.Moved:
  match o:
    case Two.Ov{a, s, m, pr, tn, bo, no, todo}:
      G.Moved{G.Craft{Rs.blast_mixer(), [a, m, s], pr, tn}, work(Two.Z{Two.Sk{x1, a2, f}, Two.Sk{x2, s2, h}, x3, x4, x5, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)}

def settledh1(o: Two.Ov, +x1: Nat, +x2: Nat, +x3: Nat, +x4: U32, +x5: Nat, +a2: Nat, +f: Bool, +s2: Nat, +h: Bool, +m2: Nat, +p2: U32, +t2: Nat, +lo: U32, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) -> {G.settle(0n, movedh1(o, x1, x2, x3, x4, x5, a2, f, s2, h, m2, p2, t2, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost)) == wk(Two.puth1(o, a2, f, s2, h, m2, p2, t2, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost)) : G.Work}:
  match o:
    case Two.Ov{a, s, m, pr, tn, bo, no, todo}:
      {==}

def crafted1(x: Maybe<&2, Two.Hit>, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: U32, +x5: Nat, +a2: Nat, +f: Bool, +s2: Nat, +h: Bool, +m2: Nat, +p2: U32, +t2: Nat, +lo: U32, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +bo: Two.Pos, +no: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.crafted(sentm(x, x1, a2, f, x2, s2, h, x3, x4, x5, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), Rs.blast_mixer(), [a, m, s], pr, tn, work(Two.Z{Two.Sk{x1, a2, f}, Two.Sk{x2, s2, h}, x3, x4, x5, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedh1(Two.mcrafted(x, a, s, m, pr, tn, bo, no, todo), x1, x2, x3, x4, x5, a2, f, s2, h, m2, p2, t2, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost) : G.Moved}:
  match x:
    case Some{Two.Hit{k, y}}:
      {==}
    case None{}:
      {==}

def less_sent(m: Nat, a: Nat, s: Nat, pr: U32, x: Maybe<&2, G.Sent>) -> G.Moved:
  match x:
    case Some{G.Sent{j, item, v}}:
      G.Moved{G.Craft{Rs.blast_mixer(), [a, m, s], pr, j}, v}
    case None{}:
      G.Moved{G.Craft{Rs.blast_mixer(), [a, m, s], pr, 0n}, G.Work{[], [], [], 0n, False{}, True{}}}

def dumped1(x: Maybe<&2, Two.Hit>, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: U32, +x5: Nat, +a2: Nat, +f: Bool, +s2: Nat, +h: Bool, +m2: Nat, +p2: U32, +t2: Nat, +lo: U32, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +bo: Two.Pos, +no: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.dumped(sentm(x, x1, a2, f, x2, s2, h, x3, x4, x5, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), Rs.blast_mixer(), [a, 1n+m, s], pr, tn, work(Two.Z{Two.Sk{x1, a2, f}, Two.Sk{x2, s2, h}, x3, x4, x5, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedh1(Two.mcrafted(x, a, s, m, pr, tn, bo, no, todo), x1, x2, x3, x4, x5, a2, f, s2, h, m2, p2, t2, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost) : G.Moved}:
  match x:
    case Some{Two.Hit{k, y}}:
      %Equal.sym(Nat, Nat.sub(m, 0n), m, sub_zero(m)) :
        {less_sent(_, a, s, pr, sentm(Some{Two.Hit{k, y}}, x1, a2, f, x2, s2, h, x3, x4, x5, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost)) == movedh1(Two.mcrafted(Some{Two.Hit{k, y}}, a, s, m, pr, tn, bo, no, todo), x1, x2, x3, x4, x5, a2, f, s2, h, m2, p2, t2, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost) : G.Moved}
      {==}
    case None{}:
      {==}

def heat1(unfinished: Bool, +c: Nat, +s: Nat, +m: Nat, +p: U32, +tn: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: U32, +x5: Nat, +a2: Nat, +f: Bool, +s2: Nat, +h: Bool, +m2: Nat, +p2: U32, +t2: Nat, +lo: U32, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +bo: Two.Pos, +no: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.heat(unfinished, Rs.blast_mixer(), [1n+c, m, 1n+s], p, fu, tn, parts(g, fu, e1, e2), t, 0n, Two.near1(e1), work(Two.Z{Two.Sk{x1, a2, f}, Two.Sk{x2, s2, h}, x3, x4, x5, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedh1(mheat(unfinished, c, s, m, p, fu, tn, False{}, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), bo, no, todo), x1, x2, x3, x4, x5, a2, f, s2, h, m2, p2, t2, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost) : G.Moved}:
  match unfinished:
    case True{}:
      {==}
    case False{}:
      %Equal.sym(+List<Nat>, G.paid([1n+c, m, 1n+s], [1n, 0n, 1n]), [c, m, s], paid_eq(c, m, s)) :
        {G.crafted(G.unload(parts(g, fu, e1, e2), t, 0n, Two.near1(e1), tn, G.only(1n, None{}), work(Two.Z{Two.Sk{x1, a2, f}, Two.Sk{x2, s2, h}, x3, x4, x5, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), Rs.blast_mixer(), _, M.lower((p - fu : U32), 1073741824), tn, work(Two.Z{Two.Sk{x1, a2, f}, Two.Sk{x2, s2, h}, x3, x4, x5, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedh1(mheat(False{}, c, s, m, p, fu, tn, False{}, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), bo, no, todo), x1, x2, x3, x4, x5, a2, f, s2, h, m2, p2, t2, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost) : G.Moved}
      %Equal.sym(Maybe<&2, G.Sent>, G.unload(parts(g, fu, e1, e2), t, 0n, Two.near1(e1), tn, G.only(1n, None{}), work(Two.Z{Two.Sk{x1, a2, f}, Two.Sk{x2, s2, h}, x3, x4, x5, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), sentm(Two.offered(False{}, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), tn, bo), x1, a2, f, x2, s2, h, x3, x4, x5, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), unload1(e1, x1, a2, f, x2, s2, h, x3, x4, x5, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, tn, g, fu, e2, t, done, todo, sold, lost)) :
        {G.crafted(_, Rs.blast_mixer(), [c, m, s], M.lower((p - fu : U32), 1073741824), tn, work(Two.Z{Two.Sk{x1, a2, f}, Two.Sk{x2, s2, h}, x3, x4, x5, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedh1(mheat(False{}, c, s, m, p, fu, tn, False{}, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), bo, no, todo), x1, x2, x3, x4, x5, a2, f, s2, h, m2, p2, t2, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost) : G.Moved}
      crafted1(Two.offered(False{}, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), tn, bo), c, s, m, M.lower((p - fu : U32), 1073741824), tn, x1, x2, x3, x4, x5, a2, f, s2, h, m2, p2, t2, lo, bc, lc, nc, bs, ls, ns, n8, n9, bo, no, done, todo, sold, lost)

def cook1(ready: Bool, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.cook(ready && G.affords([a1, m1, s1], [1n, 0n, 1n]), Rs.blast_mixer(), [a1, m1, s1], p1, t1, g, fu, parts(g, fu, e1, e2), t, 0n, Two.near1(e1), work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) ==
     movedh1(mcook(ready, a1, s1, m1, p1, t1, g, fu, False{}, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), bo, no, todo), a1, s1, m1, p1, t1, a2, f, s2, h, m2, p2, t2, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost) : G.Moved}:
  match ready:
    case False{}:
      {==}
    case True{}:
      match a1:
        case 0n:
          {==}
        case 1n+(+c):
          match s1:
            case 0n:
              %Equal.sym(Bool, G.affords([1n+c, m1, 0n], [1n, 0n, 1n]), False{}, affords_no(c, m1)) :
                {G.cook(_, Rs.blast_mixer(), [1n+c, m1, 0n], p1, t1, g, fu, parts(g, fu, e1, e2), t, 0n, Two.near1(e1), work(Two.Z{Two.Sk{1n+c, a2, f}, Two.Sk{0n, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedh1(mcook(True{}, 1n+c, 0n, m1, p1, t1, g, fu, False{}, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), bo, no, todo), 1n+c, 0n, m1, p1, t1, a2, f, s2, h, m2, p2, t2, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost) : G.Moved}
              {==}
            case 1n+(+d):
              %Equal.sym(Bool, G.affords([1n+c, m1, 1n+d], [1n, 0n, 1n]), True{}, affords_yes(c, m1, d)) :
                {G.cook(_, Rs.blast_mixer(), [1n+c, m1, 1n+d], p1, t1, g, fu, parts(g, fu, e1, e2), t, 0n, Two.near1(e1), work(Two.Z{Two.Sk{1n+c, a2, f}, Two.Sk{1n+d, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedh1(mcook(True{}, 1n+c, 1n+d, m1, p1, t1, g, fu, False{}, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), bo, no, todo), 1n+c, 1n+d, m1, p1, t1, a2, f, s2, h, m2, p2, t2, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost) : G.Moved}
              heat1(U32.is_lt(M.rounded((p1 + g : U32)), fu), c, d, m1, M.rounded((p1 + g : U32)), t1, 1n+c, 1n+d, m1, p1, t1, a2, f, s2, h, m2, p2, t2, lo, bc, lc, nc, bs, ls, ns, n8, n9, bo, no, g, fu, e1, e2, t, done, todo, sold, lost)

def dump1(fire: Bool, o: Two.Ov, +x1: Nat, +x2: Nat, +x3: Nat, +x4: U32, +x5: Nat, +a2: Nat, +f: Bool, +s2: Nat, +h: Bool, +m2: Nat, +p2: U32, +t2: Nat, +lo: U32, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.dump(fire, parts(g, fu, e1, e2), t, 0n, Two.near1(e1), movedh1(o, x1, x2, x3, x4, x5, a2, f, s2, h, m2, p2, t2, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost)) == movedh1(Two.mdump(fire, o, False{}, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo)), x1, x2, x3, x4, x5, a2, f, s2, h, m2, p2, t2, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost) : G.Moved}:
  match fire o:
    case False{} Two.Ov{a, s, m, pr, tn, bo, no, todo}:
      {==}
    case True{} Two.Ov{a, s, 0n, pr, tn, bo, no, todo}:
      {==}
    case True{} Two.Ov{+a, +s, 1n+(+made), +pr, +tn, +bo, +no, +todo}:
      %Equal.sym(Maybe<&2, G.Sent>, G.unload(parts(g, fu, e1, e2), t, 0n, Two.near1(e1), tn, G.only(1n, None{}), work(Two.Z{Two.Sk{x1, a2, f}, Two.Sk{x2, s2, h}, x3, x4, x5, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), sentm(Two.offered(False{}, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), tn, bo), x1, a2, f, x2, s2, h, x3, x4, x5, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), unload1(e1, x1, a2, f, x2, s2, h, x3, x4, x5, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, tn, g, fu, e2, t, done, todo, sold, lost)) :
        {G.dumped(_, Rs.blast_mixer(), [a, 1n+made, s], pr, tn, work(Two.Z{Two.Sk{x1, a2, f}, Two.Sk{x2, s2, h}, x3, x4, x5, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedh1(Two.mcrafted(Two.offered(False{}, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), tn, bo), a, s, made, pr, tn, bo, no, todo), x1, x2, x3, x4, x5, a2, f, s2, h, m2, p2, t2, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost) : G.Moved}
      dumped1(Two.offered(False{}, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), tn, bo), a, s, made, pr, tn, x1, x2, x3, x4, x5, a2, f, s2, h, m2, p2, t2, lo, bc, lc, nc, bs, ls, ns, n8, n9, bo, no, done, todo, sold, lost)

def vis0(z: Two.Z, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> Two.St:
  match z:
    case Two.Z{Two.Sk{+a1, +a2, +f}, Two.Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}:
      Two.puth1(msmelt(t, a1, s1, m1, p1, t1, g, fu, False{}, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), bo, no, todo), a2, f, s2, h, m2, p2, t2, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost)

def visit0(+a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.visit(Some{G.Craft{Rs.blast_mixer(), [a1, m1, s1], p1, t1}}, Some{G.Oven{True{}, True{}, g, fu, Two.near1(e1)}}, parts(g, fu, e1, e2), t, 0n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == wk(vis0(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, g, fu, e1, e2, t, done, todo, sold, lost)) : G.Work}:
  %Equal.sym(G.Moved, G.cook(Two.ready(t, m1) && G.affords([a1, m1, s1], [1n, 0n, 1n]), Rs.blast_mixer(), [a1, m1, s1], p1, t1, g, fu, parts(g, fu, e1, e2), t, 0n, Two.near1(e1), work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), movedh1(mcook(Two.ready(t, m1), a1, s1, m1, p1, t1, g, fu, False{}, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), bo, no, todo), a1, s1, m1, p1, t1, a2, f, s2, h, m2, p2, t2, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost), cook1(Two.ready(t, m1), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, done, todo, sold, lost)) :
    {G.settle(0n, G.dump(B.fire_of(t), parts(g, fu, e1, e2), t, 0n, Two.near1(e1), _)) == wk(vis0(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, g, fu, e1, e2, t, done, todo, sold, lost)) : G.Work}
  %Equal.sym(G.Moved, G.dump(B.fire_of(t), parts(g, fu, e1, e2), t, 0n, Two.near1(e1), movedh1(mcook(Two.ready(t, m1), a1, s1, m1, p1, t1, g, fu, False{}, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), bo, no, todo), a1, s1, m1, p1, t1, a2, f, s2, h, m2, p2, t2, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost)), movedh1(msmelt(t, a1, s1, m1, p1, t1, g, fu, False{}, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), bo, no, todo), a1, s1, m1, p1, t1, a2, f, s2, h, m2, p2, t2, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost),
      dump1(B.fire_of(t), mcook(Two.ready(t, m1), a1, s1, m1, p1, t1, g, fu, False{}, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), bo, no, todo), a1, s1, m1, p1, t1, a2, f, s2, h, m2, p2, t2, lo, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, done, sold, lost)) :
    {G.settle(0n, _) == wk(vis0(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, g, fu, e1, e2, t, done, todo, sold, lost)) : G.Work}
  settledh1(msmelt(t, a1, s1, m1, p1, t1, g, fu, False{}, e1, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), bo, no, todo), a1, s1, m1, p1, t1, a2, f, s2, h, m2, p2, t2, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost)

# ---- S2 ----

# After its update, before it is put back: the work still holds its old cell.
def movedh2(o: Two.Ov, +x1: Nat, +x2: Nat, +x3: Nat, +x4: U32, +x5: Nat, +a1: Nat, +f: Bool, +s1: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +lo: U32, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) -> G.Moved:
  match o:
    case Two.Ov{a, s, m, pr, tn, bo, no, todo}:
      G.Moved{G.Craft{Rs.blast_mixer(), [a, m, s], pr, tn}, work(Two.Z{Two.Sk{a1, x1, f}, Two.Sk{s1, x2, h}, m1, p1, t1, x3, x4, x5, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)}

def settledh2(o: Two.Ov, +x1: Nat, +x2: Nat, +x3: Nat, +x4: U32, +x5: Nat, +a1: Nat, +f: Bool, +s1: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +lo: U32, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) -> {G.settle(1n, movedh2(o, x1, x2, x3, x4, x5, a1, f, s1, h, m1, p1, t1, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost)) == wk(Two.puth2(o, a1, f, s1, h, m1, p1, t1, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost)) : G.Work}:
  match o:
    case Two.Ov{a, s, m, pr, tn, bo, no, todo}:
      {==}

def crafted2(x: Maybe<&2, Two.Hit>, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: U32, +x5: Nat, +a1: Nat, +f: Bool, +s1: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +lo: U32, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +bo: Two.Pos, +no: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.crafted(sentm(x, a1, x1, f, s1, x2, h, m1, p1, t1, x3, x4, x5, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), Rs.blast_mixer(), [a, m, s], pr, tn, work(Two.Z{Two.Sk{a1, x1, f}, Two.Sk{s1, x2, h}, m1, p1, t1, x3, x4, x5, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedh2(Two.mcrafted(x, a, s, m, pr, tn, bo, no, todo), x1, x2, x3, x4, x5, a1, f, s1, h, m1, p1, t1, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost) : G.Moved}:
  match x:
    case Some{Two.Hit{k, y}}:
      {==}
    case None{}:
      {==}

def dumped2(x: Maybe<&2, Two.Hit>, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: U32, +x5: Nat, +a1: Nat, +f: Bool, +s1: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +lo: U32, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +bo: Two.Pos, +no: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.dumped(sentm(x, a1, x1, f, s1, x2, h, m1, p1, t1, x3, x4, x5, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), Rs.blast_mixer(), [a, 1n+m, s], pr, tn, work(Two.Z{Two.Sk{a1, x1, f}, Two.Sk{s1, x2, h}, m1, p1, t1, x3, x4, x5, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedh2(Two.mcrafted(x, a, s, m, pr, tn, bo, no, todo), x1, x2, x3, x4, x5, a1, f, s1, h, m1, p1, t1, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost) : G.Moved}:
  match x:
    case Some{Two.Hit{k, y}}:
      %Equal.sym(Nat, Nat.sub(m, 0n), m, sub_zero(m)) :
        {less_sent(_, a, s, pr, sentm(Some{Two.Hit{k, y}}, a1, x1, f, s1, x2, h, m1, p1, t1, x3, x4, x5, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost)) == movedh2(Two.mcrafted(Some{Two.Hit{k, y}}, a, s, m, pr, tn, bo, no, todo), x1, x2, x3, x4, x5, a1, f, s1, h, m1, p1, t1, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost) : G.Moved}
      {==}
    case None{}:
      {==}

def heat2(unfinished: Bool, +c: Nat, +s: Nat, +m: Nat, +p: U32, +tn: Nat, +x1: Nat, +x2: Nat, +x3: Nat, +x4: U32, +x5: Nat, +a1: Nat, +f: Bool, +s1: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +lo: U32, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +bo: Two.Pos, +no: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.heat(unfinished, Rs.blast_mixer(), [1n+c, m, 1n+s], p, fu, tn, parts(g, fu, e1, e2), t, 1n, Two.near2(e2), work(Two.Z{Two.Sk{a1, x1, f}, Two.Sk{s1, x2, h}, m1, p1, t1, x3, x4, x5, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedh2(mheat(unfinished, c, s, m, p, fu, tn, True{}, e2, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), bo, no, todo), x1, x2, x3, x4, x5, a1, f, s1, h, m1, p1, t1, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost) : G.Moved}:
  match unfinished:
    case True{}:
      {==}
    case False{}:
      %Equal.sym(+List<Nat>, G.paid([1n+c, m, 1n+s], [1n, 0n, 1n]), [c, m, s], paid_eq(c, m, s)) :
        {G.crafted(G.unload(parts(g, fu, e1, e2), t, 1n, Two.near2(e2), tn, G.only(1n, None{}), work(Two.Z{Two.Sk{a1, x1, f}, Two.Sk{s1, x2, h}, m1, p1, t1, x3, x4, x5, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), Rs.blast_mixer(), _, M.lower((p - fu : U32), 1073741824), tn, work(Two.Z{Two.Sk{a1, x1, f}, Two.Sk{s1, x2, h}, m1, p1, t1, x3, x4, x5, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedh2(mheat(False{}, c, s, m, p, fu, tn, True{}, e2, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), bo, no, todo), x1, x2, x3, x4, x5, a1, f, s1, h, m1, p1, t1, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost) : G.Moved}
      %Equal.sym(Maybe<&2, G.Sent>, G.unload(parts(g, fu, e1, e2), t, 1n, Two.near2(e2), tn, G.only(1n, None{}), work(Two.Z{Two.Sk{a1, x1, f}, Two.Sk{s1, x2, h}, m1, p1, t1, x3, x4, x5, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), sentm(Two.offered(True{}, e2, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), tn, bo), a1, x1, f, s1, x2, h, m1, p1, t1, x3, x4, x5, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), unload2(e2, a1, x1, f, s1, x2, h, m1, p1, t1, x3, x4, x5, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, tn, g, fu, e1, t, done, todo, sold, lost)) :
        {G.crafted(_, Rs.blast_mixer(), [c, m, s], M.lower((p - fu : U32), 1073741824), tn, work(Two.Z{Two.Sk{a1, x1, f}, Two.Sk{s1, x2, h}, m1, p1, t1, x3, x4, x5, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedh2(mheat(False{}, c, s, m, p, fu, tn, True{}, e2, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), bo, no, todo), x1, x2, x3, x4, x5, a1, f, s1, h, m1, p1, t1, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost) : G.Moved}
      crafted2(Two.offered(True{}, e2, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), tn, bo), c, s, m, M.lower((p - fu : U32), 1073741824), tn, x1, x2, x3, x4, x5, a1, f, s1, h, m1, p1, t1, lo, bc, lc, nc, bs, ls, ns, n8, n9, bo, no, done, todo, sold, lost)

def cook2(ready: Bool, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.cook(ready && G.affords([a2, m2, s2], [1n, 0n, 1n]), Rs.blast_mixer(), [a2, m2, s2], p2, t2, g, fu, parts(g, fu, e1, e2), t, 1n, Two.near2(e2), work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) ==
     movedh2(mcook(ready, a2, s2, m2, p2, t2, g, fu, True{}, e2, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), bo, no, todo), a2, s2, m2, p2, t2, a1, f, s1, h, m1, p1, t1, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost) : G.Moved}:
  match ready:
    case False{}:
      {==}
    case True{}:
      match a2:
        case 0n:
          {==}
        case 1n+(+c):
          match s2:
            case 0n:
              %Equal.sym(Bool, G.affords([1n+c, m2, 0n], [1n, 0n, 1n]), False{}, affords_no(c, m2)) :
                {G.cook(_, Rs.blast_mixer(), [1n+c, m2, 0n], p2, t2, g, fu, parts(g, fu, e1, e2), t, 1n, Two.near2(e2), work(Two.Z{Two.Sk{a1, 1n+c, f}, Two.Sk{s1, 0n, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedh2(mcook(True{}, 1n+c, 0n, m2, p2, t2, g, fu, True{}, e2, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), bo, no, todo), 1n+c, 0n, m2, p2, t2, a1, f, s1, h, m1, p1, t1, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost) : G.Moved}
              {==}
            case 1n+(+d):
              %Equal.sym(Bool, G.affords([1n+c, m2, 1n+d], [1n, 0n, 1n]), True{}, affords_yes(c, m2, d)) :
                {G.cook(_, Rs.blast_mixer(), [1n+c, m2, 1n+d], p2, t2, g, fu, parts(g, fu, e1, e2), t, 1n, Two.near2(e2), work(Two.Z{Two.Sk{a1, 1n+c, f}, Two.Sk{s1, 1n+d, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedh2(mcook(True{}, 1n+c, 1n+d, m2, p2, t2, g, fu, True{}, e2, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), bo, no, todo), 1n+c, 1n+d, m2, p2, t2, a1, f, s1, h, m1, p1, t1, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost) : G.Moved}
              heat2(U32.is_lt(M.rounded((p2 + g : U32)), fu), c, d, m2, M.rounded((p2 + g : U32)), t2, 1n+c, 1n+d, m2, p2, t2, a1, f, s1, h, m1, p1, t1, lo, bc, lc, nc, bs, ls, ns, n8, n9, bo, no, g, fu, e1, e2, t, done, todo, sold, lost)

def dump2(fire: Bool, o: Two.Ov, +x1: Nat, +x2: Nat, +x3: Nat, +x4: U32, +x5: Nat, +a1: Nat, +f: Bool, +s1: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +lo: U32, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.dump(fire, parts(g, fu, e1, e2), t, 1n, Two.near2(e2), movedh2(o, x1, x2, x3, x4, x5, a1, f, s1, h, m1, p1, t1, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost)) == movedh2(Two.mdump(fire, o, True{}, e2, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo)), x1, x2, x3, x4, x5, a1, f, s1, h, m1, p1, t1, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost) : G.Moved}:
  match fire o:
    case False{} Two.Ov{a, s, m, pr, tn, bo, no, todo}:
      {==}
    case True{} Two.Ov{a, s, 0n, pr, tn, bo, no, todo}:
      {==}
    case True{} Two.Ov{+a, +s, 1n+(+made), +pr, +tn, +bo, +no, +todo}:
      %Equal.sym(Maybe<&2, G.Sent>, G.unload(parts(g, fu, e1, e2), t, 1n, Two.near2(e2), tn, G.only(1n, None{}), work(Two.Z{Two.Sk{a1, x1, f}, Two.Sk{s1, x2, h}, m1, p1, t1, x3, x4, x5, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), sentm(Two.offered(True{}, e2, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), tn, bo), a1, x1, f, s1, x2, h, m1, p1, t1, x3, x4, x5, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), unload2(e2, a1, x1, f, s1, x2, h, m1, p1, t1, x3, x4, x5, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, tn, g, fu, e1, t, done, todo, sold, lost)) :
        {G.dumped(_, Rs.blast_mixer(), [a, 1n+made, s], pr, tn, work(Two.Z{Two.Sk{a1, x1, f}, Two.Sk{s1, x2, h}, m1, p1, t1, x3, x4, x5, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == movedh2(Two.mcrafted(Two.offered(True{}, e2, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), tn, bo), a, s, made, pr, tn, bo, no, todo), x1, x2, x3, x4, x5, a1, f, s1, h, m1, p1, t1, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost) : G.Moved}
      dumped2(Two.offered(True{}, e2, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), tn, bo), a, s, made, pr, tn, x1, x2, x3, x4, x5, a1, f, s1, h, m1, p1, t1, lo, bc, lc, nc, bs, ls, ns, n8, n9, bo, no, done, todo, sold, lost)

def vis1(z: Two.Z, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> Two.St:
  match z:
    case Two.Z{Two.Sk{+a1, +a2, +f}, Two.Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}:
      Two.puth2(msmelt(t, a2, s2, m2, p2, t2, g, fu, True{}, e2, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), bo, no, todo), a1, f, s1, h, m1, p1, t1, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost)

def visit1(+a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.visit(Some{G.Craft{Rs.blast_mixer(), [a2, m2, s2], p2, t2}}, Some{G.Oven{True{}, True{}, g, fu, Two.near2(e2)}}, parts(g, fu, e1, e2), t, 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == wk(vis1(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, g, fu, e1, e2, t, done, todo, sold, lost)) : G.Work}:
  %Equal.sym(G.Moved, G.cook(Two.ready(t, m2) && G.affords([a2, m2, s2], [1n, 0n, 1n]), Rs.blast_mixer(), [a2, m2, s2], p2, t2, g, fu, parts(g, fu, e1, e2), t, 1n, Two.near2(e2), work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), movedh2(mcook(Two.ready(t, m2), a2, s2, m2, p2, t2, g, fu, True{}, e2, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), bo, no, todo), a2, s2, m2, p2, t2, a1, f, s1, h, m1, p1, t1, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost), cook2(Two.ready(t, m2), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, done, todo, sold, lost)) :
    {G.settle(1n, G.dump(B.fire_of(t), parts(g, fu, e1, e2), t, 1n, Two.near2(e2), _)) == wk(vis1(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, g, fu, e1, e2, t, done, todo, sold, lost)) : G.Work}
  %Equal.sym(G.Moved, G.dump(B.fire_of(t), parts(g, fu, e1, e2), t, 1n, Two.near2(e2), movedh2(mcook(Two.ready(t, m2), a2, s2, m2, p2, t2, g, fu, True{}, e2, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), bo, no, todo), a2, s2, m2, p2, t2, a1, f, s1, h, m1, p1, t1, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost)), movedh2(msmelt(t, a2, s2, m2, p2, t2, g, fu, True{}, e2, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), bo, no, todo), a2, s2, m2, p2, t2, a1, f, s1, h, m1, p1, t1, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost),
      dump2(B.fire_of(t), mcook(Two.ready(t, m2), a2, s2, m2, p2, t2, g, fu, True{}, e2, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), bo, no, todo), a2, s2, m2, p2, t2, a1, f, s1, h, m1, p1, t1, lo, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, done, sold, lost)) :
    {G.settle(1n, _) == wk(vis1(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, g, fu, e1, e2, t, done, todo, sold, lost)) : G.Work}
  settledh2(msmelt(t, a2, s2, m2, p2, t2, g, fu, True{}, e2, U32.is_le(M.gap(), lo), U32.is_lt(M.side_gap(), lo), bo, no, todo), a2, s2, m2, p2, t2, a1, f, s1, h, m1, p1, t1, lo, bc, lc, nc, bs, ls, ns, n8, n9, done, sold, lost)

def givenc(ok: Bool, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> Maybe<&2, G.Work>:
  match ok:
    case True{}:
      Some{work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, Two.pushed(bc, 0), lc, 0n, bs, ls, ns, n8, n9}, done, M.wake(Nat.is_eq(nc, 60n), 6n, todo), sold, lost)}
    case False{}:
      None{}

# The feed hands an item to belt 6 when its entrance is open and it holds fewer than three.
def feedc.at(open: Bool, bc: Two.Pos, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er: {U32.is_le(M.gap(), lc) == open : Bool}, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.give(parts(g, fu, e1, e2), t, Some{6n}, Game.East{}, B.supply(8n), 0n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == givenc(Two.can(open, bc), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}:
  match open bc:
    case True{} Two.P0{}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lc), True{}, er) : {G.sent(G.taken(G.belt_in(_ && True{}, load(0n, Two.P0{}), 0n, 0, lc)), parts(g, fu, e1, e2), t, Some{6n}, Game.East{}, B.supply(8n), 0n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, Two.P0{}, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == givenc(True{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, Two.P0{}, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, U32.is_le(M.gap(), lc), True{}, er) : {Some{G.stored(G.belt_in(_ && True{}, load(0n, Two.P0{}), 0n, 0, lc), Nat.is_eq(nc, 60n), Some{6n}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, Two.P0{}, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost))} == givenc(True{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, Two.P0{}, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}
    case True{} Two.P1{+p}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lc), True{}, er) : {G.sent(G.taken(G.belt_in(_ && True{}, load(0n, Two.P1{p}), 0n, 0, lc)), parts(g, fu, e1, e2), t, Some{6n}, Game.East{}, B.supply(8n), 0n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, Two.P1{p}, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == givenc(True{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, Two.P1{p}, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, U32.is_le(M.gap(), lc), True{}, er) : {Some{G.stored(G.belt_in(_ && True{}, load(0n, Two.P1{p}), 0n, 0, lc), Nat.is_eq(nc, 60n), Some{6n}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, Two.P1{p}, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost))} == givenc(True{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, Two.P1{p}, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}
    case True{} Two.P2{+p, +q}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lc), True{}, er) : {G.sent(G.taken(G.belt_in(_ && True{}, load(0n, Two.P2{p, q}), 0n, 0, lc)), parts(g, fu, e1, e2), t, Some{6n}, Game.East{}, B.supply(8n), 0n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, Two.P2{p, q}, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == givenc(True{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, Two.P2{p, q}, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, U32.is_le(M.gap(), lc), True{}, er) : {Some{G.stored(G.belt_in(_ && True{}, load(0n, Two.P2{p, q}), 0n, 0, lc), Nat.is_eq(nc, 60n), Some{6n}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, Two.P2{p, q}, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost))} == givenc(True{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, Two.P2{p, q}, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}
    case True{} Two.P3{+p, +q, +r}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lc), True{}, er) : {G.sent(G.taken(G.belt_in(_ && True{}, load(0n, Two.P3{p, q, r}), 0n, 0, lc)), parts(g, fu, e1, e2), t, Some{6n}, Game.East{}, B.supply(8n), 0n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, Two.P3{p, q, r}, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == givenc(False{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, Two.P3{p, q, r}, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}
    case False{} Two.P0{}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lc), False{}, er) : {G.sent(G.taken(G.belt_in(_ && True{}, load(0n, Two.P0{}), 0n, 0, lc)), parts(g, fu, e1, e2), t, Some{6n}, Game.East{}, B.supply(8n), 0n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, Two.P0{}, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == givenc(False{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, Two.P0{}, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}
    case False{} Two.P1{+p}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lc), False{}, er) : {G.sent(G.taken(G.belt_in(_ && True{}, load(0n, Two.P1{p}), 0n, 0, lc)), parts(g, fu, e1, e2), t, Some{6n}, Game.East{}, B.supply(8n), 0n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, Two.P1{p}, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == givenc(False{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, Two.P1{p}, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}
    case False{} Two.P2{+p, +q}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lc), False{}, er) : {G.sent(G.taken(G.belt_in(_ && True{}, load(0n, Two.P2{p, q}), 0n, 0, lc)), parts(g, fu, e1, e2), t, Some{6n}, Game.East{}, B.supply(8n), 0n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, Two.P2{p, q}, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == givenc(False{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, Two.P2{p, q}, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}
    case False{} Two.P3{+p, +q, +r}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lc), False{}, er) : {G.sent(G.taken(G.belt_in(_ && True{}, load(0n, Two.P3{p, q, r}), 0n, 0, lc)), parts(g, fu, e1, e2), t, Some{6n}, Game.East{}, B.supply(8n), 0n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, Two.P3{p, q, r}, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == givenc(False{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, Two.P3{p, q, r}, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}

def feedc(+a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {G.give(parts(g, fu, e1, e2), t, Some{6n}, Game.East{}, B.supply(8n), 0n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == givenc(Two.can(U32.is_le(M.gap(), lc), bc), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}:
  feedc.at(U32.is_le(M.gap(), lc), bc, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, nc, bs, ls, ns, n8, n9, {==}, g, fu, e1, e2, t, done, todo, sold, lost)

def fill_ofc(f_: Two.Fd, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +lc: U32, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) -> G.Fill:
  match f_:
    case Two.Fd{level, count, b, n, todo}:
      G.Fill{level, count, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, b, lc, n, bs, ls, ns, n8, n9}, done, todo, sold, lost)}

def fed_gavec(ok: Bool, +level: Nat, +unit: Nat, +count: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.fed(givenc(ok, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), level, unit, count, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == fill_ofc(Two.mfed(ok, 6n, level, unit, count, bc, nc, todo), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, done, sold, lost) : G.Fill}:
  match ok:
    case True{}:
      {==}
    case False{}:
      {==}

def fedc(ripe: Bool, +level: Nat, +unit: Nat, +count: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.fed(G.ripe_give(ripe, parts(g, fu, e1, e2), t, Some{6n}, Game.East{}, B.supply(8n), 0n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), level, unit, count, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) ==
     fill_ofc(Two.mfed(ripe && Two.can(U32.is_le(M.gap(), lc), bc), 6n, level, unit, count, bc, nc, todo), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, done, sold, lost) : G.Fill}:
  match ripe:
    case False{}:
      {==}
    case True{}:
      %Equal.sym(Maybe<&2, G.Work>, G.give(parts(g, fu, e1, e2), t, Some{6n}, Game.East{}, B.supply(8n), 0n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), givenc(Two.can(U32.is_le(M.gap(), lc), bc), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), feedc(a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, done, todo, sold, lost)) :
        {G.fed(_, level, unit, count, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == fill_ofc(Two.mfed(Two.can(U32.is_le(M.gap(), lc), bc), 6n, level, unit, count, bc, nc, todo), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, done, sold, lost) : G.Fill}
      fed_gavec(Two.can(U32.is_le(M.gap(), lc), bc), level, unit, count, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost)

def fillgoc(k: Nat, f_: Two.Fd, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +lc: U32, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +unit: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.fill.go(k, parts(g, fu, e1, e2), t, Some{6n}, Game.East{}, 8n, unit, 0n, fill_ofc(f_, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, done, sold, lost)) == fill_ofc(Two.mfill.go(k, 6n, U32.is_le(M.gap(), lc), unit, f_), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, done, sold, lost) : G.Fill}:
  match k:
    case 0n:
      {==}
    case 1n+k2:
      match f_:
        case Two.Fd{+level, +count, +bc, +nc, +todo}:
          %Equal.sym(G.Fill, G.fed(G.ripe_give(Nat.is_le(unit, level), parts(g, fu, e1, e2), t, Some{6n}, Game.East{}, B.supply(8n), 0n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), level, unit, count, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), fill_ofc(Two.mfed(Nat.is_le(unit, level) && Two.can(U32.is_le(M.gap(), lc), bc), 6n, level, unit, count, bc, nc, todo), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, done, sold, lost),
            fedc(Nat.is_le(unit, level), level, unit, count, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, done, todo, sold, lost)) :
            {G.fill.go(k2, parts(g, fu, e1, e2), t, Some{6n}, Game.East{}, 8n, unit, 0n, _) == fill_ofc(Two.mfill.go(k2, 6n, U32.is_le(M.gap(), lc), unit, Two.mfed(Nat.is_le(unit, level) && Two.can(U32.is_le(M.gap(), lc), bc), 6n, level, unit, count, bc, nc, todo)), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, done, sold, lost) : G.Fill}
          fillgoc(k2, Two.mfed(Nat.is_le(unit, level) && Two.can(U32.is_le(M.gap(), lc), bc), 6n, level, unit, count, bc, nc, todo), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, unit, done, sold, lost)

def cappedc(f_: Two.Fd, +unit: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +lc: U32, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) -> {G.capped(unit, fill_ofc(f_, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, done, sold, lost)) == fill_ofc(Two.mcap(unit, f_), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, done, sold, lost) : G.Fill}:
  match f_:
    case Two.Fd{level, count, b, n, todo}:
      {==}

# The whole feed: the backlog grows by the rate, up to six items go in, the backlog is capped.
def fillc(+rate: R.Rate, +level: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.fill(G.Feed{Some{6n}, Game.East{}, 8n, 0n, rate}, parts(g, fu, e1, e2), t, level, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) ==
     fill_ofc(Two.mfill(6n, U32.is_le(M.gap(), lc), R.num(rate), R.den(rate), level, bc, nc, todo), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, done, sold, lost) : G.Fill}:
  +unit = {R.den(rate) : Nat}
  %Equal.sym(G.Fill, G.fill.go(6n, parts(g, fu, e1, e2), t, Some{6n}, Game.East{}, 8n, unit, 0n, fill_ofc(Two.Fd{Nat.add(R.num(rate), level), 0n, bc, nc, todo}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, done, sold, lost)), fill_ofc(Two.mfill.go(6n, 6n, U32.is_le(M.gap(), lc), unit, Two.Fd{Nat.add(R.num(rate), level), 0n, bc, nc, todo}), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, done, sold, lost), fillgoc(6n, Two.Fd{Nat.add(R.num(rate), level), 0n, bc, nc, todo}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, unit, done, sold, lost)) :
    {G.capped(unit, _) == fill_ofc(Two.mfill(6n, U32.is_le(M.gap(), lc), R.num(rate), unit, level, bc, nc, todo), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, done, sold, lost) : G.Fill}
  cappedc(Two.mfill.go(6n, 6n, U32.is_le(M.gap(), lc), unit, Two.Fd{Nat.add(R.num(rate), level), 0n, bc, nc, todo}), unit, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, done, sold, lost)

def givens(ok: Bool, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> Maybe<&2, G.Work>:
  match ok:
    case True{}:
      Some{work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, Two.pushed(bs, 0), ls, 0n, n8, n9}, done, M.wake(Nat.is_eq(ns, 60n), 7n, todo), sold, lost)}
    case False{}:
      None{}

# The feed hands an item to belt 7 when its entrance is open and it holds fewer than three.
def feeds.at(open: Bool, bs: Two.Pos, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +er: {U32.is_le(M.gap(), ls) == open : Bool}, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.give(parts(g, fu, e1, e2), t, Some{7n}, Game.East{}, B.supply(9n), 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == givens(Two.can(open, bs), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}:
  match open bs:
    case True{} Two.P0{}:
      %Equal.sym(Bool, U32.is_le(M.gap(), ls), True{}, er) : {G.sent(G.taken(G.belt_in(_ && True{}, load(2n, Two.P0{}), 2n, 0, ls)), parts(g, fu, e1, e2), t, Some{7n}, Game.East{}, B.supply(9n), 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, Two.P0{}, ls, ns, n8, n9}, done, todo, sold, lost)) == givens(True{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, Two.P0{}, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, U32.is_le(M.gap(), ls), True{}, er) : {Some{G.stored(G.belt_in(_ && True{}, load(2n, Two.P0{}), 2n, 0, ls), Nat.is_eq(ns, 60n), Some{7n}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, Two.P0{}, ls, ns, n8, n9}, done, todo, sold, lost))} == givens(True{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, Two.P0{}, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}
    case True{} Two.P1{+p}:
      %Equal.sym(Bool, U32.is_le(M.gap(), ls), True{}, er) : {G.sent(G.taken(G.belt_in(_ && True{}, load(2n, Two.P1{p}), 2n, 0, ls)), parts(g, fu, e1, e2), t, Some{7n}, Game.East{}, B.supply(9n), 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, Two.P1{p}, ls, ns, n8, n9}, done, todo, sold, lost)) == givens(True{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, Two.P1{p}, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, U32.is_le(M.gap(), ls), True{}, er) : {Some{G.stored(G.belt_in(_ && True{}, load(2n, Two.P1{p}), 2n, 0, ls), Nat.is_eq(ns, 60n), Some{7n}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, Two.P1{p}, ls, ns, n8, n9}, done, todo, sold, lost))} == givens(True{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, Two.P1{p}, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}
    case True{} Two.P2{+p, +q}:
      %Equal.sym(Bool, U32.is_le(M.gap(), ls), True{}, er) : {G.sent(G.taken(G.belt_in(_ && True{}, load(2n, Two.P2{p, q}), 2n, 0, ls)), parts(g, fu, e1, e2), t, Some{7n}, Game.East{}, B.supply(9n), 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, Two.P2{p, q}, ls, ns, n8, n9}, done, todo, sold, lost)) == givens(True{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, Two.P2{p, q}, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, U32.is_le(M.gap(), ls), True{}, er) : {Some{G.stored(G.belt_in(_ && True{}, load(2n, Two.P2{p, q}), 2n, 0, ls), Nat.is_eq(ns, 60n), Some{7n}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, Two.P2{p, q}, ls, ns, n8, n9}, done, todo, sold, lost))} == givens(True{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, Two.P2{p, q}, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}
    case True{} Two.P3{+p, +q, +r}:
      %Equal.sym(Bool, U32.is_le(M.gap(), ls), True{}, er) : {G.sent(G.taken(G.belt_in(_ && True{}, load(2n, Two.P3{p, q, r}), 2n, 0, ls)), parts(g, fu, e1, e2), t, Some{7n}, Game.East{}, B.supply(9n), 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, Two.P3{p, q, r}, ls, ns, n8, n9}, done, todo, sold, lost)) == givens(False{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, Two.P3{p, q, r}, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}
    case False{} Two.P0{}:
      %Equal.sym(Bool, U32.is_le(M.gap(), ls), False{}, er) : {G.sent(G.taken(G.belt_in(_ && True{}, load(2n, Two.P0{}), 2n, 0, ls)), parts(g, fu, e1, e2), t, Some{7n}, Game.East{}, B.supply(9n), 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, Two.P0{}, ls, ns, n8, n9}, done, todo, sold, lost)) == givens(False{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, Two.P0{}, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}
    case False{} Two.P1{+p}:
      %Equal.sym(Bool, U32.is_le(M.gap(), ls), False{}, er) : {G.sent(G.taken(G.belt_in(_ && True{}, load(2n, Two.P1{p}), 2n, 0, ls)), parts(g, fu, e1, e2), t, Some{7n}, Game.East{}, B.supply(9n), 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, Two.P1{p}, ls, ns, n8, n9}, done, todo, sold, lost)) == givens(False{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, Two.P1{p}, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}
    case False{} Two.P2{+p, +q}:
      %Equal.sym(Bool, U32.is_le(M.gap(), ls), False{}, er) : {G.sent(G.taken(G.belt_in(_ && True{}, load(2n, Two.P2{p, q}), 2n, 0, ls)), parts(g, fu, e1, e2), t, Some{7n}, Game.East{}, B.supply(9n), 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, Two.P2{p, q}, ls, ns, n8, n9}, done, todo, sold, lost)) == givens(False{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, Two.P2{p, q}, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}
    case False{} Two.P3{+p, +q, +r}:
      %Equal.sym(Bool, U32.is_le(M.gap(), ls), False{}, er) : {G.sent(G.taken(G.belt_in(_ && True{}, load(2n, Two.P3{p, q, r}), 2n, 0, ls)), parts(g, fu, e1, e2), t, Some{7n}, Game.East{}, B.supply(9n), 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, Two.P3{p, q, r}, ls, ns, n8, n9}, done, todo, sold, lost)) == givens(False{}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, Two.P3{p, q, r}, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}

def feeds(+a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {G.give(parts(g, fu, e1, e2), t, Some{7n}, Game.East{}, B.supply(9n), 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == givens(Two.can(U32.is_le(M.gap(), ls), bs), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost) : Maybe<&2, G.Work>}:
  feeds.at(U32.is_le(M.gap(), ls), bs, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, ns, n8, n9, {==}, g, fu, e1, e2, t, done, todo, sold, lost)

def fill_ofs(f_: Two.Fd, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +ls: U32, +n8: Nat, +n9: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) -> G.Fill:
  match f_:
    case Two.Fd{level, count, b, n, todo}:
      G.Fill{level, count, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, b, ls, n, n8, n9}, done, todo, sold, lost)}

def fed_gaves(ok: Bool, +level: Nat, +unit: Nat, +count: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.fed(givens(ok, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), level, unit, count, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == fill_ofs(Two.mfed(ok, 7n, level, unit, count, bs, ns, todo), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, done, sold, lost) : G.Fill}:
  match ok:
    case True{}:
      {==}
    case False{}:
      {==}

def feds(ripe: Bool, +level: Nat, +unit: Nat, +count: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.fed(G.ripe_give(ripe, parts(g, fu, e1, e2), t, Some{7n}, Game.East{}, B.supply(9n), 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), level, unit, count, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) ==
     fill_ofs(Two.mfed(ripe && Two.can(U32.is_le(M.gap(), ls), bs), 7n, level, unit, count, bs, ns, todo), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, done, sold, lost) : G.Fill}:
  match ripe:
    case False{}:
      {==}
    case True{}:
      %Equal.sym(Maybe<&2, G.Work>, G.give(parts(g, fu, e1, e2), t, Some{7n}, Game.East{}, B.supply(9n), 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), givens(Two.can(U32.is_le(M.gap(), ls), bs), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost), feeds(a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, done, todo, sold, lost)) :
        {G.fed(_, level, unit, count, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) == fill_ofs(Two.mfed(Two.can(U32.is_le(M.gap(), ls), bs), 7n, level, unit, count, bs, ns, todo), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, done, sold, lost) : G.Fill}
      fed_gaves(Two.can(U32.is_le(M.gap(), ls), bs), level, unit, count, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, done, todo, sold, lost)

def fillgos(k: Nat, f_: Two.Fd, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +ls: U32, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +unit: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.fill.go(k, parts(g, fu, e1, e2), t, Some{7n}, Game.East{}, 9n, unit, 2n, fill_ofs(f_, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, done, sold, lost)) == fill_ofs(Two.mfill.go(k, 7n, U32.is_le(M.gap(), ls), unit, f_), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, done, sold, lost) : G.Fill}:
  match k:
    case 0n:
      {==}
    case 1n+k2:
      match f_:
        case Two.Fd{+level, +count, +bs, +ns, +todo}:
          %Equal.sym(G.Fill, G.fed(G.ripe_give(Nat.is_le(unit, level), parts(g, fu, e1, e2), t, Some{7n}, Game.East{}, B.supply(9n), 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), level, unit, count, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)), fill_ofs(Two.mfed(Nat.is_le(unit, level) && Two.can(U32.is_le(M.gap(), ls), bs), 7n, level, unit, count, bs, ns, todo), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, done, sold, lost),
            feds(Nat.is_le(unit, level), level, unit, count, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, done, todo, sold, lost)) :
            {G.fill.go(k2, parts(g, fu, e1, e2), t, Some{7n}, Game.East{}, 9n, unit, 2n, _) == fill_ofs(Two.mfill.go(k2, 7n, U32.is_le(M.gap(), ls), unit, Two.mfed(Nat.is_le(unit, level) && Two.can(U32.is_le(M.gap(), ls), bs), 7n, level, unit, count, bs, ns, todo)), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, done, sold, lost) : G.Fill}
          fillgos(k2, Two.mfed(Nat.is_le(unit, level) && Two.can(U32.is_le(M.gap(), ls), bs), 7n, level, unit, count, bs, ns, todo), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, g, fu, e1, e2, t, unit, done, sold, lost)

def cappeds(f_: Two.Fd, +unit: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +ls: U32, +n8: Nat, +n9: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) -> {G.capped(unit, fill_ofs(f_, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, done, sold, lost)) == fill_ofs(Two.mcap(unit, f_), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, done, sold, lost) : G.Fill}:
  match f_:
    case Two.Fd{level, count, b, n, todo}:
      {==}

# The whole feed: the backlog grows by the rate, up to six items go in, the backlog is capped.
def fills(+rate: R.Rate, +level: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.fill(G.Feed{Some{7n}, Game.East{}, 9n, 2n, rate}, parts(g, fu, e1, e2), t, level, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)) ==
     fill_ofs(Two.mfill(7n, U32.is_le(M.gap(), ls), R.num(rate), R.den(rate), level, bs, ns, todo), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, done, sold, lost) : G.Fill}:
  +unit = {R.den(rate) : Nat}
  %Equal.sym(G.Fill, G.fill.go(6n, parts(g, fu, e1, e2), t, Some{7n}, Game.East{}, 9n, unit, 2n, fill_ofs(Two.Fd{Nat.add(R.num(rate), level), 0n, bs, ns, todo}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, done, sold, lost)), fill_ofs(Two.mfill.go(6n, 7n, U32.is_le(M.gap(), ls), unit, Two.Fd{Nat.add(R.num(rate), level), 0n, bs, ns, todo}), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, done, sold, lost), fillgos(6n, Two.Fd{Nat.add(R.num(rate), level), 0n, bs, ns, todo}, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, g, fu, e1, e2, t, unit, done, sold, lost)) :
    {G.capped(unit, _) == fill_ofs(Two.mfill(7n, U32.is_le(M.gap(), ls), R.num(rate), unit, level, bs, ns, todo), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, done, sold, lost) : G.Fill}
  cappeds(Two.mfill.go(6n, 7n, U32.is_le(M.gap(), ls), unit, Two.Fd{Nat.add(R.num(rate), level), 0n, bs, ns, todo}), unit, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, done, sold, lost)

# ---- The update loop, in short ----

def mvis(i: Nat, z: Two.Z, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> Two.St:
  match i z:
    case 0n Two.Z{Two.Sk{+a1, +a2, +f}, Two.Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}:
      vis0(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, g, fu, e1, e2, t, done, todo, sold, lost)
    case 1n Two.Z{Two.Sk{+a1, +a2, +f}, Two.Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}:
      vis1(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, g, fu, e1, e2, t, done, todo, sold, lost)
    case 2n Two.Z{Two.Sk{+a1, +a2, +f}, Two.Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}:
      Two.St{Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, 2n <> done, todo, sold, lost}
    case 3n Two.Z{Two.Sk{+a1, +a2, +f}, Two.Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}:
      Two.vis3(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)
    case 4n Two.Z{Two.Sk{+a1, +a2, +f}, Two.Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}:
      Two.St{Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, 4n <> done, todo, sold, lost}
    case 5n Two.Z{Two.Sk{+a1, +a2, +f}, Two.Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}:
      Two.St{Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, 5n <> done, todo, sold, lost}
    case 6n Two.Z{Two.Sk{+a1, +a2, +f}, Two.Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}:
      Two.vis6(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)
    case 7n Two.Z{Two.Sk{+a1, +a2, +f}, Two.Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}:
      Two.vis7(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)
    case 8n Two.Z{Two.Sk{+a1, +a2, +f}, Two.Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}:
      Two.vis8(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)
    case 9n Two.Z{Two.Sk{+a1, +a2, +f}, Two.Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}:
      Two.vis9(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, todo, sold, lost)
    case 10n Two.Z{Two.Sk{+a1, +a2, +f}, Two.Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}:
      Two.St{Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, 10n <> done, todo, sold, lost}
    case 11n+(+j) Two.Z{Two.Sk{+a1, +a2, +f}, Two.Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}:
      Two.St{Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, (11n+j) <> done, todo, sold, True{}}

def mrun(fuel: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, st: Two.St) -> Two.St:
  match fuel:
    case 0n:
      match st:
        case Two.St{z, done, Nil{}, sold, lost}:
          Two.St{z, done, Nil{}, sold, lost}
        case Two.St{z, done, todo, sold, lost}:
          Two.St{z, done, todo, sold, True{}}
    case 1n+k:
      match st:
        case Two.St{z, done, Nil{}, sold, lost}:
          Two.St{z, done, Nil{}, sold, lost}
        case Two.St{z, done, Con{i, rest}, sold, lost}:
          mrun(k, g, fu, e1, e2, t, mvis(i, z, g, fu, e1, e2, t, done, rest, sold, lost))

# The model's update loop on this print is the short loop, for every order and fuel.
def run_eq(fuel: Nat, st: Two.St, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick) -> {G.run(fuel, parts(g, fu, e1, e2), t, wk(st)) == wk(mrun(fuel, g, fu, e1, e2, t, st)) : G.Work}:
  match fuel:
    case 0n:
      match st:
        case Two.St{z, done, Nil{}, sold, lost}:
          {==}
        case Two.St{z, done, Con{i, rest}, sold, lost}:
          {==}
    case 1n+(+k):
      match st:
        case Two.St{z, +done, Nil{}, +sold, +lost}:
          {==}
        case Two.St{Two.Z{Two.Sk{+a1, +a2, +f}, Two.Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, +done, Con{0n, +rest}, +sold, +lost}:
          %Equal.sym(G.Work, G.visit(Some{G.Craft{Rs.blast_mixer(), [a1, m1, s1], p1, t1}}, Some{G.Oven{True{}, True{}, g, fu, Two.near1(e1)}}, parts(g, fu, e1, e2), t, 0n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost)), wk(vis0(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, g, fu, e1, e2, t, done, rest, sold, lost)), visit0(a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, done, rest, sold, lost)) :
            {G.run(k, parts(g, fu, e1, e2), t, _) == wk(mrun(k, g, fu, e1, e2, t, vis0(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, g, fu, e1, e2, t, done, rest, sold, lost))) : G.Work}
          run_eq(k, vis0(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, g, fu, e1, e2, t, done, rest, sold, lost), g, fu, e1, e2, t)
        case Two.St{Two.Z{Two.Sk{+a1, +a2, +f}, Two.Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, +done, Con{1n, +rest}, +sold, +lost}:
          %Equal.sym(G.Work, G.visit(Some{G.Craft{Rs.blast_mixer(), [a2, m2, s2], p2, t2}}, Some{G.Oven{True{}, True{}, g, fu, Two.near2(e2)}}, parts(g, fu, e1, e2), t, 1n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost)), wk(vis1(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, g, fu, e1, e2, t, done, rest, sold, lost)), visit1(a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, done, rest, sold, lost)) :
            {G.run(k, parts(g, fu, e1, e2), t, _) == wk(mrun(k, g, fu, e1, e2, t, vis1(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, g, fu, e1, e2, t, done, rest, sold, lost))) : G.Work}
          run_eq(k, vis1(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, g, fu, e1, e2, t, done, rest, sold, lost), g, fu, e1, e2, t)
        case Two.St{Two.Z{Two.Sk{+a1, +a2, +f}, Two.Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, +done, Con{2n, +rest}, +sold, +lost}:
          %Equal.sym(G.Work, G.visit(Some{flips(f)}, Some{G.Gate{B.Sort{}, Some{2n}, B.Four{Some{3n}, Some{4n}, Some{6n}, Some{0n}}}}, parts(g, fu, e1, e2), t, 2n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost)), wk(Two.St{Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, 2n <> done, rest, sold, lost}), visit2(a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, done, rest, sold, lost)) :
            {G.run(k, parts(g, fu, e1, e2), t, _) == wk(mrun(k, g, fu, e1, e2, t, Two.St{Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, 2n <> done, rest, sold, lost})) : G.Work}
          run_eq(k, Two.St{Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, 2n <> done, rest, sold, lost}, g, fu, e1, e2, t)
        case Two.St{Two.Z{Two.Sk{+a1, +a2, +f}, Two.Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, +done, Con{3n, +rest}, +sold, +lost}:
          %Equal.sym(G.Work, G.visit(Some{G.Belt{load(1n, bo), lo, no}}, Some{G.Track{18790482, False{}, Game.East{}, Some{10n}, False{}}}, parts(g, fu, e1, e2), t, 3n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost)), wk(Two.vis3(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost)), visit3(bo, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, done, rest, sold, lost)) :
            {G.run(k, parts(g, fu, e1, e2), t, _) == wk(mrun(k, g, fu, e1, e2, t, Two.vis3(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost))) : G.Work}
          run_eq(k, Two.vis3(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost), g, fu, e1, e2, t)
        case Two.St{Two.Z{Two.Sk{+a1, +a2, +f}, Two.Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, +done, Con{4n, +rest}, +sold, +lost}:
          %Equal.sym(G.Work, G.visit(Some{flips(h)}, Some{G.Gate{B.Invert{}, Some{2n}, B.Four{Some{5n}, Some{1n}, Some{7n}, Some{2n}}}}, parts(g, fu, e1, e2), t, 4n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost)), wk(Two.St{Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, 4n <> done, rest, sold, lost}), visit4(a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, done, rest, sold, lost)) :
            {G.run(k, parts(g, fu, e1, e2), t, _) == wk(mrun(k, g, fu, e1, e2, t, Two.St{Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, 4n <> done, rest, sold, lost})) : G.Work}
          run_eq(k, Two.St{Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, 4n <> done, rest, sold, lost}, g, fu, e1, e2, t)
        case Two.St{Two.Z{Two.Sk{+a1, +a2, +f}, Two.Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, +done, Con{5n, +rest}, +sold, +lost}:
          %Equal.sym(G.Work, G.visit(Some{G.Still{}}, Some{G.Fixed{}}, parts(g, fu, e1, e2), t, 5n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost)), wk(Two.St{Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, 5n <> done, rest, sold, lost}), visit5(a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, done, rest, sold, lost)) :
            {G.run(k, parts(g, fu, e1, e2), t, _) == wk(mrun(k, g, fu, e1, e2, t, Two.St{Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, 5n <> done, rest, sold, lost})) : G.Work}
          run_eq(k, Two.St{Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, 5n <> done, rest, sold, lost}, g, fu, e1, e2, t)
        case Two.St{Two.Z{Two.Sk{+a1, +a2, +f}, Two.Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, +done, Con{6n, +rest}, +sold, +lost}:
          %Equal.sym(G.Work, G.visit(Some{G.Belt{load(0n, bc), lc, nc}}, Some{G.Track{43003360, False{}, Game.East{}, Some{2n}, False{}}}, parts(g, fu, e1, e2), t, 6n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost)), wk(Two.vis6(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost)), visit6(bc, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, done, rest, sold, lost)) :
            {G.run(k, parts(g, fu, e1, e2), t, _) == wk(mrun(k, g, fu, e1, e2, t, Two.vis6(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost))) : G.Work}
          run_eq(k, Two.vis6(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost), g, fu, e1, e2, t)
        case Two.St{Two.Z{Two.Sk{+a1, +a2, +f}, Two.Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, +done, Con{7n, +rest}, +sold, +lost}:
          %Equal.sym(G.Work, G.visit(Some{G.Belt{load(2n, bs), ls, ns}}, Some{G.Track{43003360, False{}, Game.East{}, Some{4n}, False{}}}, parts(g, fu, e1, e2), t, 7n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost)), wk(Two.vis7(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost)), visit7(bs, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, ns, n8, n9, g, fu, e1, e2, t, done, rest, sold, lost)) :
            {G.run(k, parts(g, fu, e1, e2), t, _) == wk(mrun(k, g, fu, e1, e2, t, Two.vis7(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost))) : G.Work}
          run_eq(k, Two.vis7(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost), g, fu, e1, e2, t)
        case Two.St{Two.Z{Two.Sk{+a1, +a2, +f}, Two.Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, +done, Con{8n, +rest}, +sold, +lost}:
          %Equal.sym(G.Work, G.visit(Some{G.Belt{G.Empty{}, M.one(), n8}}, Some{G.Track{18790482, False{}, Game.East{}, Some{6n}, True{}}}, parts(g, fu, e1, e2), t, 8n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost)), wk(Two.vis8(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost)), visit8(a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, done, rest, sold, lost)) :
            {G.run(k, parts(g, fu, e1, e2), t, _) == wk(mrun(k, g, fu, e1, e2, t, Two.vis8(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost))) : G.Work}
          run_eq(k, Two.vis8(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost), g, fu, e1, e2, t)
        case Two.St{Two.Z{Two.Sk{+a1, +a2, +f}, Two.Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, +done, Con{9n, +rest}, +sold, +lost}:
          %Equal.sym(G.Work, G.visit(Some{G.Belt{G.Empty{}, M.one(), n9}}, Some{G.Track{18790482, False{}, Game.East{}, Some{7n}, True{}}}, parts(g, fu, e1, e2), t, 9n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost)), wk(Two.vis9(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost)), visit9(a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, done, rest, sold, lost)) :
            {G.run(k, parts(g, fu, e1, e2), t, _) == wk(mrun(k, g, fu, e1, e2, t, Two.vis9(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost))) : G.Work}
          run_eq(k, Two.vis9(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost), g, fu, e1, e2, t)
        case Two.St{Two.Z{Two.Sk{+a1, +a2, +f}, Two.Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, +done, Con{10n, +rest}, +sold, +lost}:
          %Equal.sym(G.Work, G.visit(Some{G.Still{}}, Some{G.Sink{1n}}, parts(g, fu, e1, e2), t, 10n, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost)), wk(Two.St{Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, 10n <> done, rest, sold, lost}), visit10(a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, done, rest, sold, lost)) :
            {G.run(k, parts(g, fu, e1, e2), t, _) == wk(mrun(k, g, fu, e1, e2, t, Two.St{Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, 10n <> done, rest, sold, lost})) : G.Work}
          run_eq(k, Two.St{Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, 10n <> done, rest, sold, lost}, g, fu, e1, e2, t)
        case Two.St{Two.Z{Two.Sk{+a1, +a2, +f}, Two.Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, +done, Con{11n+(+j), +rest}, +sold, +lost}:
          %Equal.sym(G.Work, G.visit(None{}, None{}, parts(g, fu, e1, e2), t, (11n+j), work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, done, rest, sold, lost)), wk(Two.St{Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, (11n+j) <> done, rest, sold, True{}}), visit11(j, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, done, rest, sold, lost)) :
            {G.run(k, parts(g, fu, e1, e2), t, _) == wk(mrun(k, g, fu, e1, e2, t, Two.St{Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, (11n+j) <> done, rest, sold, True{}})) : G.Work}
          run_eq(k, Two.St{Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, (11n+j) <> done, rest, sold, True{}}, g, fu, e1, e2, t)

def state(u: Two.U) -> G.State:
  match u:
    case Two.U{z, order, v1, v2, clock, warm, fault}:
      G.State{cells(z), order, [v1, v2], clock, warm, fault}

def after_of(k: Two.Tk) -> G.After:
  match k:
    case Two.Tk{+u, sold, coal, sand}:
      G.After{state(u), M.deliver(Two.fault_of(u), sold)}

def mt2(f2: Two.Fd, lv1: Nat, c1: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +ls: U32, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, now: Nat, fault: Bool) -> Two.Tk:
  match f2:
    case Two.Fd{level, count, bs, ns, todo}:
      Two.mt3(mrun(44n, g, fu, e1, e2, t, Two.St{Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, Nil{}, todo, 0n, False{}}), lv1, level, c1, count, now, fault)

def mt1(f1: Two.Fd, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +lc: U32, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +r2: R.Rate, v2: Nat, +t: B.Tick, now: Nat, fault: Bool) -> Two.Tk:
  match f1:
    case Two.Fd{level, count, bc, nc, todo}:
      mt2(Two.mfill(7n, U32.is_le(M.gap(), ls), R.num(r2), R.den(r2), v2, bs, ns, todo), level, count, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, g, fu, e1, e2, t, now, fault)

def mtick(+g: U32, +fu: U32, +e1: Bool, +e2: Bool, +r1: R.Rate, +r2: R.Rate, u: Two.U) -> Two.Tk:
  match u:
    case Two.U{Two.Z{Two.Sk{+a1, +a2, +f}, Two.Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, order, v1, v2, +clock, warm, fault}:
      mt1(Two.mfill(6n, U32.is_le(M.gap(), lc), R.num(r1), R.den(r1), v1, bc, nc, order), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, g, fu, e1, e2, r2, v2, B.tick_of(B.later(clock), warm), B.later(clock), fault)

def tick3(st: Two.St, +lv1: Nat, +lv2: Nat, +c1: Nat, +c2: Nat, +now: Nat, +fault: Bool) ->
    {G.close(G.Pour{[lv1, lv2], wk(st)}, now, fault) == after_of(Two.mt3(st, lv1, lv2, c1, c2, now, fault)) : G.After}:
  match st:
    case Two.St{Two.Z{Two.Sk{+a1, +a2, +f}, Two.Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, +done, +todo, +sold, +lost}:
      %Equal.sym(Bool, lost || False{}, lost, Two.or_false(lost)) :
        {G.finish(fault || _, cells(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}), List.reverse.go(&2, Nat, done, todo), [lv1, lv2], now, sold) ==
         after_of(Two.Tk{Two.U{Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, List.reverse.go(&2, Nat, done, todo), lv1, lv2, now, True{}, fault || lost}, sold, c1, c2}) : G.After}
      {==}

def tick2(f2: Two.Fd, +lv1: Nat, +c1: Nat, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +bc: Two.Pos, +lc: U32, +nc: Nat, +ls: U32, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick, +now: Nat, +fault: Bool, +wold: G.Work) ->
    {G.close(G.ran(parts(g, fu, e1, e2), t, G.absorb(fill_ofs(f2, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, Nil{}, 0n, False{}), G.Pour{[lv1], wold})), now, fault) ==
     after_of(mt2(f2, lv1, c1, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, g, fu, e1, e2, t, now, fault)) : G.After}:
  match f2:
    case Two.Fd{+level, +count, +bs, +ns, +todo}:
      %Equal.sym(G.Work, G.run(44n, parts(g, fu, e1, e2), t, wk(Two.St{Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, Nil{}, todo, 0n, False{}})), wk(mrun(44n, g, fu, e1, e2, t, Two.St{Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, Nil{}, todo, 0n, False{}})), run_eq(44n, Two.St{Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, Nil{}, todo, 0n, False{}}, g, fu, e1, e2, t)) :
        {G.close(G.Pour{[lv1, level], _}, now, fault) == after_of(Two.mt3(mrun(44n, g, fu, e1, e2, t, Two.St{Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, Nil{}, todo, 0n, False{}}), lv1, level, c1, count, now, fault)) : G.After}
      tick3(mrun(44n, g, fu, e1, e2, t, Two.St{Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, Nil{}, todo, 0n, False{}}), lv1, level, c1, count, now, fault)

def tick1(f1: Two.Fd, +a1: Nat, +a2: Nat, +f: Bool, +s1: Nat, +s2: Nat, +h: Bool, +m1: Nat, +p1: U32, +t1: Nat, +m2: Nat, +p2: U32, +t2: Nat, +bo: Two.Pos, +lo: U32, +no: Nat, +lc: U32, +bs: Two.Pos, +ls: U32, +ns: Nat, +n8: Nat, +n9: Nat, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +r2: R.Rate, +v2: Nat, +t: B.Tick, +now: Nat, +fault: Bool, +wold: G.Work) ->
    {G.close(G.ran(parts(g, fu, e1, e2), t, G.pour([G.Feed{Some{7n}, Game.East{}, 9n, 2n, r2}], parts(g, fu, e1, e2), t, [v2],
       G.absorb(fill_ofc(f1, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, Nil{}, 0n, False{}), G.Pour{Nil{}, wold}))), now, fault) ==
     after_of(mt1(f1, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, g, fu, e1, e2, r2, v2, t, now, fault)) : G.After}:
  match f1:
    case Two.Fd{+level, +count, +bc, +nc, +todo}:
      %Equal.sym(G.Fill, G.fill(G.Feed{Some{7n}, Game.East{}, 9n, 2n, r2}, parts(g, fu, e1, e2), t, v2, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, Nil{}, todo, 0n, False{})), fill_ofs(Two.mfill(7n, U32.is_le(M.gap(), ls), R.num(r2), R.den(r2), v2, bs, ns, todo), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, Nil{}, 0n, False{}), fills(r2, v2, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, Nil{}, todo, 0n, False{})) :
        {G.close(G.ran(parts(g, fu, e1, e2), t, G.absorb(_, G.Pour{[level], work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, Nil{}, todo, 0n, False{})})), now, fault) ==
         after_of(mt2(Two.mfill(7n, U32.is_le(M.gap(), ls), R.num(r2), R.den(r2), v2, bs, ns, todo), level, count, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, g, fu, e1, e2, t, now, fault)) : G.After}
      tick2(Two.mfill(7n, U32.is_le(M.gap(), ls), R.num(r2), R.den(r2), v2, bs, ns, todo), level, count, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, ls, n8, n9, g, fu, e1, e2, t, now, fault, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, Nil{}, todo, 0n, False{}))

# One tick of the model on this print is one tick of the short machine: for every
# order of the neighbours (e1, e2), craft clock (g, fu), supply (r1, r2) and state.
def tick_eq(u: Two.U, +g: U32, +fu: U32, +e1: Bool, +e2: Bool, +r1: R.Rate, +r2: R.Rate) -> {G.tick(G.Plant{parts(g, fu, e1, e2), feeds2(r1, r2), 0n}, state(u)) == after_of(mtick(g, fu, e1, e2, r1, r2, u)) : G.After}:
  match u:
    case Two.U{Two.Z{Two.Sk{+a1, +a2, +f}, Two.Sk{+s1, +s2, +h}, +m1, +p1, +t1, +m2, +p2, +t2, +bo, +lo, +no, +bc, +lc, +nc, +bs, +ls, +ns, +n8, +n9}, +order, +v1, +v2, +clock, +warm, +fault}:
      +now = {B.later(clock) : Nat}
      +t = {B.tick_of(now, warm) : B.Tick}
      %Equal.sym(G.Fill, G.fill(G.Feed{Some{6n}, Game.East{}, 8n, 0n, r1}, parts(g, fu, e1, e2), t, v1, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, Nil{}, order, 0n, False{})), fill_ofc(Two.mfill(6n, U32.is_le(M.gap(), lc), R.num(r1), R.den(r1), v1, bc, nc, order), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, Nil{}, 0n, False{}), fillc(r1, v1, a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9, g, fu, e1, e2, t, Nil{}, order, 0n, False{})) :
        {G.close(G.ran(parts(g, fu, e1, e2), t, G.pour([G.Feed{Some{7n}, Game.East{}, 9n, 2n, r2}], parts(g, fu, e1, e2), t, [v2], G.absorb(_, G.Pour{Nil{}, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, Nil{}, order, 0n, False{})}))), now, fault) ==
         after_of(mt1(Two.mfill(6n, U32.is_le(M.gap(), lc), R.num(r1), R.den(r1), v1, bc, nc, order), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, g, fu, e1, e2, r2, v2, t, now, fault)) : G.After}
      tick1(Two.mfill(6n, U32.is_le(M.gap(), lc), R.num(r1), R.den(r1), v1, bc, nc, order), a1, a2, f, s1, s2, h, m1, p1, t1, m2, p2, t2, bo, lo, no, lc, bs, ls, ns, n8, n9, g, fu, e1, e2, r2, v2, t, now, fault, work(Two.Z{Two.Sk{a1, a2, f}, Two.Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}, Nil{}, order, 0n, False{}))

def mreport(x: Two.Run) -> Two.Tk:
  match x:
    case Two.Run{Two.Env{+g, +fu, +e1, +e2, +r1, +r2}, +u}:
      mtick(g, fu, e1, e2, r1, r2, u)

def mstep(x: Two.Run) -> Two.Run:
  match x:
    case Two.Run{Two.Env{+g, +fu, +e1, +e2, +r1, +r2}, +u}:
      Two.Run{Two.Env{g, fu, e1, e2, r1, r2}, Two.u_of(mtick(g, fu, e1, e2, r1, r2, u))}

# The model's state for a state of the short machine.
def emb(x: Two.Run) -> G.Live:
  match x:
    case Two.Run{Two.Env{g, fu, e1, e2, r1, r2}, u}:
      G.Live{G.Plant{parts(g, fu, e1, e2), feeds2(r1, r2), 0n}, state(u)}

def after_tk(k: Two.Tk, +m: G.Plant) -> {G.after(m, after_of(k)) == G.Live{m, state(Two.u_of(k))} : G.Live}:
  match k:
    case Two.Tk{u, sold, coal, sand}:
      {==}

# A step of the model is a step of the short machine.
def step_eq(+x: Two.Run) -> {G.step(emb(x)) == emb(mstep(x)) : G.Live}:
  match x:
    case Two.Run{Two.Env{+g, +fu, +e1, +e2, +r1, +r2}, +u}:
      %Equal.sym(G.After, G.tick(G.Plant{parts(g, fu, e1, e2), feeds2(r1, r2), 0n}, state(u)), after_of(mtick(g, fu, e1, e2, r1, r2, u)), tick_eq(u, g, fu, e1, e2, r1, r2)) :
        {G.after(G.Plant{parts(g, fu, e1, e2), feeds2(r1, r2), 0n}, _) == G.Live{G.Plant{parts(g, fu, e1, e2), feeds2(r1, r2), 0n}, state(Two.u_of(mtick(g, fu, e1, e2, r1, r2, u)))} : G.Live}
      after_tk(mtick(g, fu, e1, e2, r1, r2, u), G.Plant{parts(g, fu, e1, e2), feeds2(r1, r2), 0n})

def glass_of(k: Two.Tk) -> {G.report_of(after_of(k)) == Two.msold(k) : Nat}:
  match k:
    case Two.Tk{+u, sold, coal, sand}:
      {==}

def glass_eq(x: Two.Run) -> {G.report(emb(x)) == Two.msold(mreport(x)) : Nat}:
  match x:
    case Two.Run{Two.Env{+g, +fu, +e1, +e2, +r1, +r2}, +u}:
      %Equal.sym(G.After, G.tick(G.Plant{parts(g, fu, e1, e2), feeds2(r1, r2), 0n}, state(u)), after_of(mtick(g, fu, e1, e2, r1, r2, u)), tick_eq(u, g, fu, e1, e2, r1, r2)) :
        {G.report_of(_) == Two.msold(mtick(g, fu, e1, e2, r1, r2, u)) : Nat}
      glass_of(mtick(g, fu, e1, e2, r1, r2, u))

def run0(+t: M.Timing, +l: B.Luck, c: R.Rate, s: R.Rate) -> Two.Run:
  Two.Run{Two.Env{Two.gain_of(t), full_of(t), Two.turn1(l), Two.turn2(l), R.per_tick(c), R.per_tick(s)}, Two.u0()}

def started(l: B.Luck, +c: R.Rate, +s: R.Rate) ->
    {G.start(Rs.blast_compound(), G.site(two_fed(c, s)), l, Bool.not(G.placed(two_fed(c, s))) || G.dock_short(G.site(two_fed(c, s)), l)) == state(Two.u0()) : G.State}:
  match l:
    case B.Luck{o, u}:
      {==}

# The model's start state for this print, for every timing, luck and supply.
def init_eq(+t: M.Timing, +l: B.Luck, +c: R.Rate, +s: R.Rate) -> {G.init(G.Job{Rs.blast_compound(), two_fed(c, s), t, l}) == emb(run0(t, l, c, s)) : G.Live}:
  %Equal.sym(G.Plant, G.compile(G.Job{Rs.blast_compound(), two_fed(c, s), t, l}), G.Plant{parts(Two.gain_of(t), full_of(t), Two.turn1(l), Two.turn2(l)), feeds2(R.per_tick(c), R.per_tick(s)), 0n}, compiled(t, l, c, s)) :
    {G.Live{_, G.start(Rs.blast_compound(), G.site(two_fed(c, s)), l, Bool.not(G.placed(two_fed(c, s))) || G.dock_short(G.site(two_fed(c, s)), l))} == emb(run0(t, l, c, s)) : G.Live}
  %Equal.sym(G.State, G.start(Rs.blast_compound(), G.site(two_fed(c, s)), l, Bool.not(G.placed(two_fed(c, s))) || G.dock_short(G.site(two_fed(c, s)), l)), state(Two.u0()), started(l, c, s)) :
    {G.Live{G.Plant{parts(Two.gain_of(t), full_of(t), Two.turn1(l), Two.turn2(l)), feeds2(R.per_tick(c), R.per_tick(s)), 0n}, _} == emb(run0(t, l, c, s)) : G.Live}
  {==}
