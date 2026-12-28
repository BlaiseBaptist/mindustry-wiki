import Base
import ../../model/Blocks.bend as B
import ../../model/Game.bend as Game
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R
import ../../model/Law.bend as L
import ../../model/Strips.bend as S

# One design for each of the 23 skeletons of explore/strips that leak, and dry ones: four smelters in
# 11x2 with the smelters at x = 0, 3, 6, 9 (node at 5, 0) or 0, 3, 5, 9 (node at 7, 0). a and b are the
# rates of the coal and the sand inlet; the proofs hold for all.

# Every block between the smelters serves its last neighbour first: the outside, if it is an outlet.
def sink_first() -> B.Luck:
  B.Luck{[B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[3n]}, B.Row{[3n]}, B.Row{[3n]}, B.Row{[3n]}, B.Row{[3n]}], []}

def leak_0(+a: R.Rate, +b: R.Rate) -> B.Design:
  B.Design{B.Layout{11n, 2n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 2n, 0n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 8n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 5n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 8n, 1n, Game.East{}, None{}, Some{Game.Link{2n, 1n}}, []},
      B.Tile{B.Node{}, 5n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{6n, 0n}, Game.Link{9n, 0n}, Game.Link{2n, 1n}, Game.Link{8n, 1n}]}]},
    [P.Inlet{8n, 1n, Game.North{}, M.Sand{}, a}, P.Inlet{2n, 1n, Game.North{}, M.Coal{}, b}], [P.Outlet{2n, 0n, Game.South{}}], [Game.Link{5n, 0n}]}

def leak_0_seen(+a: R.Rate, +b: R.Rate) -> M.Yes(S.leaks(leak_0(a, b), sink_first(), 17n)):
  {==}

def leak_0_fails(+q: R.Request, +n: Nat, +a: R.Rate, +b: R.Rate, +four: S.Needs_four(q, n), w: L.works(q, leak_0(a, b), n)) -> Empty:
  S.leak_fails(q, leak_0(a, b), n, S.needs_wanted(q, n, four), sink_first(), 17n, leak_0_seen(a, b), w)

def leak_1(+a: R.Rate, +b: R.Rate) -> B.Design:
  B.Design{B.Layout{11n, 2n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 0n, Game.East{}, None{}, Some{Game.Link{8n, 0n}}, []},
      B.Tile{B.Phase{}, 8n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 5n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 8n, 1n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Node{}, 5n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{6n, 0n}, Game.Link{9n, 0n}, Game.Link{2n, 0n}, Game.Link{8n, 0n}]}]},
    [P.Inlet{8n, 0n, Game.South{}, M.Sand{}, a}, P.Inlet{2n, 0n, Game.South{}, M.Coal{}, b}], [P.Outlet{8n, 1n, Game.North{}}], [Game.Link{5n, 0n}]}

def leak_1_seen(+a: R.Rate, +b: R.Rate) -> M.Yes(S.leaks(leak_1(a, b), sink_first(), 16n)):
  {==}

def leak_1_fails(+q: R.Request, +n: Nat, +a: R.Rate, +b: R.Rate, +four: S.Needs_four(q, n), w: L.works(q, leak_1(a, b), n)) -> Empty:
  S.leak_fails(q, leak_1(a, b), n, S.needs_wanted(q, n, four), sink_first(), 16n, leak_1_seen(a, b), w)

def leak_2(+a: R.Rate, +b: R.Rate) -> B.Design:
  B.Design{B.Layout{11n, 2n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 8n, 0n, Game.East{}, None{}, Some{Game.Link{2n, 0n}}, []},
      B.Tile{B.Titanium{}, 2n, 1n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 5n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 8n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 5n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{6n, 0n}, Game.Link{9n, 0n}, Game.Link{2n, 0n}, Game.Link{8n, 0n}]}]},
    [P.Inlet{8n, 0n, Game.South{}, M.Sand{}, a}, P.Inlet{2n, 0n, Game.South{}, M.Coal{}, b}], [P.Outlet{2n, 1n, Game.North{}}], [Game.Link{5n, 0n}]}

def leak_2_seen(+a: R.Rate, +b: R.Rate) -> M.Yes(S.leaks(leak_2(a, b), sink_first(), 16n)):
  {==}

def leak_2_fails(+q: R.Request, +n: Nat, +a: R.Rate, +b: R.Rate, +four: S.Needs_four(q, n), w: L.works(q, leak_2(a, b), n)) -> Empty:
  S.leak_fails(q, leak_2(a, b), n, S.needs_wanted(q, n, four), sink_first(), 16n, leak_2_seen(a, b), w)

