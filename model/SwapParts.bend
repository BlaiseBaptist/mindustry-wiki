import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./Ports.bend as P
import ./Swap.bend as Sw
import ./SwapNear.bend as Nr
import ./SwapStep.bend as St

# Two neighbours in the file change numbers: the machine that is built from the
# site. As in SwapStep.bend, same_f says that f commutes with the change; here
# the list of what stands where and the rows of links change places too. A site
# is fit (fitsL_Tile) if it has both places and the two blocks don't overlap.
# Written by explore/rename/make_site.py; the rest is from hand_site.bend there.

def eL_Tile(z: Nat, ts: +List<B.Tile>) -> +List<B.Tile>:
  Sw.at(z, B.Tile, ts)

def eM_Tile(z: Nat, t: Maybe<&2, B.Tile>) -> Maybe<&2, B.Tile>:
  t

def fitsL_Tile(+z: Nat, +ts: +List<B.Tile>) -> Bool:
  Sw.fits(z, B.Tile, ts) && Nr.parted(z, ts)

def fitsL_Row(z: Nat, rs: +List<B.Row>) -> Bool:
  Sw.fits(z, B.Row, rs)

def get_Tile(+z: Nat, +ts: +List<B.Tile>, +k: Nat, +h: M.Yes(fitsL_Tile(z, ts))) -> {List.get(&2, B.Tile, eL_Tile(z, ts), Sw.no(z, k)) == List.get(&2, B.Tile, ts, k) : Maybe<&2, B.Tile>}:
  Sw.get_at(z, B.Tile, ts, k, M.left(Sw.fits(z, B.Tile, ts), Nr.parted(z, ts), h))

def e_Spot(+z: Nat, x: B.Spot) -> B.Spot:
  match x:
    case B.Spot{index, tile}:
      B.Spot{Sw.no(z, index), tile}

def eM_Spot(z: Nat, x: Maybe<&2, B.Spot>) -> Maybe<&2, B.Spot>:
  match x:
    case None{}:
      None{}
    case Some{y}:
      Some{e_Spot(z, y)}

def e_Row(+z: Nat, x: B.Row) -> B.Row:
  match x:
    case B.Row{xs}:
      B.Row{St.eL_Nat(z, xs)}

def eM_Row(z: Nat, x: Maybe<&2, B.Row>) -> Maybe<&2, B.Row>:
  match x:
    case None{}:
      None{}
    case Some{y}:
      Some{e_Row(z, y)}

def each_Row(+z: Nat, rs: +List<B.Row>) -> +List<B.Row>:
  match rs:
    case Nil{}:
      Nil{}
    case Con{r, more}:
      e_Row(z, r) <> each_Row(z, more)

def eL_Row(+z: Nat, rs: +List<B.Row>) -> +List<B.Row>:
  Sw.at(z, B.Row, each_Row(z, rs))

def same_set4(+z: Nat, +f: B.Four, +d: Game.Rot, +k: Nat) -> {B.set4(St.e_Four(z, f), d, Sw.no(z, k)) == St.e_Four(z, B.set4(f, d, k)) : B.Four}:
  match f:
    case B.Four{+e_1, +n_2, +w_3, +s_4}:
      match d:
        case Game.East{}:
          {==}
        case Game.North{}:
          {==}
        case Game.West{}:
          {==}
        case Game.South{}:
          {==}

def same_four(+z: Nat, +ws: +List<B.Way>) -> {B.four(St.eL_Way(z, ws)) == St.e_Four(z, B.four(ws)) : B.Four}:
  match ws:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      match x_1:
        case B.Way{+to_3, +dir_4}:
          %Equal.sym(B.Four, B.four(St.eL_Way(z, r_2)), St.e_Four(z, B.four(r_2)), same_four(z, r_2)) : {B.set4(_, dir_4, Sw.no(z, to_3)) == St.e_Four(z, B.four(Con{B.Way{to_3, dir_4}, r_2})) : B.Four}
          same_set4(z, B.four(r_2), dir_4, to_3)

def spot_is(+z: Nat, m: Maybe<&2, B.Spot>) -> {Nr.spotted(z, m) == eM_Spot(z, m) : Maybe<&2, B.Spot>}:
  match m:
    case None{}:
      {==}
    case Some{B.Spot{k, t}}:
      {==}

def same_find(+z: Nat, +ts: +List<B.Tile>, +x: Nat, +y: Nat, +h: M.Yes(fitsL_Tile(z, ts))) -> {B.find(eL_Tile(z, ts), 0n, x, y) == eM_Spot(z, B.find(ts, 0n, x, y)) : Maybe<&2, B.Spot>}:
  Equal.trans(Maybe<&2, B.Spot>, B.find(eL_Tile(z, ts), 0n, x, y), Nr.spotted(z, B.find(ts, 0n, x, y)), eM_Spot(z, B.find(ts, 0n, x, y)),
    Nr.find_at(z, ts, x, y, M.left(Sw.fits(z, B.Tile, ts), Nr.parted(z, ts), h), M.right(Sw.fits(z, B.Tile, ts), Nr.parted(z, ts), h)), spot_is(z, B.find(ts, 0n, x, y)))

def each_fits_Row(z: Nat, +y: Nat, xs: +List<B.Row>) -> {Sw.fits(z, B.Row, each_Row(y, xs)) == Sw.fits(z, B.Row, xs) : Bool}:
  match z xs:
    case 0n Nil{}:
      {==}
    case 0n Con{a, Nil{}}:
      {==}
    case 0n Con{a, Con{b, r}}:
      {==}
    case 1n+z Nil{}:
      {==}
    case 1n+z Con{a, r}:
      each_fits_Row(z, y, r)

def each_get_Row(+z: Nat, xs: +List<B.Row>, k: Nat) -> {List.get(&2, B.Row, each_Row(z, xs), k) == eM_Row(z, List.get(&2, B.Row, xs, k)) : Maybe<&2, B.Row>}:
  match xs k:
    case Nil{} 0n:
      {==}
    case Nil{} 1n+k:
      {==}
    case Con{x, r} 0n:
      {==}
    case Con{x, r} 1n+k:
      each_get_Row(z, r, k)

def each_set_Row(+z: Nat, xs: +List<B.Row>, k: Nat, +v: B.Row) -> {List.set(&2, B.Row, each_Row(z, xs), k, e_Row(z, v)) == each_Row(z, List.set(&2, B.Row, xs, k, v)) : +List<B.Row>}:
  match xs k:
    case Nil{} 0n:
      {==}
    case Nil{} 1n+k:
      {==}
    case Con{x, r} 0n:
      {==}
    case Con{+x, +r} 1n++k:
      Equal.cong(+List<B.Row>, +List<B.Row>, t => e_Row(z, x) <> t, List.set(&2, B.Row, each_Row(z, r), k, e_Row(z, v)), each_Row(z, List.set(&2, B.Row, r, k, v)), each_set_Row(z, r, k, v))

def both_Row(+z: Nat, +xs: +List<B.Row>, h: M.Yes(fitsL_Row(z, xs))) -> M.Yes(Sw.fits(z, B.Row, each_Row(z, xs))):
  %Equal.sym(Bool, Sw.fits(z, B.Row, each_Row(z, xs)), Sw.fits(z, B.Row, xs), each_fits_Row(z, z, xs)) : M.Yes(_)
  h

