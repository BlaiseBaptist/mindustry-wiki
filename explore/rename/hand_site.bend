# first
def eL_Tile(z: Nat, ts: +List<B.Tile>) -> +List<B.Tile>:
  Sw.at(z, B.Tile, ts)

# first
def eM_Tile(z: Nat, t: Maybe<&2, B.Tile>) -> Maybe<&2, B.Tile>:
  t

# first
def fitsL_Tile(+z: Nat, +ts: +List<B.Tile>) -> Bool:
  Sw.fits(z, B.Tile, ts) && Nr.parted(z, ts)

# first
def fitsL_Row(z: Nat, rs: +List<B.Row>) -> Bool:
  Sw.fits(z, B.Row, rs)

# first
def get_Tile(+z: Nat, +ts: +List<B.Tile>, +k: Nat, +h: M.Yes(fitsL_Tile(z, ts))) -> {List.get(&2, B.Tile, eL_Tile(z, ts), Sw.no(z, k)) == List.get(&2, B.Tile, ts, k) : Maybe<&2, B.Tile>}:
  Sw.get_at(z, B.Tile, ts, k, M.left(Sw.fits(z, B.Tile, ts), Nr.parted(z, ts), h))

# before row_get
# needs List<B.Row>
def spot_is(+z: Nat, m: Maybe<&2, B.Spot>) -> {Nr.spotted(z, m) == eM_Spot(z, m) : Maybe<&2, B.Spot>}:
  match m:
    case None{}:
      {==}
    case Some{B.Spot{k, t}}:
      {==}

# before row_get
def same_find(+z: Nat, +ts: +List<B.Tile>, +x: Nat, +y: Nat, +h: M.Yes(fitsL_Tile(z, ts))) -> {B.find(eL_Tile(z, ts), 0n, x, y) == eM_Spot(z, B.find(ts, 0n, x, y)) : Maybe<&2, B.Spot>}:
  Equal.trans(Maybe<&2, B.Spot>, B.find(eL_Tile(z, ts), 0n, x, y), Nr.spotted(z, B.find(ts, 0n, x, y)), eM_Spot(z, B.find(ts, 0n, x, y)),
    Nr.find_at(z, ts, x, y, M.left(Sw.fits(z, B.Tile, ts), Nr.parted(z, ts), h), M.right(Sw.fits(z, B.Tile, ts), Nr.parted(z, ts), h)), spot_is(z, B.find(ts, 0n, x, y)))

# before row_get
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

# before row_get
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

# before row_get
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

# before row_get
def both_Row(+z: Nat, +xs: +List<B.Row>, h: M.Yes(fitsL_Row(z, xs))) -> M.Yes(Sw.fits(z, B.Row, each_Row(z, xs))):
  %Equal.sym(Bool, Sw.fits(z, B.Row, each_Row(z, xs)), Sw.fits(z, B.Row, xs), each_fits_Row(z, z, xs)) : M.Yes(_)
  h

# before row_get
def get_Row(+z: Nat, +xs: +List<B.Row>, +k: Nat, +h: M.Yes(fitsL_Row(z, xs))) -> {List.get(&2, B.Row, eL_Row(z, xs), Sw.no(z, k)) == eM_Row(z, List.get(&2, B.Row, xs, k)) : Maybe<&2, B.Row>}:
  Equal.trans(Maybe<&2, B.Row>, List.get(&2, B.Row, eL_Row(z, xs), Sw.no(z, k)), List.get(&2, B.Row, each_Row(z, xs), k), eM_Row(z, List.get(&2, B.Row, xs, k)),
    Sw.get_at(z, B.Row, each_Row(z, xs), k, both_Row(z, xs, h)), each_get_Row(z, xs, k))