def leak_3(+a: R.Rate, +b: R.Rate) -> B.Design:
  B.Design{B.Layout{11n, 2n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 8n, 0n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 1n, Game.East{}, None{}, Some{Game.Link{8n, 1n}}, []},
      B.Tile{B.Unloader{}, 5n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 8n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 5n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{6n, 0n}, Game.Link{9n, 0n}, Game.Link{2n, 1n}, Game.Link{8n, 1n}]}]},
    [P.Inlet{8n, 1n, Game.North{}, M.Sand{}, a}, P.Inlet{2n, 1n, Game.North{}, M.Coal{}, b}], [P.Outlet{8n, 0n, Game.South{}}], [Game.Link{5n, 0n}]}

def leak_3_seen(+a: R.Rate, +b: R.Rate) -> M.Yes(S.leaks(leak_3(a, b), sink_first(), 17n)):
  {==}

def leak_3_fails(+q: R.Request, +n: Nat, +a: R.Rate, +b: R.Rate, +four: S.Needs_four(q, n), w: L.works(q, leak_3(a, b), n)) -> Empty:
  S.leak_fails(q, leak_3(a, b), n, S.needs_wanted(q, n, four), sink_first(), 17n, leak_3_seen(a, b), w)

def leak_4(+a: R.Rate, +b: R.Rate) -> B.Design:
  B.Design{B.Layout{11n, 2n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 5n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 8n, 0n, Game.East{}, None{}, Some{Game.Link{2n, 0n}}, []},
      B.Tile{B.Titanium{}, 2n, 1n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Plastanium{}, 7n, 1n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Overflow{}, 8n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 7n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{5n, 0n}, Game.Link{9n, 0n}, Game.Link{2n, 0n}, Game.Link{8n, 0n}]}]},
    [P.Inlet{8n, 1n, Game.North{}, M.Sand{}, a}, P.Inlet{7n, 1n, Game.North{}, M.Coal{}, b}], [P.Outlet{2n, 1n, Game.North{}}], [Game.Link{7n, 0n}]}

def leak_4_seen(+a: R.Rate, +b: R.Rate) -> M.Yes(S.leaks(leak_4(a, b), sink_first(), 32n)):
  {==}

def leak_4_fails(+q: R.Request, +n: Nat, +a: R.Rate, +b: R.Rate, +four: S.Needs_four(q, n), w: L.works(q, leak_4(a, b), n)) -> Empty:
  S.leak_fails(q, leak_4(a, b), n, S.needs_wanted(q, n, four), sink_first(), 32n, leak_4_seen(a, b), w)

def leak_5(+a: R.Rate, +b: R.Rate) -> B.Design:
  B.Design{B.Layout{11n, 2n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 8n, 0n, Game.East{}, None{}, Some{Game.Link{2n, 0n}}, []},
      B.Tile{B.Phase{}, 2n, 1n, Game.East{}, None{}, Some{Game.Link{2n, 0n}}, []},
      B.Tile{B.Unloader{}, 5n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 8n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 5n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{6n, 0n}, Game.Link{9n, 0n}, Game.Link{2n, 0n}, Game.Link{8n, 0n}, Game.Link{2n, 1n}]}]},
    [P.Inlet{2n, 1n, Game.North{}, M.Sand{}, a}, P.Inlet{8n, 0n, Game.South{}, M.Coal{}, b}], [P.Outlet{2n, 0n, Game.South{}}], [Game.Link{5n, 0n}]}

def leak_5_seen(+a: R.Rate, +b: R.Rate) -> M.Yes(S.leaks(leak_5(a, b), sink_first(), 34n)):
  {==}

def leak_5_fails(+q: R.Request, +n: Nat, +a: R.Rate, +b: R.Rate, +four: S.Needs_four(q, n), w: L.works(q, leak_5(a, b), n)) -> Empty:
  S.leak_fails(q, leak_5(a, b), n, S.needs_wanted(q, n, four), sink_first(), 34n, leak_5_seen(a, b), w)

def leak_6(+a: R.Rate, +b: R.Rate) -> B.Design:
  B.Design{B.Layout{11n, 2n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 8n, 0n, Game.East{}, None{}, Some{Game.Link{2n, 0n}}, []},
      B.Tile{B.Phase{}, 2n, 1n, Game.East{}, None{}, Some{Game.Link{8n, 1n}}, []},
      B.Tile{B.Conveyor{}, 5n, 1n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 8n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 5n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{6n, 0n}, Game.Link{9n, 0n}, Game.Link{2n, 0n}, Game.Link{8n, 0n}, Game.Link{2n, 1n}, Game.Link{8n, 1n}]}]},
    [P.Inlet{2n, 1n, Game.North{}, M.Sand{}, a}, P.Inlet{8n, 0n, Game.South{}, M.Coal{}, b}], [P.Outlet{2n, 0n, Game.South{}}, P.Outlet{5n, 1n, Game.North{}}, P.Outlet{8n, 1n, Game.North{}}], [Game.Link{5n, 0n}]}

def leak_6_seen(+a: R.Rate, +b: R.Rate) -> M.Yes(S.leaks(leak_6(a, b), sink_first(), 33n)):
  {==}