def get_Row(+z: Nat, +xs: +List<B.Row>, +k: Nat, +h: M.Yes(fitsL_Row(z, xs))) -> {List.get(&2, B.Row, eL_Row(z, xs), Sw.no(z, k)) == eM_Row(z, List.get(&2, B.Row, xs, k)) : Maybe<&2, B.Row>}:
  Equal.trans(Maybe<&2, B.Row>, List.get(&2, B.Row, eL_Row(z, xs), Sw.no(z, k)), List.get(&2, B.Row, each_Row(z, xs), k), eM_Row(z, List.get(&2, B.Row, xs, k)),
    Sw.get_at(z, B.Row, each_Row(z, xs), k, both_Row(z, xs, h)), each_get_Row(z, xs, k))

def set_Row(+z: Nat, +xs: +List<B.Row>, +k: Nat, +v: B.Row, +h: M.Yes(fitsL_Row(z, xs))) -> {List.set(&2, B.Row, eL_Row(z, xs), Sw.no(z, k), e_Row(z, v)) == eL_Row(z, List.set(&2, B.Row, xs, k, v)) : +List<B.Row>}:
  Equal.trans(+List<B.Row>, List.set(&2, B.Row, eL_Row(z, xs), Sw.no(z, k), e_Row(z, v)), Sw.at(z, B.Row, List.set(&2, B.Row, each_Row(z, xs), k, e_Row(z, v))), eL_Row(z, List.set(&2, B.Row, xs, k, v)),
    Sw.set_at(z, B.Row, each_Row(z, xs), k, e_Row(z, v), both_Row(z, xs, h)),
    Equal.cong(+List<B.Row>, +List<B.Row>, t => Sw.at(z, B.Row, t), List.set(&2, B.Row, each_Row(z, xs), k, e_Row(z, v)), each_Row(z, List.set(&2, B.Row, xs, k, v)), each_set_Row(z, xs, k, v)))

def len_Nat(+z: Nat, xs: +List<Nat>) -> {List.length(&2, Nat, St.eL_Nat(z, xs)) == List.length(&2, Nat, xs) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{x, +r}:
      Equal.cong(Nat, Nat, n => 1n+n, List.length(&2, Nat, St.eL_Nat(z, r)), List.length(&2, Nat, r), len_Nat(z, r))

def same_row_get(+z: Nat, +r: Maybe<&2, B.Row>) -> {B.row_get(eM_Row(z, r)) == St.eL_Nat(z, B.row_get(r)) : +List<Nat>}:
  match r:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Row{+xs_2}:
          {==}

def same_row_at(+z: Nat, +rs: +List<B.Row>, +i: Nat, +h_rs: M.Yes(fitsL_Row(z, rs))) -> {B.row_at(eL_Row(z, rs), Sw.no(z, i)) == St.eL_Nat(z, B.row_at(rs, i)) : +List<Nat>}:
  %Equal.sym(Maybe<&2, B.Row>, List.get(&2, B.Row, eL_Row(z, rs), Sw.no(z, i)), eM_Row(z, List.get(&2, B.Row, rs, i)), get_Row(z, rs, i, h_rs)) : {B.row_get(_) == St.eL_Nat(z, B.row_at(rs, i)) : +List<Nat>}
  same_row_get(z, List.get(&2, B.Row, rs, i))

def same_way_or(+z: Nat, +yes: Bool, +w: B.Way) -> {B.way_or(yes, St.e_Way(z, w)) == St.eM_Way(z, B.way_or(yes, w)) : Maybe<&2, B.Way>}:
  match yes:
    case True{}:
      {==}
    case False{}:
      {==}

def same_link_hit(+z: Nat, +s: Maybe<&2, B.Spot>, +b: B.Block, +x: Nat, +y: Nat, +tx: Nat, +ty: Nat) -> {B.link_hit(eM_Spot(z, s), b, x, y, tx, ty) == St.eM_Way(z, B.link_hit(s, b, x, y, tx, ty)) : Maybe<&2, B.Way>}:
  match s:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Spot{+index_2, +tile_3}:
          match tile_3:
            case B.Tile{+block_4, +x_5, +y_6, +rot_7, +item_8, +to_9, +links_10}:
              same_way_or(z, (B.same_span(b, block_4) && (Nat.is_eq(x_5, tx) && (Nat.is_eq(y_6, ty) && ((Nat.is_eq(x, tx) || Nat.is_eq(y, ty)) && (Nat.is_le(B.dist(x, tx), B.reach(b)) && (Nat.is_le(B.dist(y, ty), B.reach(b)) && Bool.not(B.points_at(to_9, x, y)))))))), B.Way{index_2, B.link_dir(x, y, tx, ty)})

def same_link_way(+z: Nat, +places: +List<B.Tile>, +t: B.Tile, +h_places: M.Yes(fitsL_Tile(z, places))) -> {B.link_way(eL_Tile(z, places), t) == St.eM_Way(z, B.link_way(places, t)) : Maybe<&2, B.Way>}:
  match t:
    case B.Tile{+block_1, +x_2, +y_3, +rot_4, +item_5, +to_6, +links_7}:
      match to_6:
        case None{}:
          {==}
        case Some{+y_8}:
          match y_8:
            case Game.Link{+x_9, +y_10}:
              %Equal.sym(Maybe<&2, B.Spot>, B.find(eL_Tile(z, places), 0n, x_9, y_10), eM_Spot(z, B.find(places, 0n, x_9, y_10)), same_find(z, places, x_9, y_10, h_places)) : {B.link_hit(_, block_1, x_2, y_3, x_9, y_10) == St.eM_Way(z, B.link_way(places, B.Tile{block_1, x_2, y_3, rot_4, item_5, Some{Game.Link{x_9, y_10}}, links_7})) : Maybe<&2, B.Way>}
              same_link_hit(z, B.find(places, 0n, x_9, y_10), block_1, x_2, y_3, x_9, y_10)

def same_comes(+z: Nat, +w: Maybe<&2, B.Way>, +i: Nat, +d: Game.Rot) -> {B.comes(St.eM_Way(z, w), Sw.no(z, i), d) == B.comes(w, i, d) : Bool}:
  match w:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Way{+to_2, +dir_3}:
          %Equal.sym(Bool, Nat.is_eq(Sw.no(z, to_2), Sw.no(z, i)), Nat.is_eq(to_2, i), Sw.eq_no(z, to_2, i)) : {(_ && P.same_rot(B.back(dir_3), d)) == B.comes(Some{B.Way{to_2, dir_3}}, i, d) : Bool}
          {==}

def or_swap(a: Bool, b: Bool, +c: Bool) -> {(a || (b || c)) == (b || (a || c)) : Bool}:
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} b:
      {==}

# The order in which the links are looked through doesn't matter.
def comes_at(y: Nat, ps: +List<B.Tile>, +places: +List<B.Tile>, +i: Nat, +d: Game.Rot) -> {B.any_comes(Sw.at(y, B.Tile, ps), places, i, d) == B.any_comes(ps, places, i, d) : Bool}:
  match y ps:
    case 0n Nil{}:
      {==}
    case 0n Con{a, Nil{}}:
      {==}
    case 0n Con{+a, Con{+b, +r}}:
      or_swap(B.comes(B.link_way(places, b), i, d), B.comes(B.link_way(places, a), i, d), B.any_comes(r, places, i, d))
    case 1n+y Nil{}:
      {==}
    case 1n++y Con{+a, +r}:
      Equal.cong(Bool, Bool, t => B.comes(B.link_way(places, a), i, d) || t, B.any_comes(Sw.at(y, B.Tile, r), places, i, d), B.any_comes(r, places, i, d), comes_at(y, r, places, i, d))

