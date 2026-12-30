import Base
import ./Blocks.bend as B
import ./FourBoard.bend as F
import ./FourSmelters.bend as Four
import ./Game.bend as Game
import ./KeepUp.bend as K
import ./Luck.bend as Lu
import ./Machine.bend as M
import ./Rate.bend as R
import ./Table.bend as Tb

# The 24-tile print with four smelters starts as the plant and the state of
# FourBoard, for every timing, luck and supply. In stages: the site, its power,
# each block, each cell.

def outside(+c: R.Rate, +s: R.Rate) -> B.Site:
  B.Site{F.site(), [B.Feed{Some{11n}, Game.North{}, 13n, M.Coal{}, R.per_tick(c)}, B.Feed{Some{12n}, Game.North{}, 14n, M.Sand{}, R.per_tick(s)}], [10n], [11n, 12n]}

def site_is(+c: R.Rate, +s: R.Rate) -> {B.site(Tb.made(Four.four(), c, s)) == outside(c, s) : B.Site}:
  {==}

# ---- Power ----

def rows() -> +List<B.Row>:
  [B.Row{[10n]}, B.Row{[]}, B.Row{[10n]}, B.Row{[10n]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[0n, 2n, 3n]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}]

def on0() -> +List<Bool>:
  [False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, True{}, True{}, True{}, False{}, False{}, False{}, False{}]

def on() -> +List<Bool>:
  [True{}, True{}, True{}, True{}, False{}, False{}, False{}, False{}, False{}, False{}, True{}, True{}, True{}, False{}, False{}, False{}, False{}]

def rows_are() -> {B.wire(F.site(), 0n, F.site(), B.no_rows(F.site())) == rows() : +List<B.Row>}:
  {==}

def first_are() -> {B.lit_first(F.site(), 0n, [10n], [11n, 12n], rows()) == on0() : +List<Bool>}:
  {==}

def once() -> {B.round(F.site(), on0(), 0n, F.site(), on0(), rows()) == on() : +List<Bool>}:
  {==}

def again() -> {B.round(F.site(), on(), 0n, F.site(), on(), rows()) == on() : +List<Bool>}:
  {==}

def stays(n: Nat) -> {B.spread(n, F.site(), rows(), on()) == on() : +List<Bool>}:
  match n:
    case 0n:
      {==}
    case 1n+n:
      %Equal.sym(+List<Bool>, B.round(F.site(), on(), 0n, F.site(), on(), rows()), on(), again()) : {B.spread(n, F.site(), rows(), _) == on() : +List<Bool>}
      stays(n)

def spreads(+n: Nat) -> {B.spread(1n+n, F.site(), rows(), on0()) == on() : +List<Bool>}:
  %Equal.sym(+List<Bool>, B.round(F.site(), on0(), 0n, F.site(), on0(), rows()), on(), once()) : {B.spread(n, F.site(), rows(), _) == on() : +List<Bool>}
  stays(n)

def lit(+ws: +List<B.Row>) -> +List<Bool>:
  B.spread(B.members(F.site()), F.site(), ws, B.lit_first(F.site(), 0n, [10n], [11n, 12n], ws))

def members_are() -> {B.members(F.site()) == 9n : Nat}:
  {==}

def power_is() -> {B.power(F.site(), [10n], [11n, 12n]) == on() : +List<Bool>}:
  %Equal.sym(+List<B.Row>, B.wire(F.site(), 0n, F.site(), B.no_rows(F.site())), rows(), rows_are()) : {lit(_) == on() : +List<Bool>}
  %Equal.sym(+List<Bool>, B.lit_first(F.site(), 0n, [10n], [11n, 12n], rows()), on0(), first_are()) : {B.spread(B.members(F.site()), F.site(), rows(), _) == on() : +List<Bool>}
  %Equal.sym(Nat, B.members(F.site()), 9n, members_are()) : {B.spread(_, F.site(), rows(), on0()) == on() : +List<Bool>}
  spreads(8n)

# ---- The parts, one by one ----

def part(+x: B.Tile, +k: Nat, +t: M.Timing, +o: +List<B.Row>, +ws: +List<B.Way>) -> B.Part:
  B.part_of(B.block_of(x), B.rot_of(x), B.set_of(x), x, t, F.site(), k, B.bool_at(on(), k), B.permute(B.row_at(o, k), ws))

def grown(+x: B.Tile, +xs: +List<B.Tile>, +k: Nat, +t: M.Timing, +o: +List<B.Row>, +ws: +List<B.Way>, +p: B.Part, +ps: +List<B.Part>, +n: {B.near(F.site(), 0n, x) == ws : +List<B.Way>},
  +h: {part(x, k, t, o, ws) == p : B.Part}, +r: {B.parts(xs, 1n+k, F.site(), t, on(), o) == ps : +List<B.Part>}) -> {B.parts(x <> xs, k, F.site(), t, on(), o) == p <> ps : +List<B.Part>}:
  %h : {B.parts(x <> xs, k, F.site(), t, on(), o) == _ <> ps : +List<B.Part>}
  %r : {B.parts(x <> xs, k, F.site(), t, on(), o) == part(x, k, t, o, ws) <> _ : +List<B.Part>}
  %n : {B.parts(x <> xs, k, F.site(), t, on(), o) == part(x, k, t, o, _) <> B.parts(xs, 1n+k, F.site(), t, on(), o) : +List<B.Part>}
  {==}

def fresh(+x: B.Tile, +k: Nat, +o: +List<B.Row>, +u: +List<B.Row>, +ws: +List<B.Way>) -> B.Cell:
  B.fresh(B.block_of(x), B.rot_of(x), B.permute(B.row_at(o, k), ws), B.row_at(u, k))

def tile0() -> B.Tile:
  B.Tile{B.Smelter{}, 4n, 4n, Game.East{}, None{}, None{}, []}

def tile1() -> B.Tile:
  B.Tile{B.Smelter{}, 5n, 6n, Game.East{}, None{}, None{}, []}

def tile2() -> B.Tile:
  B.Tile{B.Smelter{}, 8n, 4n, Game.East{}, None{}, None{}, []}

def tile3() -> B.Tile:
  B.Tile{B.Smelter{}, 7n, 6n, Game.East{}, None{}, None{}, []}

def tile4() -> B.Tile:
  B.Tile{B.Phase{}, 6n, 4n, Game.East{}, None{}, None{}, []}

def tile5() -> B.Tile:
  B.Tile{B.Phase{}, 7n, 4n, Game.East{}, None{}, None{}, []}

def tile6() -> B.Tile:
  B.Tile{B.Underflow{}, 6n, 5n, Game.East{}, None{}, None{}, []}

def tile7() -> B.Tile:
  B.Tile{B.Underflow{}, 7n, 5n, Game.East{}, None{}, None{}, []}

def tile8() -> B.Tile:
  B.Tile{B.Titanium{}, 4n, 6n, Game.West{}, None{}, None{}, []}

def tile9() -> B.Tile:
  B.Tile{B.Titanium{}, 9n, 6n, Game.East{}, None{}, None{}, []}

def tile10() -> B.Tile:
  B.Tile{B.Node{}, 4n, 7n, Game.East{}, None{}, None{}, [Game.Link{4n, 4n}, Game.Link{8n, 4n}, Game.Link{7n, 6n}]}

def tile11() -> B.Tile:
  B.Tile{B.Phase{}, 6n, 2n, Game.North{}, None{}, Some{Game.Link{6n, 4n}}, []}

def tile12() -> B.Tile:
  B.Tile{B.Phase{}, 7n, 2n, Game.North{}, None{}, Some{Game.Link{7n, 4n}}, []}

def tile13() -> B.Tile:
  B.Tile{B.Conveyor{}, 6n, 1n, Game.North{}, None{}, None{}, []}

def tile14() -> B.Tile:
  B.Tile{B.Conveyor{}, 7n, 1n, Game.North{}, None{}, None{}, []}

def tile15() -> B.Tile:
  B.Tile{B.Void{}, 3n, 6n, Game.West{}, None{}, None{}, []}

def tile16() -> B.Tile:
  B.Tile{B.Void{}, 10n, 6n, Game.East{}, None{}, None{}, []}

def near0() -> {B.near(F.site(), 0n, tile0()) == [B.Way{1n, Game.North{}}, B.Way{4n, Game.East{}}, B.Way{6n, Game.East{}}, B.Way{8n, Game.North{}}] : +List<B.Way>}:
  {==}

def near1() -> {B.near(F.site(), 0n, tile1()) == [B.Way{0n, Game.South{}}, B.Way{3n, Game.East{}}, B.Way{6n, Game.South{}}, B.Way{8n, Game.West{}}, B.Way{10n, Game.West{}}] : +List<B.Way>}:
  {==}

def near2() -> {B.near(F.site(), 0n, tile2()) == [B.Way{3n, Game.North{}}, B.Way{5n, Game.West{}}, B.Way{7n, Game.West{}}, B.Way{9n, Game.North{}}] : +List<B.Way>}:
  {==}

def near3() -> {B.near(F.site(), 0n, tile3()) == [B.Way{1n, Game.West{}}, B.Way{2n, Game.South{}}, B.Way{7n, Game.South{}}, B.Way{9n, Game.East{}}] : +List<B.Way>}:
  {==}