def leak_6_fails(+q: R.Request, +n: Nat, +a: R.Rate, +b: R.Rate, +four: S.Needs_four(q, n), w: L.works(q, leak_6(a, b), n)) -> Empty:
  S.leak_fails(q, leak_6(a, b), n, S.needs_wanted(q, n, four), sink_first(), 33n, leak_6_seen(a, b), w)

def leak_7(+a: R.Rate, +b: R.Rate) -> B.Design:
  B.Design{B.Layout{11n, 2n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 8n, 0n, Game.East{}, None{}, Some{Game.Link{2n, 0n}}, []},
      B.Tile{B.Phase{}, 2n, 1n, Game.East{}, None{}, Some{Game.Link{8n, 1n}}, []},
      B.Tile{B.Unloader{}, 5n, 1n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Phase{}, 8n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 5n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{6n, 0n}, Game.Link{9n, 0n}, Game.Link{2n, 0n}, Game.Link{8n, 0n}, Game.Link{2n, 1n}, Game.Link{8n, 1n}]}]},
    [P.Inlet{8n, 0n, Game.South{}, M.Sand{}, a}, P.Inlet{2n, 1n, Game.North{}, M.Coal{}, b}], [P.Outlet{2n, 0n, Game.South{}}, P.Outlet{5n, 1n, Game.North{}}, P.Outlet{8n, 1n, Game.North{}}], [Game.Link{5n, 0n}]}

def leak_7_seen(+a: R.Rate, +b: R.Rate) -> M.Yes(S.leaks(leak_7(a, b), sink_first(), 33n)):
  {==}

def leak_7_fails(+q: R.Request, +n: Nat, +a: R.Rate, +b: R.Rate, +four: S.Needs_four(q, n), w: L.works(q, leak_7(a, b), n)) -> Empty:
  S.leak_fails(q, leak_7(a, b), n, S.needs_wanted(q, n, four), sink_first(), 33n, leak_7_seen(a, b), w)

def leak_8(+a: R.Rate, +b: R.Rate) -> B.Design:
  B.Design{B.Layout{11n, 2n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 0n, Game.East{}, None{}, Some{Game.Link{8n, 0n}}, []},
      B.Tile{B.Phase{}, 8n, 0n, Game.East{}, None{}, Some{Game.Link{8n, 1n}}, []},
      B.Tile{B.Unloader{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 5n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 8n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 5n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{6n, 0n}, Game.Link{9n, 0n}, Game.Link{2n, 0n}, Game.Link{8n, 0n}, Game.Link{8n, 1n}]}]},
    [P.Inlet{8n, 0n, Game.South{}, M.Sand{}, a}, P.Inlet{2n, 0n, Game.South{}, M.Coal{}, b}], [P.Outlet{8n, 1n, Game.North{}}], [Game.Link{5n, 0n}]}

def leak_8_seen(+a: R.Rate, +b: R.Rate) -> M.Yes(S.leaks(leak_8(a, b), sink_first(), 33n)):
  {==}

def leak_8_fails(+q: R.Request, +n: Nat, +a: R.Rate, +b: R.Rate, +four: S.Needs_four(q, n), w: L.works(q, leak_8(a, b), n)) -> Empty:
  S.leak_fails(q, leak_8(a, b), n, S.needs_wanted(q, n, four), sink_first(), 33n, leak_8_seen(a, b), w)

def leak_9(+a: R.Rate, +b: R.Rate) -> B.Design:
  B.Design{B.Layout{11n, 2n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 0n, Game.East{}, None{}, Some{Game.Link{8n, 0n}}, []},
      B.Tile{B.Phase{}, 8n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 5n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 8n, 1n, Game.East{}, None{}, Some{Game.Link{8n, 0n}}, []},
      B.Tile{B.Node{}, 5n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{6n, 0n}, Game.Link{9n, 0n}, Game.Link{2n, 0n}, Game.Link{8n, 0n}, Game.Link{8n, 1n}]}]},
    [P.Inlet{8n, 1n, Game.North{}, M.Sand{}, a}, P.Inlet{2n, 0n, Game.South{}, M.Coal{}, b}], [P.Outlet{8n, 0n, Game.South{}}], [Game.Link{5n, 0n}]}

def leak_9_seen(+a: R.Rate, +b: R.Rate) -> M.Yes(S.leaks(leak_9(a, b), sink_first(), 33n)):
  {==}

def leak_9_fails(+q: R.Request, +n: Nat, +a: R.Rate, +b: R.Rate, +four: S.Needs_four(q, n), w: L.works(q, leak_9(a, b), n)) -> Empty:
  S.leak_fails(q, leak_9(a, b), n, S.needs_wanted(q, n, four), sink_first(), 33n, leak_9_seen(a, b), w)