def comes_no(+z: Nat, ps: +List<B.Tile>, +places: +List<B.Tile>, +i: Nat, +d: Game.Rot, +h: M.Yes(fitsL_Tile(z, places))) ->
    {B.any_comes(ps, eL_Tile(z, places), Sw.no(z, i), d) == B.any_comes(ps, places, i, d) : Bool}:
  match ps:
    case Nil{}:
      {==}
    case Con{+p, +r}:
      %Equal.sym(Maybe<&2, B.Way>, B.link_way(eL_Tile(z, places), p), St.eM_Way(z, B.link_way(places, p)), same_link_way(z, places, p, h)) :
        {(B.comes(_, Sw.no(z, i), d) || B.any_comes(r, eL_Tile(z, places), Sw.no(z, i), d)) == (B.comes(B.link_way(places, p), i, d) || B.any_comes(r, places, i, d)) : Bool}
      %Equal.sym(Bool, B.comes(St.eM_Way(z, B.link_way(places, p)), Sw.no(z, i), d), B.comes(B.link_way(places, p), i, d), same_comes(z, B.link_way(places, p), i, d)) :
        {(_ || B.any_comes(r, eL_Tile(z, places), Sw.no(z, i), d)) == (B.comes(B.link_way(places, p), i, d) || B.any_comes(r, places, i, d)) : Bool}
      Equal.cong(Bool, Bool, t => B.comes(B.link_way(places, p), i, d) || t, B.any_comes(r, eL_Tile(z, places), Sw.no(z, i), d), B.any_comes(r, places, i, d), comes_no(z, r, places, i, d, h))

def same_any_comes(+z: Nat, +ps: +List<B.Tile>, +places: +List<B.Tile>, +i: Nat, +d: Game.Rot, +g: M.Yes(fitsL_Tile(z, ps)), +h: M.Yes(fitsL_Tile(z, places))) ->
    {B.any_comes(eL_Tile(z, ps), eL_Tile(z, places), Sw.no(z, i), d) == B.any_comes(ps, places, i, d) : Bool}:
  Equal.trans(Bool, B.any_comes(eL_Tile(z, ps), eL_Tile(z, places), Sw.no(z, i), d), B.any_comes(ps, eL_Tile(z, places), Sw.no(z, i), d), B.any_comes(ps, places, i, d),
    comes_at(z, ps, eL_Tile(z, places), Sw.no(z, i), d), comes_no(z, ps, places, i, d, h))

def same_open_sides(+z: Nat, +places: +List<B.Tile>, +i: Nat, +h_places: M.Yes(fitsL_Tile(z, places))) -> {B.open_sides(eL_Tile(z, places), Sw.no(z, i)) == B.open_sides(places, i) : B.Sides}:
  %Equal.sym(Bool, B.any_comes(eL_Tile(z, places), eL_Tile(z, places), Sw.no(z, i), Game.East{}), B.any_comes(places, places, i, Game.East{}), same_any_comes(z, places, places, i, Game.East{}, h_places, h_places)) : {B.Sides{Bool.not(_), Bool.not(B.any_comes(eL_Tile(z, places), eL_Tile(z, places), Sw.no(z, i), Game.North{})), Bool.not(B.any_comes(eL_Tile(z, places), eL_Tile(z, places), Sw.no(z, i), Game.West{})), Bool.not(B.any_comes(eL_Tile(z, places), eL_Tile(z, places), Sw.no(z, i), Game.South{}))} == B.open_sides(places, i) : B.Sides}
  %Equal.sym(Bool, B.any_comes(eL_Tile(z, places), eL_Tile(z, places), Sw.no(z, i), Game.North{}), B.any_comes(places, places, i, Game.North{}), same_any_comes(z, places, places, i, Game.North{}, h_places, h_places)) : {B.Sides{Bool.not(B.any_comes(places, places, i, Game.East{})), Bool.not(_), Bool.not(B.any_comes(eL_Tile(z, places), eL_Tile(z, places), Sw.no(z, i), Game.West{})), Bool.not(B.any_comes(eL_Tile(z, places), eL_Tile(z, places), Sw.no(z, i), Game.South{}))} == B.open_sides(places, i) : B.Sides}
  %Equal.sym(Bool, B.any_comes(eL_Tile(z, places), eL_Tile(z, places), Sw.no(z, i), Game.West{}), B.any_comes(places, places, i, Game.West{}), same_any_comes(z, places, places, i, Game.West{}, h_places, h_places)) : {B.Sides{Bool.not(B.any_comes(places, places, i, Game.East{})), Bool.not(B.any_comes(places, places, i, Game.North{})), Bool.not(_), Bool.not(B.any_comes(eL_Tile(z, places), eL_Tile(z, places), Sw.no(z, i), Game.South{}))} == B.open_sides(places, i) : B.Sides}
  %Equal.sym(Bool, B.any_comes(eL_Tile(z, places), eL_Tile(z, places), Sw.no(z, i), Game.South{}), B.any_comes(places, places, i, Game.South{}), same_any_comes(z, places, places, i, Game.South{}, h_places, h_places)) : {B.Sides{Bool.not(B.any_comes(places, places, i, Game.East{})), Bool.not(B.any_comes(places, places, i, Game.North{})), Bool.not(B.any_comes(places, places, i, Game.West{})), Bool.not(_)} == B.open_sides(places, i) : B.Sides}
  {==}

def same_has_nat(+z: Nat, +xs: +List<Nat>, +b: Nat) -> {B.has_nat(St.eL_Nat(z, xs), Sw.no(z, b)) == B.has_nat(xs, b) : Bool}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      %Equal.sym(Bool, Nat.is_eq(Sw.no(z, x_1), Sw.no(z, b)), Nat.is_eq(x_1, b), Sw.eq_no(z, x_1, b)) : {(_ || B.has_nat(St.eL_Nat(z, r_2), Sw.no(z, b))) == B.has_nat(Con{x_1, r_2}, b) : Bool}
      %Equal.sym(Bool, B.has_nat(St.eL_Nat(z, r_2), Sw.no(z, b)), B.has_nat(r_2, b), same_has_nat(z, r_2, b)) : {(Nat.is_eq(x_1, b) || _) == B.has_nat(Con{x_1, r_2}, b) : Bool}
      {==}

def same_drop_if(+z: Nat, +yes: Bool, +x: Nat, +rest: +List<Nat>) -> {B.drop_if(yes, Sw.no(z, x), St.eL_Nat(z, rest)) == St.eL_Nat(z, B.drop_if(yes, x, rest)) : +List<Nat>}:
  match yes:
    case True{}:
      {==}
    case False{}:
      {==}

