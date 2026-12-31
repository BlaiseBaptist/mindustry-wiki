import Base
import ./BlockPlace.bend as BP
import ./Blocks.bend as B
import ./LastCanon.bend as K
import ./Machine.bend as M

# A print with given power starts alike wherever its box stands (as BlockPlace.move_init, but with the power given).

def wired_up(s: B.Site, +on: +List<Bool>, l: B.Luck, +bx: Bool, +by: Bool) -> {K.wired(s, on, l) == K.wired(BP.up_site(s, bx, by), on, l) : B.Plant}:
  match s l:
    case B.Site{+ps, +feeds, +nodes, +own} B.Luck{+orders, +used}:
      +us = {BP.up_tiles(ps, bx, by) : +List<B.Tile>}
      +was = {K.wired(B.Site{ps, feeds, nodes, own}, on, B.Luck{orders, used}) : B.Plant}
      %K.parts_same(us, 0n, us, on, orders) : {was == B.Plant{B.trays(B.has_tray(us), _, us, orders), feeds} : B.Plant}
      %BP.parts_up(ps, 0n, ps, M.Nominal{}, on, orders, bx, by) : {was == B.Plant{B.trays(B.has_tray(us), _, us, orders), feeds} : B.Plant}
      %BP.has_tray_up(ps, bx, by) : {was == B.Plant{B.trays(_, B.parts(ps, 0n, ps, M.Nominal{}, on, orders), us, orders), feeds} : B.Plant}
      %BP.trays_up(B.has_tray(ps), B.parts(ps, 0n, ps, M.Nominal{}, on, orders), ps, orders, bx, by) : {was == B.Plant{_, feeds} : B.Plant}
      %Equal.sym(+List<B.Part>, B.parts(ps, 0n, ps, M.Nominal{}, on, orders), K.parts(ps, 0n, ps, on, orders), K.parts_same(ps, 0n, ps, on, orders)) : {was == B.Plant{B.trays(B.has_tray(ps), _, ps, orders), feeds} : B.Plant}
      {==}

def fresh_up(+d: B.Design, +on: +List<Bool>, +l: B.Luck, +bx: Bool, +by: Bool) -> {K.fresh(d, on, l) == K.fresh(BP.up_design(d, bx, by), on, l) : B.Live}:
  +s = {B.site(d) : B.Site}
  %BP.site_up(d, bx, by) : {K.fresh(d, on, l) == B.Live{K.wired(_, on, l), B.start(_, l, False{})} : B.Live}
  %wired_up(s, on, l, bx, by) : {K.fresh(d, on, l) == B.Live{_, B.start(BP.up_site(s, bx, by), l, False{})} : B.Live}
  %BP.start_up(s, l, False{}, bx, by) : {K.fresh(d, on, l) == B.Live{K.wired(s, on, l), _} : B.Live}
  {==}

def fresh_move(dx: Nat, dy: Nat, +d: B.Design, +on: +List<Bool>, +l: B.Luck) -> {K.fresh(d, on, l) == K.fresh(BP.move(d, dx, dy), on, l) : B.Live}:
  match dx dy:
    case 0n 0n:
      %Equal.sym(B.Design, BP.move(d, 0n, 0n), d, BP.z_design(d)) : {K.fresh(d, on, l) == K.fresh(_, on, l) : B.Live}
      {==}
    case 0n 1n++p:
      %BP.y_design(d, p) : {K.fresh(d, on, l) == K.fresh(_, on, l) : B.Live}
      Equal.trans(B.Live, K.fresh(d, on, l), K.fresh(BP.move(d, 0n, p), on, l), K.fresh(BP.up_design(BP.move(d, 0n, p), False{}, True{}), on, l), fresh_move(0n, p, d, on, l), fresh_up(BP.move(d, 0n, p), on, l, False{}, True{}))
    case 1n++p +dy:
      %BP.x_design(d, p, dy) : {K.fresh(d, on, l) == K.fresh(_, on, l) : B.Live}
      Equal.trans(B.Live, K.fresh(d, on, l), K.fresh(BP.move(d, p, dy), on, l), K.fresh(BP.up_design(BP.move(d, p, dy), True{}, False{}), on, l), fresh_move(p, dy, d, on, l), fresh_up(BP.move(d, p, dy), on, l, True{}, False{}))