def leak_10(+a: R.Rate, +b: R.Rate) -> B.Design:
  B.Design{B.Layout{11n, 2n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 0n, Game.East{}, None{}, Some{Game.Link{2n, 1n}}, []},
      B.Tile{B.Phase{}, 8n, 0n, Game.East{}, None{}, Some{Game.Link{2n, 0n}}, []},
      B.Tile{B.Phase{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 5n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 8n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 5n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{6n, 0n}, Game.Link{9n, 0n}, Game.Link{2n, 0n}, Game.Link{8n, 0n}, Game.Link{2n, 1n}]}]},
    [P.Inlet{8n, 0n, Game.South{}, M.Sand{}, a}, P.Inlet{2n, 0n, Game.South{}, M.Coal{}, b}], [P.Outlet{2n, 1n, Game.North{}}], [Game.Link{5n, 0n}]}

def leak_10_seen(+a: R.Rate, +b: R.Rate) -> M.Yes(S.leaks(leak_10(a, b), sink_first(), 33n)):
  {==}

def leak_10_fails(+q: R.Request, +n: Nat, +a: R.Rate, +b: R.Rate, +four: S.Needs_four(q, n), w: L.works(q, leak_10(a, b), n)) -> Empty:
  S.leak_fails(q, leak_10(a, b), n, S.needs_wanted(q, n, four), sink_first(), 33n, leak_10_seen(a, b), w)

def leak_11(+a: R.Rate, +b: R.Rate) -> B.Design:
  B.Design{B.Layout{11n, 2n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 0n, Game.East{}, None{}, Some{Game.Link{2n, 1n}}, []},
      B.Tile{B.Unloader{}, 8n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 5n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 8n, 1n, Game.East{}, None{}, Some{Game.Link{2n, 1n}}, []},
      B.Tile{B.Node{}, 5n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{6n, 0n}, Game.Link{9n, 0n}, Game.Link{2n, 0n}, Game.Link{2n, 1n}, Game.Link{8n, 1n}]}]},
    [P.Inlet{8n, 1n, Game.North{}, M.Sand{}, a}, P.Inlet{2n, 0n, Game.South{}, M.Coal{}, b}], [P.Outlet{2n, 1n, Game.North{}}], [Game.Link{5n, 0n}]}

def leak_11_seen(+a: R.Rate, +b: R.Rate) -> M.Yes(S.leaks(leak_11(a, b), sink_first(), 33n)):
  {==}

def leak_11_fails(+q: R.Request, +n: Nat, +a: R.Rate, +b: R.Rate, +four: S.Needs_four(q, n), w: L.works(q, leak_11(a, b), n)) -> Empty:
  S.leak_fails(q, leak_11(a, b), n, S.needs_wanted(q, n, four), sink_first(), 33n, leak_11_seen(a, b), w)

def leak_12(+a: R.Rate, +b: R.Rate) -> B.Design:
  B.Design{B.Layout{11n, 2n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 8n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 1n, Game.East{}, None{}, Some{Game.Link{2n, 0n}}, []},
      B.Tile{B.Unloader{}, 5n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 8n, 1n, Game.East{}, None{}, Some{Game.Link{2n, 1n}}, []},
      B.Tile{B.Node{}, 5n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{6n, 0n}, Game.Link{9n, 0n}, Game.Link{2n, 0n}, Game.Link{2n, 1n}, Game.Link{8n, 1n}]}]},
    [P.Inlet{8n, 1n, Game.North{}, M.Sand{}, a}, P.Inlet{2n, 1n, Game.North{}, M.Coal{}, b}], [P.Outlet{2n, 0n, Game.South{}}], [Game.Link{5n, 0n}]}

def leak_12_seen(+a: R.Rate, +b: R.Rate) -> M.Yes(S.leaks(leak_12(a, b), sink_first(), 34n)):
  {==}

def leak_12_fails(+q: R.Request, +n: Nat, +a: R.Rate, +b: R.Rate, +four: S.Needs_four(q, n), w: L.works(q, leak_12(a, b), n)) -> Empty:
  S.leak_fails(q, leak_12(a, b), n, S.needs_wanted(q, n, four), sink_first(), 34n, leak_12_seen(a, b), w)

def leak_13(+a: R.Rate, +b: R.Rate) -> B.Design:
  B.Design{B.Layout{11n, 2n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 8n, 0n, Game.East{}, None{}, Some{Game.Link{8n, 1n}}, []},
      B.Tile{B.Phase{}, 2n, 1n, Game.East{}, None{}, Some{Game.Link{8n, 1n}}, []},
      B.Tile{B.Unloader{}, 5n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 8n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 5n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{6n, 0n}, Game.Link{9n, 0n}, Game.Link{8n, 0n}, Game.Link{2n, 1n}, Game.Link{8n, 1n}]}]},
    [P.Inlet{2n, 1n, Game.North{}, M.Sand{}, a}, P.Inlet{8n, 0n, Game.South{}, M.Coal{}, b}], [P.Outlet{8n, 1n, Game.North{}}], [Game.Link{5n, 0n}]}