def same_without(+z: Nat, +xs: +List<Nat>, +b: Nat) -> {B.without(St.eL_Nat(z, xs), Sw.no(z, b)) == St.eL_Nat(z, B.without(xs, b)) : +List<Nat>}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      %Equal.sym(Bool, Nat.is_eq(Sw.no(z, x_1), Sw.no(z, b)), Nat.is_eq(x_1, b), Sw.eq_no(z, x_1, b)) : {B.drop_if(_, Sw.no(z, x_1), B.without(St.eL_Nat(z, r_2), Sw.no(z, b))) == St.eL_Nat(z, B.without(Con{x_1, r_2}, b)) : +List<Nat>}
      %Equal.sym(+List<Nat>, B.without(St.eL_Nat(z, r_2), Sw.no(z, b)), St.eL_Nat(z, B.without(r_2, b)), same_without(z, r_2, b)) : {B.drop_if(Nat.is_eq(x_1, b), Sw.no(z, x_1), _) == St.eL_Nat(z, B.without(Con{x_1, r_2}, b)) : +List<Nat>}
      same_drop_if(z, Nat.is_eq(x_1, b), x_1, B.without(r_2, b))

def same_add_new(+z: Nat, +has: Bool, +xs: +List<Nat>, +b: Nat) -> {B.add_new(has, St.eL_Nat(z, xs), Sw.no(z, b)) == St.eL_Nat(z, B.add_new(has, xs, b)) : +List<Nat>}:
  match has:
    case True{}:
      {==}
    case False{}:
      St.app_Nat(z, xs, Con{b, Nil{}})

def same_with(+z: Nat, +xs: +List<Nat>, +b: Nat) -> {B.with(St.eL_Nat(z, xs), Sw.no(z, b)) == St.eL_Nat(z, B.with(xs, b)) : +List<Nat>}:
  %Equal.sym(Bool, B.has_nat(St.eL_Nat(z, xs), Sw.no(z, b)), B.has_nat(xs, b), same_has_nat(z, xs, b)) : {B.add_new(_, St.eL_Nat(z, xs), Sw.no(z, b)) == St.eL_Nat(z, B.with(xs, b)) : +List<Nat>}
  same_add_new(z, B.has_nat(xs, b), xs, b)

def same_set_row(+z: Nat, +rs: +List<B.Row>, +i: Nat, +xs: +List<Nat>, +h_rs: M.Yes(fitsL_Row(z, rs))) -> {B.set_row(eL_Row(z, rs), Sw.no(z, i), St.eL_Nat(z, xs)) == eL_Row(z, B.set_row(rs, i, xs)) : +List<B.Row>}:
  set_Row(z, rs, i, B.Row{xs}, h_rs)

def keep_set_row(+z: Nat, +rs: +List<B.Row>, +i: Nat, +xs: +List<Nat>, +h_rs: M.Yes(fitsL_Row(z, rs))) -> M.Yes(fitsL_Row(z, B.set_row(rs, i, xs))):
  Sw.set_fits(z, B.Row, rs, i, B.Row{xs}, h_rs)

def same_unlink_one(+z: Nat, +rs: +List<B.Row>, +a: Nat, +b: Nat, +h_rs: M.Yes(fitsL_Row(z, rs))) -> {B.unlink_one(eL_Row(z, rs), Sw.no(z, a), Sw.no(z, b)) == eL_Row(z, B.unlink_one(rs, a, b)) : +List<B.Row>}:
  %Equal.sym(+List<Nat>, B.row_at(eL_Row(z, rs), Sw.no(z, a)), St.eL_Nat(z, B.row_at(rs, a)), same_row_at(z, rs, a, h_rs)) : {B.set_row(eL_Row(z, rs), Sw.no(z, a), B.without(_, Sw.no(z, b))) == eL_Row(z, B.unlink_one(rs, a, b)) : +List<B.Row>}
  %Equal.sym(+List<Nat>, B.without(St.eL_Nat(z, B.row_at(rs, a)), Sw.no(z, b)), St.eL_Nat(z, B.without(B.row_at(rs, a), b)), same_without(z, B.row_at(rs, a), b)) : {B.set_row(eL_Row(z, rs), Sw.no(z, a), _) == eL_Row(z, B.unlink_one(rs, a, b)) : +List<B.Row>}
  same_set_row(z, rs, a, B.without(B.row_at(rs, a), b), h_rs)

def keep_unlink_one(+z: Nat, +rs: +List<B.Row>, +a: Nat, +b: Nat, +h_rs: M.Yes(fitsL_Row(z, rs))) -> M.Yes(fitsL_Row(z, B.unlink_one(rs, a, b))):
  keep_set_row(z, rs, a, B.without(B.row_at(rs, a), b), h_rs)

def same_unlink(+z: Nat, +rs: +List<B.Row>, +a: Nat, +b: Nat, +h_rs: M.Yes(fitsL_Row(z, rs))) -> {B.unlink(eL_Row(z, rs), Sw.no(z, a), Sw.no(z, b)) == eL_Row(z, B.unlink(rs, a, b)) : +List<B.Row>}:
  %Equal.sym(+List<B.Row>, B.unlink_one(eL_Row(z, rs), Sw.no(z, a), Sw.no(z, b)), eL_Row(z, B.unlink_one(rs, a, b)), same_unlink_one(z, rs, a, b, h_rs)) : {B.unlink_one(_, Sw.no(z, b), Sw.no(z, a)) == eL_Row(z, B.unlink(rs, a, b)) : +List<B.Row>}
  same_unlink_one(z, B.unlink_one(rs, a, b), b, a, keep_unlink_one(z, rs, a, b, h_rs))

def keep_unlink(+z: Nat, +rs: +List<B.Row>, +a: Nat, +b: Nat, +h_rs: M.Yes(fitsL_Row(z, rs))) -> M.Yes(fitsL_Row(z, B.unlink(rs, a, b))):
  keep_unlink_one(z, B.unlink_one(rs, a, b), b, a, keep_unlink_one(z, rs, a, b, h_rs))

def same_link_one(+z: Nat, +rs: +List<B.Row>, +a: Nat, +b: Nat, +h_rs: M.Yes(fitsL_Row(z, rs))) -> {B.link_one(eL_Row(z, rs), Sw.no(z, a), Sw.no(z, b)) == eL_Row(z, B.link_one(rs, a, b)) : +List<B.Row>}:
  %Equal.sym(+List<Nat>, B.row_at(eL_Row(z, rs), Sw.no(z, a)), St.eL_Nat(z, B.row_at(rs, a)), same_row_at(z, rs, a, h_rs)) : {B.set_row(eL_Row(z, rs), Sw.no(z, a), B.with(_, Sw.no(z, b))) == eL_Row(z, B.link_one(rs, a, b)) : +List<B.Row>}
  %Equal.sym(+List<Nat>, B.with(St.eL_Nat(z, B.row_at(rs, a)), Sw.no(z, b)), St.eL_Nat(z, B.with(B.row_at(rs, a), b)), same_with(z, B.row_at(rs, a), b)) : {B.set_row(eL_Row(z, rs), Sw.no(z, a), _) == eL_Row(z, B.link_one(rs, a, b)) : +List<B.Row>}
  same_set_row(z, rs, a, B.with(B.row_at(rs, a), b), h_rs)

def keep_link_one(+z: Nat, +rs: +List<B.Row>, +a: Nat, +b: Nat, +h_rs: M.Yes(fitsL_Row(z, rs))) -> M.Yes(fitsL_Row(z, B.link_one(rs, a, b))):
  keep_set_row(z, rs, a, B.with(B.row_at(rs, a), b), h_rs)

