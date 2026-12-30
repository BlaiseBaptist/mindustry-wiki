import Base
import ./Blocks.bend as B
import ./SixBoard.bend as F
import ./SixPrint.bend as Six
import ./Game.bend as Game
import ./KeepUp.bend as K
import ./Luck.bend as Lu
import ./Machine.bend as M
import ./PhaseEnd.bend as En
import ./Rate.bend as R
import ./Table.bend as Tb

# The 35-tile print with six smelters starts as the plant and the state of
# SixBoard, for every timing, luck and supply. In stages: the site, its power,
# each block, each cell.

def outside(+c: R.Rate, +s: R.Rate) -> B.Site:
  B.Site{F.site(), [B.Feed{Some{17n}, Game.North{}, 23n, M.Coal{}, R.per_tick(c)}, B.Feed{Some{18n}, Game.South{}, 24n, M.Sand{}, R.per_tick(s)}], [16n], [17n, 18n]}

def site_is(+c: R.Rate, +s: R.Rate) -> {B.site(Tb.made(Six.six(), c, s)) == outside(c, s) : B.Site}:
  {==}

# ---- Power ----

def rows() -> +List<B.Row>:
  [B.Row{[16n]}, B.Row{[16n]}, B.Row{[]}, B.Row{[16n]}, B.Row{[16n]}, B.Row{[16n]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[0n, 1n, 3n, 4n, 5n]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}]

def on0() -> +List<Bool>:
  [False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, True{}, True{}, True{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}]