def leak_13_seen(+a: R.Rate, +b: R.Rate) -> M.Yes(S.leaks(leak_13(a, b), sink_first(), 33n)):
  {==}

def leak_13_fails(+q: R.Request, +n: Nat, +a: R.Rate, +b: R.Rate, +four: S.Needs_four(q, n), w: L.works(q, leak_13(a, b), n)) -> Empty:
  S.leak_fails(q, leak_13(a, b), n, S.needs_wanted(q, n, four), sink_first(), 33n, leak_13_seen(a, b), w)

def leak_14(+a: R.Rate, +b: R.Rate) -> B.Design:
  B.Design{B.Layout{11n, 2n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 8n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 1n, Game.East{}, None{}, Some{Game.Link{8n, 1n}}, []},
      B.Tile{B.Unloader{}, 5n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 8n, 1n, Game.East{}, None{}, Some{Game.Link{8n, 0n}}, []},
      B.Tile{B.Node{}, 5n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{6n, 0n}, Game.Link{9n, 0n}, Game.Link{8n, 0n}, Game.Link{2n, 1n}, Game.Link{8n, 1n}]}]},
    [P.Inlet{8n, 1n, Game.North{}, M.Sand{}, a}, P.Inlet{2n, 1n, Game.North{}, M.Coal{}, b}], [P.Outlet{8n, 0n, Game.South{}}], [Game.Link{5n, 0n}]}

def leak_14_seen(+a: R.Rate, +b: R.Rate) -> M.Yes(S.leaks(leak_14(a, b), sink_first(), 34n)):
  {==}

def leak_14_fails(+q: R.Request, +n: Nat, +a: R.Rate, +b: R.Rate, +four: S.Needs_four(q, n), w: L.works(q, leak_14(a, b), n)) -> Empty:
  S.leak_fails(q, leak_14(a, b), n, S.needs_wanted(q, n, four), sink_first(), 34n, leak_14_seen(a, b), w)

def leak_15(+a: R.Rate, +b: R.Rate) -> B.Design:
  B.Design{B.Layout{11n, 2n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 8n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 1n, Game.East{}, None{}, Some{Game.Link{5n, 1n}}, []},
      B.Tile{B.Phase{}, 5n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 8n, 1n, Game.East{}, None{}, Some{Game.Link{2n, 1n}}, []},
      B.Tile{B.Node{}, 5n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{6n, 0n}, Game.Link{9n, 0n}, Game.Link{2n, 1n}, Game.Link{5n, 1n}, Game.Link{8n, 1n}]}]},
    [P.Inlet{8n, 1n, Game.North{}, M.Sand{}, a}, P.Inlet{2n, 1n, Game.North{}, M.Coal{}, b}], [P.Outlet{5n, 1n, Game.North{}}], [Game.Link{5n, 0n}]}

def leak_15_seen(+a: R.Rate, +b: R.Rate) -> M.Yes(S.leaks(leak_15(a, b), sink_first(), 33n)):
  {==}

def leak_15_fails(+q: R.Request, +n: Nat, +a: R.Rate, +b: R.Rate, +four: S.Needs_four(q, n), w: L.works(q, leak_15(a, b), n)) -> Empty:
  S.leak_fails(q, leak_15(a, b), n, S.needs_wanted(q, n, four), sink_first(), 33n, leak_15_seen(a, b), w)

def leak_16(+a: R.Rate, +b: R.Rate) -> B.Design:
  B.Design{B.Layout{11n, 2n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 8n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 1n, Game.East{}, None{}, Some{Game.Link{5n, 1n}}, []},
      B.Tile{B.Phase{}, 5n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 8n, 1n, Game.East{}, None{}, Some{Game.Link{5n, 1n}}, []},
      B.Tile{B.Node{}, 5n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{6n, 0n}, Game.Link{9n, 0n}, Game.Link{2n, 1n}, Game.Link{5n, 1n}, Game.Link{8n, 1n}]}]},
    [P.Inlet{8n, 1n, Game.North{}, M.Sand{}, a}, P.Inlet{2n, 1n, Game.North{}, M.Coal{}, b}], [P.Outlet{5n, 1n, Game.North{}}], [Game.Link{5n, 0n}]}

def leak_16_seen(+a: R.Rate, +b: R.Rate) -> M.Yes(S.leaks(leak_16(a, b), sink_first(), 33n)):
  {==}

def leak_16_fails(+q: R.Request, +n: Nat, +a: R.Rate, +b: R.Rate, +four: S.Needs_four(q, n), w: L.works(q, leak_16(a, b), n)) -> Empty:
  S.leak_fails(q, leak_16(a, b), n, S.needs_wanted(q, n, four), sink_first(), 33n, leak_16_seen(a, b), w)