def same_link(+z: Nat, +rs: +List<B.Row>, +a: Nat, +b: Nat, +h_rs: M.Yes(fitsL_Row(z, rs))) -> {B.link(eL_Row(z, rs), Sw.no(z, a), Sw.no(z, b)) == eL_Row(z, B.link(rs, a, b)) : +List<B.Row>}:
  %Equal.sym(+List<B.Row>, B.link_one(eL_Row(z, rs), Sw.no(z, a), Sw.no(z, b)), eL_Row(z, B.link_one(rs, a, b)), same_link_one(z, rs, a, b, h_rs)) : {B.link_one(_, Sw.no(z, b), Sw.no(z, a)) == eL_Row(z, B.link(rs, a, b)) : +List<B.Row>}
  same_link_one(z, B.link_one(rs, a, b), b, a, keep_link_one(z, rs, a, b, h_rs))

def keep_link(+z: Nat, +rs: +List<B.Row>, +a: Nat, +b: Nat, +h_rs: M.Yes(fitsL_Row(z, rs))) -> M.Yes(fitsL_Row(z, B.link(rs, a, b))):
  keep_link_one(z, B.link_one(rs, a, b), b, a, keep_link_one(z, rs, a, b, h_rs))

def same_rlen(+z: Nat, +xs: +List<Nat>) -> {B.rlen(St.eL_Nat(z, xs)) == B.rlen(xs) : Nat}:
  len_Nat(z, xs)

def same_toggle_go(+z: Nat, +undo: Bool, +ok: Bool, +rs: +List<B.Row>, +a: Nat, +b: Nat, +h_rs: M.Yes(fitsL_Row(z, rs))) -> {B.toggle_go(undo, ok, eL_Row(z, rs), Sw.no(z, a), Sw.no(z, b)) == eL_Row(z, B.toggle_go(undo, ok, rs, a, b)) : +List<B.Row>}:
  match undo:
    case True{}:
      same_unlink(z, rs, a, b, h_rs)
    case False{}:
      match ok:
        case True{}:
          same_link(z, rs, a, b, h_rs)
        case False{}:
          {==}

def keep_toggle_go(+z: Nat, +undo: Bool, +ok: Bool, +rs: +List<B.Row>, +a: Nat, +b: Nat, +h_rs: M.Yes(fitsL_Row(z, rs))) -> M.Yes(fitsL_Row(z, B.toggle_go(undo, ok, rs, a, b))):
  match undo:
    case True{}:
      keep_unlink(z, rs, a, b, h_rs)
    case False{}:
      match ok:
        case True{}:
          keep_link(z, rs, a, b, h_rs)
        case False{}:
          h_rs