def near4() -> {B.near(F.site(), 0n, tile4()) == [B.Way{0n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{6n, Game.North{}}] : +List<B.Way>}:
  {==}

def near5() -> {B.near(F.site(), 0n, tile5()) == [B.Way{2n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{7n, Game.North{}}] : +List<B.Way>}:
  {==}

def near6() -> {B.near(F.site(), 0n, tile6()) == [B.Way{0n, Game.West{}}, B.Way{1n, Game.North{}}, B.Way{4n, Game.South{}}, B.Way{7n, Game.East{}}] : +List<B.Way>}:
  {==}

def near7() -> {B.near(F.site(), 0n, tile7()) == [B.Way{2n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{5n, Game.South{}}, B.Way{6n, Game.West{}}] : +List<B.Way>}:
  {==}

def near8() -> {B.near(F.site(), 0n, tile8()) == [B.Way{0n, Game.South{}}, B.Way{1n, Game.East{}}, B.Way{10n, Game.North{}}, B.Way{15n, Game.West{}}] : +List<B.Way>}:
  {==}

def near9() -> {B.near(F.site(), 0n, tile9()) == [B.Way{2n, Game.South{}}, B.Way{3n, Game.West{}}, B.Way{16n, Game.East{}}] : +List<B.Way>}:
  {==}

def near11() -> {B.near(F.site(), 0n, tile11()) == [B.Way{12n, Game.East{}}, B.Way{13n, Game.South{}}] : +List<B.Way>}:
  {==}

def near12() -> {B.near(F.site(), 0n, tile12()) == [B.Way{11n, Game.West{}}, B.Way{14n, Game.South{}}] : +List<B.Way>}:
  {==}

def near13() -> {B.near(F.site(), 0n, tile13()) == [B.Way{11n, Game.North{}}, B.Way{14n, Game.East{}}] : +List<B.Way>}:
  {==}

def near14() -> {B.near(F.site(), 0n, tile14()) == [B.Way{12n, Game.North{}}, B.Way{13n, Game.West{}}] : +List<B.Way>}:
  {==}

def part0(t: M.Timing, +o: +List<B.Row>) -> {part(tile0(), 0n, t, o, [B.Way{1n, Game.North{}}, B.Way{4n, Game.East{}}, B.Way{6n, Game.East{}}, B.Way{8n, Game.North{}}]) == F.oven(t, B.permute(B.row_at(o, 0n), [B.Way{1n, Game.North{}}, B.Way{4n, Game.East{}}, B.Way{6n, Game.East{}}, B.Way{8n, Game.North{}}])) : B.Part}:
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def part1(t: M.Timing, +o: +List<B.Row>) -> {part(tile1(), 1n, t, o, [B.Way{0n, Game.South{}}, B.Way{3n, Game.East{}}, B.Way{6n, Game.South{}}, B.Way{8n, Game.West{}}, B.Way{10n, Game.West{}}]) == F.oven(t, B.permute(B.row_at(o, 1n), [B.Way{0n, Game.South{}}, B.Way{3n, Game.East{}}, B.Way{6n, Game.South{}}, B.Way{8n, Game.West{}}, B.Way{10n, Game.West{}}])) : B.Part}:
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def part2(t: M.Timing, +o: +List<B.Row>) -> {part(tile2(), 2n, t, o, [B.Way{3n, Game.North{}}, B.Way{5n, Game.West{}}, B.Way{7n, Game.West{}}, B.Way{9n, Game.North{}}]) == F.oven(t, B.permute(B.row_at(o, 2n), [B.Way{3n, Game.North{}}, B.Way{5n, Game.West{}}, B.Way{7n, Game.West{}}, B.Way{9n, Game.North{}}])) : B.Part}:
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def part3(t: M.Timing, +o: +List<B.Row>) -> {part(tile3(), 3n, t, o, [B.Way{1n, Game.West{}}, B.Way{2n, Game.South{}}, B.Way{7n, Game.South{}}, B.Way{9n, Game.East{}}]) == F.oven(t, B.permute(B.row_at(o, 3n), [B.Way{1n, Game.West{}}, B.Way{2n, Game.South{}}, B.Way{7n, Game.South{}}, B.Way{9n, Game.East{}}])) : B.Part}:
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def part4(t: M.Timing, +o: +List<B.Row>) -> {part(tile4(), 4n, t, o, [B.Way{0n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{6n, Game.North{}}]) == F.end(B.permute(B.row_at(o, 4n), [B.Way{0n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{6n, Game.North{}}])) : B.Part}:
  {==}

def part5(t: M.Timing, +o: +List<B.Row>) -> {part(tile5(), 5n, t, o, [B.Way{2n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{7n, Game.North{}}]) == F.end(B.permute(B.row_at(o, 5n), [B.Way{2n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{7n, Game.North{}}])) : B.Part}:
  {==}

def part6(t: M.Timing, +o: +List<B.Row>) -> {part(tile6(), 6n, t, o, [B.Way{0n, Game.West{}}, B.Way{1n, Game.North{}}, B.Way{4n, Game.South{}}, B.Way{7n, Game.East{}}]) == B.Gate{B.Under{}, None{}, B.four([B.Way{0n, Game.West{}}, B.Way{1n, Game.North{}}, B.Way{4n, Game.South{}}, B.Way{7n, Game.East{}}])} : B.Part}:
  %Lu.sides_same(B.row_at(o, 6n), [B.Way{0n, Game.West{}}, B.Way{1n, Game.North{}}, B.Way{4n, Game.South{}}, B.Way{7n, Game.East{}}], {==}) : {part(tile6(), 6n, t, o, [B.Way{0n, Game.West{}}, B.Way{1n, Game.North{}}, B.Way{4n, Game.South{}}, B.Way{7n, Game.East{}}]) == B.Gate{B.Under{}, None{}, _} : B.Part}
  {==}

def part7(t: M.Timing, +o: +List<B.Row>) -> {part(tile7(), 7n, t, o, [B.Way{2n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{5n, Game.South{}}, B.Way{6n, Game.West{}}]) == B.Gate{B.Under{}, None{}, B.four([B.Way{2n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{5n, Game.South{}}, B.Way{6n, Game.West{}}])} : B.Part}:
  %Lu.sides_same(B.row_at(o, 7n), [B.Way{2n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{5n, Game.South{}}, B.Way{6n, Game.West{}}], {==}) : {part(tile7(), 7n, t, o, [B.Way{2n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{5n, Game.South{}}, B.Way{6n, Game.West{}}]) == B.Gate{B.Under{}, None{}, _} : B.Part}
  {==}

def part8(t: M.Timing, +o: +List<B.Row>) -> {part(tile8(), 8n, t, o, [B.Way{0n, Game.South{}}, B.Way{1n, Game.East{}}, B.Way{10n, Game.North{}}, B.Way{15n, Game.West{}}]) == F.road(F.fast(), Game.West{}, B.four([B.Way{0n, Game.South{}}, B.Way{1n, Game.East{}}, B.Way{10n, Game.North{}}, B.Way{15n, Game.West{}}])) : B.Part}:
  %Lu.sides_same(B.row_at(o, 8n), [B.Way{0n, Game.South{}}, B.Way{1n, Game.East{}}, B.Way{10n, Game.North{}}, B.Way{15n, Game.West{}}], {==}) : {part(tile8(), 8n, t, o, [B.Way{0n, Game.South{}}, B.Way{1n, Game.East{}}, B.Way{10n, Game.North{}}, B.Way{15n, Game.West{}}]) == F.road(F.fast(), Game.West{}, _) : B.Part}
  {==}

def part9(t: M.Timing, +o: +List<B.Row>) -> {part(tile9(), 9n, t, o, [B.Way{2n, Game.South{}}, B.Way{3n, Game.West{}}, B.Way{16n, Game.East{}}]) == F.road(F.fast(), Game.East{}, B.four([B.Way{2n, Game.South{}}, B.Way{3n, Game.West{}}, B.Way{16n, Game.East{}}])) : B.Part}:
  %Lu.sides_same(B.row_at(o, 9n), [B.Way{2n, Game.South{}}, B.Way{3n, Game.West{}}, B.Way{16n, Game.East{}}], {==}) : {part(tile9(), 9n, t, o, [B.Way{2n, Game.South{}}, B.Way{3n, Game.West{}}, B.Way{16n, Game.East{}}]) == F.road(F.fast(), Game.East{}, _) : B.Part}
  {==}

def part10(t: M.Timing, +o: +List<B.Row>) -> {part(tile10(), 10n, t, o, B.near(F.site(), 0n, tile10())) == B.Fixed{} : B.Part}:
  {==}

def part11(t: M.Timing, +o: +List<B.Row>) -> {part(tile11(), 11n, t, o, [B.Way{12n, Game.East{}}, B.Way{13n, Game.South{}}]) == F.link(4n, B.permute(B.row_at(o, 11n), [B.Way{12n, Game.East{}}, B.Way{13n, Game.South{}}])) : B.Part}:
  {==}

def part12(t: M.Timing, +o: +List<B.Row>) -> {part(tile12(), 12n, t, o, [B.Way{11n, Game.West{}}, B.Way{14n, Game.South{}}]) == F.link(5n, B.permute(B.row_at(o, 12n), [B.Way{11n, Game.West{}}, B.Way{14n, Game.South{}}])) : B.Part}:
  {==}

def part13(t: M.Timing, +o: +List<B.Row>) -> {part(tile13(), 13n, t, o, [B.Way{11n, Game.North{}}, B.Way{14n, Game.East{}}]) == F.road(F.slow(), Game.North{}, B.four([B.Way{11n, Game.North{}}, B.Way{14n, Game.East{}}])) : B.Part}:
  %Lu.sides_same(B.row_at(o, 13n), [B.Way{11n, Game.North{}}, B.Way{14n, Game.East{}}], {==}) : {part(tile13(), 13n, t, o, [B.Way{11n, Game.North{}}, B.Way{14n, Game.East{}}]) == F.road(F.slow(), Game.North{}, _) : B.Part}
  {==}

def part14(t: M.Timing, +o: +List<B.Row>) -> {part(tile14(), 14n, t, o, [B.Way{12n, Game.North{}}, B.Way{13n, Game.West{}}]) == F.road(F.slow(), Game.North{}, B.four([B.Way{12n, Game.North{}}, B.Way{13n, Game.West{}}])) : B.Part}:
  %Lu.sides_same(B.row_at(o, 14n), [B.Way{12n, Game.North{}}, B.Way{13n, Game.West{}}], {==}) : {part(tile14(), 14n, t, o, [B.Way{12n, Game.North{}}, B.Way{13n, Game.West{}}]) == F.road(F.slow(), Game.North{}, _) : B.Part}
  {==}

def part15(t: M.Timing, +o: +List<B.Row>) -> {part(tile15(), 15n, t, o, B.near(F.site(), 0n, tile15())) == B.Sink{} : B.Part}:
  {==}

def part16(t: M.Timing, +o: +List<B.Row>) -> {part(tile16(), 16n, t, o, B.near(F.site(), 0n, tile16())) == B.Sink{} : B.Part}:
  {==}

def parts16(+t: M.Timing, +o: +List<B.Row>) -> {B.parts(tile16() <> [], 16n, F.site(), t, on(), o) == B.Sink{} <> [] : +List<B.Part>}:
  grown(tile16(), [], 16n, t, o, B.near(F.site(), 0n, tile16()), B.Sink{}, [], {==}, part16(t, o), {==})

def parts15(+t: M.Timing, +o: +List<B.Row>) -> {B.parts(tile15() <> [tile16()], 15n, F.site(), t, on(), o) == B.Sink{} <> [B.Sink{}] : +List<B.Part>}:
  grown(tile15(), [tile16()], 15n, t, o, B.near(F.site(), 0n, tile15()), B.Sink{}, [B.Sink{}], {==}, part15(t, o), parts16(t, o))

def parts14(+t: M.Timing, +o: +List<B.Row>) -> {B.parts(tile14() <> [tile15(), tile16()], 14n, F.site(), t, on(), o) == F.road(F.slow(), Game.North{}, B.four([B.Way{12n, Game.North{}}, B.Way{13n, Game.West{}}])) <> [B.Sink{}, B.Sink{}] : +List<B.Part>}:
  grown(tile14(), [tile15(), tile16()], 14n, t, o, [B.Way{12n, Game.North{}}, B.Way{13n, Game.West{}}], F.road(F.slow(), Game.North{}, B.four([B.Way{12n, Game.North{}}, B.Way{13n, Game.West{}}])), [B.Sink{}, B.Sink{}], near14(), part14(t, o), parts15(t, o))

def parts13(+t: M.Timing, +o: +List<B.Row>) -> {B.parts(tile13() <> [tile14(), tile15(), tile16()], 13n, F.site(), t, on(), o) == F.road(F.slow(), Game.North{}, B.four([B.Way{11n, Game.North{}}, B.Way{14n, Game.East{}}])) <> [F.road(F.slow(), Game.North{}, B.four([B.Way{12n, Game.North{}}, B.Way{13n, Game.West{}}])), B.Sink{}, B.Sink{}] : +List<B.Part>}:
  grown(tile13(), [tile14(), tile15(), tile16()], 13n, t, o, [B.Way{11n, Game.North{}}, B.Way{14n, Game.East{}}], F.road(F.slow(), Game.North{}, B.four([B.Way{11n, Game.North{}}, B.Way{14n, Game.East{}}])), [F.road(F.slow(), Game.North{}, B.four([B.Way{12n, Game.North{}}, B.Way{13n, Game.West{}}])), B.Sink{}, B.Sink{}], near13(), part13(t, o), parts14(t, o))

def parts12(+t: M.Timing, +o: +List<B.Row>) -> {B.parts(tile12() <> [tile13(), tile14(), tile15(), tile16()], 12n, F.site(), t, on(), o) == F.link(5n, B.permute(B.row_at(o, 12n), [B.Way{11n, Game.West{}}, B.Way{14n, Game.South{}}])) <> [F.road(F.slow(), Game.North{}, B.four([B.Way{11n, Game.North{}}, B.Way{14n, Game.East{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{12n, Game.North{}}, B.Way{13n, Game.West{}}])), B.Sink{}, B.Sink{}] : +List<B.Part>}:
  grown(tile12(), [tile13(), tile14(), tile15(), tile16()], 12n, t, o, [B.Way{11n, Game.West{}}, B.Way{14n, Game.South{}}], F.link(5n, B.permute(B.row_at(o, 12n), [B.Way{11n, Game.West{}}, B.Way{14n, Game.South{}}])), [F.road(F.slow(), Game.North{}, B.four([B.Way{11n, Game.North{}}, B.Way{14n, Game.East{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{12n, Game.North{}}, B.Way{13n, Game.West{}}])), B.Sink{}, B.Sink{}], near12(), part12(t, o), parts13(t, o))

def parts11(+t: M.Timing, +o: +List<B.Row>) -> {B.parts(tile11() <> [tile12(), tile13(), tile14(), tile15(), tile16()], 11n, F.site(), t, on(), o) == F.link(4n, B.permute(B.row_at(o, 11n), [B.Way{12n, Game.East{}}, B.Way{13n, Game.South{}}])) <> [F.link(5n, B.permute(B.row_at(o, 12n), [B.Way{11n, Game.West{}}, B.Way{14n, Game.South{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{11n, Game.North{}}, B.Way{14n, Game.East{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{12n, Game.North{}}, B.Way{13n, Game.West{}}])), B.Sink{}, B.Sink{}] : +List<B.Part>}:
  grown(tile11(), [tile12(), tile13(), tile14(), tile15(), tile16()], 11n, t, o, [B.Way{12n, Game.East{}}, B.Way{13n, Game.South{}}], F.link(4n, B.permute(B.row_at(o, 11n), [B.Way{12n, Game.East{}}, B.Way{13n, Game.South{}}])), [F.link(5n, B.permute(B.row_at(o, 12n), [B.Way{11n, Game.West{}}, B.Way{14n, Game.South{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{11n, Game.North{}}, B.Way{14n, Game.East{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{12n, Game.North{}}, B.Way{13n, Game.West{}}])), B.Sink{}, B.Sink{}], near11(), part11(t, o), parts12(t, o))

def parts10(+t: M.Timing, +o: +List<B.Row>) -> {B.parts(tile10() <> [tile11(), tile12(), tile13(), tile14(), tile15(), tile16()], 10n, F.site(), t, on(), o) == B.Fixed{} <> [F.link(4n, B.permute(B.row_at(o, 11n), [B.Way{12n, Game.East{}}, B.Way{13n, Game.South{}}])), F.link(5n, B.permute(B.row_at(o, 12n), [B.Way{11n, Game.West{}}, B.Way{14n, Game.South{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{11n, Game.North{}}, B.Way{14n, Game.East{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{12n, Game.North{}}, B.Way{13n, Game.West{}}])), B.Sink{}, B.Sink{}] : +List<B.Part>}:
  grown(tile10(), [tile11(), tile12(), tile13(), tile14(), tile15(), tile16()], 10n, t, o, B.near(F.site(), 0n, tile10()), B.Fixed{}, [F.link(4n, B.permute(B.row_at(o, 11n), [B.Way{12n, Game.East{}}, B.Way{13n, Game.South{}}])), F.link(5n, B.permute(B.row_at(o, 12n), [B.Way{11n, Game.West{}}, B.Way{14n, Game.South{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{11n, Game.North{}}, B.Way{14n, Game.East{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{12n, Game.North{}}, B.Way{13n, Game.West{}}])), B.Sink{}, B.Sink{}], {==}, part10(t, o), parts11(t, o))

def parts9(+t: M.Timing, +o: +List<B.Row>) -> {B.parts(tile9() <> [tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16()], 9n, F.site(), t, on(), o) == F.road(F.fast(), Game.East{}, B.four([B.Way{2n, Game.South{}}, B.Way{3n, Game.West{}}, B.Way{16n, Game.East{}}])) <> [B.Fixed{}, F.link(4n, B.permute(B.row_at(o, 11n), [B.Way{12n, Game.East{}}, B.Way{13n, Game.South{}}])), F.link(5n, B.permute(B.row_at(o, 12n), [B.Way{11n, Game.West{}}, B.Way{14n, Game.South{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{11n, Game.North{}}, B.Way{14n, Game.East{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{12n, Game.North{}}, B.Way{13n, Game.West{}}])), B.Sink{}, B.Sink{}] : +List<B.Part>}:
  grown(tile9(), [tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16()], 9n, t, o, [B.Way{2n, Game.South{}}, B.Way{3n, Game.West{}}, B.Way{16n, Game.East{}}], F.road(F.fast(), Game.East{}, B.four([B.Way{2n, Game.South{}}, B.Way{3n, Game.West{}}, B.Way{16n, Game.East{}}])), [B.Fixed{}, F.link(4n, B.permute(B.row_at(o, 11n), [B.Way{12n, Game.East{}}, B.Way{13n, Game.South{}}])), F.link(5n, B.permute(B.row_at(o, 12n), [B.Way{11n, Game.West{}}, B.Way{14n, Game.South{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{11n, Game.North{}}, B.Way{14n, Game.East{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{12n, Game.North{}}, B.Way{13n, Game.West{}}])), B.Sink{}, B.Sink{}], near9(), part9(t, o), parts10(t, o))

def parts8(+t: M.Timing, +o: +List<B.Row>) -> {B.parts(tile8() <> [tile9(), tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16()], 8n, F.site(), t, on(), o) == F.road(F.fast(), Game.West{}, B.four([B.Way{0n, Game.South{}}, B.Way{1n, Game.East{}}, B.Way{10n, Game.North{}}, B.Way{15n, Game.West{}}])) <> [F.road(F.fast(), Game.East{}, B.four([B.Way{2n, Game.South{}}, B.Way{3n, Game.West{}}, B.Way{16n, Game.East{}}])), B.Fixed{}, F.link(4n, B.permute(B.row_at(o, 11n), [B.Way{12n, Game.East{}}, B.Way{13n, Game.South{}}])), F.link(5n, B.permute(B.row_at(o, 12n), [B.Way{11n, Game.West{}}, B.Way{14n, Game.South{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{11n, Game.North{}}, B.Way{14n, Game.East{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{12n, Game.North{}}, B.Way{13n, Game.West{}}])), B.Sink{}, B.Sink{}] : +List<B.Part>}:
  grown(tile8(), [tile9(), tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16()], 8n, t, o, [B.Way{0n, Game.South{}}, B.Way{1n, Game.East{}}, B.Way{10n, Game.North{}}, B.Way{15n, Game.West{}}], F.road(F.fast(), Game.West{}, B.four([B.Way{0n, Game.South{}}, B.Way{1n, Game.East{}}, B.Way{10n, Game.North{}}, B.Way{15n, Game.West{}}])), [F.road(F.fast(), Game.East{}, B.four([B.Way{2n, Game.South{}}, B.Way{3n, Game.West{}}, B.Way{16n, Game.East{}}])), B.Fixed{}, F.link(4n, B.permute(B.row_at(o, 11n), [B.Way{12n, Game.East{}}, B.Way{13n, Game.South{}}])), F.link(5n, B.permute(B.row_at(o, 12n), [B.Way{11n, Game.West{}}, B.Way{14n, Game.South{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{11n, Game.North{}}, B.Way{14n, Game.East{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{12n, Game.North{}}, B.Way{13n, Game.West{}}])), B.Sink{}, B.Sink{}], near8(), part8(t, o), parts9(t, o))

def parts7(+t: M.Timing, +o: +List<B.Row>) -> {B.parts(tile7() <> [tile8(), tile9(), tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16()], 7n, F.site(), t, on(), o) == B.Gate{B.Under{}, None{}, B.four([B.Way{2n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{5n, Game.South{}}, B.Way{6n, Game.West{}}])} <> [F.road(F.fast(), Game.West{}, B.four([B.Way{0n, Game.South{}}, B.Way{1n, Game.East{}}, B.Way{10n, Game.North{}}, B.Way{15n, Game.West{}}])), F.road(F.fast(), Game.East{}, B.four([B.Way{2n, Game.South{}}, B.Way{3n, Game.West{}}, B.Way{16n, Game.East{}}])), B.Fixed{}, F.link(4n, B.permute(B.row_at(o, 11n), [B.Way{12n, Game.East{}}, B.Way{13n, Game.South{}}])), F.link(5n, B.permute(B.row_at(o, 12n), [B.Way{11n, Game.West{}}, B.Way{14n, Game.South{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{11n, Game.North{}}, B.Way{14n, Game.East{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{12n, Game.North{}}, B.Way{13n, Game.West{}}])), B.Sink{}, B.Sink{}] : +List<B.Part>}:
  grown(tile7(), [tile8(), tile9(), tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16()], 7n, t, o, [B.Way{2n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{5n, Game.South{}}, B.Way{6n, Game.West{}}], B.Gate{B.Under{}, None{}, B.four([B.Way{2n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{5n, Game.South{}}, B.Way{6n, Game.West{}}])}, [F.road(F.fast(), Game.West{}, B.four([B.Way{0n, Game.South{}}, B.Way{1n, Game.East{}}, B.Way{10n, Game.North{}}, B.Way{15n, Game.West{}}])), F.road(F.fast(), Game.East{}, B.four([B.Way{2n, Game.South{}}, B.Way{3n, Game.West{}}, B.Way{16n, Game.East{}}])), B.Fixed{}, F.link(4n, B.permute(B.row_at(o, 11n), [B.Way{12n, Game.East{}}, B.Way{13n, Game.South{}}])), F.link(5n, B.permute(B.row_at(o, 12n), [B.Way{11n, Game.West{}}, B.Way{14n, Game.South{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{11n, Game.North{}}, B.Way{14n, Game.East{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{12n, Game.North{}}, B.Way{13n, Game.West{}}])), B.Sink{}, B.Sink{}], near7(), part7(t, o), parts8(t, o))

def parts6(+t: M.Timing, +o: +List<B.Row>) -> {B.parts(tile6() <> [tile7(), tile8(), tile9(), tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16()], 6n, F.site(), t, on(), o) == B.Gate{B.Under{}, None{}, B.four([B.Way{0n, Game.West{}}, B.Way{1n, Game.North{}}, B.Way{4n, Game.South{}}, B.Way{7n, Game.East{}}])} <> [B.Gate{B.Under{}, None{}, B.four([B.Way{2n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{5n, Game.South{}}, B.Way{6n, Game.West{}}])}, F.road(F.fast(), Game.West{}, B.four([B.Way{0n, Game.South{}}, B.Way{1n, Game.East{}}, B.Way{10n, Game.North{}}, B.Way{15n, Game.West{}}])), F.road(F.fast(), Game.East{}, B.four([B.Way{2n, Game.South{}}, B.Way{3n, Game.West{}}, B.Way{16n, Game.East{}}])), B.Fixed{}, F.link(4n, B.permute(B.row_at(o, 11n), [B.Way{12n, Game.East{}}, B.Way{13n, Game.South{}}])), F.link(5n, B.permute(B.row_at(o, 12n), [B.Way{11n, Game.West{}}, B.Way{14n, Game.South{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{11n, Game.North{}}, B.Way{14n, Game.East{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{12n, Game.North{}}, B.Way{13n, Game.West{}}])), B.Sink{}, B.Sink{}] : +List<B.Part>}:
  grown(tile6(), [tile7(), tile8(), tile9(), tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16()], 6n, t, o, [B.Way{0n, Game.West{}}, B.Way{1n, Game.North{}}, B.Way{4n, Game.South{}}, B.Way{7n, Game.East{}}], B.Gate{B.Under{}, None{}, B.four([B.Way{0n, Game.West{}}, B.Way{1n, Game.North{}}, B.Way{4n, Game.South{}}, B.Way{7n, Game.East{}}])}, [B.Gate{B.Under{}, None{}, B.four([B.Way{2n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{5n, Game.South{}}, B.Way{6n, Game.West{}}])}, F.road(F.fast(), Game.West{}, B.four([B.Way{0n, Game.South{}}, B.Way{1n, Game.East{}}, B.Way{10n, Game.North{}}, B.Way{15n, Game.West{}}])), F.road(F.fast(), Game.East{}, B.four([B.Way{2n, Game.South{}}, B.Way{3n, Game.West{}}, B.Way{16n, Game.East{}}])), B.Fixed{}, F.link(4n, B.permute(B.row_at(o, 11n), [B.Way{12n, Game.East{}}, B.Way{13n, Game.South{}}])), F.link(5n, B.permute(B.row_at(o, 12n), [B.Way{11n, Game.West{}}, B.Way{14n, Game.South{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{11n, Game.North{}}, B.Way{14n, Game.East{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{12n, Game.North{}}, B.Way{13n, Game.West{}}])), B.Sink{}, B.Sink{}], near6(), part6(t, o), parts7(t, o))

def parts5(+t: M.Timing, +o: +List<B.Row>) -> {B.parts(tile5() <> [tile6(), tile7(), tile8(), tile9(), tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16()], 5n, F.site(), t, on(), o) == F.end(B.permute(B.row_at(o, 5n), [B.Way{2n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{7n, Game.North{}}])) <> [B.Gate{B.Under{}, None{}, B.four([B.Way{0n, Game.West{}}, B.Way{1n, Game.North{}}, B.Way{4n, Game.South{}}, B.Way{7n, Game.East{}}])}, B.Gate{B.Under{}, None{}, B.four([B.Way{2n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{5n, Game.South{}}, B.Way{6n, Game.West{}}])}, F.road(F.fast(), Game.West{}, B.four([B.Way{0n, Game.South{}}, B.Way{1n, Game.East{}}, B.Way{10n, Game.North{}}, B.Way{15n, Game.West{}}])), F.road(F.fast(), Game.East{}, B.four([B.Way{2n, Game.South{}}, B.Way{3n, Game.West{}}, B.Way{16n, Game.East{}}])), B.Fixed{}, F.link(4n, B.permute(B.row_at(o, 11n), [B.Way{12n, Game.East{}}, B.Way{13n, Game.South{}}])), F.link(5n, B.permute(B.row_at(o, 12n), [B.Way{11n, Game.West{}}, B.Way{14n, Game.South{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{11n, Game.North{}}, B.Way{14n, Game.East{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{12n, Game.North{}}, B.Way{13n, Game.West{}}])), B.Sink{}, B.Sink{}] : +List<B.Part>}:
  grown(tile5(), [tile6(), tile7(), tile8(), tile9(), tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16()], 5n, t, o, [B.Way{2n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{7n, Game.North{}}], F.end(B.permute(B.row_at(o, 5n), [B.Way{2n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{7n, Game.North{}}])), [B.Gate{B.Under{}, None{}, B.four([B.Way{0n, Game.West{}}, B.Way{1n, Game.North{}}, B.Way{4n, Game.South{}}, B.Way{7n, Game.East{}}])}, B.Gate{B.Under{}, None{}, B.four([B.Way{2n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{5n, Game.South{}}, B.Way{6n, Game.West{}}])}, F.road(F.fast(), Game.West{}, B.four([B.Way{0n, Game.South{}}, B.Way{1n, Game.East{}}, B.Way{10n, Game.North{}}, B.Way{15n, Game.West{}}])), F.road(F.fast(), Game.East{}, B.four([B.Way{2n, Game.South{}}, B.Way{3n, Game.West{}}, B.Way{16n, Game.East{}}])), B.Fixed{}, F.link(4n, B.permute(B.row_at(o, 11n), [B.Way{12n, Game.East{}}, B.Way{13n, Game.South{}}])), F.link(5n, B.permute(B.row_at(o, 12n), [B.Way{11n, Game.West{}}, B.Way{14n, Game.South{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{11n, Game.North{}}, B.Way{14n, Game.East{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{12n, Game.North{}}, B.Way{13n, Game.West{}}])), B.Sink{}, B.Sink{}], near5(), part5(t, o), parts6(t, o))

def parts4(+t: M.Timing, +o: +List<B.Row>) -> {B.parts(tile4() <> [tile5(), tile6(), tile7(), tile8(), tile9(), tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16()], 4n, F.site(), t, on(), o) == F.end(B.permute(B.row_at(o, 4n), [B.Way{0n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{6n, Game.North{}}])) <> [F.end(B.permute(B.row_at(o, 5n), [B.Way{2n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{7n, Game.North{}}])), B.Gate{B.Under{}, None{}, B.four([B.Way{0n, Game.West{}}, B.Way{1n, Game.North{}}, B.Way{4n, Game.South{}}, B.Way{7n, Game.East{}}])}, B.Gate{B.Under{}, None{}, B.four([B.Way{2n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{5n, Game.South{}}, B.Way{6n, Game.West{}}])}, F.road(F.fast(), Game.West{}, B.four([B.Way{0n, Game.South{}}, B.Way{1n, Game.East{}}, B.Way{10n, Game.North{}}, B.Way{15n, Game.West{}}])), F.road(F.fast(), Game.East{}, B.four([B.Way{2n, Game.South{}}, B.Way{3n, Game.West{}}, B.Way{16n, Game.East{}}])), B.Fixed{}, F.link(4n, B.permute(B.row_at(o, 11n), [B.Way{12n, Game.East{}}, B.Way{13n, Game.South{}}])), F.link(5n, B.permute(B.row_at(o, 12n), [B.Way{11n, Game.West{}}, B.Way{14n, Game.South{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{11n, Game.North{}}, B.Way{14n, Game.East{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{12n, Game.North{}}, B.Way{13n, Game.West{}}])), B.Sink{}, B.Sink{}] : +List<B.Part>}:
  grown(tile4(), [tile5(), tile6(), tile7(), tile8(), tile9(), tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16()], 4n, t, o, [B.Way{0n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{6n, Game.North{}}], F.end(B.permute(B.row_at(o, 4n), [B.Way{0n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{6n, Game.North{}}])), [F.end(B.permute(B.row_at(o, 5n), [B.Way{2n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{7n, Game.North{}}])), B.Gate{B.Under{}, None{}, B.four([B.Way{0n, Game.West{}}, B.Way{1n, Game.North{}}, B.Way{4n, Game.South{}}, B.Way{7n, Game.East{}}])}, B.Gate{B.Under{}, None{}, B.four([B.Way{2n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{5n, Game.South{}}, B.Way{6n, Game.West{}}])}, F.road(F.fast(), Game.West{}, B.four([B.Way{0n, Game.South{}}, B.Way{1n, Game.East{}}, B.Way{10n, Game.North{}}, B.Way{15n, Game.West{}}])), F.road(F.fast(), Game.East{}, B.four([B.Way{2n, Game.South{}}, B.Way{3n, Game.West{}}, B.Way{16n, Game.East{}}])), B.Fixed{}, F.link(4n, B.permute(B.row_at(o, 11n), [B.Way{12n, Game.East{}}, B.Way{13n, Game.South{}}])), F.link(5n, B.permute(B.row_at(o, 12n), [B.Way{11n, Game.West{}}, B.Way{14n, Game.South{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{11n, Game.North{}}, B.Way{14n, Game.East{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{12n, Game.North{}}, B.Way{13n, Game.West{}}])), B.Sink{}, B.Sink{}], near4(), part4(t, o), parts5(t, o))

def parts3(+t: M.Timing, +o: +List<B.Row>) -> {B.parts(tile3() <> [tile4(), tile5(), tile6(), tile7(), tile8(), tile9(), tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16()], 3n, F.site(), t, on(), o) == F.oven(t, B.permute(B.row_at(o, 3n), [B.Way{1n, Game.West{}}, B.Way{2n, Game.South{}}, B.Way{7n, Game.South{}}, B.Way{9n, Game.East{}}])) <> [F.end(B.permute(B.row_at(o, 4n), [B.Way{0n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{6n, Game.North{}}])), F.end(B.permute(B.row_at(o, 5n), [B.Way{2n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{7n, Game.North{}}])), B.Gate{B.Under{}, None{}, B.four([B.Way{0n, Game.West{}}, B.Way{1n, Game.North{}}, B.Way{4n, Game.South{}}, B.Way{7n, Game.East{}}])}, B.Gate{B.Under{}, None{}, B.four([B.Way{2n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{5n, Game.South{}}, B.Way{6n, Game.West{}}])}, F.road(F.fast(), Game.West{}, B.four([B.Way{0n, Game.South{}}, B.Way{1n, Game.East{}}, B.Way{10n, Game.North{}}, B.Way{15n, Game.West{}}])), F.road(F.fast(), Game.East{}, B.four([B.Way{2n, Game.South{}}, B.Way{3n, Game.West{}}, B.Way{16n, Game.East{}}])), B.Fixed{}, F.link(4n, B.permute(B.row_at(o, 11n), [B.Way{12n, Game.East{}}, B.Way{13n, Game.South{}}])), F.link(5n, B.permute(B.row_at(o, 12n), [B.Way{11n, Game.West{}}, B.Way{14n, Game.South{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{11n, Game.North{}}, B.Way{14n, Game.East{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{12n, Game.North{}}, B.Way{13n, Game.West{}}])), B.Sink{}, B.Sink{}] : +List<B.Part>}:
  grown(tile3(), [tile4(), tile5(), tile6(), tile7(), tile8(), tile9(), tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16()], 3n, t, o, [B.Way{1n, Game.West{}}, B.Way{2n, Game.South{}}, B.Way{7n, Game.South{}}, B.Way{9n, Game.East{}}], F.oven(t, B.permute(B.row_at(o, 3n), [B.Way{1n, Game.West{}}, B.Way{2n, Game.South{}}, B.Way{7n, Game.South{}}, B.Way{9n, Game.East{}}])), [F.end(B.permute(B.row_at(o, 4n), [B.Way{0n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{6n, Game.North{}}])), F.end(B.permute(B.row_at(o, 5n), [B.Way{2n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{7n, Game.North{}}])), B.Gate{B.Under{}, None{}, B.four([B.Way{0n, Game.West{}}, B.Way{1n, Game.North{}}, B.Way{4n, Game.South{}}, B.Way{7n, Game.East{}}])}, B.Gate{B.Under{}, None{}, B.four([B.Way{2n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{5n, Game.South{}}, B.Way{6n, Game.West{}}])}, F.road(F.fast(), Game.West{}, B.four([B.Way{0n, Game.South{}}, B.Way{1n, Game.East{}}, B.Way{10n, Game.North{}}, B.Way{15n, Game.West{}}])), F.road(F.fast(), Game.East{}, B.four([B.Way{2n, Game.South{}}, B.Way{3n, Game.West{}}, B.Way{16n, Game.East{}}])), B.Fixed{}, F.link(4n, B.permute(B.row_at(o, 11n), [B.Way{12n, Game.East{}}, B.Way{13n, Game.South{}}])), F.link(5n, B.permute(B.row_at(o, 12n), [B.Way{11n, Game.West{}}, B.Way{14n, Game.South{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{11n, Game.North{}}, B.Way{14n, Game.East{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{12n, Game.North{}}, B.Way{13n, Game.West{}}])), B.Sink{}, B.Sink{}], near3(), part3(t, o), parts4(t, o))

def parts2(+t: M.Timing, +o: +List<B.Row>) -> {B.parts(tile2() <> [tile3(), tile4(), tile5(), tile6(), tile7(), tile8(), tile9(), tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16()], 2n, F.site(), t, on(), o) == F.oven(t, B.permute(B.row_at(o, 2n), [B.Way{3n, Game.North{}}, B.Way{5n, Game.West{}}, B.Way{7n, Game.West{}}, B.Way{9n, Game.North{}}])) <> [F.oven(t, B.permute(B.row_at(o, 3n), [B.Way{1n, Game.West{}}, B.Way{2n, Game.South{}}, B.Way{7n, Game.South{}}, B.Way{9n, Game.East{}}])), F.end(B.permute(B.row_at(o, 4n), [B.Way{0n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{6n, Game.North{}}])), F.end(B.permute(B.row_at(o, 5n), [B.Way{2n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{7n, Game.North{}}])), B.Gate{B.Under{}, None{}, B.four([B.Way{0n, Game.West{}}, B.Way{1n, Game.North{}}, B.Way{4n, Game.South{}}, B.Way{7n, Game.East{}}])}, B.Gate{B.Under{}, None{}, B.four([B.Way{2n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{5n, Game.South{}}, B.Way{6n, Game.West{}}])}, F.road(F.fast(), Game.West{}, B.four([B.Way{0n, Game.South{}}, B.Way{1n, Game.East{}}, B.Way{10n, Game.North{}}, B.Way{15n, Game.West{}}])), F.road(F.fast(), Game.East{}, B.four([B.Way{2n, Game.South{}}, B.Way{3n, Game.West{}}, B.Way{16n, Game.East{}}])), B.Fixed{}, F.link(4n, B.permute(B.row_at(o, 11n), [B.Way{12n, Game.East{}}, B.Way{13n, Game.South{}}])), F.link(5n, B.permute(B.row_at(o, 12n), [B.Way{11n, Game.West{}}, B.Way{14n, Game.South{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{11n, Game.North{}}, B.Way{14n, Game.East{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{12n, Game.North{}}, B.Way{13n, Game.West{}}])), B.Sink{}, B.Sink{}] : +List<B.Part>}:
  grown(tile2(), [tile3(), tile4(), tile5(), tile6(), tile7(), tile8(), tile9(), tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16()], 2n, t, o, [B.Way{3n, Game.North{}}, B.Way{5n, Game.West{}}, B.Way{7n, Game.West{}}, B.Way{9n, Game.North{}}], F.oven(t, B.permute(B.row_at(o, 2n), [B.Way{3n, Game.North{}}, B.Way{5n, Game.West{}}, B.Way{7n, Game.West{}}, B.Way{9n, Game.North{}}])), [F.oven(t, B.permute(B.row_at(o, 3n), [B.Way{1n, Game.West{}}, B.Way{2n, Game.South{}}, B.Way{7n, Game.South{}}, B.Way{9n, Game.East{}}])), F.end(B.permute(B.row_at(o, 4n), [B.Way{0n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{6n, Game.North{}}])), F.end(B.permute(B.row_at(o, 5n), [B.Way{2n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{7n, Game.North{}}])), B.Gate{B.Under{}, None{}, B.four([B.Way{0n, Game.West{}}, B.Way{1n, Game.North{}}, B.Way{4n, Game.South{}}, B.Way{7n, Game.East{}}])}, B.Gate{B.Under{}, None{}, B.four([B.Way{2n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{5n, Game.South{}}, B.Way{6n, Game.West{}}])}, F.road(F.fast(), Game.West{}, B.four([B.Way{0n, Game.South{}}, B.Way{1n, Game.East{}}, B.Way{10n, Game.North{}}, B.Way{15n, Game.West{}}])), F.road(F.fast(), Game.East{}, B.four([B.Way{2n, Game.South{}}, B.Way{3n, Game.West{}}, B.Way{16n, Game.East{}}])), B.Fixed{}, F.link(4n, B.permute(B.row_at(o, 11n), [B.Way{12n, Game.East{}}, B.Way{13n, Game.South{}}])), F.link(5n, B.permute(B.row_at(o, 12n), [B.Way{11n, Game.West{}}, B.Way{14n, Game.South{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{11n, Game.North{}}, B.Way{14n, Game.East{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{12n, Game.North{}}, B.Way{13n, Game.West{}}])), B.Sink{}, B.Sink{}], near2(), part2(t, o), parts3(t, o))

def parts1(+t: M.Timing, +o: +List<B.Row>) -> {B.parts(tile1() <> [tile2(), tile3(), tile4(), tile5(), tile6(), tile7(), tile8(), tile9(), tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16()], 1n, F.site(), t, on(), o) == F.oven(t, B.permute(B.row_at(o, 1n), [B.Way{0n, Game.South{}}, B.Way{3n, Game.East{}}, B.Way{6n, Game.South{}}, B.Way{8n, Game.West{}}, B.Way{10n, Game.West{}}])) <> [F.oven(t, B.permute(B.row_at(o, 2n), [B.Way{3n, Game.North{}}, B.Way{5n, Game.West{}}, B.Way{7n, Game.West{}}, B.Way{9n, Game.North{}}])), F.oven(t, B.permute(B.row_at(o, 3n), [B.Way{1n, Game.West{}}, B.Way{2n, Game.South{}}, B.Way{7n, Game.South{}}, B.Way{9n, Game.East{}}])), F.end(B.permute(B.row_at(o, 4n), [B.Way{0n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{6n, Game.North{}}])), F.end(B.permute(B.row_at(o, 5n), [B.Way{2n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{7n, Game.North{}}])), B.Gate{B.Under{}, None{}, B.four([B.Way{0n, Game.West{}}, B.Way{1n, Game.North{}}, B.Way{4n, Game.South{}}, B.Way{7n, Game.East{}}])}, B.Gate{B.Under{}, None{}, B.four([B.Way{2n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{5n, Game.South{}}, B.Way{6n, Game.West{}}])}, F.road(F.fast(), Game.West{}, B.four([B.Way{0n, Game.South{}}, B.Way{1n, Game.East{}}, B.Way{10n, Game.North{}}, B.Way{15n, Game.West{}}])), F.road(F.fast(), Game.East{}, B.four([B.Way{2n, Game.South{}}, B.Way{3n, Game.West{}}, B.Way{16n, Game.East{}}])), B.Fixed{}, F.link(4n, B.permute(B.row_at(o, 11n), [B.Way{12n, Game.East{}}, B.Way{13n, Game.South{}}])), F.link(5n, B.permute(B.row_at(o, 12n), [B.Way{11n, Game.West{}}, B.Way{14n, Game.South{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{11n, Game.North{}}, B.Way{14n, Game.East{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{12n, Game.North{}}, B.Way{13n, Game.West{}}])), B.Sink{}, B.Sink{}] : +List<B.Part>}:
  grown(tile1(), [tile2(), tile3(), tile4(), tile5(), tile6(), tile7(), tile8(), tile9(), tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16()], 1n, t, o, [B.Way{0n, Game.South{}}, B.Way{3n, Game.East{}}, B.Way{6n, Game.South{}}, B.Way{8n, Game.West{}}, B.Way{10n, Game.West{}}], F.oven(t, B.permute(B.row_at(o, 1n), [B.Way{0n, Game.South{}}, B.Way{3n, Game.East{}}, B.Way{6n, Game.South{}}, B.Way{8n, Game.West{}}, B.Way{10n, Game.West{}}])), [F.oven(t, B.permute(B.row_at(o, 2n), [B.Way{3n, Game.North{}}, B.Way{5n, Game.West{}}, B.Way{7n, Game.West{}}, B.Way{9n, Game.North{}}])), F.oven(t, B.permute(B.row_at(o, 3n), [B.Way{1n, Game.West{}}, B.Way{2n, Game.South{}}, B.Way{7n, Game.South{}}, B.Way{9n, Game.East{}}])), F.end(B.permute(B.row_at(o, 4n), [B.Way{0n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{6n, Game.North{}}])), F.end(B.permute(B.row_at(o, 5n), [B.Way{2n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{7n, Game.North{}}])), B.Gate{B.Under{}, None{}, B.four([B.Way{0n, Game.West{}}, B.Way{1n, Game.North{}}, B.Way{4n, Game.South{}}, B.Way{7n, Game.East{}}])}, B.Gate{B.Under{}, None{}, B.four([B.Way{2n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{5n, Game.South{}}, B.Way{6n, Game.West{}}])}, F.road(F.fast(), Game.West{}, B.four([B.Way{0n, Game.South{}}, B.Way{1n, Game.East{}}, B.Way{10n, Game.North{}}, B.Way{15n, Game.West{}}])), F.road(F.fast(), Game.East{}, B.four([B.Way{2n, Game.South{}}, B.Way{3n, Game.West{}}, B.Way{16n, Game.East{}}])), B.Fixed{}, F.link(4n, B.permute(B.row_at(o, 11n), [B.Way{12n, Game.East{}}, B.Way{13n, Game.South{}}])), F.link(5n, B.permute(B.row_at(o, 12n), [B.Way{11n, Game.West{}}, B.Way{14n, Game.South{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{11n, Game.North{}}, B.Way{14n, Game.East{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{12n, Game.North{}}, B.Way{13n, Game.West{}}])), B.Sink{}, B.Sink{}], near1(), part1(t, o), parts2(t, o))

def parts0(+t: M.Timing, +o: +List<B.Row>) -> {B.parts(tile0() <> [tile1(), tile2(), tile3(), tile4(), tile5(), tile6(), tile7(), tile8(), tile9(), tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16()], 0n, F.site(), t, on(), o) == F.oven(t, B.permute(B.row_at(o, 0n), [B.Way{1n, Game.North{}}, B.Way{4n, Game.East{}}, B.Way{6n, Game.East{}}, B.Way{8n, Game.North{}}])) <> [F.oven(t, B.permute(B.row_at(o, 1n), [B.Way{0n, Game.South{}}, B.Way{3n, Game.East{}}, B.Way{6n, Game.South{}}, B.Way{8n, Game.West{}}, B.Way{10n, Game.West{}}])), F.oven(t, B.permute(B.row_at(o, 2n), [B.Way{3n, Game.North{}}, B.Way{5n, Game.West{}}, B.Way{7n, Game.West{}}, B.Way{9n, Game.North{}}])), F.oven(t, B.permute(B.row_at(o, 3n), [B.Way{1n, Game.West{}}, B.Way{2n, Game.South{}}, B.Way{7n, Game.South{}}, B.Way{9n, Game.East{}}])), F.end(B.permute(B.row_at(o, 4n), [B.Way{0n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{6n, Game.North{}}])), F.end(B.permute(B.row_at(o, 5n), [B.Way{2n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{7n, Game.North{}}])), B.Gate{B.Under{}, None{}, B.four([B.Way{0n, Game.West{}}, B.Way{1n, Game.North{}}, B.Way{4n, Game.South{}}, B.Way{7n, Game.East{}}])}, B.Gate{B.Under{}, None{}, B.four([B.Way{2n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{5n, Game.South{}}, B.Way{6n, Game.West{}}])}, F.road(F.fast(), Game.West{}, B.four([B.Way{0n, Game.South{}}, B.Way{1n, Game.East{}}, B.Way{10n, Game.North{}}, B.Way{15n, Game.West{}}])), F.road(F.fast(), Game.East{}, B.four([B.Way{2n, Game.South{}}, B.Way{3n, Game.West{}}, B.Way{16n, Game.East{}}])), B.Fixed{}, F.link(4n, B.permute(B.row_at(o, 11n), [B.Way{12n, Game.East{}}, B.Way{13n, Game.South{}}])), F.link(5n, B.permute(B.row_at(o, 12n), [B.Way{11n, Game.West{}}, B.Way{14n, Game.South{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{11n, Game.North{}}, B.Way{14n, Game.East{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{12n, Game.North{}}, B.Way{13n, Game.West{}}])), B.Sink{}, B.Sink{}] : +List<B.Part>}:
  grown(tile0(), [tile1(), tile2(), tile3(), tile4(), tile5(), tile6(), tile7(), tile8(), tile9(), tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16()], 0n, t, o, [B.Way{1n, Game.North{}}, B.Way{4n, Game.East{}}, B.Way{6n, Game.East{}}, B.Way{8n, Game.North{}}], F.oven(t, B.permute(B.row_at(o, 0n), [B.Way{1n, Game.North{}}, B.Way{4n, Game.East{}}, B.Way{6n, Game.East{}}, B.Way{8n, Game.North{}}])), [F.oven(t, B.permute(B.row_at(o, 1n), [B.Way{0n, Game.South{}}, B.Way{3n, Game.East{}}, B.Way{6n, Game.South{}}, B.Way{8n, Game.West{}}, B.Way{10n, Game.West{}}])), F.oven(t, B.permute(B.row_at(o, 2n), [B.Way{3n, Game.North{}}, B.Way{5n, Game.West{}}, B.Way{7n, Game.West{}}, B.Way{9n, Game.North{}}])), F.oven(t, B.permute(B.row_at(o, 3n), [B.Way{1n, Game.West{}}, B.Way{2n, Game.South{}}, B.Way{7n, Game.South{}}, B.Way{9n, Game.East{}}])), F.end(B.permute(B.row_at(o, 4n), [B.Way{0n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{6n, Game.North{}}])), F.end(B.permute(B.row_at(o, 5n), [B.Way{2n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{7n, Game.North{}}])), B.Gate{B.Under{}, None{}, B.four([B.Way{0n, Game.West{}}, B.Way{1n, Game.North{}}, B.Way{4n, Game.South{}}, B.Way{7n, Game.East{}}])}, B.Gate{B.Under{}, None{}, B.four([B.Way{2n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{5n, Game.South{}}, B.Way{6n, Game.West{}}])}, F.road(F.fast(), Game.West{}, B.four([B.Way{0n, Game.South{}}, B.Way{1n, Game.East{}}, B.Way{10n, Game.North{}}, B.Way{15n, Game.West{}}])), F.road(F.fast(), Game.East{}, B.four([B.Way{2n, Game.South{}}, B.Way{3n, Game.West{}}, B.Way{16n, Game.East{}}])), B.Fixed{}, F.link(4n, B.permute(B.row_at(o, 11n), [B.Way{12n, Game.East{}}, B.Way{13n, Game.South{}}])), F.link(5n, B.permute(B.row_at(o, 12n), [B.Way{11n, Game.West{}}, B.Way{14n, Game.South{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{11n, Game.North{}}, B.Way{14n, Game.East{}}])), F.road(F.slow(), Game.North{}, B.four([B.Way{12n, Game.North{}}, B.Way{13n, Game.West{}}])), B.Sink{}, B.Sink{}], near0(), part0(t, o), parts1(t, o))

def cell_on(+c: B.Cell, +d: B.Cell, +xs: +List<B.Cell>, +ys: +List<B.Cell>, +h: {c == d : B.Cell}, +r: {xs == ys : +List<B.Cell>}) -> {c <> xs == d <> ys : +List<B.Cell>}:
  %h : {c <> xs == _ <> ys : +List<B.Cell>}
  %r : {c <> xs == c <> _ : +List<B.Cell>}
  {==}

def cells17(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells([], 17n, F.site(), o, u) == [] : +List<B.Cell>}:
  {==}

def cells16(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells([tile16()], 16n, F.site(), o, u) == [B.Still{}] : +List<B.Cell>}:
  cell_on(B.fresh(B.block_of(tile16()), B.rot_of(tile16()), B.permute(B.row_at(o, 16n), B.near(F.site(), 0n, tile16())), B.row_at(u, 16n)), B.Still{}, B.cells([], 17n, F.site(), o, u), [], {==}, cells17(o, u))

def cells15(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells([tile15(), tile16()], 15n, F.site(), o, u) == [B.Still{}, B.Still{}] : +List<B.Cell>}:
  cell_on(B.fresh(B.block_of(tile15()), B.rot_of(tile15()), B.permute(B.row_at(o, 15n), B.near(F.site(), 0n, tile15())), B.row_at(u, 15n)), B.Still{}, B.cells([tile16()], 16n, F.site(), o, u), [B.Still{}], {==}, cells16(o, u))

def cells14(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells([tile14(), tile15(), tile16()], 14n, F.site(), o, u) == [F.new_belt(), B.Still{}, B.Still{}] : +List<B.Cell>}:
  cell_on(B.fresh(B.block_of(tile14()), B.rot_of(tile14()), B.permute(B.row_at(o, 14n), B.near(F.site(), 0n, tile14())), B.row_at(u, 14n)), F.new_belt(), B.cells([tile15(), tile16()], 15n, F.site(), o, u), [B.Still{}, B.Still{}], {==}, cells15(o, u))

def cells13(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells([tile13(), tile14(), tile15(), tile16()], 13n, F.site(), o, u) == [F.new_belt(), F.new_belt(), B.Still{}, B.Still{}] : +List<B.Cell>}:
  cell_on(B.fresh(B.block_of(tile13()), B.rot_of(tile13()), B.permute(B.row_at(o, 13n), B.near(F.site(), 0n, tile13())), B.row_at(u, 13n)), F.new_belt(), B.cells([tile14(), tile15(), tile16()], 14n, F.site(), o, u), [F.new_belt(), B.Still{}, B.Still{}], {==}, cells14(o, u))

def cells12(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells([tile12(), tile13(), tile14(), tile15(), tile16()], 12n, F.site(), o, u) == [F.new_span(), F.new_belt(), F.new_belt(), B.Still{}, B.Still{}] : +List<B.Cell>}:
  cell_on(B.fresh(B.block_of(tile12()), B.rot_of(tile12()), B.permute(B.row_at(o, 12n), B.near(F.site(), 0n, tile12())), B.row_at(u, 12n)), F.new_span(), B.cells([tile13(), tile14(), tile15(), tile16()], 13n, F.site(), o, u), [F.new_belt(), F.new_belt(), B.Still{}, B.Still{}], {==}, cells13(o, u))

def cells11(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells([tile11(), tile12(), tile13(), tile14(), tile15(), tile16()], 11n, F.site(), o, u) == [F.new_span(), F.new_span(), F.new_belt(), F.new_belt(), B.Still{}, B.Still{}] : +List<B.Cell>}:
  cell_on(B.fresh(B.block_of(tile11()), B.rot_of(tile11()), B.permute(B.row_at(o, 11n), B.near(F.site(), 0n, tile11())), B.row_at(u, 11n)), F.new_span(), B.cells([tile12(), tile13(), tile14(), tile15(), tile16()], 12n, F.site(), o, u), [F.new_span(), F.new_belt(), F.new_belt(), B.Still{}, B.Still{}], {==}, cells12(o, u))

def cells10(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells([tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16()], 10n, F.site(), o, u) == [B.Still{}, F.new_span(), F.new_span(), F.new_belt(), F.new_belt(), B.Still{}, B.Still{}] : +List<B.Cell>}:
  cell_on(B.fresh(B.block_of(tile10()), B.rot_of(tile10()), B.permute(B.row_at(o, 10n), B.near(F.site(), 0n, tile10())), B.row_at(u, 10n)), B.Still{}, B.cells([tile11(), tile12(), tile13(), tile14(), tile15(), tile16()], 11n, F.site(), o, u), [F.new_span(), F.new_span(), F.new_belt(), F.new_belt(), B.Still{}, B.Still{}], {==}, cells11(o, u))

def cells9(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells([tile9(), tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16()], 9n, F.site(), o, u) == [F.new_belt(), B.Still{}, F.new_span(), F.new_span(), F.new_belt(), F.new_belt(), B.Still{}, B.Still{}] : +List<B.Cell>}:
  cell_on(B.fresh(B.block_of(tile9()), B.rot_of(tile9()), B.permute(B.row_at(o, 9n), B.near(F.site(), 0n, tile9())), B.row_at(u, 9n)), F.new_belt(), B.cells([tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16()], 10n, F.site(), o, u), [B.Still{}, F.new_span(), F.new_span(), F.new_belt(), F.new_belt(), B.Still{}, B.Still{}], {==}, cells10(o, u))

def cells8(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells([tile8(), tile9(), tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16()], 8n, F.site(), o, u) == [F.new_belt(), F.new_belt(), B.Still{}, F.new_span(), F.new_span(), F.new_belt(), F.new_belt(), B.Still{}, B.Still{}] : +List<B.Cell>}:
  cell_on(B.fresh(B.block_of(tile8()), B.rot_of(tile8()), B.permute(B.row_at(o, 8n), B.near(F.site(), 0n, tile8())), B.row_at(u, 8n)), F.new_belt(), B.cells([tile9(), tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16()], 9n, F.site(), o, u), [F.new_belt(), B.Still{}, F.new_span(), F.new_span(), F.new_belt(), F.new_belt(), B.Still{}, B.Still{}], {==}, cells9(o, u))

def cells7(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells([tile7(), tile8(), tile9(), tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16()], 7n, F.site(), o, u) == [F.new_flips(), F.new_belt(), F.new_belt(), B.Still{}, F.new_span(), F.new_span(), F.new_belt(), F.new_belt(), B.Still{}, B.Still{}] : +List<B.Cell>}:
  cell_on(B.fresh(B.block_of(tile7()), B.rot_of(tile7()), B.permute(B.row_at(o, 7n), B.near(F.site(), 0n, tile7())), B.row_at(u, 7n)), F.new_flips(), B.cells([tile8(), tile9(), tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16()], 8n, F.site(), o, u), [F.new_belt(), F.new_belt(), B.Still{}, F.new_span(), F.new_span(), F.new_belt(), F.new_belt(), B.Still{}, B.Still{}], {==}, cells8(o, u))

def cells6(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells([tile6(), tile7(), tile8(), tile9(), tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16()], 6n, F.site(), o, u) == [F.new_flips(), F.new_flips(), F.new_belt(), F.new_belt(), B.Still{}, F.new_span(), F.new_span(), F.new_belt(), F.new_belt(), B.Still{}, B.Still{}] : +List<B.Cell>}:
  cell_on(B.fresh(B.block_of(tile6()), B.rot_of(tile6()), B.permute(B.row_at(o, 6n), B.near(F.site(), 0n, tile6())), B.row_at(u, 6n)), F.new_flips(), B.cells([tile7(), tile8(), tile9(), tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16()], 7n, F.site(), o, u), [F.new_flips(), F.new_belt(), F.new_belt(), B.Still{}, F.new_span(), F.new_span(), F.new_belt(), F.new_belt(), B.Still{}, B.Still{}], {==}, cells7(o, u))

def cells5(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells([tile5(), tile6(), tile7(), tile8(), tile9(), tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16()], 5n, F.site(), o, u) == [F.new_span(), F.new_flips(), F.new_flips(), F.new_belt(), F.new_belt(), B.Still{}, F.new_span(), F.new_span(), F.new_belt(), F.new_belt(), B.Still{}, B.Still{}] : +List<B.Cell>}:
  cell_on(B.fresh(B.block_of(tile5()), B.rot_of(tile5()), B.permute(B.row_at(o, 5n), B.near(F.site(), 0n, tile5())), B.row_at(u, 5n)), F.new_span(), B.cells([tile6(), tile7(), tile8(), tile9(), tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16()], 6n, F.site(), o, u), [F.new_flips(), F.new_flips(), F.new_belt(), F.new_belt(), B.Still{}, F.new_span(), F.new_span(), F.new_belt(), F.new_belt(), B.Still{}, B.Still{}], {==}, cells6(o, u))

def cells4(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells([tile4(), tile5(), tile6(), tile7(), tile8(), tile9(), tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16()], 4n, F.site(), o, u) == [F.new_span(), F.new_span(), F.new_flips(), F.new_flips(), F.new_belt(), F.new_belt(), B.Still{}, F.new_span(), F.new_span(), F.new_belt(), F.new_belt(), B.Still{}, B.Still{}] : +List<B.Cell>}:
  cell_on(B.fresh(B.block_of(tile4()), B.rot_of(tile4()), B.permute(B.row_at(o, 4n), B.near(F.site(), 0n, tile4())), B.row_at(u, 4n)), F.new_span(), B.cells([tile5(), tile6(), tile7(), tile8(), tile9(), tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16()], 5n, F.site(), o, u), [F.new_span(), F.new_flips(), F.new_flips(), F.new_belt(), F.new_belt(), B.Still{}, F.new_span(), F.new_span(), F.new_belt(), F.new_belt(), B.Still{}, B.Still{}], {==}, cells5(o, u))

def cells3(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells([tile3(), tile4(), tile5(), tile6(), tile7(), tile8(), tile9(), tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16()], 3n, F.site(), o, u) == [F.new_smelt(), F.new_span(), F.new_span(), F.new_flips(), F.new_flips(), F.new_belt(), F.new_belt(), B.Still{}, F.new_span(), F.new_span(), F.new_belt(), F.new_belt(), B.Still{}, B.Still{}] : +List<B.Cell>}:
  cell_on(B.fresh(B.block_of(tile3()), B.rot_of(tile3()), B.permute(B.row_at(o, 3n), B.near(F.site(), 0n, tile3())), B.row_at(u, 3n)), F.new_smelt(), B.cells([tile4(), tile5(), tile6(), tile7(), tile8(), tile9(), tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16()], 4n, F.site(), o, u), [F.new_span(), F.new_span(), F.new_flips(), F.new_flips(), F.new_belt(), F.new_belt(), B.Still{}, F.new_span(), F.new_span(), F.new_belt(), F.new_belt(), B.Still{}, B.Still{}], {==}, cells4(o, u))

def cells2(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells([tile2(), tile3(), tile4(), tile5(), tile6(), tile7(), tile8(), tile9(), tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16()], 2n, F.site(), o, u) == [F.new_smelt(), F.new_smelt(), F.new_span(), F.new_span(), F.new_flips(), F.new_flips(), F.new_belt(), F.new_belt(), B.Still{}, F.new_span(), F.new_span(), F.new_belt(), F.new_belt(), B.Still{}, B.Still{}] : +List<B.Cell>}:
  cell_on(B.fresh(B.block_of(tile2()), B.rot_of(tile2()), B.permute(B.row_at(o, 2n), B.near(F.site(), 0n, tile2())), B.row_at(u, 2n)), F.new_smelt(), B.cells([tile3(), tile4(), tile5(), tile6(), tile7(), tile8(), tile9(), tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16()], 3n, F.site(), o, u), [F.new_smelt(), F.new_span(), F.new_span(), F.new_flips(), F.new_flips(), F.new_belt(), F.new_belt(), B.Still{}, F.new_span(), F.new_span(), F.new_belt(), F.new_belt(), B.Still{}, B.Still{}], {==}, cells3(o, u))

def cells1(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells([tile1(), tile2(), tile3(), tile4(), tile5(), tile6(), tile7(), tile8(), tile9(), tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16()], 1n, F.site(), o, u) == [F.new_smelt(), F.new_smelt(), F.new_smelt(), F.new_span(), F.new_span(), F.new_flips(), F.new_flips(), F.new_belt(), F.new_belt(), B.Still{}, F.new_span(), F.new_span(), F.new_belt(), F.new_belt(), B.Still{}, B.Still{}] : +List<B.Cell>}:
  cell_on(B.fresh(B.block_of(tile1()), B.rot_of(tile1()), B.permute(B.row_at(o, 1n), B.near(F.site(), 0n, tile1())), B.row_at(u, 1n)), F.new_smelt(), B.cells([tile2(), tile3(), tile4(), tile5(), tile6(), tile7(), tile8(), tile9(), tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16()], 2n, F.site(), o, u), [F.new_smelt(), F.new_smelt(), F.new_span(), F.new_span(), F.new_flips(), F.new_flips(), F.new_belt(), F.new_belt(), B.Still{}, F.new_span(), F.new_span(), F.new_belt(), F.new_belt(), B.Still{}, B.Still{}], {==}, cells2(o, u))

def cells0(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells([tile0(), tile1(), tile2(), tile3(), tile4(), tile5(), tile6(), tile7(), tile8(), tile9(), tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16()], 0n, F.site(), o, u) == [F.new_smelt(), F.new_smelt(), F.new_smelt(), F.new_smelt(), F.new_span(), F.new_span(), F.new_flips(), F.new_flips(), F.new_belt(), F.new_belt(), B.Still{}, F.new_span(), F.new_span(), F.new_belt(), F.new_belt(), B.Still{}, B.Still{}] : +List<B.Cell>}:
  cell_on(B.fresh(B.block_of(tile0()), B.rot_of(tile0()), B.permute(B.row_at(o, 0n), B.near(F.site(), 0n, tile0())), B.row_at(u, 0n)), F.new_smelt(), B.cells([tile1(), tile2(), tile3(), tile4(), tile5(), tile6(), tile7(), tile8(), tile9(), tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16()], 1n, F.site(), o, u), [F.new_smelt(), F.new_smelt(), F.new_smelt(), F.new_span(), F.new_span(), F.new_flips(), F.new_flips(), F.new_belt(), F.new_belt(), B.Still{}, F.new_span(), F.new_span(), F.new_belt(), F.new_belt(), B.Still{}, B.Still{}], {==}, cells1(o, u))

# ---- All of it ----

def feeds(+c: R.Rate, +s: R.Rate) -> +List<B.Feed>:
  [B.Feed{Some{11n}, Game.North{}, 13n, M.Coal{}, R.per_tick(c)}, B.Feed{Some{12n}, Game.North{}, 14n, M.Sand{}, R.per_tick(s)}]

def compiled(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>, +c: R.Rate, +s: R.Rate) ->
    {B.plant_of(outside(c, s), t, B.Luck{o, u}) == F.plant(t, B.Luck{o, u}, R.per_tick(c), R.per_tick(s)) : B.Plant}:
  %Equal.sym(+List<Bool>, B.power(F.site(), [10n], [11n, 12n]), on(), power_is()) :
    {B.Plant{B.trays(B.has_tray(F.site()), B.parts(F.site(), 0n, F.site(), t, _, o), F.site(), o), feeds(c, s)} == F.plant(t, B.Luck{o, u}, R.per_tick(c), R.per_tick(s)) : B.Plant}
  %Equal.sym(+List<B.Part>, B.parts(F.site(), 0n, F.site(), t, on(), o), F.parts(t, B.Luck{o, u}), parts0(t, o)) :
    {B.Plant{B.trays(B.has_tray(F.site()), _, F.site(), o), feeds(c, s)} == F.plant(t, B.Luck{o, u}, R.per_tick(c), R.per_tick(s)) : B.Plant}
  {==}

def order_is() -> {B.order(F.site(), 0n) == [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 11n, 12n, 13n, 14n, 15n, 16n] : +List<Nat>}:
  {==}

def begun(+o: +List<B.Row>, +u: +List<B.Row>, +c: R.Rate, +s: R.Rate) -> {B.start(outside(c, s), B.Luck{o, u}, False{}) == F.new_state() : B.State}:
  %Equal.sym(+List<B.Cell>, B.cells(F.site(), 0n, F.site(), o, u), [F.new_smelt(), F.new_smelt(), F.new_smelt(), F.new_smelt(), F.new_span(), F.new_span(), F.new_flips(), F.new_flips(), F.new_belt(), F.new_belt(), B.Still{}, F.new_span(), F.new_span(), F.new_belt(), F.new_belt(), B.Still{}, B.Still{}], cells0(o, u)) :
    {B.State{_, B.order(F.site(), 0n), [0n, 0n], 0n, False{}, False{}} == F.new_state() : B.State}
  %Equal.sym(+List<Nat>, B.order(F.site(), 0n), [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 11n, 12n, 13n, 14n, 15n, 16n], order_is()) :
    {B.State{[F.new_smelt(), F.new_smelt(), F.new_smelt(), F.new_smelt(), F.new_span(), F.new_span(), F.new_flips(), F.new_flips(), F.new_belt(), F.new_belt(), B.Still{}, F.new_span(), F.new_span(), F.new_belt(), F.new_belt(), B.Still{}, B.Still{}], _, [0n, 0n], 0n, False{}, False{}} == F.new_state() : B.State}
  {==}

def no_fault(+o: +List<B.Row>, +u: +List<B.Row>, +c: R.Rate, +s: R.Rate) ->
    {Bool.not(B.all_modelled(B.tiles_of(Tb.made(Four.four(), c, s))) && B.apart(B.places_of(outside(c, s)))) || B.dock_short(outside(c, s), B.Luck{o, u}) == False{} : Bool}:
  {==}

def live(+x: B.Site, +t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>, +c: R.Rate, +s: R.Rate) -> B.Live:
  B.Live{B.plant_of(x, t, B.Luck{o, u}), B.start(x, B.Luck{o, u}, Bool.not(B.all_modelled(B.tiles_of(Tb.made(Four.four(), c, s))) && B.apart(B.places_of(x))) || B.dock_short(x, B.Luck{o, u}))}

def goal(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>, +c: R.Rate, +s: R.Rate) -> B.Live:
  B.Live{F.plant(t, B.Luck{o, u}, R.per_tick(c), R.per_tick(s)), F.new_state()}

def live_is(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>, +c: R.Rate, +s: R.Rate) -> {live(outside(c, s), t, o, u, c, s) == goal(t, o, u, c, s) : B.Live}:
  %Equal.sym(B.Plant, B.plant_of(outside(c, s), t, B.Luck{o, u}), F.plant(t, B.Luck{o, u}, R.per_tick(c), R.per_tick(s)), compiled(t, o, u, c, s)) :
    {B.Live{_, B.start(outside(c, s), B.Luck{o, u}, Bool.not(B.all_modelled(B.tiles_of(Tb.made(Four.four(), c, s))) && B.apart(B.places_of(outside(c, s)))) || B.dock_short(outside(c, s), B.Luck{o, u}))} == goal(t, o, u, c, s) : B.Live}
  %Equal.sym(Bool, Bool.not(B.all_modelled(B.tiles_of(Tb.made(Four.four(), c, s))) && B.apart(B.places_of(outside(c, s)))) || B.dock_short(outside(c, s), B.Luck{o, u}), False{}, no_fault(o, u, c, s)) :
    {B.Live{F.plant(t, B.Luck{o, u}, R.per_tick(c), R.per_tick(s)), B.start(outside(c, s), B.Luck{o, u}, _)} == goal(t, o, u, c, s) : B.Live}
  %Equal.sym(B.State, B.start(outside(c, s), B.Luck{o, u}, False{}), F.new_state(), begun(o, u, c, s)) :
    {B.Live{F.plant(t, B.Luck{o, u}, R.per_tick(c), R.per_tick(s)), _} == goal(t, o, u, c, s) : B.Live}
  {==}

# The whole print at the start, for every timing, luck and supply.
law init_is:
  for +t: M.Timing
  for l: B.Luck
  for +c: R.Rate
  for +s: R.Rate
  {K.begin(Four.four(), c, s, t, l) == B.Live{F.plant(t, l, R.per_tick(c), R.per_tick(s)), F.new_state()} : B.Live}

def init_is(t, l, c, s):
  match l:
    case B.Luck{+o, +u}:
      %Equal.sym(B.Site, B.site(Tb.made(Four.four(), c, s)), outside(c, s), site_is(c, s)) : {live(_, t, o, u, c, s) == goal(t, o, u, c, s) : B.Live}
      live_is(t, o, u, c, s)