def leak_17(+a: R.Rate, +b: R.Rate) -> B.Design:
  B.Design{B.Layout{11n, 2n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 8n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 1n, Game.East{}, None{}, Some{Game.Link{8n, 1n}}, []},
      B.Tile{B.Phase{}, 5n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 8n, 1n, Game.East{}, None{}, Some{Game.Link{5n, 1n}}, []},
      B.Tile{B.Node{}, 5n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{6n, 0n}, Game.Link{9n, 0n}, Game.Link{2n, 1n}, Game.Link{5n, 1n}, Game.Link{8n, 1n}]}]},
    [P.Inlet{2n, 1n, Game.North{}, M.Sand{}, a}, P.Inlet{8n, 1n, Game.North{}, M.Coal{}, b}], [P.Outlet{5n, 1n, Game.North{}}], [Game.Link{5n, 0n}]}

def leak_17_seen(+a: R.Rate, +b: R.Rate) -> M.Yes(S.leaks(leak_17(a, b), sink_first(), 34n)):
  {==}

def leak_17_fails(+q: R.Request, +n: Nat, +a: R.Rate, +b: R.Rate, +four: S.Needs_four(q, n), w: L.works(q, leak_17(a, b), n)) -> Empty:
  S.leak_fails(q, leak_17(a, b), n, S.needs_wanted(q, n, four), sink_first(), 34n, leak_17_seen(a, b), w)

def leak_18(+a: R.Rate, +b: R.Rate) -> B.Design:
  B.Design{B.Layout{11n, 2n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 0n, Game.East{}, None{}, Some{Game.Link{8n, 0n}}, []},
      B.Tile{B.Phase{}, 8n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 5n, 1n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 8n, 1n, Game.East{}, None{}, Some{Game.Link{2n, 1n}}, []},
      B.Tile{B.Node{}, 5n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{6n, 0n}, Game.Link{9n, 0n}, Game.Link{2n, 0n}, Game.Link{8n, 0n}, Game.Link{2n, 1n}, Game.Link{8n, 1n}]}]},
    [P.Inlet{8n, 1n, Game.North{}, M.Sand{}, a}, P.Inlet{2n, 0n, Game.South{}, M.Coal{}, b}], [P.Outlet{2n, 1n, Game.North{}}, P.Outlet{5n, 1n, Game.North{}}], [Game.Link{5n, 0n}]}

def leak_18_seen(+a: R.Rate, +b: R.Rate) -> M.Yes(S.leaks(leak_18(a, b), sink_first(), 34n)):
  {==}

def leak_18_fails(+q: R.Request, +n: Nat, +a: R.Rate, +b: R.Rate, +four: S.Needs_four(q, n), w: L.works(q, leak_18(a, b), n)) -> Empty:
  S.leak_fails(q, leak_18(a, b), n, S.needs_wanted(q, n, four), sink_first(), 34n, leak_18_seen(a, b), w)

def leak_19(+a: R.Rate, +b: R.Rate) -> B.Design:
  B.Design{B.Layout{11n, 2n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 0n, Game.East{}, None{}, Some{Game.Link{8n, 0n}}, []},
      B.Tile{B.Phase{}, 8n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 5n, 1n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Phase{}, 8n, 1n, Game.East{}, None{}, Some{Game.Link{2n, 1n}}, []},
      B.Tile{B.Node{}, 5n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{6n, 0n}, Game.Link{9n, 0n}, Game.Link{2n, 0n}, Game.Link{8n, 0n}, Game.Link{2n, 1n}, Game.Link{8n, 1n}]}]},
    [P.Inlet{2n, 1n, Game.North{}, M.Sand{}, a}, P.Inlet{2n, 0n, Game.South{}, M.Coal{}, b}], [P.Outlet{8n, 0n, Game.South{}}, P.Outlet{5n, 1n, Game.North{}}], [Game.Link{5n, 0n}]}

def leak_19_seen(+a: R.Rate, +b: R.Rate) -> M.Yes(S.leaks(leak_19(a, b), sink_first(), 33n)):
  {==}

def leak_19_fails(+q: R.Request, +n: Nat, +a: R.Rate, +b: R.Rate, +four: S.Needs_four(q, n), w: L.works(q, leak_19(a, b), n)) -> Empty:
  S.leak_fails(q, leak_19(a, b), n, S.needs_wanted(q, n, four), sink_first(), 33n, leak_19_seen(a, b), w)

def leak_20(+a: R.Rate, +b: R.Rate) -> B.Design:
  B.Design{B.Layout{11n, 2n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 5n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 8n, 0n, Game.East{}, None{}, Some{Game.Link{2n, 0n}}, []},
      B.Tile{B.Phase{}, 2n, 1n, Game.East{}, None{}, Some{Game.Link{2n, 0n}}, []},
      B.Tile{B.Plastanium{}, 7n, 1n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Overflow{}, 8n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 7n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{5n, 0n}, Game.Link{9n, 0n}, Game.Link{2n, 0n}, Game.Link{8n, 0n}, Game.Link{2n, 1n}]}]},
    [P.Inlet{8n, 1n, Game.North{}, M.Sand{}, a}, P.Inlet{7n, 1n, Game.North{}, M.Coal{}, b}], [P.Outlet{2n, 0n, Game.South{}}], [Game.Link{7n, 0n}]}