def same_relink(+z: Nat, +hit: Maybe<&2, B.Spot>, +rs: +List<B.Row>, +a: Nat, +pa: B.Tile, +tx: Nat, +ty: Nat, +h_rs: M.Yes(fitsL_Row(z, rs))) -> {B.relink(eM_Spot(z, hit), eL_Row(z, rs), Sw.no(z, a), pa, tx, ty) == eL_Row(z, B.relink(hit, rs, a, pa, tx, ty)) : +List<B.Row>}:
  match hit:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Spot{+index_2, +tile_3}:
          %Equal.sym(+List<Nat>, B.row_at(eL_Row(z, rs), Sw.no(z, a)), St.eL_Nat(z, B.row_at(rs, a)), same_row_at(z, rs, a, h_rs)) : {B.toggle_go((B.own_tile(tile_3, tx, ty) && B.has_nat(_, Sw.no(z, index_2))), (Bool.not(Nat.is_eq(Sw.no(z, a), Sw.no(z, index_2))) && (B.has_power(B.block_of(tile_3)) && ((B.laser(pa, tile_3) || (B.is_node(B.block_of(tile_3)) && B.laser(tile_3, pa))) && ((Bool.not(B.is_node(B.block_of(tile_3))) || (Nat.is_lt(B.rlen(B.row_at(eL_Row(z, rs), Sw.no(z, index_2))), 10n) || B.has_nat(B.row_at(eL_Row(z, rs), Sw.no(z, index_2)), Sw.no(z, a)))) && Nat.is_lt(B.rlen(_), 10n))))), eL_Row(z, rs), Sw.no(z, a), Sw.no(z, index_2)) == eL_Row(z, B.relink(Some{B.Spot{index_2, tile_3}}, rs, a, pa, tx, ty)) : +List<B.Row>}
          %Equal.sym(Bool, B.has_nat(St.eL_Nat(z, B.row_at(rs, a)), Sw.no(z, index_2)), B.has_nat(B.row_at(rs, a), index_2), same_has_nat(z, B.row_at(rs, a), index_2)) : {B.toggle_go((B.own_tile(tile_3, tx, ty) && _), (Bool.not(Nat.is_eq(Sw.no(z, a), Sw.no(z, index_2))) && (B.has_power(B.block_of(tile_3)) && ((B.laser(pa, tile_3) || (B.is_node(B.block_of(tile_3)) && B.laser(tile_3, pa))) && ((Bool.not(B.is_node(B.block_of(tile_3))) || (Nat.is_lt(B.rlen(B.row_at(eL_Row(z, rs), Sw.no(z, index_2))), 10n) || B.has_nat(B.row_at(eL_Row(z, rs), Sw.no(z, index_2)), Sw.no(z, a)))) && Nat.is_lt(B.rlen(St.eL_Nat(z, B.row_at(rs, a))), 10n))))), eL_Row(z, rs), Sw.no(z, a), Sw.no(z, index_2)) == eL_Row(z, B.relink(Some{B.Spot{index_2, tile_3}}, rs, a, pa, tx, ty)) : +List<B.Row>}
          %Equal.sym(Bool, Nat.is_eq(Sw.no(z, a), Sw.no(z, index_2)), Nat.is_eq(a, index_2), Sw.eq_no(z, a, index_2)) : {B.toggle_go((B.own_tile(tile_3, tx, ty) && B.has_nat(B.row_at(rs, a), index_2)), (Bool.not(_) && (B.has_power(B.block_of(tile_3)) && ((B.laser(pa, tile_3) || (B.is_node(B.block_of(tile_3)) && B.laser(tile_3, pa))) && ((Bool.not(B.is_node(B.block_of(tile_3))) || (Nat.is_lt(B.rlen(B.row_at(eL_Row(z, rs), Sw.no(z, index_2))), 10n) || B.has_nat(B.row_at(eL_Row(z, rs), Sw.no(z, index_2)), Sw.no(z, a)))) && Nat.is_lt(B.rlen(St.eL_Nat(z, B.row_at(rs, a))), 10n))))), eL_Row(z, rs), Sw.no(z, a), Sw.no(z, index_2)) == eL_Row(z, B.relink(Some{B.Spot{index_2, tile_3}}, rs, a, pa, tx, ty)) : +List<B.Row>}
          %Equal.sym(+List<Nat>, B.row_at(eL_Row(z, rs), Sw.no(z, index_2)), St.eL_Nat(z, B.row_at(rs, index_2)), same_row_at(z, rs, index_2, h_rs)) : {B.toggle_go((B.own_tile(tile_3, tx, ty) && B.has_nat(B.row_at(rs, a), index_2)), (Bool.not(Nat.is_eq(a, index_2)) && (B.has_power(B.block_of(tile_3)) && ((B.laser(pa, tile_3) || (B.is_node(B.block_of(tile_3)) && B.laser(tile_3, pa))) && ((Bool.not(B.is_node(B.block_of(tile_3))) || (Nat.is_lt(B.rlen(_), 10n) || B.has_nat(_, Sw.no(z, a)))) && Nat.is_lt(B.rlen(St.eL_Nat(z, B.row_at(rs, a))), 10n))))), eL_Row(z, rs), Sw.no(z, a), Sw.no(z, index_2)) == eL_Row(z, B.relink(Some{B.Spot{index_2, tile_3}}, rs, a, pa, tx, ty)) : +List<B.Row>}
          %Equal.sym(Nat, B.rlen(St.eL_Nat(z, B.row_at(rs, index_2))), B.rlen(B.row_at(rs, index_2)), same_rlen(z, B.row_at(rs, index_2))) : {B.toggle_go((B.own_tile(tile_3, tx, ty) && B.has_nat(B.row_at(rs, a), index_2)), (Bool.not(Nat.is_eq(a, index_2)) && (B.has_power(B.block_of(tile_3)) && ((B.laser(pa, tile_3) || (B.is_node(B.block_of(tile_3)) && B.laser(tile_3, pa))) && ((Bool.not(B.is_node(B.block_of(tile_3))) || (Nat.is_lt(_, 10n) || B.has_nat(St.eL_Nat(z, B.row_at(rs, index_2)), Sw.no(z, a)))) && Nat.is_lt(B.rlen(St.eL_Nat(z, B.row_at(rs, a))), 10n))))), eL_Row(z, rs), Sw.no(z, a), Sw.no(z, index_2)) == eL_Row(z, B.relink(Some{B.Spot{index_2, tile_3}}, rs, a, pa, tx, ty)) : +List<B.Row>}
          %Equal.sym(Bool, B.has_nat(St.eL_Nat(z, B.row_at(rs, index_2)), Sw.no(z, a)), B.has_nat(B.row_at(rs, index_2), a), same_has_nat(z, B.row_at(rs, index_2), a)) : {B.toggle_go((B.own_tile(tile_3, tx, ty) && B.has_nat(B.row_at(rs, a), index_2)), (Bool.not(Nat.is_eq(a, index_2)) && (B.has_power(B.block_of(tile_3)) && ((B.laser(pa, tile_3) || (B.is_node(B.block_of(tile_3)) && B.laser(tile_3, pa))) && ((Bool.not(B.is_node(B.block_of(tile_3))) || (Nat.is_lt(B.rlen(B.row_at(rs, index_2)), 10n) || _)) && Nat.is_lt(B.rlen(St.eL_Nat(z, B.row_at(rs, a))), 10n))))), eL_Row(z, rs), Sw.no(z, a), Sw.no(z, index_2)) == eL_Row(z, B.relink(Some{B.Spot{index_2, tile_3}}, rs, a, pa, tx, ty)) : +List<B.Row>}
          %Equal.sym(Nat, B.rlen(St.eL_Nat(z, B.row_at(rs, a))), B.rlen(B.row_at(rs, a)), same_rlen(z, B.row_at(rs, a))) : {B.toggle_go((B.own_tile(tile_3, tx, ty) && B.has_nat(B.row_at(rs, a), index_2)), (Bool.not(Nat.is_eq(a, index_2)) && (B.has_power(B.block_of(tile_3)) && ((B.laser(pa, tile_3) || (B.is_node(B.block_of(tile_3)) && B.laser(tile_3, pa))) && ((Bool.not(B.is_node(B.block_of(tile_3))) || (Nat.is_lt(B.rlen(B.row_at(rs, index_2)), 10n) || B.has_nat(B.row_at(rs, index_2), a))) && Nat.is_lt(_, 10n))))), eL_Row(z, rs), Sw.no(z, a), Sw.no(z, index_2)) == eL_Row(z, B.relink(Some{B.Spot{index_2, tile_3}}, rs, a, pa, tx, ty)) : +List<B.Row>}
          same_toggle_go(z, (B.own_tile(tile_3, tx, ty) && B.has_nat(B.row_at(rs, a), index_2)), (Bool.not(Nat.is_eq(a, index_2)) && (B.has_power(B.block_of(tile_3)) && ((B.laser(pa, tile_3) || (B.is_node(B.block_of(tile_3)) && B.laser(tile_3, pa))) && ((Bool.not(B.is_node(B.block_of(tile_3))) || (Nat.is_lt(B.rlen(B.row_at(rs, index_2)), 10n) || B.has_nat(B.row_at(rs, index_2), a))) && Nat.is_lt(B.rlen(B.row_at(rs, a)), 10n))))), rs, a, index_2, h_rs)

def keep_relink(+z: Nat, +hit: Maybe<&2, B.Spot>, +rs: +List<B.Row>, +a: Nat, +pa: B.Tile, +tx: Nat, +ty: Nat, +h_rs: M.Yes(fitsL_Row(z, rs))) -> M.Yes(fitsL_Row(z, B.relink(hit, rs, a, pa, tx, ty))):
  match hit:
    case None{}:
      h_rs
    case Some{+y_1}:
      match y_1:
        case B.Spot{+index_2, +tile_3}:
          keep_toggle_go(z, (B.own_tile(tile_3, tx, ty) && B.has_nat(B.row_at(rs, a), index_2)), (Bool.not(Nat.is_eq(a, index_2)) && (B.has_power(B.block_of(tile_3)) && ((B.laser(pa, tile_3) || (B.is_node(B.block_of(tile_3)) && B.laser(tile_3, pa))) && ((Bool.not(B.is_node(B.block_of(tile_3))) || (Nat.is_lt(B.rlen(B.row_at(rs, index_2)), 10n) || B.has_nat(B.row_at(rs, index_2), a))) && Nat.is_lt(B.rlen(B.row_at(rs, a)), 10n))))), rs, a, index_2, h_rs)

def same_clear(+z: Nat, +olds: +List<Nat>, +rs: +List<B.Row>, +a: Nat, +h_rs: M.Yes(fitsL_Row(z, rs))) -> {B.clear(St.eL_Nat(z, olds), eL_Row(z, rs), Sw.no(z, a)) == eL_Row(z, B.clear(olds, rs, a)) : +List<B.Row>}:
  match olds:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      %Equal.sym(+List<B.Row>, B.unlink(eL_Row(z, rs), Sw.no(z, a), Sw.no(z, x_1)), eL_Row(z, B.unlink(rs, a, x_1)), same_unlink(z, rs, a, x_1, h_rs)) : {B.clear(St.eL_Nat(z, r_2), _, Sw.no(z, a)) == eL_Row(z, B.clear(Con{x_1, r_2}, rs, a)) : +List<B.Row>}
      same_clear(z, r_2, B.unlink(rs, a, x_1), a, keep_unlink(z, rs, a, x_1, h_rs))