# before row_get
def set_Row(+z: Nat, +xs: +List<B.Row>, +k: Nat, +v: B.Row, +h: M.Yes(fitsL_Row(z, xs))) -> {List.set(&2, B.Row, eL_Row(z, xs), Sw.no(z, k), e_Row(z, v)) == eL_Row(z, List.set(&2, B.Row, xs, k, v)) : +List<B.Row>}:
  Equal.trans(+List<B.Row>, List.set(&2, B.Row, eL_Row(z, xs), Sw.no(z, k), e_Row(z, v)), Sw.at(z, B.Row, List.set(&2, B.Row, each_Row(z, xs), k, e_Row(z, v))), eL_Row(z, List.set(&2, B.Row, xs, k, v)),
    Sw.set_at(z, B.Row, each_Row(z, xs), k, e_Row(z, v), both_Row(z, xs, h)),
    Equal.cong(+List<B.Row>, +List<B.Row>, t => Sw.at(z, B.Row, t), List.set(&2, B.Row, each_Row(z, xs), k, e_Row(z, v)), each_Row(z, List.set(&2, B.Row, xs, k, v)), each_set_Row(z, xs, k, v)))

# before row_get
def len_Nat(+z: Nat, xs: +List<Nat>) -> {List.length(&2, Nat, eL_Nat(z, xs)) == List.length(&2, Nat, xs) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{x, +r}:
      Equal.cong(Nat, Nat, n => 1n+n, List.length(&2, Nat, eL_Nat(z, r)), List.length(&2, Nat, r), len_Nat(z, r))

# before open_sides
def or_swap(a: Bool, b: Bool, +c: Bool) -> {(a || (b || c)) == (b || (a || c)) : Bool}:
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} b:
      {==}

# before open_sides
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

# before open_sides
def comes_no(+z: Nat, ps: +List<B.Tile>, +places: +List<B.Tile>, +i: Nat, +d: Game.Rot, +h: M.Yes(fitsL_Tile(z, places))) ->
    {B.any_comes(ps, eL_Tile(z, places), Sw.no(z, i), d) == B.any_comes(ps, places, i, d) : Bool}:
  match ps:
    case Nil{}:
      {==}
    case Con{+p, +r}:
      %Equal.sym(Maybe<&2, B.Way>, B.link_way(eL_Tile(z, places), p), eM_Way(z, B.link_way(places, p)), same_link_way(z, places, p, h)) :
        {(B.comes(_, Sw.no(z, i), d) || B.any_comes(r, eL_Tile(z, places), Sw.no(z, i), d)) == (B.comes(B.link_way(places, p), i, d) || B.any_comes(r, places, i, d)) : Bool}
      %Equal.sym(Bool, B.comes(eM_Way(z, B.link_way(places, p)), Sw.no(z, i), d), B.comes(B.link_way(places, p), i, d), same_comes(z, B.link_way(places, p), i, d)) :
        {(_ || B.any_comes(r, eL_Tile(z, places), Sw.no(z, i), d)) == (B.comes(B.link_way(places, p), i, d) || B.any_comes(r, places, i, d)) : Bool}
      Equal.cong(Bool, Bool, t => B.comes(B.link_way(places, p), i, d) || t, B.any_comes(r, eL_Tile(z, places), Sw.no(z, i), d), B.any_comes(r, places, i, d), comes_no(z, r, places, i, d, h))

# before open_sides
def same_any_comes(+z: Nat, +ps: +List<B.Tile>, +places: +List<B.Tile>, +i: Nat, +d: Game.Rot, +g: M.Yes(fitsL_Tile(z, ps)), +h: M.Yes(fitsL_Tile(z, places))) ->
    {B.any_comes(eL_Tile(z, ps), eL_Tile(z, places), Sw.no(z, i), d) == B.any_comes(ps, places, i, d) : Bool}:
  Equal.trans(Bool, B.any_comes(eL_Tile(z, ps), eL_Tile(z, places), Sw.no(z, i), d), B.any_comes(ps, eL_Tile(z, places), Sw.no(z, i), d), B.any_comes(ps, places, i, d),
    comes_at(z, ps, eL_Tile(z, places), Sw.no(z, i), d), comes_no(z, ps, places, i, d, h))
