import Base
import ../../../model/Blocks.bend as B
import ../../../model/Game.bend as Game
import ../../../model/Machine.bend as M
import ../../../model/Ports.bend as P
import ../../../model/Rate.bend as R
import ../../../model/Cycle.bend as C
import ../../../model/Handover.bend as H
import ../../../model/Law.bend as L
import ../../../model/Strips.bend as S

def sink_first() -> B.Luck:
  B.Luck{[B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[3n]}, B.Row{[3n]}, B.Row{[3n]}, B.Row{[3n]}, B.Row{[3n]}], []}

def dry_4(+a: R.Rate, +b: R.Rate) -> B.Design:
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
    [P.Inlet{7n, 1n, Game.North{}, M.Sand{}, a}, P.Inlet{8n, 1n, Game.North{}, M.Coal{}, b}], [P.Outlet{2n, 1n, Game.North{}}], [Game.Link{7n, 0n}]}

def dry_4_full() -> B.Design:
  B.Design{B.Layout{11n, 2n, [B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 5n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Phase{}, 2n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Phase{}, 8n, 0n, Game.East{}, None{}, Some{Game.Link{2n, 0n}}, []}, B.Tile{B.Plastanium{}, 2n, 1n, Game.North{}, None{}, None{}, []}, B.Tile{B.Plastanium{}, 7n, 1n, Game.South{}, None{}, None{}, []}, B.Tile{B.Plastanium{}, 8n, 1n, Game.South{}, None{}, None{}, []}, B.Tile{B.Node{}, 7n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{5n, 0n}, Game.Link{9n, 0n}, Game.Link{2n, 0n}, Game.Link{8n, 0n}]}]}, [P.Inlet{7n, 1n, Game.North{}, M.Sand{}, R.Rate{11n, 0n}}, P.Inlet{8n, 1n, Game.North{}, M.Coal{}, R.Rate{11n, 0n}}], [P.Outlet{2n, 1n, Game.North{}}], [Game.Link{7n, 0n}]}

def dry_4_site() -> B.Site:
  B.Site{[B.Tile{B.Smelter{}, 4n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 7n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 9n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 13n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Phase{}, 6n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Phase{}, 12n, 4n, Game.East{}, None{}, Some{Game.Link{6n, 4n}}, []}, B.Tile{B.Plastanium{}, 6n, 5n, Game.North{}, None{}, None{}, []}, B.Tile{B.Plastanium{}, 11n, 5n, Game.South{}, None{}, None{}, []}, B.Tile{B.Plastanium{}, 12n, 5n, Game.South{}, None{}, None{}, []}, B.Tile{B.Node{}, 11n, 4n, Game.East{}, None{}, None{}, [Game.Link{4n, 4n}, Game.Link{7n, 4n}, Game.Link{9n, 4n}, Game.Link{13n, 4n}, Game.Link{6n, 4n}, Game.Link{12n, 4n}]}, B.Tile{B.Titanium{}, 11n, 6n, Game.South{}, None{}, None{}, []}, B.Tile{B.Titanium{}, 12n, 6n, Game.South{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 6n, 6n, Game.North{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 11n, 7n, Game.South{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 12n, 7n, Game.South{}, None{}, None{}, []}, B.Tile{B.Void{}, 6n, 7n, Game.North{}, None{}, None{}, []}], [B.Feed{Some{10n}, Game.South{}, 13n, M.Sand{}, R.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.South{}, 14n, M.Coal{}, R.Rate{11n, 59n}}], [9n], []}

def dry_4_plant() -> B.Plant:
  B.Plant{[B.Oven{True{}, 1, 40, [B.Way{4n, Game.East{}}, B.Way{6n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{2n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{6n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.West{}}, B.Way{7n, Game.East{}}, B.Way{9n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{5n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Span{True{}, True{}, None{}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{6n, Game.North{}}, B.Way{0n, Game.West{}}, B.Way{1n, Game.East{}}]}, B.Span{True{}, True{}, Some{B.Way{4n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{9n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{8n, Game.North{}}]}, B.Stack{B.Hauls{}, Some{12n}, [B.Way{12n, Game.North{}}, B.Way{0n, Game.West{}}, B.Way{1n, Game.East{}}, B.Way{4n, Game.South{}}]}, B.Stack{B.Hauls{}, Some{9n}, [B.Way{10n, Game.North{}}, B.Way{2n, Game.West{}}, B.Way{8n, Game.East{}}, B.Way{9n, Game.South{}}]}, B.Stack{B.Hauls{}, Some{5n}, [B.Way{11n, Game.North{}}, B.Way{3n, Game.East{}}, B.Way{5n, Game.South{}}, B.Way{7n, Game.West{}}]}, B.Fixed{}, B.Track{43003360, False{}, Game.South{}, Some{7n}, False{}}, B.Track{43003360, False{}, Game.South{}, Some{8n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, True{}}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 13n, M.Sand{}, R.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.South{}, 14n, M.Coal{}, R.Rate{11n, 59n}}]}

def dry_4_at0() -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Tray{None{}, 0n, False{}, 0n, 0n, 0n}, B.Tray{None{}, 0n, False{}, 0n, 0n, 0n}, B.Tray{None{}, 0n, False{}, 0n, 0n, 0n}, B.Still{}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def dry_4_filled(+a: R.Rate, +b: R.Rate) -> {S.filled(dry_4(a, b)) == dry_4_full() : B.Design}:
  {==}

def dry_4_sited() -> {B.site(dry_4_full()) == dry_4_site() : B.Site}:
  {==}

def dry_4_placed() -> M.Yes(B.all_modelled(B.tiles_of(dry_4_full())) && B.apart(B.places_of(dry_4_site()))):
  {==}

def dry_4_docks() -> {B.dock_short(dry_4_site(), sink_first()) == False{} : Bool}:
  {==}

def dry_4_parts() -> {B.plant_of(dry_4_site(), M.Nominal{}, sink_first()) == dry_4_plant() : B.Plant}:
  {==}

def dry_4_state() -> {B.start(dry_4_site(), sink_first(), False{}) == dry_4_at0() : B.State}:
  {==}

def dry_4_begun() -> {B.init(B.Job{dry_4_full(), M.Nominal{}, sink_first()}) == B.Live{dry_4_plant(), dry_4_at0()} : B.Live}:
  S.begun(dry_4_full(), sink_first(), dry_4_site(), dry_4_plant(), dry_4_at0(), dry_4_sited(), dry_4_placed(), dry_4_docks(), dry_4_parts(), dry_4_state())

def dry_4_marks() -> +List<H.Mark>:
  [H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, True{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}]

def dry_4_closed() -> M.Yes(H.certifies(B.Live{dry_4_plant(), dry_4_at0()}, dry_4_marks())):
  {==}

def dry_4_few() -> M.Yes(Nat.is_le(H.makers_in(B.Live{dry_4_plant(), dry_4_at0()}, dry_4_marks()), 3n)):
  {==}

def dry_4_fails(+q: R.Request, +n: Nat, +a: R.Rate, +b: R.Rate, +four: S.Needs_four(q, n), w: L.works(q, dry_4(a, b), n)) -> Empty:
  S.cut_off(q, dry_4(a, b), n, four, sink_first(), dry_4_full(), B.Live{dry_4_plant(), dry_4_at0()}, dry_4_marks(), dry_4_filled(a, b), dry_4_begun(), dry_4_closed(), dry_4_few(), w)
