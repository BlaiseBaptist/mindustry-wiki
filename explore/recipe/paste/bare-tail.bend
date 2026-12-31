
def law_bounds_bare(ts: +List<G.Tile>) -> {L.bounds(bares(ts)) == L.bounds(ts) : B.Bounds}:
  match ts:
    case Nil{}:
      {==}
    case Con{G.Tile{+b, +x, +y, rot, item, to, links}, Nil{}}:
      {==}
    case Con{G.Tile{+b, +x, +y, rot, item, to, links}, Con{+u, +r}}:
      Equal.cong(B.Bounds, B.Bounds, z => L.widen(z, x, y, G.size(b)), L.bounds(bares(u <> r)), L.bounds(u <> r), law_bounds_bare(u <> r))

# ---- A design ----

def shift_bare(ts: +List<G.Tile>) -> {G.shift(bares(ts)) == bares(G.shift(ts)) : +List<G.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case Con{G.Tile{+b, +x, +y, +rot, +item, +to, links}, +r}:
      +one = {G.Tile{b, 4n+x, 4n+y, rot, item, B.shift_to(to), Nil{}} : G.Tile}
      Equal.cong(+List<G.Tile>, +List<G.Tile>, z => one <> z, G.shift(bares(r)), bares(G.shift(r)), shift_bare(r))

def append_bare(as: +List<G.Tile>, +bs: +List<G.Tile>) -> {bares(List.append(&2, G.Tile, as, bs)) == List.append(&2, G.Tile, bares(as), bares(bs)) : +List<G.Tile>}:
  match as:
    case Nil{}:
      {==}
    case Con{+a, +r}:
      Equal.cong(+List<G.Tile>, +List<G.Tile>, z => bare(a) <> z, bares(List.append(&2, G.Tile, r, bs)), List.append(&2, G.Tile, bares(r), bares(bs)), append_bare(r, bs))

def bare_twice(ts: +List<G.Tile>) -> {bares(bares(ts)) == bares(ts) : +List<G.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case Con{G.Tile{+b, +x, +y, +rot, +item, +to, links}, +r}:
      +one = {G.Tile{b, x, y, rot, item, to, Nil{}} : G.Tile}
      Equal.cong(+List<G.Tile>, +List<G.Tile>, z => one <> z, bares(bares(r)), bares(r), bare_twice(r))
