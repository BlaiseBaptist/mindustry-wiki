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

def dry_3(+a: R.Rate, +b: R.Rate) -> B.Design:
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

def dry_3_full() -> B.Design:
  B.Design{B.Layout{11n, 2n, [B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Unloader{}, 2n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Unloader{}, 8n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Bridge{}, 2n, 1n, Game.East{}, None{}, Some{Game.Link{5n, 1n}}, []}, B.Tile{B.Bridge{}, 5n, 1n, Game.East{}, None{}, None{}, []}, B.Tile{B.Bridge{}, 8n, 1n, Game.East{}, None{}, Some{Game.Link{5n, 1n}}, []}, B.Tile{B.Node{}, 5n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{6n, 0n}, Game.Link{9n, 0n}]}]}, [P.Inlet{8n, 1n, Game.North{}, M.Sand{}, R.Rate{11n, 0n}}, P.Inlet{2n, 1n, Game.North{}, M.Coal{}, R.Rate{11n, 0n}}], [P.Outlet{2n, 0n, Game.South{}}, P.Outlet{8n, 0n, Game.South{}}], [Game.Link{5n, 0n}]}

def dry_3_site() -> B.Site:
  B.Site{[B.Tile{B.Smelter{}, 4n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 7n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 10n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 13n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Unloader{}, 6n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Unloader{}, 12n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Bridge{}, 6n, 5n, Game.East{}, None{}, Some{Game.Link{9n, 5n}}, []}, B.Tile{B.Bridge{}, 9n, 5n, Game.East{}, None{}, None{}, []}, B.Tile{B.Bridge{}, 12n, 5n, Game.East{}, None{}, Some{Game.Link{9n, 5n}}, []}, B.Tile{B.Node{}, 9n, 4n, Game.East{}, None{}, None{}, [Game.Link{4n, 4n}, Game.Link{7n, 4n}, Game.Link{10n, 4n}, Game.Link{13n, 4n}]}, B.Tile{B.Titanium{}, 12n, 6n, Game.South{}, None{}, None{}, []}, B.Tile{B.Titanium{}, 6n, 6n, Game.South{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 6n, 3n, Game.South{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 12n, 3n, Game.South{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 12n, 7n, Game.South{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 6n, 7n, Game.South{}, None{}, None{}, []}, B.Tile{B.Void{}, 6n, 2n, Game.South{}, None{}, None{}, []}, B.Tile{B.Void{}, 12n, 2n, Game.South{}, None{}, None{}, []}], [B.Feed{Some{10n}, Game.South{}, 14n, M.Sand{}, R.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.South{}, 15n, M.Coal{}, R.Rate{11n, 59n}}], [9n], []}

def dry_3_plant() -> B.Plant:
  B.Plant{[B.Oven{True{}, 1, 40, [B.Way{4n, Game.East{}}, B.Way{6n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{4n, Game.West{}}, B.Way{6n, Game.West{}}, B.Way{7n, Game.East{}}, B.Way{9n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{5n, Game.East{}}, B.Way{7n, Game.West{}}, B.Way{8n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{5n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Lifter{None{}, 11, 60}, B.Lifter{None{}, 11, 60}, B.Span{False{}, False{}, Some{B.Way{7n, Game.East{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{11n, Game.North{}}, B.Way{0n, Game.West{}}, B.Way{1n, Game.East{}}, B.Way{4n, Game.South{}}]}, B.Span{False{}, False{}, None{}, B.Sides{False{}, True{}, False{}, True{}}, [B.Way{9n, Game.South{}}, B.Way{1n, Game.West{}}, B.Way{2n, Game.East{}}]}, B.Span{False{}, False{}, Some{B.Way{7n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{10n, Game.North{}}, B.Way{2n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{5n, Game.South{}}]}, B.Fixed{}, B.Track{43003360, False{}, Game.South{}, Some{8n}, False{}}, B.Track{43003360, False{}, Game.South{}, Some{6n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{16n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{17n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, True{}}, B.Sink{}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 14n, M.Sand{}, R.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.South{}, 15n, M.Coal{}, R.Rate{11n, 59n}}]}

def dry_3_at0() -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Lift{0, M.Silicon{}, [B.Partner{12n, Game.South{}, 0n}, B.Partner{0n, Game.West{}, 0n}, B.Partner{1n, Game.East{}, 0n}, B.Partner{6n, Game.North{}, 0n}]}, B.Lift{0, M.Silicon{}, [B.Partner{13n, Game.South{}, 0n}, B.Partner{2n, Game.West{}, 0n}, B.Partner{3n, Game.East{}, 0n}, B.Partner{8n, Game.North{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Still{}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def dry_3_filled(+a: R.Rate, +b: R.Rate) -> {S.filled(dry_3(a, b)) == dry_3_full() : B.Design}:
  {==}

def dry_3_sited() -> {B.site(dry_3_full()) == dry_3_site() : B.Site}:
  {==}

def dry_3_placed() -> M.Yes(B.all_modelled(B.tiles_of(dry_3_full())) && B.apart(B.places_of(dry_3_site()))):
  {==}

def dry_3_docks() -> {B.dock_short(dry_3_site(), sink_first()) == False{} : Bool}:
  {==}

def dry_3_parts() -> {B.plant_of(dry_3_site(), M.Nominal{}, sink_first()) == dry_3_plant() : B.Plant}:
  {==}

def dry_3_state() -> {B.start(dry_3_site(), sink_first(), False{}) == dry_3_at0() : B.State}:
  {==}

def dry_3_begun() -> {B.init(B.Job{dry_3_full(), M.Nominal{}, sink_first()}) == B.Live{dry_3_plant(), dry_3_at0()} : B.Live}:
  S.begun(dry_3_full(), sink_first(), dry_3_site(), dry_3_plant(), dry_3_at0(), dry_3_sited(), dry_3_placed(), dry_3_docks(), dry_3_parts(), dry_3_state())

def dry_3_marks() -> +List<H.Mark>:
  [H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, True{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, True{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}]

def dry_3_closed() -> M.Yes(H.certifies(B.Live{dry_3_plant(), dry_3_at0()}, dry_3_marks())):
  {==}

def dry_3_few() -> M.Yes(Nat.is_le(H.makers_in(B.Live{dry_3_plant(), dry_3_at0()}, dry_3_marks()), 3n)):
  {==}

def dry_3_fails(+q: R.Request, +n: Nat, +a: R.Rate, +b: R.Rate, +four: S.Needs_four(q, n), w: L.works(q, dry_3(a, b), n)) -> Empty:
  S.cut_off(q, dry_3(a, b), n, four, sink_first(), dry_3_full(), B.Live{dry_3_plant(), dry_3_at0()}, dry_3_marks(), dry_3_filled(a, b), dry_3_begun(), dry_3_closed(), dry_3_few(), w)