def on() -> +List<Bool>:
  [True{}, True{}, True{}, True{}, True{}, True{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, True{}, True{}, True{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}]

def rows_are() -> {B.wire(F.site(), 0n, F.site(), B.no_rows(F.site())) == rows() : +List<B.Row>}:
  {==}

def first_are() -> {B.lit_first(F.site(), 0n, [16n], [17n, 18n], rows()) == on0() : +List<Bool>}:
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
  B.spread(B.members(F.site()), F.site(), ws, B.lit_first(F.site(), 0n, [16n], [17n, 18n], ws))

def members_are() -> {B.members(F.site()) == 11n : Nat}:
  {==}

def power_is() -> {B.power(F.site(), [16n], [17n, 18n]) == on() : +List<Bool>}:
  %Equal.sym(+List<B.Row>, B.wire(F.site(), 0n, F.site(), B.no_rows(F.site())), rows(), rows_are()) : {lit(_) == on() : +List<Bool>}
  %Equal.sym(+List<Bool>, B.lit_first(F.site(), 0n, [16n], [17n, 18n], rows()), on0(), first_are()) : {B.spread(B.members(F.site()), F.site(), rows(), _) == on() : +List<Bool>}
  %Equal.sym(Nat, B.members(F.site()), 11n, members_are()) : {B.spread(_, F.site(), rows(), on0()) == on() : +List<Bool>}
  spreads(10n)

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
  B.Tile{B.Smelter{}, 7n, 4n, Game.East{}, None{}, None{}, []}

def tile2() -> B.Tile:
  B.Tile{B.Smelter{}, 9n, 5n, Game.East{}, None{}, None{}, []}

def tile3() -> B.Tile:
  B.Tile{B.Smelter{}, 6n, 6n, Game.East{}, None{}, None{}, []}

def tile4() -> B.Tile:
  B.Tile{B.Smelter{}, 4n, 7n, Game.East{}, None{}, None{}, []}

def tile5() -> B.Tile:
  B.Tile{B.Smelter{}, 8n, 7n, Game.East{}, None{}, None{}, []}

def tile6() -> B.Tile:
  B.Tile{B.Phase{}, 6n, 4n, Game.East{}, None{}, None{}, []}

def tile7() -> B.Tile:
  B.Tile{B.Phase{}, 7n, 8n, Game.East{}, None{}, None{}, []}

def tile8() -> B.Tile:
  B.Tile{B.Unloader{}, 6n, 5n, Game.East{}, Some{M.Sand{}}, None{}, []}

def tile9() -> B.Tile:
  B.Tile{B.Unloader{}, 10n, 7n, Game.East{}, Some{M.Sand{}}, None{}, []}

def tile10() -> B.Tile:
  B.Tile{B.Unloader{}, 5n, 6n, Game.East{}, Some{M.Coal{}}, None{}, []}

def tile11() -> B.Tile:
  B.Tile{B.Unloader{}, 8n, 6n, Game.East{}, Some{M.Coal{}}, None{}, []}

def tile12() -> B.Tile:
  B.Tile{B.Unloader{}, 4n, 6n, Game.East{}, Some{M.Silicon{}}, None{}, []}

def tile13() -> B.Tile:
  B.Tile{B.Unloader{}, 10n, 8n, Game.East{}, Some{M.Silicon{}}, None{}, []}

def tile14() -> B.Tile:
  B.Tile{B.Inverted{}, 6n, 8n, Game.East{}, Some{M.Coal{}}, None{}, []}

def tile15() -> B.Tile:
  B.Tile{B.Underflow{}, 9n, 4n, Game.East{}, None{}, None{}, []}

def tile16() -> B.Tile:
  B.Tile{B.Node{}, 10n, 4n, Game.East{}, None{}, None{}, [Game.Link{4n, 4n}, Game.Link{7n, 4n}, Game.Link{6n, 6n}, Game.Link{4n, 7n}, Game.Link{8n, 7n}]}

def tile17() -> B.Tile:
  B.Tile{B.Phase{}, 6n, 2n, Game.North{}, None{}, Some{Game.Link{6n, 4n}}, []}

def tile18() -> B.Tile:
  B.Tile{B.Phase{}, 7n, 10n, Game.South{}, None{}, Some{Game.Link{7n, 8n}}, []}

def tile19() -> B.Tile:
  B.Tile{B.Conveyor{}, 9n, 3n, Game.South{}, None{}, None{}, []}

def tile20() -> B.Tile:
  B.Tile{B.Conveyor{}, 3n, 6n, Game.West{}, None{}, None{}, []}

def tile21() -> B.Tile:
  B.Tile{B.Conveyor{}, 6n, 9n, Game.North{}, None{}, None{}, []}

def tile22() -> B.Tile:
  B.Tile{B.Conveyor{}, 10n, 9n, Game.North{}, None{}, None{}, []}

def tile23() -> B.Tile:
  B.Tile{B.Conveyor{}, 6n, 1n, Game.North{}, None{}, None{}, []}

def tile24() -> B.Tile:
  B.Tile{B.Conveyor{}, 7n, 11n, Game.South{}, None{}, None{}, []}

def tile25() -> B.Tile:
  B.Tile{B.Void{}, 9n, 2n, Game.South{}, None{}, None{}, []}

def tile26() -> B.Tile:
  B.Tile{B.Void{}, 2n, 6n, Game.West{}, None{}, None{}, []}

def tile27() -> B.Tile:
  B.Tile{B.Void{}, 6n, 10n, Game.North{}, None{}, None{}, []}

def tile28() -> B.Tile:
  B.Tile{B.Void{}, 10n, 10n, Game.North{}, None{}, None{}, []}

def near0() -> {B.near(F.site(), 0n, tile0()) == F.ways0() : +List<B.Way>}:
  {==}

def near1() -> {B.near(F.site(), 0n, tile1()) == F.ways1() : +List<B.Way>}:
  {==}

def near2() -> {B.near(F.site(), 0n, tile2()) == F.ways2() : +List<B.Way>}:
  {==}

def near3() -> {B.near(F.site(), 0n, tile3()) == F.ways3() : +List<B.Way>}:
  {==}

def near4() -> {B.near(F.site(), 0n, tile4()) == F.ways4() : +List<B.Way>}:
  {==}

def near5() -> {B.near(F.site(), 0n, tile5()) == F.ways5() : +List<B.Way>}:
  {==}

def near6() -> {B.near(F.site(), 0n, tile6()) == F.ways6() : +List<B.Way>}:
  {==}

def near7() -> {B.near(F.site(), 0n, tile7()) == F.ways7() : +List<B.Way>}:
  {==}

def near8() -> {B.near(F.site(), 0n, tile8()) == F.ways8() : +List<B.Way>}:
  {==}

def near9() -> {B.near(F.site(), 0n, tile9()) == F.ways9() : +List<B.Way>}:
  {==}

def near10() -> {B.near(F.site(), 0n, tile10()) == F.ways10() : +List<B.Way>}:
  {==}

def near11() -> {B.near(F.site(), 0n, tile11()) == F.ways11() : +List<B.Way>}:
  {==}

def near12() -> {B.near(F.site(), 0n, tile12()) == F.ways12() : +List<B.Way>}:
  {==}

def near13() -> {B.near(F.site(), 0n, tile13()) == F.ways13() : +List<B.Way>}:
  {==}

def near14() -> {B.near(F.site(), 0n, tile14()) == F.ways14() : +List<B.Way>}:
  {==}

def near15() -> {B.near(F.site(), 0n, tile15()) == F.ways15() : +List<B.Way>}:
  {==}

def near16() -> {B.near(F.site(), 0n, tile16()) == F.ways16() : +List<B.Way>}:
  {==}

def near17() -> {B.near(F.site(), 0n, tile17()) == F.ways17() : +List<B.Way>}:
  {==}

def near18() -> {B.near(F.site(), 0n, tile18()) == F.ways18() : +List<B.Way>}:
  {==}

def near19() -> {B.near(F.site(), 0n, tile19()) == F.ways19() : +List<B.Way>}:
  {==}

def near20() -> {B.near(F.site(), 0n, tile20()) == F.ways20() : +List<B.Way>}:
  {==}

def near21() -> {B.near(F.site(), 0n, tile21()) == F.ways21() : +List<B.Way>}:
  {==}

def near22() -> {B.near(F.site(), 0n, tile22()) == F.ways22() : +List<B.Way>}:
  {==}

def near23() -> {B.near(F.site(), 0n, tile23()) == F.ways23() : +List<B.Way>}:
  {==}

def near24() -> {B.near(F.site(), 0n, tile24()) == F.ways24() : +List<B.Way>}:
  {==}

def near25() -> {B.near(F.site(), 0n, tile25()) == F.ways25() : +List<B.Way>}:
  {==}

def near26() -> {B.near(F.site(), 0n, tile26()) == F.ways26() : +List<B.Way>}:
  {==}

def near27() -> {B.near(F.site(), 0n, tile27()) == F.ways27() : +List<B.Way>}:
  {==}

def near28() -> {B.near(F.site(), 0n, tile28()) == F.ways28() : +List<B.Way>}:
  {==}

def part0(t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {part(tile0(), 0n, t, o, F.ways0()) == F.oven(t, F.near(B.Luck{o, u}, 0n, F.ways0())) : B.Part}:
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def part1(t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {part(tile1(), 1n, t, o, F.ways1()) == F.oven(t, F.near(B.Luck{o, u}, 1n, F.ways1())) : B.Part}:
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def part2(t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {part(tile2(), 2n, t, o, F.ways2()) == F.oven(t, F.near(B.Luck{o, u}, 2n, F.ways2())) : B.Part}:
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def part3(t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {part(tile3(), 3n, t, o, F.ways3()) == F.oven(t, F.near(B.Luck{o, u}, 3n, F.ways3())) : B.Part}:
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def part4(t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {part(tile4(), 4n, t, o, F.ways4()) == F.oven(t, F.near(B.Luck{o, u}, 4n, F.ways4())) : B.Part}:
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def part5(t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {part(tile5(), 5n, t, o, F.ways5()) == F.oven(t, F.near(B.Luck{o, u}, 5n, F.ways5())) : B.Part}:
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def part6(t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {part(tile6(), 6n, t, o, F.ways6()) == F.end(En.open3(), F.near(B.Luck{o, u}, 6n, F.ways6())) : B.Part}:
  {==}

def part7(t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {part(tile7(), 7n, t, o, F.ways7()) == F.end(F.open_down(), F.near(B.Luck{o, u}, 7n, F.ways7())) : B.Part}:
  {==}

def part8(t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {part(tile8(), 8n, t, o, F.ways8()) == B.lifter_part(t, Some{M.Sand{}}) : B.Part}:
  {==}

def part9(t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {part(tile9(), 9n, t, o, F.ways9()) == B.lifter_part(t, Some{M.Sand{}}) : B.Part}:
  {==}

def part10(t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {part(tile10(), 10n, t, o, F.ways10()) == B.lifter_part(t, Some{M.Coal{}}) : B.Part}:
  {==}

def part11(t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {part(tile11(), 11n, t, o, F.ways11()) == B.lifter_part(t, Some{M.Coal{}}) : B.Part}:
  {==}

def part12(t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {part(tile12(), 12n, t, o, F.ways12()) == B.lifter_part(t, Some{M.Silicon{}}) : B.Part}:
  {==}

def part13(t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {part(tile13(), 13n, t, o, F.ways13()) == B.lifter_part(t, Some{M.Silicon{}}) : B.Part}:
  {==}

def part14(t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {part(tile14(), 14n, t, o, F.ways14()) == B.Gate{B.Invert{}, Some{M.Coal{}}, B.four(F.ways14())} : B.Part}:
  %Lu.sides_same(B.row_at(o, 14n), F.ways14(), {==}) : {part(tile14(), 14n, t, o, F.ways14()) == B.Gate{B.Invert{}, Some{M.Coal{}}, _} : B.Part}
  {==}

def part15(t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {part(tile15(), 15n, t, o, F.ways15()) == B.Gate{B.Under{}, None{}, B.four(F.ways15())} : B.Part}:
  %Lu.sides_same(B.row_at(o, 15n), F.ways15(), {==}) : {part(tile15(), 15n, t, o, F.ways15()) == B.Gate{B.Under{}, None{}, _} : B.Part}
  {==}

def part16(t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {part(tile16(), 16n, t, o, F.ways16()) == B.Fixed{} : B.Part}:
  {==}

def part17(t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {part(tile17(), 17n, t, o, F.ways17()) == F.link(B.Way{6n, Game.North{}}, F.near(B.Luck{o, u}, 17n, F.ways17())) : B.Part}:
  {==}

def part18(t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {part(tile18(), 18n, t, o, F.ways18()) == F.link(B.Way{7n, Game.South{}}, F.near(B.Luck{o, u}, 18n, F.ways18())) : B.Part}:
  {==}

def part19(t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {part(tile19(), 19n, t, o, F.ways19()) == F.road(F.slow(), Game.South{}, B.four(F.ways19())) : B.Part}:
  %Lu.sides_same(B.row_at(o, 19n), F.ways19(), {==}) : {part(tile19(), 19n, t, o, F.ways19()) == F.road(F.slow(), Game.South{}, _) : B.Part}
  {==}

def part20(t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {part(tile20(), 20n, t, o, F.ways20()) == F.road(F.slow(), Game.West{}, B.four(F.ways20())) : B.Part}:
  %Lu.sides_same(B.row_at(o, 20n), F.ways20(), {==}) : {part(tile20(), 20n, t, o, F.ways20()) == F.road(F.slow(), Game.West{}, _) : B.Part}
  {==}

def part21(t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {part(tile21(), 21n, t, o, F.ways21()) == F.road(F.slow(), Game.North{}, B.four(F.ways21())) : B.Part}:
  %Lu.sides_same(B.row_at(o, 21n), F.ways21(), {==}) : {part(tile21(), 21n, t, o, F.ways21()) == F.road(F.slow(), Game.North{}, _) : B.Part}
  {==}

def part22(t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {part(tile22(), 22n, t, o, F.ways22()) == F.road(F.slow(), Game.North{}, B.four(F.ways22())) : B.Part}:
  %Lu.sides_same(B.row_at(o, 22n), F.ways22(), {==}) : {part(tile22(), 22n, t, o, F.ways22()) == F.road(F.slow(), Game.North{}, _) : B.Part}
  {==}

def part23(t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {part(tile23(), 23n, t, o, F.ways23()) == F.road(F.slow(), Game.North{}, B.four(F.ways23())) : B.Part}:
  %Lu.sides_same(B.row_at(o, 23n), F.ways23(), {==}) : {part(tile23(), 23n, t, o, F.ways23()) == F.road(F.slow(), Game.North{}, _) : B.Part}
  {==}

def part24(t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {part(tile24(), 24n, t, o, F.ways24()) == F.road(F.slow(), Game.South{}, B.four(F.ways24())) : B.Part}:
  %Lu.sides_same(B.row_at(o, 24n), F.ways24(), {==}) : {part(tile24(), 24n, t, o, F.ways24()) == F.road(F.slow(), Game.South{}, _) : B.Part}
  {==}

def part25(t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {part(tile25(), 25n, t, o, F.ways25()) == B.Sink{} : B.Part}:
  {==}

def part26(t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {part(tile26(), 26n, t, o, F.ways26()) == B.Sink{} : B.Part}:
  {==}

def part27(t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {part(tile27(), 27n, t, o, F.ways27()) == B.Sink{} : B.Part}:
  {==}

def part28(t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {part(tile28(), 28n, t, o, F.ways28()) == B.Sink{} : B.Part}:
  {==}

def tiles0() -> +List<B.Tile>:
  [tile0(), tile1(), tile2(), tile3(), tile4(), tile5(), tile6(), tile7(), tile8(), tile9(), tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16(), tile17(), tile18(), tile19(), tile20(), tile21(), tile22(), tile23(), tile24(), tile25(), tile26(), tile27(), tile28()]

def tiles1() -> +List<B.Tile>:
  [tile1(), tile2(), tile3(), tile4(), tile5(), tile6(), tile7(), tile8(), tile9(), tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16(), tile17(), tile18(), tile19(), tile20(), tile21(), tile22(), tile23(), tile24(), tile25(), tile26(), tile27(), tile28()]

def tiles2() -> +List<B.Tile>:
  [tile2(), tile3(), tile4(), tile5(), tile6(), tile7(), tile8(), tile9(), tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16(), tile17(), tile18(), tile19(), tile20(), tile21(), tile22(), tile23(), tile24(), tile25(), tile26(), tile27(), tile28()]

def tiles3() -> +List<B.Tile>:
  [tile3(), tile4(), tile5(), tile6(), tile7(), tile8(), tile9(), tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16(), tile17(), tile18(), tile19(), tile20(), tile21(), tile22(), tile23(), tile24(), tile25(), tile26(), tile27(), tile28()]

def tiles4() -> +List<B.Tile>:
  [tile4(), tile5(), tile6(), tile7(), tile8(), tile9(), tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16(), tile17(), tile18(), tile19(), tile20(), tile21(), tile22(), tile23(), tile24(), tile25(), tile26(), tile27(), tile28()]

def tiles5() -> +List<B.Tile>:
  [tile5(), tile6(), tile7(), tile8(), tile9(), tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16(), tile17(), tile18(), tile19(), tile20(), tile21(), tile22(), tile23(), tile24(), tile25(), tile26(), tile27(), tile28()]

def tiles6() -> +List<B.Tile>:
  [tile6(), tile7(), tile8(), tile9(), tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16(), tile17(), tile18(), tile19(), tile20(), tile21(), tile22(), tile23(), tile24(), tile25(), tile26(), tile27(), tile28()]

def tiles7() -> +List<B.Tile>:
  [tile7(), tile8(), tile9(), tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16(), tile17(), tile18(), tile19(), tile20(), tile21(), tile22(), tile23(), tile24(), tile25(), tile26(), tile27(), tile28()]

def tiles8() -> +List<B.Tile>:
  [tile8(), tile9(), tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16(), tile17(), tile18(), tile19(), tile20(), tile21(), tile22(), tile23(), tile24(), tile25(), tile26(), tile27(), tile28()]

def tiles9() -> +List<B.Tile>:
  [tile9(), tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16(), tile17(), tile18(), tile19(), tile20(), tile21(), tile22(), tile23(), tile24(), tile25(), tile26(), tile27(), tile28()]

def tiles10() -> +List<B.Tile>:
  [tile10(), tile11(), tile12(), tile13(), tile14(), tile15(), tile16(), tile17(), tile18(), tile19(), tile20(), tile21(), tile22(), tile23(), tile24(), tile25(), tile26(), tile27(), tile28()]

def tiles11() -> +List<B.Tile>:
  [tile11(), tile12(), tile13(), tile14(), tile15(), tile16(), tile17(), tile18(), tile19(), tile20(), tile21(), tile22(), tile23(), tile24(), tile25(), tile26(), tile27(), tile28()]

def tiles12() -> +List<B.Tile>:
  [tile12(), tile13(), tile14(), tile15(), tile16(), tile17(), tile18(), tile19(), tile20(), tile21(), tile22(), tile23(), tile24(), tile25(), tile26(), tile27(), tile28()]

def tiles13() -> +List<B.Tile>:
  [tile13(), tile14(), tile15(), tile16(), tile17(), tile18(), tile19(), tile20(), tile21(), tile22(), tile23(), tile24(), tile25(), tile26(), tile27(), tile28()]

def tiles14() -> +List<B.Tile>:
  [tile14(), tile15(), tile16(), tile17(), tile18(), tile19(), tile20(), tile21(), tile22(), tile23(), tile24(), tile25(), tile26(), tile27(), tile28()]

def tiles15() -> +List<B.Tile>:
  [tile15(), tile16(), tile17(), tile18(), tile19(), tile20(), tile21(), tile22(), tile23(), tile24(), tile25(), tile26(), tile27(), tile28()]

def tiles16() -> +List<B.Tile>:
  [tile16(), tile17(), tile18(), tile19(), tile20(), tile21(), tile22(), tile23(), tile24(), tile25(), tile26(), tile27(), tile28()]

def tiles17() -> +List<B.Tile>:
  [tile17(), tile18(), tile19(), tile20(), tile21(), tile22(), tile23(), tile24(), tile25(), tile26(), tile27(), tile28()]

def tiles18() -> +List<B.Tile>:
  [tile18(), tile19(), tile20(), tile21(), tile22(), tile23(), tile24(), tile25(), tile26(), tile27(), tile28()]

def tiles19() -> +List<B.Tile>:
  [tile19(), tile20(), tile21(), tile22(), tile23(), tile24(), tile25(), tile26(), tile27(), tile28()]

def tiles20() -> +List<B.Tile>:
  [tile20(), tile21(), tile22(), tile23(), tile24(), tile25(), tile26(), tile27(), tile28()]

def tiles21() -> +List<B.Tile>:
  [tile21(), tile22(), tile23(), tile24(), tile25(), tile26(), tile27(), tile28()]

def tiles22() -> +List<B.Tile>:
  [tile22(), tile23(), tile24(), tile25(), tile26(), tile27(), tile28()]

def tiles23() -> +List<B.Tile>:
  [tile23(), tile24(), tile25(), tile26(), tile27(), tile28()]

def tiles24() -> +List<B.Tile>:
  [tile24(), tile25(), tile26(), tile27(), tile28()]

def tiles25() -> +List<B.Tile>:
  [tile25(), tile26(), tile27(), tile28()]

def tiles26() -> +List<B.Tile>:
  [tile26(), tile27(), tile28()]

def tiles27() -> +List<B.Tile>:
  [tile27(), tile28()]

def tiles28() -> +List<B.Tile>:
  [tile28()]

def tiles29() -> +List<B.Tile>:
  []

def ps29(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Part>:
  []

def cs29(+o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Cell>:
  []

def ps28(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Part>:
  B.Sink{} <> ps29(t, o, u)

def cs28(+o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Cell>:
  B.Still{} <> cs29(o, u)

def ps27(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Part>:
  B.Sink{} <> ps28(t, o, u)

def cs27(+o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Cell>:
  B.Still{} <> cs28(o, u)

def ps26(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Part>:
  B.Sink{} <> ps27(t, o, u)

def cs26(+o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Cell>:
  B.Still{} <> cs27(o, u)

def ps25(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Part>:
  B.Sink{} <> ps26(t, o, u)

def cs25(+o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Cell>:
  B.Still{} <> cs26(o, u)

def ps24(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Part>:
  F.road(F.slow(), Game.South{}, B.four(F.ways24())) <> ps25(t, o, u)

def cs24(+o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Cell>:
  F.new_belt() <> cs25(o, u)

def ps23(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Part>:
  F.road(F.slow(), Game.North{}, B.four(F.ways23())) <> ps24(t, o, u)

def cs23(+o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Cell>:
  F.new_belt() <> cs24(o, u)

def ps22(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Part>:
  F.road(F.slow(), Game.North{}, B.four(F.ways22())) <> ps23(t, o, u)

def cs22(+o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Cell>:
  F.new_belt() <> cs23(o, u)

def ps21(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Part>:
  F.road(F.slow(), Game.North{}, B.four(F.ways21())) <> ps22(t, o, u)

def cs21(+o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Cell>:
  F.new_belt() <> cs22(o, u)

def ps20(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Part>:
  F.road(F.slow(), Game.West{}, B.four(F.ways20())) <> ps21(t, o, u)

def cs20(+o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Cell>:
  F.new_belt() <> cs21(o, u)

def ps19(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Part>:
  F.road(F.slow(), Game.South{}, B.four(F.ways19())) <> ps20(t, o, u)

def cs19(+o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Cell>:
  F.new_belt() <> cs20(o, u)

def ps18(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Part>:
  F.link(B.Way{7n, Game.South{}}, F.near(B.Luck{o, u}, 18n, F.ways18())) <> ps19(t, o, u)

def cs18(+o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Cell>:
  F.new_span() <> cs19(o, u)

def ps17(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Part>:
  F.link(B.Way{6n, Game.North{}}, F.near(B.Luck{o, u}, 17n, F.ways17())) <> ps18(t, o, u)

def cs17(+o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Cell>:
  F.new_span() <> cs18(o, u)

def ps16(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Part>:
  B.Fixed{} <> ps17(t, o, u)

def cs16(+o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Cell>:
  B.Still{} <> cs17(o, u)

def ps15(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Part>:
  B.Gate{B.Under{}, None{}, B.four(F.ways15())} <> ps16(t, o, u)

def cs15(+o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Cell>:
  F.new_flips() <> cs16(o, u)

def ps14(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Part>:
  B.Gate{B.Invert{}, Some{M.Coal{}}, B.four(F.ways14())} <> ps15(t, o, u)

def cs14(+o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Cell>:
  F.new_flips() <> cs15(o, u)

def ps13(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Part>:
  B.lifter_part(t, Some{M.Silicon{}}) <> ps14(t, o, u)

def cs13(+o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Cell>:
  F.new_lift(B.Luck{o, u}, 13n, F.ways13()) <> cs14(o, u)

def ps12(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Part>:
  B.lifter_part(t, Some{M.Silicon{}}) <> ps13(t, o, u)

def cs12(+o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Cell>:
  F.new_lift(B.Luck{o, u}, 12n, F.ways12()) <> cs13(o, u)

def ps11(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Part>:
  B.lifter_part(t, Some{M.Coal{}}) <> ps12(t, o, u)

def cs11(+o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Cell>:
  F.new_lift(B.Luck{o, u}, 11n, F.ways11()) <> cs12(o, u)

def ps10(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Part>:
  B.lifter_part(t, Some{M.Coal{}}) <> ps11(t, o, u)

def cs10(+o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Cell>:
  F.new_lift(B.Luck{o, u}, 10n, F.ways10()) <> cs11(o, u)

def ps9(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Part>:
  B.lifter_part(t, Some{M.Sand{}}) <> ps10(t, o, u)

def cs9(+o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Cell>:
  F.new_lift(B.Luck{o, u}, 9n, F.ways9()) <> cs10(o, u)

def ps8(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Part>:
  B.lifter_part(t, Some{M.Sand{}}) <> ps9(t, o, u)

def cs8(+o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Cell>:
  F.new_lift(B.Luck{o, u}, 8n, F.ways8()) <> cs9(o, u)

def ps7(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Part>:
  F.end(F.open_down(), F.near(B.Luck{o, u}, 7n, F.ways7())) <> ps8(t, o, u)

def cs7(+o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Cell>:
  F.new_span() <> cs8(o, u)

def ps6(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Part>:
  F.end(En.open3(), F.near(B.Luck{o, u}, 6n, F.ways6())) <> ps7(t, o, u)

def cs6(+o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Cell>:
  F.new_span() <> cs7(o, u)

def ps5(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Part>:
  F.oven(t, F.near(B.Luck{o, u}, 5n, F.ways5())) <> ps6(t, o, u)

def cs5(+o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Cell>:
  F.new_smelt() <> cs6(o, u)

def ps4(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Part>:
  F.oven(t, F.near(B.Luck{o, u}, 4n, F.ways4())) <> ps5(t, o, u)

def cs4(+o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Cell>:
  F.new_smelt() <> cs5(o, u)

def ps3(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Part>:
  F.oven(t, F.near(B.Luck{o, u}, 3n, F.ways3())) <> ps4(t, o, u)

def cs3(+o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Cell>:
  F.new_smelt() <> cs4(o, u)

def ps2(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Part>:
  F.oven(t, F.near(B.Luck{o, u}, 2n, F.ways2())) <> ps3(t, o, u)

def cs2(+o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Cell>:
  F.new_smelt() <> cs3(o, u)

def ps1(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Part>:
  F.oven(t, F.near(B.Luck{o, u}, 1n, F.ways1())) <> ps2(t, o, u)

def cs1(+o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Cell>:
  F.new_smelt() <> cs2(o, u)

def ps0(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Part>:
  F.oven(t, F.near(B.Luck{o, u}, 0n, F.ways0())) <> ps1(t, o, u)

def cs0(+o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Cell>:
  F.new_smelt() <> cs1(o, u)

def parts29(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {B.parts(tiles29(), 29n, F.site(), t, on(), o) == ps29(t, o, u) : +List<B.Part>}:
  {==}

def parts28(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {B.parts(tiles28(), 28n, F.site(), t, on(), o) == ps28(t, o, u) : +List<B.Part>}:
  grown(tile28(), tiles29(), 28n, t, o, F.ways28(), B.Sink{}, ps29(t, o, u), near28(), part28(t, o, u), parts29(t, o, u))

def parts27(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {B.parts(tiles27(), 27n, F.site(), t, on(), o) == ps27(t, o, u) : +List<B.Part>}:
  grown(tile27(), tiles28(), 27n, t, o, F.ways27(), B.Sink{}, ps28(t, o, u), near27(), part27(t, o, u), parts28(t, o, u))

def parts26(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {B.parts(tiles26(), 26n, F.site(), t, on(), o) == ps26(t, o, u) : +List<B.Part>}:
  grown(tile26(), tiles27(), 26n, t, o, F.ways26(), B.Sink{}, ps27(t, o, u), near26(), part26(t, o, u), parts27(t, o, u))

def parts25(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {B.parts(tiles25(), 25n, F.site(), t, on(), o) == ps25(t, o, u) : +List<B.Part>}:
  grown(tile25(), tiles26(), 25n, t, o, F.ways25(), B.Sink{}, ps26(t, o, u), near25(), part25(t, o, u), parts26(t, o, u))

def parts24(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {B.parts(tiles24(), 24n, F.site(), t, on(), o) == ps24(t, o, u) : +List<B.Part>}:
  grown(tile24(), tiles25(), 24n, t, o, F.ways24(), F.road(F.slow(), Game.South{}, B.four(F.ways24())), ps25(t, o, u), near24(), part24(t, o, u), parts25(t, o, u))

def parts23(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {B.parts(tiles23(), 23n, F.site(), t, on(), o) == ps23(t, o, u) : +List<B.Part>}:
  grown(tile23(), tiles24(), 23n, t, o, F.ways23(), F.road(F.slow(), Game.North{}, B.four(F.ways23())), ps24(t, o, u), near23(), part23(t, o, u), parts24(t, o, u))

def parts22(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {B.parts(tiles22(), 22n, F.site(), t, on(), o) == ps22(t, o, u) : +List<B.Part>}:
  grown(tile22(), tiles23(), 22n, t, o, F.ways22(), F.road(F.slow(), Game.North{}, B.four(F.ways22())), ps23(t, o, u), near22(), part22(t, o, u), parts23(t, o, u))

def parts21(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {B.parts(tiles21(), 21n, F.site(), t, on(), o) == ps21(t, o, u) : +List<B.Part>}:
  grown(tile21(), tiles22(), 21n, t, o, F.ways21(), F.road(F.slow(), Game.North{}, B.four(F.ways21())), ps22(t, o, u), near21(), part21(t, o, u), parts22(t, o, u))

def parts20(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {B.parts(tiles20(), 20n, F.site(), t, on(), o) == ps20(t, o, u) : +List<B.Part>}:
  grown(tile20(), tiles21(), 20n, t, o, F.ways20(), F.road(F.slow(), Game.West{}, B.four(F.ways20())), ps21(t, o, u), near20(), part20(t, o, u), parts21(t, o, u))

def parts19(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {B.parts(tiles19(), 19n, F.site(), t, on(), o) == ps19(t, o, u) : +List<B.Part>}:
  grown(tile19(), tiles20(), 19n, t, o, F.ways19(), F.road(F.slow(), Game.South{}, B.four(F.ways19())), ps20(t, o, u), near19(), part19(t, o, u), parts20(t, o, u))

def parts18(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {B.parts(tiles18(), 18n, F.site(), t, on(), o) == ps18(t, o, u) : +List<B.Part>}:
  grown(tile18(), tiles19(), 18n, t, o, F.ways18(), F.link(B.Way{7n, Game.South{}}, F.near(B.Luck{o, u}, 18n, F.ways18())), ps19(t, o, u), near18(), part18(t, o, u), parts19(t, o, u))

def parts17(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {B.parts(tiles17(), 17n, F.site(), t, on(), o) == ps17(t, o, u) : +List<B.Part>}:
  grown(tile17(), tiles18(), 17n, t, o, F.ways17(), F.link(B.Way{6n, Game.North{}}, F.near(B.Luck{o, u}, 17n, F.ways17())), ps18(t, o, u), near17(), part17(t, o, u), parts18(t, o, u))

def parts16(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {B.parts(tiles16(), 16n, F.site(), t, on(), o) == ps16(t, o, u) : +List<B.Part>}:
  grown(tile16(), tiles17(), 16n, t, o, F.ways16(), B.Fixed{}, ps17(t, o, u), near16(), part16(t, o, u), parts17(t, o, u))

def parts15(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {B.parts(tiles15(), 15n, F.site(), t, on(), o) == ps15(t, o, u) : +List<B.Part>}:
  grown(tile15(), tiles16(), 15n, t, o, F.ways15(), B.Gate{B.Under{}, None{}, B.four(F.ways15())}, ps16(t, o, u), near15(), part15(t, o, u), parts16(t, o, u))

def parts14(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {B.parts(tiles14(), 14n, F.site(), t, on(), o) == ps14(t, o, u) : +List<B.Part>}:
  grown(tile14(), tiles15(), 14n, t, o, F.ways14(), B.Gate{B.Invert{}, Some{M.Coal{}}, B.four(F.ways14())}, ps15(t, o, u), near14(), part14(t, o, u), parts15(t, o, u))

def parts13(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {B.parts(tiles13(), 13n, F.site(), t, on(), o) == ps13(t, o, u) : +List<B.Part>}:
  grown(tile13(), tiles14(), 13n, t, o, F.ways13(), B.lifter_part(t, Some{M.Silicon{}}), ps14(t, o, u), near13(), part13(t, o, u), parts14(t, o, u))

def parts12(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {B.parts(tiles12(), 12n, F.site(), t, on(), o) == ps12(t, o, u) : +List<B.Part>}:
  grown(tile12(), tiles13(), 12n, t, o, F.ways12(), B.lifter_part(t, Some{M.Silicon{}}), ps13(t, o, u), near12(), part12(t, o, u), parts13(t, o, u))

def parts11(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {B.parts(tiles11(), 11n, F.site(), t, on(), o) == ps11(t, o, u) : +List<B.Part>}:
  grown(tile11(), tiles12(), 11n, t, o, F.ways11(), B.lifter_part(t, Some{M.Coal{}}), ps12(t, o, u), near11(), part11(t, o, u), parts12(t, o, u))

def parts10(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {B.parts(tiles10(), 10n, F.site(), t, on(), o) == ps10(t, o, u) : +List<B.Part>}:
  grown(tile10(), tiles11(), 10n, t, o, F.ways10(), B.lifter_part(t, Some{M.Coal{}}), ps11(t, o, u), near10(), part10(t, o, u), parts11(t, o, u))

def parts9(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {B.parts(tiles9(), 9n, F.site(), t, on(), o) == ps9(t, o, u) : +List<B.Part>}:
  grown(tile9(), tiles10(), 9n, t, o, F.ways9(), B.lifter_part(t, Some{M.Sand{}}), ps10(t, o, u), near9(), part9(t, o, u), parts10(t, o, u))

def parts8(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {B.parts(tiles8(), 8n, F.site(), t, on(), o) == ps8(t, o, u) : +List<B.Part>}:
  grown(tile8(), tiles9(), 8n, t, o, F.ways8(), B.lifter_part(t, Some{M.Sand{}}), ps9(t, o, u), near8(), part8(t, o, u), parts9(t, o, u))

def parts7(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {B.parts(tiles7(), 7n, F.site(), t, on(), o) == ps7(t, o, u) : +List<B.Part>}:
  grown(tile7(), tiles8(), 7n, t, o, F.ways7(), F.end(F.open_down(), F.near(B.Luck{o, u}, 7n, F.ways7())), ps8(t, o, u), near7(), part7(t, o, u), parts8(t, o, u))

def parts6(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {B.parts(tiles6(), 6n, F.site(), t, on(), o) == ps6(t, o, u) : +List<B.Part>}:
  grown(tile6(), tiles7(), 6n, t, o, F.ways6(), F.end(En.open3(), F.near(B.Luck{o, u}, 6n, F.ways6())), ps7(t, o, u), near6(), part6(t, o, u), parts7(t, o, u))

def parts5(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {B.parts(tiles5(), 5n, F.site(), t, on(), o) == ps5(t, o, u) : +List<B.Part>}:
  grown(tile5(), tiles6(), 5n, t, o, F.ways5(), F.oven(t, F.near(B.Luck{o, u}, 5n, F.ways5())), ps6(t, o, u), near5(), part5(t, o, u), parts6(t, o, u))

def parts4(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {B.parts(tiles4(), 4n, F.site(), t, on(), o) == ps4(t, o, u) : +List<B.Part>}:
  grown(tile4(), tiles5(), 4n, t, o, F.ways4(), F.oven(t, F.near(B.Luck{o, u}, 4n, F.ways4())), ps5(t, o, u), near4(), part4(t, o, u), parts5(t, o, u))

def parts3(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {B.parts(tiles3(), 3n, F.site(), t, on(), o) == ps3(t, o, u) : +List<B.Part>}:
  grown(tile3(), tiles4(), 3n, t, o, F.ways3(), F.oven(t, F.near(B.Luck{o, u}, 3n, F.ways3())), ps4(t, o, u), near3(), part3(t, o, u), parts4(t, o, u))

def parts2(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {B.parts(tiles2(), 2n, F.site(), t, on(), o) == ps2(t, o, u) : +List<B.Part>}:
  grown(tile2(), tiles3(), 2n, t, o, F.ways2(), F.oven(t, F.near(B.Luck{o, u}, 2n, F.ways2())), ps3(t, o, u), near2(), part2(t, o, u), parts3(t, o, u))

def parts1(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {B.parts(tiles1(), 1n, F.site(), t, on(), o) == ps1(t, o, u) : +List<B.Part>}:
  grown(tile1(), tiles2(), 1n, t, o, F.ways1(), F.oven(t, F.near(B.Luck{o, u}, 1n, F.ways1())), ps2(t, o, u), near1(), part1(t, o, u), parts2(t, o, u))

def parts0(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {B.parts(tiles0(), 0n, F.site(), t, on(), o) == ps0(t, o, u) : +List<B.Part>}:
  grown(tile0(), tiles1(), 0n, t, o, F.ways0(), F.oven(t, F.near(B.Luck{o, u}, 0n, F.ways0())), ps1(t, o, u), near0(), part0(t, o, u), parts1(t, o, u))

def cell_on(+c: B.Cell, +d: B.Cell, +xs: +List<B.Cell>, +ys: +List<B.Cell>, +h: {c == d : B.Cell}, +r: {xs == ys : +List<B.Cell>}) -> {c <> xs == d <> ys : +List<B.Cell>}:
  %h : {c <> xs == _ <> ys : +List<B.Cell>}
  %r : {c <> xs == c <> _ : +List<B.Cell>}
  {==}

def new_at(+x: B.Tile, +k: Nat, +o: +List<B.Row>, +u: +List<B.Row>, +ws: +List<B.Way>) -> B.Cell:
  B.fresh(B.block_of(x), B.rot_of(x), B.permute(B.row_at(o, k), ws), B.row_at(u, k))

def cell_near(+x: B.Tile, +k: Nat, +o: +List<B.Row>, +u: +List<B.Row>, +ws: +List<B.Way>, +d: B.Cell, +n: {B.near(F.site(), 0n, x) == ws : +List<B.Way>},
  +h: {new_at(x, k, o, u, ws) == d : B.Cell}) -> {new_at(x, k, o, u, B.near(F.site(), 0n, x)) == d : B.Cell}:
  %Equal.sym(+List<B.Way>, B.near(F.site(), 0n, x), ws, n) : {new_at(x, k, o, u, _) == d : B.Cell}
  h

def cells29(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells(tiles29(), 29n, F.site(), o, u) == cs29(o, u) : +List<B.Cell>}:
  {==}

def cells28(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells(tiles28(), 28n, F.site(), o, u) == cs28(o, u) : +List<B.Cell>}:
  cell_on(new_at(tile28(), 28n, o, u, B.near(F.site(), 0n, tile28())), B.Still{}, B.cells(tiles29(), 29n, F.site(), o, u), cs29(o, u),
    cell_near(tile28(), 28n, o, u, F.ways28(), B.Still{}, near28(), {==}), cells29(o, u))

def cells27(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells(tiles27(), 27n, F.site(), o, u) == cs27(o, u) : +List<B.Cell>}:
  cell_on(new_at(tile27(), 27n, o, u, B.near(F.site(), 0n, tile27())), B.Still{}, B.cells(tiles28(), 28n, F.site(), o, u), cs28(o, u),
    cell_near(tile27(), 27n, o, u, F.ways27(), B.Still{}, near27(), {==}), cells28(o, u))

def cells26(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells(tiles26(), 26n, F.site(), o, u) == cs26(o, u) : +List<B.Cell>}:
  cell_on(new_at(tile26(), 26n, o, u, B.near(F.site(), 0n, tile26())), B.Still{}, B.cells(tiles27(), 27n, F.site(), o, u), cs27(o, u),
    cell_near(tile26(), 26n, o, u, F.ways26(), B.Still{}, near26(), {==}), cells27(o, u))

def cells25(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells(tiles25(), 25n, F.site(), o, u) == cs25(o, u) : +List<B.Cell>}:
  cell_on(new_at(tile25(), 25n, o, u, B.near(F.site(), 0n, tile25())), B.Still{}, B.cells(tiles26(), 26n, F.site(), o, u), cs26(o, u),
    cell_near(tile25(), 25n, o, u, F.ways25(), B.Still{}, near25(), {==}), cells26(o, u))

def cells24(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells(tiles24(), 24n, F.site(), o, u) == cs24(o, u) : +List<B.Cell>}:
  cell_on(new_at(tile24(), 24n, o, u, B.near(F.site(), 0n, tile24())), F.new_belt(), B.cells(tiles25(), 25n, F.site(), o, u), cs25(o, u),
    cell_near(tile24(), 24n, o, u, F.ways24(), F.new_belt(), near24(), {==}), cells25(o, u))

def cells23(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells(tiles23(), 23n, F.site(), o, u) == cs23(o, u) : +List<B.Cell>}:
  cell_on(new_at(tile23(), 23n, o, u, B.near(F.site(), 0n, tile23())), F.new_belt(), B.cells(tiles24(), 24n, F.site(), o, u), cs24(o, u),
    cell_near(tile23(), 23n, o, u, F.ways23(), F.new_belt(), near23(), {==}), cells24(o, u))

def cells22(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells(tiles22(), 22n, F.site(), o, u) == cs22(o, u) : +List<B.Cell>}:
  cell_on(new_at(tile22(), 22n, o, u, B.near(F.site(), 0n, tile22())), F.new_belt(), B.cells(tiles23(), 23n, F.site(), o, u), cs23(o, u),
    cell_near(tile22(), 22n, o, u, F.ways22(), F.new_belt(), near22(), {==}), cells23(o, u))

def cells21(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells(tiles21(), 21n, F.site(), o, u) == cs21(o, u) : +List<B.Cell>}:
  cell_on(new_at(tile21(), 21n, o, u, B.near(F.site(), 0n, tile21())), F.new_belt(), B.cells(tiles22(), 22n, F.site(), o, u), cs22(o, u),
    cell_near(tile21(), 21n, o, u, F.ways21(), F.new_belt(), near21(), {==}), cells22(o, u))

def cells20(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells(tiles20(), 20n, F.site(), o, u) == cs20(o, u) : +List<B.Cell>}:
  cell_on(new_at(tile20(), 20n, o, u, B.near(F.site(), 0n, tile20())), F.new_belt(), B.cells(tiles21(), 21n, F.site(), o, u), cs21(o, u),
    cell_near(tile20(), 20n, o, u, F.ways20(), F.new_belt(), near20(), {==}), cells21(o, u))

def cells19(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells(tiles19(), 19n, F.site(), o, u) == cs19(o, u) : +List<B.Cell>}:
  cell_on(new_at(tile19(), 19n, o, u, B.near(F.site(), 0n, tile19())), F.new_belt(), B.cells(tiles20(), 20n, F.site(), o, u), cs20(o, u),
    cell_near(tile19(), 19n, o, u, F.ways19(), F.new_belt(), near19(), {==}), cells20(o, u))

def cells18(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells(tiles18(), 18n, F.site(), o, u) == cs18(o, u) : +List<B.Cell>}:
  cell_on(new_at(tile18(), 18n, o, u, B.near(F.site(), 0n, tile18())), F.new_span(), B.cells(tiles19(), 19n, F.site(), o, u), cs19(o, u),
    cell_near(tile18(), 18n, o, u, F.ways18(), F.new_span(), near18(), {==}), cells19(o, u))

def cells17(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells(tiles17(), 17n, F.site(), o, u) == cs17(o, u) : +List<B.Cell>}:
  cell_on(new_at(tile17(), 17n, o, u, B.near(F.site(), 0n, tile17())), F.new_span(), B.cells(tiles18(), 18n, F.site(), o, u), cs18(o, u),
    cell_near(tile17(), 17n, o, u, F.ways17(), F.new_span(), near17(), {==}), cells18(o, u))

def cells16(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells(tiles16(), 16n, F.site(), o, u) == cs16(o, u) : +List<B.Cell>}:
  cell_on(new_at(tile16(), 16n, o, u, B.near(F.site(), 0n, tile16())), B.Still{}, B.cells(tiles17(), 17n, F.site(), o, u), cs17(o, u),
    cell_near(tile16(), 16n, o, u, F.ways16(), B.Still{}, near16(), {==}), cells17(o, u))

def cells15(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells(tiles15(), 15n, F.site(), o, u) == cs15(o, u) : +List<B.Cell>}:
  cell_on(new_at(tile15(), 15n, o, u, B.near(F.site(), 0n, tile15())), F.new_flips(), B.cells(tiles16(), 16n, F.site(), o, u), cs16(o, u),
    cell_near(tile15(), 15n, o, u, F.ways15(), F.new_flips(), near15(), {==}), cells16(o, u))

def cells14(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells(tiles14(), 14n, F.site(), o, u) == cs14(o, u) : +List<B.Cell>}:
  cell_on(new_at(tile14(), 14n, o, u, B.near(F.site(), 0n, tile14())), F.new_flips(), B.cells(tiles15(), 15n, F.site(), o, u), cs15(o, u),
    cell_near(tile14(), 14n, o, u, F.ways14(), F.new_flips(), near14(), {==}), cells15(o, u))

def cells13(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells(tiles13(), 13n, F.site(), o, u) == cs13(o, u) : +List<B.Cell>}:
  cell_on(new_at(tile13(), 13n, o, u, B.near(F.site(), 0n, tile13())), F.new_lift(B.Luck{o, u}, 13n, F.ways13()), B.cells(tiles14(), 14n, F.site(), o, u), cs14(o, u),
    cell_near(tile13(), 13n, o, u, F.ways13(), F.new_lift(B.Luck{o, u}, 13n, F.ways13()), near13(), {==}), cells14(o, u))

def cells12(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells(tiles12(), 12n, F.site(), o, u) == cs12(o, u) : +List<B.Cell>}:
  cell_on(new_at(tile12(), 12n, o, u, B.near(F.site(), 0n, tile12())), F.new_lift(B.Luck{o, u}, 12n, F.ways12()), B.cells(tiles13(), 13n, F.site(), o, u), cs13(o, u),
    cell_near(tile12(), 12n, o, u, F.ways12(), F.new_lift(B.Luck{o, u}, 12n, F.ways12()), near12(), {==}), cells13(o, u))

def cells11(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells(tiles11(), 11n, F.site(), o, u) == cs11(o, u) : +List<B.Cell>}:
  cell_on(new_at(tile11(), 11n, o, u, B.near(F.site(), 0n, tile11())), F.new_lift(B.Luck{o, u}, 11n, F.ways11()), B.cells(tiles12(), 12n, F.site(), o, u), cs12(o, u),
    cell_near(tile11(), 11n, o, u, F.ways11(), F.new_lift(B.Luck{o, u}, 11n, F.ways11()), near11(), {==}), cells12(o, u))

def cells10(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells(tiles10(), 10n, F.site(), o, u) == cs10(o, u) : +List<B.Cell>}:
  cell_on(new_at(tile10(), 10n, o, u, B.near(F.site(), 0n, tile10())), F.new_lift(B.Luck{o, u}, 10n, F.ways10()), B.cells(tiles11(), 11n, F.site(), o, u), cs11(o, u),
    cell_near(tile10(), 10n, o, u, F.ways10(), F.new_lift(B.Luck{o, u}, 10n, F.ways10()), near10(), {==}), cells11(o, u))

def cells9(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells(tiles9(), 9n, F.site(), o, u) == cs9(o, u) : +List<B.Cell>}:
  cell_on(new_at(tile9(), 9n, o, u, B.near(F.site(), 0n, tile9())), F.new_lift(B.Luck{o, u}, 9n, F.ways9()), B.cells(tiles10(), 10n, F.site(), o, u), cs10(o, u),
    cell_near(tile9(), 9n, o, u, F.ways9(), F.new_lift(B.Luck{o, u}, 9n, F.ways9()), near9(), {==}), cells10(o, u))

def cells8(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells(tiles8(), 8n, F.site(), o, u) == cs8(o, u) : +List<B.Cell>}:
  cell_on(new_at(tile8(), 8n, o, u, B.near(F.site(), 0n, tile8())), F.new_lift(B.Luck{o, u}, 8n, F.ways8()), B.cells(tiles9(), 9n, F.site(), o, u), cs9(o, u),
    cell_near(tile8(), 8n, o, u, F.ways8(), F.new_lift(B.Luck{o, u}, 8n, F.ways8()), near8(), {==}), cells9(o, u))

def cells7(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells(tiles7(), 7n, F.site(), o, u) == cs7(o, u) : +List<B.Cell>}:
  cell_on(new_at(tile7(), 7n, o, u, B.near(F.site(), 0n, tile7())), F.new_span(), B.cells(tiles8(), 8n, F.site(), o, u), cs8(o, u),
    cell_near(tile7(), 7n, o, u, F.ways7(), F.new_span(), near7(), {==}), cells8(o, u))

def cells6(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells(tiles6(), 6n, F.site(), o, u) == cs6(o, u) : +List<B.Cell>}:
  cell_on(new_at(tile6(), 6n, o, u, B.near(F.site(), 0n, tile6())), F.new_span(), B.cells(tiles7(), 7n, F.site(), o, u), cs7(o, u),
    cell_near(tile6(), 6n, o, u, F.ways6(), F.new_span(), near6(), {==}), cells7(o, u))

def cells5(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells(tiles5(), 5n, F.site(), o, u) == cs5(o, u) : +List<B.Cell>}:
  cell_on(new_at(tile5(), 5n, o, u, B.near(F.site(), 0n, tile5())), F.new_smelt(), B.cells(tiles6(), 6n, F.site(), o, u), cs6(o, u),
    cell_near(tile5(), 5n, o, u, F.ways5(), F.new_smelt(), near5(), {==}), cells6(o, u))

def cells4(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells(tiles4(), 4n, F.site(), o, u) == cs4(o, u) : +List<B.Cell>}:
  cell_on(new_at(tile4(), 4n, o, u, B.near(F.site(), 0n, tile4())), F.new_smelt(), B.cells(tiles5(), 5n, F.site(), o, u), cs5(o, u),
    cell_near(tile4(), 4n, o, u, F.ways4(), F.new_smelt(), near4(), {==}), cells5(o, u))

def cells3(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells(tiles3(), 3n, F.site(), o, u) == cs3(o, u) : +List<B.Cell>}:
  cell_on(new_at(tile3(), 3n, o, u, B.near(F.site(), 0n, tile3())), F.new_smelt(), B.cells(tiles4(), 4n, F.site(), o, u), cs4(o, u),
    cell_near(tile3(), 3n, o, u, F.ways3(), F.new_smelt(), near3(), {==}), cells4(o, u))

def cells2(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells(tiles2(), 2n, F.site(), o, u) == cs2(o, u) : +List<B.Cell>}:
  cell_on(new_at(tile2(), 2n, o, u, B.near(F.site(), 0n, tile2())), F.new_smelt(), B.cells(tiles3(), 3n, F.site(), o, u), cs3(o, u),
    cell_near(tile2(), 2n, o, u, F.ways2(), F.new_smelt(), near2(), {==}), cells3(o, u))

def cells1(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells(tiles1(), 1n, F.site(), o, u) == cs1(o, u) : +List<B.Cell>}:
  cell_on(new_at(tile1(), 1n, o, u, B.near(F.site(), 0n, tile1())), F.new_smelt(), B.cells(tiles2(), 2n, F.site(), o, u), cs2(o, u),
    cell_near(tile1(), 1n, o, u, F.ways1(), F.new_smelt(), near1(), {==}), cells2(o, u))

def cells0(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells(tiles0(), 0n, F.site(), o, u) == cs0(o, u) : +List<B.Cell>}:
  cell_on(new_at(tile0(), 0n, o, u, B.near(F.site(), 0n, tile0())), F.new_smelt(), B.cells(tiles1(), 1n, F.site(), o, u), cs1(o, u),
    cell_near(tile0(), 0n, o, u, F.ways0(), F.new_smelt(), near0(), {==}), cells1(o, u))

# ---- All of it ----

def feeds(+c: R.Rate, +s: R.Rate) -> +List<B.Feed>:
  [B.Feed{Some{17n}, Game.North{}, 23n, M.Coal{}, R.per_tick(c)}, B.Feed{Some{18n}, Game.South{}, 24n, M.Sand{}, R.per_tick(s)}]

def compiled(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>, +c: R.Rate, +s: R.Rate) ->
    {B.plant_of(outside(c, s), t, B.Luck{o, u}) == F.plant(t, B.Luck{o, u}, R.per_tick(c), R.per_tick(s)) : B.Plant}:
  %Equal.sym(+List<Bool>, B.power(F.site(), [16n], [17n, 18n]), on(), power_is()) :
    {B.Plant{B.trays(B.has_tray(F.site()), B.parts(F.site(), 0n, F.site(), t, _, o), F.site(), o), feeds(c, s)} == F.plant(t, B.Luck{o, u}, R.per_tick(c), R.per_tick(s)) : B.Plant}
  %Equal.sym(+List<B.Part>, B.parts(F.site(), 0n, F.site(), t, on(), o), F.parts(t, B.Luck{o, u}), parts0(t, o, u)) :
    {B.Plant{B.trays(B.has_tray(F.site()), _, F.site(), o), feeds(c, s)} == F.plant(t, B.Luck{o, u}, R.per_tick(c), R.per_tick(s)) : B.Plant}
  {==}

def order_is() -> {B.order(F.site(), 0n) == F.new_order() : +List<Nat>}:
  {==}

def begun(+o: +List<B.Row>, +u: +List<B.Row>, +c: R.Rate, +s: R.Rate) -> {B.start(outside(c, s), B.Luck{o, u}, False{}) == F.new_state(B.Luck{o, u}) : B.State}:
  %Equal.sym(+List<B.Cell>, B.cells(F.site(), 0n, F.site(), o, u), F.new_cells(B.Luck{o, u}), cells0(o, u)) :
    {B.State{_, B.order(F.site(), 0n), [0n, 0n], 0n, False{}, False{}} == F.new_state(B.Luck{o, u}) : B.State}
  %Equal.sym(+List<Nat>, B.order(F.site(), 0n), F.new_order(), order_is()) :
    {B.State{F.new_cells(B.Luck{o, u}), _, [0n, 0n], 0n, False{}, False{}} == F.new_state(B.Luck{o, u}) : B.State}
  {==}

def no_fault(+o: +List<B.Row>, +u: +List<B.Row>, +c: R.Rate, +s: R.Rate) ->
    {Bool.not(B.all_modelled(B.tiles_of(Tb.made(Six.six(), c, s))) && B.apart(B.places_of(outside(c, s)))) || B.dock_short(outside(c, s), B.Luck{o, u}) == False{} : Bool}:
  {==}

def live(+x: B.Site, +t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>, +c: R.Rate, +s: R.Rate) -> B.Live:
  B.Live{B.plant_of(x, t, B.Luck{o, u}), B.start(x, B.Luck{o, u}, Bool.not(B.all_modelled(B.tiles_of(Tb.made(Six.six(), c, s))) && B.apart(B.places_of(x))) || B.dock_short(x, B.Luck{o, u}))}

def goal(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>, +c: R.Rate, +s: R.Rate) -> B.Live:
  B.Live{F.plant(t, B.Luck{o, u}, R.per_tick(c), R.per_tick(s)), F.new_state(B.Luck{o, u})}

def live_is(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>, +c: R.Rate, +s: R.Rate) -> {live(outside(c, s), t, o, u, c, s) == goal(t, o, u, c, s) : B.Live}:
  %Equal.sym(B.Plant, B.plant_of(outside(c, s), t, B.Luck{o, u}), F.plant(t, B.Luck{o, u}, R.per_tick(c), R.per_tick(s)), compiled(t, o, u, c, s)) :
    {B.Live{_, B.start(outside(c, s), B.Luck{o, u}, Bool.not(B.all_modelled(B.tiles_of(Tb.made(Six.six(), c, s))) && B.apart(B.places_of(outside(c, s)))) || B.dock_short(outside(c, s), B.Luck{o, u}))} == goal(t, o, u, c, s) : B.Live}
  %Equal.sym(Bool, Bool.not(B.all_modelled(B.tiles_of(Tb.made(Six.six(), c, s))) && B.apart(B.places_of(outside(c, s)))) || B.dock_short(outside(c, s), B.Luck{o, u}), False{}, no_fault(o, u, c, s)) :
    {B.Live{F.plant(t, B.Luck{o, u}, R.per_tick(c), R.per_tick(s)), B.start(outside(c, s), B.Luck{o, u}, _)} == goal(t, o, u, c, s) : B.Live}
  %Equal.sym(B.State, B.start(outside(c, s), B.Luck{o, u}, False{}), F.new_state(B.Luck{o, u}), begun(o, u, c, s)) :
    {B.Live{F.plant(t, B.Luck{o, u}, R.per_tick(c), R.per_tick(s)), _} == goal(t, o, u, c, s) : B.Live}
  {==}

# The whole print at the start, for every timing, luck and supply.
law init_is:
  for +t: M.Timing
  for +l: B.Luck
  for +c: R.Rate
  for +s: R.Rate
  {K.begin(Six.six(), c, s, t, l) == B.Live{F.plant(t, l, R.per_tick(c), R.per_tick(s)), F.new_state(l)} : B.Live}

def init_is(t, l, c, s):
  match l:
    case B.Luck{+o, +u}:
      %Equal.sym(B.Site, B.site(Tb.made(Six.six(), c, s)), outside(c, s), site_is(c, s)) : {live(_, t, o, u, c, s) == goal(t, o, u, c, s) : B.Live}
      live_is(t, o, u, c, s)