def leak_20_seen(+a: R.Rate, +b: R.Rate) -> M.Yes(S.leaks(leak_20(a, b), sink_first(), 48n)):
  {==}

def leak_20_fails(+q: R.Request, +n: Nat, +a: R.Rate, +b: R.Rate, +four: S.Needs_four(q, n), w: L.works(q, leak_20(a, b), n)) -> Empty:
  S.leak_fails(q, leak_20(a, b), n, S.needs_wanted(q, n, four), sink_first(), 48n, leak_20_seen(a, b), w)

def leak_21(+a: R.Rate, +b: R.Rate) -> B.Design:
  B.Design{B.Layout{11n, 2n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 5n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 8n, 0n, Game.East{}, None{}, Some{Game.Link{2n, 0n}}, []},
      B.Tile{B.Unloader{}, 2n, 1n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Plastanium{}, 7n, 1n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Overflow{}, 8n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 7n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{5n, 0n}, Game.Link{9n, 0n}, Game.Link{2n, 0n}, Game.Link{8n, 0n}]}]},
    [P.Inlet{8n, 1n, Game.North{}, M.Sand{}, a}, P.Inlet{7n, 1n, Game.North{}, M.Coal{}, b}], [P.Outlet{2n, 0n, Game.South{}}, P.Outlet{2n, 1n, Game.North{}}], [Game.Link{7n, 0n}]}

def leak_21_seen(+a: R.Rate, +b: R.Rate) -> M.Yes(S.leaks(leak_21(a, b), sink_first(), 48n)):
  {==}

def leak_21_fails(+q: R.Request, +n: Nat, +a: R.Rate, +b: R.Rate, +four: S.Needs_four(q, n), w: L.works(q, leak_21(a, b), n)) -> Empty:
  S.leak_fails(q, leak_21(a, b), n, S.needs_wanted(q, n, four), sink_first(), 48n, leak_21_seen(a, b), w)

def leak_22(+a: R.Rate, +b: R.Rate) -> B.Design:
  B.Design{B.Layout{11n, 2n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 5n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 0n, Game.East{}, None{}, Some{Game.Link{2n, 1n}}, []},
      B.Tile{B.Phase{}, 8n, 0n, Game.East{}, None{}, Some{Game.Link{2n, 0n}}, []},
      B.Tile{B.Phase{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Plastanium{}, 7n, 1n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Overflow{}, 8n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 7n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{5n, 0n}, Game.Link{9n, 0n}, Game.Link{2n, 0n}, Game.Link{8n, 0n}, Game.Link{2n, 1n}]}]},
    [P.Inlet{8n, 1n, Game.North{}, M.Sand{}, a}, P.Inlet{7n, 1n, Game.North{}, M.Coal{}, b}], [P.Outlet{2n, 1n, Game.North{}}], [Game.Link{7n, 0n}]}

def leak_22_seen(+a: R.Rate, +b: R.Rate) -> M.Yes(S.leaks(leak_22(a, b), sink_first(), 49n)):
  {==}

def leak_22_fails(+q: R.Request, +n: Nat, +a: R.Rate, +b: R.Rate, +four: S.Needs_four(q, n), w: L.works(q, leak_22(a, b), n)) -> Empty:
  S.leak_fails(q, leak_22(a, b), n, S.needs_wanted(q, n, four), sink_first(), 49n, leak_22_seen(a, b), w)

def dry_0(+a: R.Rate, +b: R.Rate) -> B.Design:
  B.Design{B.Layout{11n, 2n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 5n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 8n, 0n, Game.East{}, None{}, Some{Game.Link{2n, 0n}}, []},
      B.Tile{B.Plastanium{}, 2n, 1n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Router{}, 7n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Router{}, 8n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 7n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{5n, 0n}, Game.Link{9n, 0n}, Game.Link{2n, 0n}, Game.Link{8n, 0n}]}]},
    [P.Inlet{8n, 1n, Game.North{}, M.Sand{}, a}, P.Inlet{7n, 1n, Game.North{}, M.Coal{}, b}], [P.Outlet{2n, 1n, Game.North{}}], [Game.Link{7n, 0n}]}

def dry_0_seen(+a: R.Rate, +b: R.Rate) -> M.Yes(S.starved(dry_0(a, b))):
  {==}

def dry_0_fails(+q: R.Request, +n: Nat, +a: R.Rate, +b: R.Rate, +four: S.Needs_four(q, n), w: L.works(q, dry_0(a, b), n)) -> Empty:
  S.starved_fails(q, dry_0(a, b), n, four, dry_0_seen(a, b), w)