def keep_clear(+z: Nat, +olds: +List<Nat>, +rs: +List<B.Row>, +a: Nat, +h_rs: M.Yes(fitsL_Row(z, rs))) -> M.Yes(fitsL_Row(z, B.clear(olds, rs, a))):
  match olds:
    case Nil{}:
      h_rs
    case Con{+x_1, +r_2}:
      keep_clear(z, r_2, B.unlink(rs, a, x_1), a, keep_unlink(z, rs, a, x_1, h_rs))

def same_node_links(+z: Nat, +ks: +List<Game.Link>, +places: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +pa: B.Tile, +h_places: M.Yes(fitsL_Tile(z, places)), +h_rs: M.Yes(fitsL_Row(z, rs))) -> {B.node_links(ks, eL_Tile(z, places), eL_Row(z, rs), Sw.no(z, a), pa) == eL_Row(z, B.node_links(ks, places, rs, a, pa)) : +List<B.Row>}:
  match ks:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      match x_1:
        case Game.Link{+x_3, +y_4}:
          %Equal.sym(Maybe<&2, B.Spot>, B.find(eL_Tile(z, places), 0n, x_3, y_4), eM_Spot(z, B.find(places, 0n, x_3, y_4)), same_find(z, places, x_3, y_4, h_places)) : {B.node_links(r_2, eL_Tile(z, places), B.relink(_, eL_Row(z, rs), Sw.no(z, a), pa, x_3, y_4), Sw.no(z, a), pa) == eL_Row(z, B.node_links(Con{Game.Link{x_3, y_4}, r_2}, places, rs, a, pa)) : +List<B.Row>}
          %Equal.sym(+List<B.Row>, B.relink(eM_Spot(z, B.find(places, 0n, x_3, y_4)), eL_Row(z, rs), Sw.no(z, a), pa, x_3, y_4), eL_Row(z, B.relink(B.find(places, 0n, x_3, y_4), rs, a, pa, x_3, y_4)), same_relink(z, B.find(places, 0n, x_3, y_4), rs, a, pa, x_3, y_4, h_rs)) : {B.node_links(r_2, eL_Tile(z, places), _, Sw.no(z, a), pa) == eL_Row(z, B.node_links(Con{Game.Link{x_3, y_4}, r_2}, places, rs, a, pa)) : +List<B.Row>}
          same_node_links(z, r_2, places, B.relink(B.find(places, 0n, x_3, y_4), rs, a, pa, x_3, y_4), a, pa, h_places, keep_relink(z, B.find(places, 0n, x_3, y_4), rs, a, pa, x_3, y_4, h_rs))

def keep_node_links(+z: Nat, +ks: +List<Game.Link>, +places: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +pa: B.Tile, +h_rs: M.Yes(fitsL_Row(z, rs))) -> M.Yes(fitsL_Row(z, B.node_links(ks, places, rs, a, pa))):
  match ks:
    case Nil{}:
      h_rs
    case Con{+x_1, +r_2}:
      match x_1:
        case Game.Link{+x_3, +y_4}:
          keep_node_links(z, r_2, places, B.relink(B.find(places, 0n, x_3, y_4), rs, a, pa, x_3, y_4), a, pa, keep_relink(z, B.find(places, 0n, x_3, y_4), rs, a, pa, x_3, y_4, h_rs))

def same_wire_one(+z: Nat, +ks: Maybe<&2, +List<Game.Link>>, +places: +List<B.Tile>, +rs: +List<B.Row>, +k: Nat, +t: B.Tile, +h_places: M.Yes(fitsL_Tile(z, places)), +h_rs: M.Yes(fitsL_Row(z, rs))) -> {B.wire_one(ks, eL_Tile(z, places), eL_Row(z, rs), Sw.no(z, k), t) == eL_Row(z, B.wire_one(ks, places, rs, k, t)) : +List<B.Row>}:
  match ks:
    case None{}:
      {==}
    case Some{+y_1}:
      %Equal.sym(+List<Nat>, B.row_at(eL_Row(z, rs), Sw.no(z, k)), St.eL_Nat(z, B.row_at(rs, k)), same_row_at(z, rs, k, h_rs)) : {B.node_links(y_1, eL_Tile(z, places), B.clear(_, eL_Row(z, rs), Sw.no(z, k)), Sw.no(z, k), t) == eL_Row(z, B.wire_one(Some{y_1}, places, rs, k, t)) : +List<B.Row>}
      %Equal.sym(+List<B.Row>, B.clear(St.eL_Nat(z, B.row_at(rs, k)), eL_Row(z, rs), Sw.no(z, k)), eL_Row(z, B.clear(B.row_at(rs, k), rs, k)), same_clear(z, B.row_at(rs, k), rs, k, h_rs)) : {B.node_links(y_1, eL_Tile(z, places), _, Sw.no(z, k), t) == eL_Row(z, B.wire_one(Some{y_1}, places, rs, k, t)) : +List<B.Row>}
      same_node_links(z, y_1, places, B.clear(B.row_at(rs, k), rs, k), k, t, h_places, keep_clear(z, B.row_at(rs, k), rs, k, h_rs))

def keep_wire_one(+z: Nat, +ks: Maybe<&2, +List<Game.Link>>, +places: +List<B.Tile>, +rs: +List<B.Row>, +k: Nat, +t: B.Tile, +h_rs: M.Yes(fitsL_Row(z, rs))) -> M.Yes(fitsL_Row(z, B.wire_one(ks, places, rs, k, t))):
  match ks:
    case None{}:
      h_rs
    case Some{+y_1}:
      keep_node_links(z, y_1, places, B.clear(B.row_at(rs, k), rs, k), k, t, keep_clear(z, B.row_at(rs, k), rs, k, h_rs))

def same_tile_at(+z: Nat, +places: +List<B.Tile>, +i: Maybe<&2, Nat>, +h_places: M.Yes(fitsL_Tile(z, places))) -> {B.tile_at(eL_Tile(z, places), St.eM_Nat(z, i)) == B.tile_at(places, i) : Maybe<&2, B.Tile>}:
  match i:
    case None{}:
      {==}
    case Some{+y_1}:
      get_Tile(z, places, y_1, h_places)

def same_track(+z: Nat, +speed: U32, +armored: Bool, +rot: Game.Rot, +front: Maybe<&2, Nat>, +places: +List<B.Tile>, +h_places: M.Yes(fitsL_Tile(z, places))) -> {B.track(speed, armored, rot, St.eM_Nat(z, front), eL_Tile(z, places)) == St.e_Part(z, B.track(speed, armored, rot, front, places)) : B.Part}:
  %Equal.sym(Maybe<&2, B.Tile>, B.tile_at(eL_Tile(z, places), St.eM_Nat(z, front)), B.tile_at(places, front), same_tile_at(z, places, front, h_places)) : {B.Track{speed, armored, rot, St.eM_Nat(z, front), B.belt_facing(_, rot)} == St.e_Part(z, B.track(speed, armored, rot, front, places)) : B.Part}
  {==}

