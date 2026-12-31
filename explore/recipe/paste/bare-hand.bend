def hit_bare(yes: Bool, k: Nat, t: G.Tile, -f: Maybe<&2, G.Spot>, -g: Maybe<&2, G.Spot>, h: {f == spotm(g) : Maybe<&2, G.Spot>}) ->
    {G.hit(yes, k, bare(t), u => f) == spotm(G.hit(yes, k, t, u => g)) : Maybe<&2, G.Spot>}:
  match yes:
    case True{}:
      {==}
    case False{}:
      h

def find_bare(ts: +List<G.Tile>, +k: Nat, +x: Nat, +y: Nat) -> {G.find(bares(ts), k, x, y) == spotm(G.find(ts, k, x, y)) : Maybe<&2, G.Spot>}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %covers_bare(t, x, y) : {G.find(bares(t <> r), k, x, y) == spotm(G.hit(_, k, t, u => G.find(r, 1n+k, x, y))) : Maybe<&2, G.Spot>}
      hit_bare(G.covers(bare(t), x, y), k, t, G.find(bares(r), 1n+k, x, y), G.find(r, 1n+k, x, y), find_bare(r, 1n+k, x, y))
# ==
def tlen_bare(ts: +List<G.Tile>) -> {G.tlen(bares(ts)) == G.tlen(ts) : Nat}:
  length_bare(ts)
# ==
def law_makers_bare(ts: +List<G.Tile>) -> {L.makers(bares(ts)) == L.makers(ts) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{G.Tile{G.Factory{k}, x, y, rot, item, to, links}, r}:
      Equal.cong(Nat, Nat, z => 1n+z, L.makers(bares(r)), L.makers(r), law_makers_bare(r))
    case Con{G.Tile{G.Conveyor{}, x, y, rot, item, to, links}, r}:
      law_makers_bare(r)
    case Con{G.Tile{G.Titanium{}, x, y, rot, item, to, links}, r}:
      law_makers_bare(r)
    case Con{G.Tile{G.Armored{}, x, y, rot, item, to, links}, r}:
      law_makers_bare(r)
    case Con{G.Tile{G.Junction{}, x, y, rot, item, to, links}, r}:
      law_makers_bare(r)
    case Con{G.Tile{G.Bridge{}, x, y, rot, item, to, links}, r}:
      law_makers_bare(r)
    case Con{G.Tile{G.Phase{}, x, y, rot, item, to, links}, r}:
      law_makers_bare(r)
    case Con{G.Tile{G.Sorter{}, x, y, rot, item, to, links}, r}:
      law_makers_bare(r)
    case Con{G.Tile{G.Inverted{}, x, y, rot, item, to, links}, r}:
      law_makers_bare(r)
    case Con{G.Tile{G.Overflow{}, x, y, rot, item, to, links}, r}:
      law_makers_bare(r)
    case Con{G.Tile{G.Underflow{}, x, y, rot, item, to, links}, r}:
      law_makers_bare(r)
    case Con{G.Tile{G.Router{}, x, y, rot, item, to, links}, r}:
      law_makers_bare(r)
    case Con{G.Tile{G.Distributor{}, x, y, rot, item, to, links}, r}:
      law_makers_bare(r)
    case Con{G.Tile{G.Unloader{}, x, y, rot, item, to, links}, r}:
      law_makers_bare(r)
    case Con{G.Tile{G.Void{}, x, y, rot, item, to, links}, r}:
      law_makers_bare(r)
    case Con{G.Tile{G.Node{}, x, y, rot, item, to, links}, r}:
      law_makers_bare(r)
    case Con{G.Tile{G.Large{}, x, y, rot, item, to, links}, r}:
      law_makers_bare(r)
    case Con{G.Tile{G.Driver{}, x, y, rot, item, to, links}, r}:
      law_makers_bare(r)
    case Con{G.Tile{G.Plastanium{}, x, y, rot, item, to, links}, r}:
      law_makers_bare(r)