def dry_1(+a: R.Rate, +b: R.Rate) -> B.Design:
  B.Design{B.Layout{11n, 2n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 5n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 8n, 0n, Game.East{}, None{}, Some{Game.Link{2n, 0n}}, []},
      B.Tile{B.Plastanium{}, 2n, 1n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Plastanium{}, 7n, 1n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Router{}, 8n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 7n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{5n, 0n}, Game.Link{9n, 0n}, Game.Link{2n, 0n}, Game.Link{8n, 0n}]}]},
    [P.Inlet{8n, 1n, Game.North{}, M.Sand{}, a}, P.Inlet{7n, 1n, Game.North{}, M.Coal{}, b}], [P.Outlet{2n, 1n, Game.North{}}], [Game.Link{7n, 0n}]}

def dry_1_seen(+a: R.Rate, +b: R.Rate) -> M.Yes(S.starved(dry_1(a, b))):
  {==}

def dry_1_fails(+q: R.Request, +n: Nat, +a: R.Rate, +b: R.Rate, +four: S.Needs_four(q, n), w: L.works(q, dry_1(a, b), n)) -> Empty:
  S.starved_fails(q, dry_1(a, b), n, four, dry_1_seen(a, b), w)

def dry_2(+a: R.Rate, +b: R.Rate) -> B.Design:
  B.Design{B.Layout{11n, 2n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 5n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 8n, 0n, Game.East{}, None{}, Some{Game.Link{2n, 0n}}, []},
      B.Tile{B.Plastanium{}, 2n, 1n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Plastanium{}, 7n, 1n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Plastanium{}, 8n, 1n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Node{}, 7n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{5n, 0n}, Game.Link{9n, 0n}, Game.Link{2n, 0n}, Game.Link{8n, 0n}]}]},
    [P.Inlet{8n, 1n, Game.North{}, M.Sand{}, a}, P.Inlet{7n, 1n, Game.North{}, M.Coal{}, b}], [P.Outlet{2n, 1n, Game.North{}}], [Game.Link{7n, 0n}]}

def dry_2_seen(+a: R.Rate, +b: R.Rate) -> M.Yes(S.starved(dry_2(a, b))):
  {==}

def dry_2_fails(+q: R.Request, +n: Nat, +a: R.Rate, +b: R.Rate, +four: S.Needs_four(q, n), w: L.works(q, dry_2(a, b), n)) -> Empty:
  S.starved_fails(q, dry_2(a, b), n, four, dry_2_seen(a, b), w)

def dry_3(+a: R.Rate, +b: R.Rate) -> B.Design:
  B.Design{B.Layout{11n, 2n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 8n, 0n, Game.East{}, None{}, Some{Game.Link{2n, 0n}}, []},
      B.Tile{B.Plastanium{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 5n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 8n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 5n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{6n, 0n}, Game.Link{9n, 0n}, Game.Link{2n, 0n}, Game.Link{8n, 0n}]}]},
    [P.Inlet{8n, 0n, Game.South{}, M.Sand{}, a}, P.Inlet{2n, 0n, Game.South{}, M.Coal{}, b}], [P.Outlet{2n, 1n, Game.North{}}, P.Outlet{5n, 1n, Game.North{}}], [Game.Link{5n, 0n}]}

def dry_3_seen(+a: R.Rate, +b: R.Rate) -> M.Yes(S.starved(dry_3(a, b))):
  {==}

def dry_3_fails(+q: R.Request, +n: Nat, +a: R.Rate, +b: R.Rate, +four: S.Needs_four(q, n), w: L.works(q, dry_3(a, b), n)) -> Empty:
  S.starved_fails(q, dry_3(a, b), n, four, dry_3_seen(a, b), w)

def dry_4(+a: R.Rate, +b: R.Rate) -> B.Design:
  B.Design{B.Layout{11n, 2n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 8n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Bridge{}, 2n, 1n, Game.East{}, None{}, Some{Game.Link{5n, 1n}}, []},
      B.Tile{B.Bridge{}, 5n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Bridge{}, 8n, 1n, Game.East{}, None{}, Some{Game.Link{5n, 1n}}, []},
      B.Tile{B.Node{}, 5n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{6n, 0n}, Game.Link{9n, 0n}]}]},
    [P.Inlet{8n, 1n, Game.North{}, M.Sand{}, a}, P.Inlet{2n, 1n, Game.North{}, M.Coal{}, b}], [P.Outlet{2n, 0n, Game.South{}}, P.Outlet{8n, 0n, Game.South{}}], [Game.Link{5n, 0n}]}

def dry_4_seen(+a: R.Rate, +b: R.Rate) -> M.Yes(S.starved(dry_4(a, b))):
  {==}

def dry_4_fails(+q: R.Request, +n: Nat, +a: R.Rate, +b: R.Rate, +four: S.Needs_four(q, n), w: L.works(q, dry_4(a, b), n)) -> Empty:
  S.starved_fails(q, dry_4(a, b), n, four, dry_4_seen(a, b), w)