def same_oven(+z: Nat, +t: M.Timing, +on: Bool, +ws: +List<B.Way>) -> {B.oven(t, on, St.eL_Way(z, ws)) == St.e_Part(z, B.oven(t, on, ws)) : B.Part}:
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def same_lifter_part(+z: Nat, +t: M.Timing, +item: Maybe<&2, M.Item>) -> {B.lifter_part(t, item) == St.e_Part(z, B.lifter_part(t, item)) : B.Part}:
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def same_part_of(+z: Nat, +b: B.Block, +rot: Game.Rot, +item: Maybe<&2, M.Item>, +t: B.Tile, +timing: M.Timing, +places: +List<B.Tile>, +i: Nat, +on: Bool, +ws: +List<B.Way>, +h_places: M.Yes(fitsL_Tile(z, places))) -> {B.part_of(b, rot, item, t, timing, eL_Tile(z, places), Sw.no(z, i), on, St.eL_Way(z, ws)) == St.e_Part(z, B.part_of(b, rot, item, t, timing, places, i, on, ws)) : B.Part}:
  match b:
    case B.Smelter{}:
      same_oven(z, timing, on, ws)
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      %Equal.sym(B.Four, B.four(St.eL_Way(z, ws)), St.e_Four(z, B.four(ws)), same_four(z, ws)) : {B.track(18790482, False{}, rot, B.pick4(_, rot), eL_Tile(z, places)) == St.e_Part(z, B.part_of(B.Conveyor{}, rot, item, t, timing, places, i, on, ws)) : B.Part}
      %Equal.sym(Maybe<&2, Nat>, B.pick4(St.e_Four(z, B.four(ws)), rot), St.eM_Nat(z, B.pick4(B.four(ws), rot)), St.same_pick4(z, B.four(ws), rot)) : {B.track(18790482, False{}, rot, _, eL_Tile(z, places)) == St.e_Part(z, B.part_of(B.Conveyor{}, rot, item, t, timing, places, i, on, ws)) : B.Part}
      same_track(z, 18790482, False{}, rot, B.pick4(B.four(ws), rot), places, h_places)
    case B.Titanium{}:
      %Equal.sym(B.Four, B.four(St.eL_Way(z, ws)), St.e_Four(z, B.four(ws)), same_four(z, ws)) : {B.track(43003360, False{}, rot, B.pick4(_, rot), eL_Tile(z, places)) == St.e_Part(z, B.part_of(B.Titanium{}, rot, item, t, timing, places, i, on, ws)) : B.Part}
      %Equal.sym(Maybe<&2, Nat>, B.pick4(St.e_Four(z, B.four(ws)), rot), St.eM_Nat(z, B.pick4(B.four(ws), rot)), St.same_pick4(z, B.four(ws), rot)) : {B.track(43003360, False{}, rot, _, eL_Tile(z, places)) == St.e_Part(z, B.part_of(B.Titanium{}, rot, item, t, timing, places, i, on, ws)) : B.Part}
      same_track(z, 43003360, False{}, rot, B.pick4(B.four(ws), rot), places, h_places)
    case B.Armored{}:
      %Equal.sym(B.Four, B.four(St.eL_Way(z, ws)), St.e_Four(z, B.four(ws)), same_four(z, ws)) : {B.track(43003360, True{}, rot, B.pick4(_, rot), eL_Tile(z, places)) == St.e_Part(z, B.part_of(B.Armored{}, rot, item, t, timing, places, i, on, ws)) : B.Part}
      %Equal.sym(Maybe<&2, Nat>, B.pick4(St.e_Four(z, B.four(ws)), rot), St.eM_Nat(z, B.pick4(B.four(ws), rot)), St.same_pick4(z, B.four(ws), rot)) : {B.track(43003360, True{}, rot, _, eL_Tile(z, places)) == St.e_Part(z, B.part_of(B.Armored{}, rot, item, t, timing, places, i, on, ws)) : B.Part}
      same_track(z, 43003360, True{}, rot, B.pick4(B.four(ws), rot), places, h_places)
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      %Equal.sym(B.Four, B.four(St.eL_Way(z, ws)), St.e_Four(z, B.four(ws)), same_four(z, ws)) : {B.Cross{_} == St.e_Part(z, B.part_of(B.Junction{}, rot, item, t, timing, places, i, on, ws)) : B.Part}
      {==}
    case B.Bridge{}:
      %Equal.sym(Maybe<&2, B.Way>, B.link_way(eL_Tile(z, places), t), St.eM_Way(z, B.link_way(places, t)), same_link_way(z, places, t, h_places)) : {B.Span{False{}, on, _, B.open_sides(eL_Tile(z, places), Sw.no(z, i)), St.eL_Way(z, ws)} == St.e_Part(z, B.part_of(B.Bridge{}, rot, item, t, timing, places, i, on, ws)) : B.Part}
      %Equal.sym(B.Sides, B.open_sides(eL_Tile(z, places), Sw.no(z, i)), B.open_sides(places, i), same_open_sides(z, places, i, h_places)) : {B.Span{False{}, on, St.eM_Way(z, B.link_way(places, t)), _, St.eL_Way(z, ws)} == St.e_Part(z, B.part_of(B.Bridge{}, rot, item, t, timing, places, i, on, ws)) : B.Part}
      {==}
    case B.Phase{}:
      %Equal.sym(Maybe<&2, B.Way>, B.link_way(eL_Tile(z, places), t), St.eM_Way(z, B.link_way(places, t)), same_link_way(z, places, t, h_places)) : {B.Span{True{}, on, _, B.open_sides(eL_Tile(z, places), Sw.no(z, i)), St.eL_Way(z, ws)} == St.e_Part(z, B.part_of(B.Phase{}, rot, item, t, timing, places, i, on, ws)) : B.Part}
      %Equal.sym(B.Sides, B.open_sides(eL_Tile(z, places), Sw.no(z, i)), B.open_sides(places, i), same_open_sides(z, places, i, h_places)) : {B.Span{True{}, on, St.eM_Way(z, B.link_way(places, t)), _, St.eL_Way(z, ws)} == St.e_Part(z, B.part_of(B.Phase{}, rot, item, t, timing, places, i, on, ws)) : B.Part}
      {==}
    case B.Sorter{}:
      %Equal.sym(B.Four, B.four(St.eL_Way(z, ws)), St.e_Four(z, B.four(ws)), same_four(z, ws)) : {B.Gate{B.Sort{}, item, _} == St.e_Part(z, B.part_of(B.Sorter{}, rot, item, t, timing, places, i, on, ws)) : B.Part}
      {==}
    case B.Inverted{}:
      %Equal.sym(B.Four, B.four(St.eL_Way(z, ws)), St.e_Four(z, B.four(ws)), same_four(z, ws)) : {B.Gate{B.Invert{}, item, _} == St.e_Part(z, B.part_of(B.Inverted{}, rot, item, t, timing, places, i, on, ws)) : B.Part}
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      %Equal.sym(B.Four, B.four(St.eL_Way(z, ws)), St.e_Four(z, B.four(ws)), same_four(z, ws)) : {B.Gate{B.Over{}, item, _} == St.e_Part(z, B.part_of(B.Overflow{}, rot, item, t, timing, places, i, on, ws)) : B.Part}
      {==}
    case B.Underflow{}:
      %Equal.sym(B.Four, B.four(St.eL_Way(z, ws)), St.e_Four(z, B.four(ws)), same_four(z, ws)) : {B.Gate{B.Under{}, item, _} == St.e_Part(z, B.part_of(B.Underflow{}, rot, item, t, timing, places, i, on, ws)) : B.Part}
      {==}
    case B.Unloader{}:
      same_lifter_part(z, timing, item)
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}
