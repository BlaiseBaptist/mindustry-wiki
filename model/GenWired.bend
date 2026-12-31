import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLit.bend as Li
import ./Machine.bend as M

# Who has power in a print, known from the file alone. ts are its blocks and gs the
# places the grid is linked to. ws is what stands around it to supply it, which
# differs with the rates but never has a node. If all links of the file lead to
# blocks of the print, ws changes none of them (links_app). So if every block that
# needs power has it with the print alone (lit_with), it has it on the site
# too: `all_powered`.

# ---- The table of links, with rows added for ws ----

def and_more(+rs: +List<B.Row>, +ws: +List<G.Tile>) -> +List<B.Row>:
  List.append(&2, B.Row, rs, G.no_rows(ws))

def none_row(ws: +List<G.Tile>, i: Nat) -> {B.row_at(G.no_rows(ws), i) == Nil{} : +List<Nat>}:
  match ws i:
    case Nil{} _:
      {==}
    case Con{t, r} 0n:
      {==}
    case Con{t, r} 1n+j:
      none_row(r, j)

def row_app(rs: +List<B.Row>, +ws: +List<G.Tile>, i: Nat) -> {B.row_at(and_more(rs, ws), i) == B.row_at(rs, i) : +List<Nat>}:
  match rs i:
    case Nil{} j:
      none_row(ws, j)
    case Con{x, r} 0n:
      {==}
    case Con{x, r} 1n+j:
      row_app(r, ws, j)

def in_range(rs: +List<B.Row>, i: Nat) -> Bool:
  match rs i:
    case Nil{} _:
      False{}
    case Con{x, r} 0n:
      True{}
    case Con{x, r} 1n+j:
      in_range(r, j)

def cons_rows(+x: B.Row, +a: +List<B.Row>, +b: +List<B.Row>, e: {a == b : +List<B.Row>}) -> {x <> a == x <> b : +List<B.Row>}:
  Equal.cong(+List<B.Row>, +List<B.Row>, z => x <> z, a, b, e)

def set_app(rs: +List<B.Row>, +ws: +List<G.Tile>, a: Nat, +ys: +List<Nat>, +h: M.Yes(in_range(rs, a))) ->
    {B.set_row(and_more(rs, ws), a, ys) == and_more(B.set_row(rs, a, ys), ws) : +List<B.Row>}:
  match rs a:
    case Nil{} b:
      Empty.absurd({B.set_row(and_more(Nil{}, ws), b, ys) == and_more(B.set_row(Nil{}, b, ys), ws) : +List<B.Row>}, M.clash(h))
    case Con{x, r} 0n:
      {==}
    case Con{+x, +r} 1n++b:
      cons_rows(x, B.set_row(and_more(r, ws), b, ys), and_more(B.set_row(r, b, ys), ws), set_app(r, ws, b, ys, h))

def range_set(rs: +List<B.Row>, a: Nat, +ys: +List<Nat>, i: Nat) -> {in_range(B.set_row(rs, a, ys), i) == in_range(rs, i) : Bool}:
  match rs a i:
    case Nil{} _ _:
      {==}
    case Con{x, r} 0n 0n:
      {==}
    case Con{x, r} 0n 1n+j:
      {==}
    case Con{x, r} 1n+b 0n:
      {==}
    case Con{x, r} 1n+b 1n+j:
      range_set(r, b, ys, j)

def link_one_app(+rs: +List<B.Row>, +ws: +List<G.Tile>, +a: Nat, +b: Nat, +h: M.Yes(in_range(rs, a))) ->
    {B.link_one(and_more(rs, ws), a, b) == and_more(B.link_one(rs, a, b), ws) : +List<B.Row>}:
  %Equal.sym(+List<Nat>, B.row_at(and_more(rs, ws), a), B.row_at(rs, a), row_app(rs, ws, a)) :
    {B.set_row(and_more(rs, ws), a, B.with(_, b)) == and_more(B.link_one(rs, a, b), ws) : +List<B.Row>}
  set_app(rs, ws, a, B.with(B.row_at(rs, a), b), h)

def link_app(+rs: +List<B.Row>, +ws: +List<G.Tile>, +a: Nat, +b: Nat, +h: M.Yes(in_range(rs, a)), +k: M.Yes(in_range(rs, b))) ->
    {B.link(and_more(rs, ws), a, b) == and_more(B.link(rs, a, b), ws) : +List<B.Row>}:
  +one = B.link_one(rs, a, b)
  %Equal.sym(+List<B.Row>, B.link_one(and_more(rs, ws), a, b), and_more(one, ws), link_one_app(rs, ws, a, b, h)) :
    {B.link_one(_, b, a) == and_more(B.link(rs, a, b), ws) : +List<B.Row>}
  link_one_app(one, ws, b, a, (%Equal.sym(Bool, in_range(one, b), in_range(rs, b), range_set(rs, a, B.with(B.row_at(rs, a), b), b)) : M.Yes(_); k))

# A row without links has none to take away.
def unlink_none(ws: +List<G.Tile>, a: Nat, +b: Nat) -> {B.unlink_one(G.no_rows(ws), a, b) == G.no_rows(ws) : +List<B.Row>}:
  match ws a:
    case Nil{} _:
      {==}
    case Con{t, r} 0n:
      {==}
    case Con{t, +r} 1n++j:
      cons_rows(B.Row{Nil{}}, B.unlink_one(G.no_rows(r), j, b), G.no_rows(r), unlink_none(r, j, b))

def unlink_one_app(rs: +List<B.Row>, +ws: +List<G.Tile>, a: Nat, +b: Nat) ->
    {B.unlink_one(and_more(rs, ws), a, b) == and_more(B.unlink_one(rs, a, b), ws) : +List<B.Row>}:
  match rs a:
    case Nil{} j:
      unlink_none(ws, j, b)
    case Con{x, r} 0n:
      {==}
    case Con{+x, +r} 1n++j:
      cons_rows(x, B.unlink_one(and_more(r, ws), j, b), and_more(B.unlink_one(r, j, b), ws), unlink_one_app(r, ws, j, b))

def unlink_app(+rs: +List<B.Row>, +ws: +List<G.Tile>, +a: Nat, +b: Nat) ->
    {B.unlink(and_more(rs, ws), a, b) == and_more(B.unlink(rs, a, b), ws) : +List<B.Row>}:
  +one = B.unlink_one(rs, a, b)
  %Equal.sym(+List<B.Row>, B.unlink_one(and_more(rs, ws), a, b), and_more(one, ws), unlink_one_app(rs, ws, a, b)) :
    {B.unlink_one(_, b, a) == and_more(B.unlink(rs, a, b), ws) : +List<B.Row>}
  unlink_one_app(one, ws, b, a)

def clear_app(olds: +List<Nat>, +rs: +List<B.Row>, +ws: +List<G.Tile>, +a: Nat) ->
    {B.clear(olds, and_more(rs, ws), a) == and_more(B.clear(olds, rs, a), ws) : +List<B.Row>}:
  match olds:
    case Nil{}:
      {==}
    case Con{+o, +rest}:
      %Equal.sym(+List<B.Row>, B.unlink(and_more(rs, ws), a, o), and_more(B.unlink(rs, a, o), ws), unlink_app(rs, ws, a, o)) :
        {B.clear(rest, _, a) == and_more(B.clear(o <> rest, rs, a), ws) : +List<B.Row>}
      clear_app(rest, B.unlink(rs, a, o), ws, a)

def toggle_app(undo: Bool, ok: Bool, +rs: +List<B.Row>, +ws: +List<G.Tile>, +a: Nat, +b: Nat, +h: M.Yes(in_range(rs, a)), +k: M.Yes(in_range(rs, b))) ->
    {B.toggle_go(undo, ok, and_more(rs, ws), a, b) == and_more(B.toggle_go(undo, ok, rs, a, b), ws) : +List<B.Row>}:
  match undo ok:
    case True{} _:
      unlink_app(rs, ws, a, b)
    case False{} True{}:
      link_app(rs, ws, a, b, h, k)
    case False{} False{}:
      {==}

# ---- One row for each block ----

def even(rs: +List<B.Row>, ts: +List<G.Tile>) -> Bool:
  match rs ts:
    case Nil{} Nil{}:
      True{}
    case Con{x, r} Con{t, s}:
      even(r, s)
    case _ _:
      False{}

def even_set(rs: +List<B.Row>, ts: +List<G.Tile>, a: Nat, +ys: +List<Nat>, +e: M.Yes(even(rs, ts))) -> M.Yes(even(B.set_row(rs, a, ys), ts)):
  match rs ts a:
    case Nil{} _ _:
      e
    case Con{x, r} Nil{} j:
      Empty.absurd(M.Yes(even(B.set_row(x <> r, j, ys), Nil{})), M.clash(e))
    case Con{x, r} Con{t, s} 0n:
      e
    case Con{x, r} Con{t, s} 1n+j:
      even_set(r, s, j, ys, e)

def even_link(+rs: +List<B.Row>, +ts: +List<G.Tile>, +a: Nat, +b: Nat, +e: M.Yes(even(rs, ts))) -> M.Yes(even(B.link(rs, a, b), ts)):
  +one = B.link_one(rs, a, b)
  even_set(one, ts, b, B.with(B.row_at(one, b), a), even_set(rs, ts, a, B.with(B.row_at(rs, a), b), e))

def even_unlink(+rs: +List<B.Row>, +ts: +List<G.Tile>, +a: Nat, +b: Nat, +e: M.Yes(even(rs, ts))) -> M.Yes(even(B.unlink(rs, a, b), ts)):
  +one = B.unlink_one(rs, a, b)
  even_set(one, ts, b, B.without(B.row_at(one, b), a), even_set(rs, ts, a, B.without(B.row_at(rs, a), b), e))

def even_clear(olds: +List<Nat>, +rs: +List<B.Row>, +ts: +List<G.Tile>, +a: Nat, +e: M.Yes(even(rs, ts))) -> M.Yes(even(B.clear(olds, rs, a), ts)):
  match olds:
    case Nil{}:
      e
    case Con{+o, +rest}:
      even_clear(rest, B.unlink(rs, a, o), ts, a, even_unlink(rs, ts, a, o, e))

def even_toggle(undo: Bool, ok: Bool, +rs: +List<B.Row>, +ts: +List<G.Tile>, +a: Nat, +b: Nat, +e: M.Yes(even(rs, ts))) -> M.Yes(even(B.toggle_go(undo, ok, rs, a, b), ts)):
  match undo ok:
    case True{} _:
      even_unlink(rs, ts, a, b, e)
    case False{} True{}:
      even_link(rs, ts, a, b, e)
    case False{} False{}:
      e

def reaches(rs: +List<B.Row>, ts: +List<G.Tile>, i: Nat, +e: M.Yes(even(rs, ts)), +l: M.Yes(Nat.is_lt(i, G.tlen(ts)))) -> M.Yes(in_range(rs, i)):
  match rs ts i:
    case Nil{} Nil{} j:
      Empty.absurd(M.Yes(False{}), A.not_lt_zero(j, l))
    case Nil{} Con{t, s} j:
      Empty.absurd(M.Yes(False{}), M.clash(e))
    case Con{x, r} Nil{} j:
      Empty.absurd(M.Yes(in_range(x <> r, j)), M.clash(e))
    case Con{x, r} Con{t, s} 0n:
      {==}
    case Con{x, r} Con{t, s} 1n+j:
      reaches(r, s, j, e, l)

def rows_even(ts: +List<G.Tile>) -> M.Yes(even(G.no_rows(ts), ts)):
  match ts:
    case Nil{}:
      {==}
    case Con{t, r}:
      rows_even(r)

# ---- Finding a block ----

def found(s: Maybe<&2, G.Spot>) -> Bool:
  match s:
    case None{}:
      False{}
    case Some{x}:
      True{}

def hit_app(yes: Bool, +k: Nat, +t: G.Tile, -f: Maybe<&2, G.Spot>, -g: Maybe<&2, G.Spot>, h: M.Yes(found(g)) -> {f == g : Maybe<&2, G.Spot>},
  l: M.Yes(found(G.hit(yes, k, t, u => g)))) -> {G.hit(yes, k, t, u => f) == G.hit(yes, k, t, u => g) : Maybe<&2, G.Spot>}:
  match yes:
    case True{}:
      {==}
    case False{}:
      h(l)

def find_app(ts: +List<G.Tile>, +ws: +List<G.Tile>, +k: Nat, +x: Nat, +y: Nat, +l: M.Yes(found(G.find(ts, k, x, y)))) ->
    {G.find(Li.joined(ts, ws), k, x, y) == G.find(ts, k, x, y) : Maybe<&2, G.Spot>}:
  match ts:
    case Nil{}:
      Empty.absurd({G.find(Li.joined(Nil{}, ws), k, x, y) == None{} : Maybe<&2, G.Spot>}, M.clash(l))
    case Con{+t, +r}:
      hit_app(G.covers(t, x, y), k, t, G.find(Li.joined(r, ws), 1n+k, x, y), G.find(r, 1n+k, x, y), +z => find_app(r, ws, 1n+k, x, y, z), l)

# The block found is one of n, counted from k.
def spot_below(s: Maybe<&2, G.Spot>, +n: Nat) -> Bool:
  match s:
    case None{}:
      True{}
    case Some{G.Spot{b, q}}:
      Nat.is_lt(b, n)

def hit_below(yes: Bool, +k: Nat, t: G.Tile, -f: Maybe<&2, G.Spot>, +m: Nat, h: M.Yes(spot_below(f, 1n+Nat.add(m, k)))) -> M.Yes(spot_below(G.hit(yes, k, t, u => f), 1n+Nat.add(m, k))):
  match yes:
    case True{}:
      A.lt_of_succ_le(k, 1n+Nat.add(m, k), A.le_add_l(m, k))
    case False{}:
      h

def find_below(ts: +List<G.Tile>, +k: Nat, +x: Nat, +y: Nat) -> M.Yes(spot_below(G.find(ts, k, x, y), Nat.add(G.tlen(ts), k))):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      hit_below(G.covers(t, x, y), k, t, G.find(r, 1n+k, x, y), G.tlen(r),
        (%A.add_succ(G.tlen(r), k) : M.Yes(spot_below(G.find(r, 1n+k, x, y), _)); find_below(r, 1n+k, x, y)))

# ---- The links of a file ----

def all_land(ks: +List<Game.Link>, +ts: +List<G.Tile>) -> Bool:
  match ks:
    case Nil{}:
      True{}
    case Con{Game.Link{x, y}, r}:
      Bool.and(found(G.find(ts, 0n, x, y)), all_land(r, ts))

def these_land(ks: Maybe<&2, +List<Game.Link>>, +ts: +List<G.Tile>) -> Bool:
  match ks:
    case None{}:
      True{}
    case Some{links}:
      all_land(links, ts)

# Every link that a node of qs lists leads to a block of ts.
def lands(qs: +List<G.Tile>, +ts: +List<G.Tile>) -> Bool:
  match qs:
    case Nil{}:
      True{}
    case Con{t, r}:
      Bool.and(these_land(G.node_of(t), ts), lands(r, ts))

# The condition for a link from a to b, block q; ra and rb are their links.
def fit(+ra: +List<Nat>, +rb: +List<Nat>, +a: Nat, +pa: G.Tile, +b: Nat, +q: G.Tile) -> Bool:
  Bool.not(Nat.is_eq(a, b)) && (G.has_power(G.block_of(q)) &&
    ((G.laser(pa, q) || (G.is_node(G.block_of(q)) && G.laser(q, pa))) &&
    ((Bool.not(G.is_node(G.block_of(q))) || (Nat.is_lt(B.rlen(rb), G.slots(G.block_of(q))) || B.has_nat(rb, a))) &&
    Nat.is_lt(B.rlen(ra), G.slots(G.block_of(pa))))))

def relink_app(s: Maybe<&2, G.Spot>, +rs: +List<B.Row>, +ts: +List<G.Tile>, +ws: +List<G.Tile>, +a: Nat, +pa: G.Tile, +x: Nat, +y: Nat,
  +e: M.Yes(even(rs, ts)), +l: M.Yes(Nat.is_lt(a, G.tlen(ts))), +b: M.Yes(spot_below(s, G.tlen(ts)))) ->
    {G.relink(s, and_more(rs, ws), a, pa, x, y) == and_more(G.relink(s, rs, a, pa, x, y), ws) : +List<B.Row>}:
  match s:
    case None{}:
      {==}
    case Some{G.Spot{+j, +q}}:
      +big = and_more(rs, ws)
      +out = and_more(G.relink(Some{G.Spot{j, q}}, rs, a, pa, x, y), ws)
      %Equal.sym(+List<Nat>, B.row_at(big, j), B.row_at(rs, j), row_app(rs, ws, j)) :
        {B.toggle_go(G.own_tile(q, x, y) && B.has_nat(B.row_at(big, a), j), fit(B.row_at(big, a), _, a, pa, j, q), big, a, j) == out : +List<B.Row>}
      %Equal.sym(+List<Nat>, B.row_at(big, a), B.row_at(rs, a), row_app(rs, ws, a)) :
        {B.toggle_go(G.own_tile(q, x, y) && B.has_nat(_, j), fit(_, B.row_at(rs, j), a, pa, j, q), big, a, j) == out : +List<B.Row>}
      toggle_app(G.own_tile(q, x, y) && B.has_nat(B.row_at(rs, a), j), fit(B.row_at(rs, a), B.row_at(rs, j), a, pa, j, q), rs, ws, a, j,
        reaches(rs, ts, a, e, l), reaches(rs, ts, j, e, b))

def even_relink(s: Maybe<&2, G.Spot>, +rs: +List<B.Row>, +ts: +List<G.Tile>, +a: Nat, +pa: G.Tile, +x: Nat, +y: Nat, +e: M.Yes(even(rs, ts))) ->
    M.Yes(even(G.relink(s, rs, a, pa, x, y), ts)):
  match s:
    case None{}:
      e
    case Some{G.Spot{+j, +q}}:
      even_toggle(G.own_tile(q, x, y) && B.has_nat(B.row_at(rs, a), j), fit(B.row_at(rs, a), B.row_at(rs, j), a, pa, j, q), rs, ts, a, j, e)

def links_one_app(ks: +List<Game.Link>, +rs: +List<B.Row>, +ts: +List<G.Tile>, +ws: +List<G.Tile>, +a: Nat, +pa: G.Tile,
  +e: M.Yes(even(rs, ts)), +l: M.Yes(Nat.is_lt(a, G.tlen(ts))), +g: M.Yes(all_land(ks, ts))) ->
    {G.node_links(ks, Li.joined(ts, ws), and_more(rs, ws), a, pa) == and_more(G.node_links(ks, ts, rs, a, pa), ws) : +List<B.Row>}:
  match ks:
    case Nil{}:
      {==}
    case Con{Game.Link{+x, +y}, +r}:
      +f = found(G.find(ts, 0n, x, y))
      +now = G.relink(G.find(ts, 0n, x, y), rs, a, pa, x, y)
      +out = and_more(G.node_links(Game.Link{x, y} <> r, ts, rs, a, pa), ws)
      %Equal.sym(Maybe<&2, G.Spot>, G.find(Li.joined(ts, ws), 0n, x, y), G.find(ts, 0n, x, y), find_app(ts, ws, 0n, x, y, M.left(f, all_land(r, ts), g))) :
        {G.node_links(r, Li.joined(ts, ws), G.relink(_, and_more(rs, ws), a, pa, x, y), a, pa) == out : +List<B.Row>}
      %Equal.sym(+List<B.Row>, G.relink(G.find(ts, 0n, x, y), and_more(rs, ws), a, pa, x, y), and_more(now, ws),
        relink_app(G.find(ts, 0n, x, y), rs, ts, ws, a, pa, x, y, e, l, (%A.add_zero(G.tlen(ts)) : M.Yes(spot_below(G.find(ts, 0n, x, y), _)); find_below(ts, 0n, x, y)))) :
        {G.node_links(r, Li.joined(ts, ws), _, a, pa) == out : +List<B.Row>}
      links_one_app(r, now, ts, ws, a, pa, even_relink(G.find(ts, 0n, x, y), rs, ts, a, pa, x, y, e), l, M.right(f, all_land(r, ts), g))

def even_links(ks: +List<Game.Link>, +rs: +List<B.Row>, +ts: +List<G.Tile>, +a: Nat, +pa: G.Tile, +e: M.Yes(even(rs, ts))) -> M.Yes(even(G.node_links(ks, ts, rs, a, pa), ts)):
  match ks:
    case Nil{}:
      e
    case Con{Game.Link{+x, +y}, +r}:
      even_links(r, G.relink(G.find(ts, 0n, x, y), rs, a, pa, x, y), ts, a, pa, even_relink(G.find(ts, 0n, x, y), rs, ts, a, pa, x, y, e))

def wire_one_app(ks: Maybe<&2, +List<Game.Link>>, +rs: +List<B.Row>, +ts: +List<G.Tile>, +ws: +List<G.Tile>, +k: Nat, +t: G.Tile,
  +e: M.Yes(even(rs, ts)), +l: M.Yes(Nat.is_lt(k, G.tlen(ts))), +g: M.Yes(these_land(ks, ts))) ->
    {G.wire_one(ks, Li.joined(ts, ws), and_more(rs, ws), k, t) == and_more(G.wire_one(ks, ts, rs, k, t), ws) : +List<B.Row>}:
  match ks:
    case None{}:
      {==}
    case Some{+links}:
      +big = and_more(rs, ws)
      +out = and_more(G.wire_one(Some{links}, ts, rs, k, t), ws)
      +old = B.row_at(rs, k)
      %Equal.sym(+List<Nat>, B.row_at(big, k), old, row_app(rs, ws, k)) : {G.node_links(links, Li.joined(ts, ws), B.clear(_, big, k), k, t) == out : +List<B.Row>}
      %Equal.sym(+List<B.Row>, B.clear(old, big, k), and_more(B.clear(old, rs, k), ws), clear_app(old, rs, ws, k)) :
        {G.node_links(links, Li.joined(ts, ws), _, k, t) == out : +List<B.Row>}
      links_one_app(links, B.clear(old, rs, k), ts, ws, k, t, even_clear(old, rs, ts, k, e), l, g)

def even_wire_one(ks: Maybe<&2, +List<Game.Link>>, +rs: +List<B.Row>, +ts: +List<G.Tile>, +k: Nat, +t: G.Tile, +e: M.Yes(even(rs, ts))) -> M.Yes(even(G.wire_one(ks, ts, rs, k, t), ts)):
  match ks:
    case None{}:
      e
    case Some{+links}:
      even_links(links, B.clear(B.row_at(rs, k), rs, k), ts, k, t, even_clear(B.row_at(rs, k), rs, ts, k, e))

def is_none(ks: Maybe<&2, +List<Game.Link>>) -> Bool:
  match ks:
    case None{}:
      True{}
    case Some{links}:
      False{}

def nodeless(ws: +List<G.Tile>) -> Bool:
  match ws:
    case Nil{}:
      True{}
    case Con{t, r}:
      Bool.and(is_none(G.node_of(t)), nodeless(r))

def wire_none(ks: Maybe<&2, +List<Game.Link>>, +ps: +List<G.Tile>, +rs: +List<B.Row>, +k: Nat, +t: G.Tile, n: M.Yes(is_none(ks))) -> {G.wire_one(ks, ps, rs, k, t) == rs : +List<B.Row>}:
  match ks:
    case None{}:
      {==}
    case Some{links}:
      Empty.absurd({G.wire_one(Some{links}, ps, rs, k, t) == rs : +List<B.Row>}, M.clash(n))

def wire_nodeless(ws: +List<G.Tile>, +k: Nat, +ps: +List<G.Tile>, +rs: +List<B.Row>, +n: M.Yes(nodeless(ws))) -> {G.wire(ws, k, ps, rs) == rs : +List<B.Row>}:
  match ws:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +a = is_none(G.node_of(t))
      %Equal.sym(+List<B.Row>, G.wire_one(G.node_of(t), ps, rs, k, t), rs, wire_none(G.node_of(t), ps, rs, k, t, M.left(a, nodeless(r), n))) :
        {G.wire(r, 1n+k, ps, _) == rs : +List<B.Row>}
      wire_nodeless(r, 1n+k, ps, rs, M.right(a, nodeless(r), n))

# qs are the blocks of ts from number k on.
def wire_app(qs: +List<G.Tile>, +k: Nat, +rs: +List<B.Row>, +ts: +List<G.Tile>, +ws: +List<G.Tile>, +e: M.Yes(even(rs, ts)),
  +l: M.Yes(Nat.is_le(Nat.add(G.tlen(qs), k), G.tlen(ts))), +g: M.Yes(lands(qs, ts)), +n: M.Yes(nodeless(ws))) ->
    {G.wire(Li.joined(qs, ws), k, Li.joined(ts, ws), and_more(rs, ws)) == and_more(G.wire(qs, k, ts, rs), ws) : +List<B.Row>}:
  match qs:
    case Nil{}:
      wire_nodeless(ws, k, Li.joined(ts, ws), and_more(rs, ws), n)
    case Con{+t, +r}:
      +g1 = these_land(G.node_of(t), ts)
      +now = G.wire_one(G.node_of(t), ts, rs, k, t)
      %Equal.sym(+List<B.Row>, G.wire_one(G.node_of(t), Li.joined(ts, ws), and_more(rs, ws), k, t), and_more(now, ws),
        wire_one_app(G.node_of(t), rs, ts, ws, k, t, e, A.lt_of_succ_le(k, G.tlen(ts), A.le_trans(1n+k, 1n+Nat.add(G.tlen(r), k), G.tlen(ts), A.le_add_l(G.tlen(r), k), l)),
          M.left(g1, lands(r, ts), g))) :
        {G.wire(Li.joined(r, ws), 1n+k, Li.joined(ts, ws), _) == and_more(G.wire(t <> r, k, ts, rs), ws) : +List<B.Row>}
      wire_app(r, 1n+k, now, ts, ws, even_wire_one(G.node_of(t), rs, ts, k, t, e),
        (%Equal.sym(Nat, Nat.add(G.tlen(r), 1n+k), 1n+Nat.add(G.tlen(r), k), A.add_succ(G.tlen(r), k)) : M.Yes(Nat.is_le(_, G.tlen(ts))); l), M.right(g1, lands(r, ts), g), n)

# The links of a file, by the numbers of the blocks.
def links_of(+ts: +List<G.Tile>) -> +List<B.Row>:
  G.wire(ts, 0n, ts, G.no_rows(ts))

def rows_app(ts: +List<G.Tile>, +ws: +List<G.Tile>) -> {G.no_rows(Li.joined(ts, ws)) == and_more(G.no_rows(ts), ws) : +List<B.Row>}:
  match ts:
    case Nil{}:
      {==}
    case Con{t, +r}:
      cons_rows(B.Row{Nil{}}, G.no_rows(Li.joined(r, ws)), and_more(G.no_rows(r), ws), rows_app(r, ws))

law links_app:
  for +ts: +List<G.Tile>
  for +ws: +List<G.Tile>
  for +g: M.Yes(lands(ts, ts))
  for +n: M.Yes(nodeless(ws))
  {links_of(Li.joined(ts, ws)) == and_more(links_of(ts), ws) : +List<B.Row>}

def links_app(ts, ws, g, n):
  %Equal.sym(+List<B.Row>, G.no_rows(Li.joined(ts, ws)), and_more(G.no_rows(ts), ws), rows_app(ts, ws)) :
    {G.wire(Li.joined(ts, ws), 0n, Li.joined(ts, ws), _) == and_more(links_of(ts), ws) : +List<B.Row>}
  wire_app(ts, 0n, G.no_rows(ts), ts, ws, rows_even(ts), (%Equal.sym(Nat, Nat.add(G.tlen(ts), 0n), G.tlen(ts), A.add_zero(G.tlen(ts))) : M.Yes(Nat.is_le(_, G.tlen(ts))); A.le_refl(G.tlen(ts))), g, n)

# ---- What has power to begin with ----

def self_or(+c: Bool, b: Bool) -> M.Yes(Li.imp(c || False{}, c || b)):
  match c:
    case True{}:
      {==}
    case False{}:
      {==}

def first_app(ts: +List<G.Tile>, +k: Nat, +ns: +List<Nat>, +own: +List<Nat>, +rs: +List<B.Row>, +ws: +List<G.Tile>) ->
    M.Yes(Li.fewer(G.lit_first(ts, k, ns, Nil{}, rs), G.lit_first(Li.joined(ts, ws), k, ns, own, and_more(rs, ws)))):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +c = B.has_nat(ns, k) && Nat.is_lt(B.rlen(B.row_at(rs, k)), G.slots(G.block_of(t)))
      +big = and_more(rs, ws)
      Li.both(Li.imp(c || False{}, (B.has_nat(ns, k) && Nat.is_lt(B.rlen(B.row_at(big, k)), G.slots(G.block_of(t)))) || B.has_nat(own, k)),
        Li.fewer(G.lit_first(r, 1n+k, ns, Nil{}, rs), G.lit_first(Li.joined(r, ws), 1n+k, ns, own, big)),
        (%Equal.sym(+List<Nat>, B.row_at(big, k), B.row_at(rs, k), row_app(rs, ws, k)) :
          M.Yes(Li.imp(c || False{}, (B.has_nat(ns, k) && Nat.is_lt(B.rlen(_), G.slots(G.block_of(t)))) || B.has_nat(own, k)));
         self_or(c, B.has_nat(own, k))),
        first_app(r, 1n+k, ns, own, rs, ws))

def first_fits(ts: +List<G.Tile>, +k: Nat, +ns: +List<Nat>, +own: +List<Nat>, +rs: +List<B.Row>) -> M.Yes(Li.fits(G.lit_first(ts, k, ns, own, rs), ts)):
  match ts:
    case Nil{}:
      {==}
    case Con{t, r}:
      first_fits(r, 1n+k, ns, own, rs)

def members_app(ts: +List<G.Tile>, +ws: +List<G.Tile>) -> M.Yes(Nat.is_le(G.members(ts), G.members(Li.joined(ts, ws)))):
  match ts:
    case Nil{}:
      A.zero_le(G.members(ws))
    case Con{+t, +r}:
      A.add_le_add_l(M.ones(G.has_power(G.block_of(t))), G.members(r), G.members(Li.joined(r, ws)), members_app(r, ws))

def or_right(a: Bool, -b: Bool, h: M.Yes(b)) -> M.Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      h

def all_wider(xs: +List<Nat>, +y: Nat, +ys: +List<Nat>, +h: M.Yes(Li.has_all(xs, ys))) -> M.Yes(Li.has_all(xs, y <> ys)):
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      Li.both(B.has_nat(y <> ys, x), Li.has_all(r, y <> ys), or_right(Nat.is_eq(y, x), B.has_nat(ys, x), M.left(B.has_nat(ys, x), Li.has_all(r, ys), h)),
        all_wider(r, y, ys, M.right(B.has_nat(ys, x), Li.has_all(r, ys), h)))

def all_self(xs: +List<Nat>) -> M.Yes(Li.has_all(xs, xs)):
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      Li.both(B.has_nat(x <> r, x), Li.has_all(r, x <> r), (%Equal.sym(Bool, Nat.is_eq(x, x), True{}, A.is_eq_refl(x)) : M.Yes(_ || B.has_nat(r, x)); {==}), all_wider(r, x, r, all_self(r)))

def rows_in_app(rs: +List<B.Row>, +ws: +List<G.Tile>) -> M.Yes(Li.rows_in(rs, and_more(rs, ws))):
  match rs:
    case Nil{}:
      {==}
    case Con{B.Row{+xs}, +r}:
      Li.both(Li.has_all(xs, xs), Li.rows_in(r, and_more(r, ws)), all_self(xs), rows_in_app(r, ws))

# ---- The blocks around the print ----

# Each block that needs power, counted from k, has its own.
def owned(ws: +List<G.Tile>, +k: Nat, +own: +List<Nat>) -> Bool:
  match ws:
    case Nil{}:
      True{}
    case Con{t, r}:
      Bool.and(Li.imp(Li.needs(t), B.has_nat(own, k)), owned(r, 1n+k, own))

def or_later(+u: Bool, +o: Bool, a: Bool, h: M.Yes(Li.imp(u, o))) -> M.Yes(Li.imp(u, a || o)):
  match u a:
    case False{} _:
      {==}
    case True{} True{}:
      {==}
    case True{} False{}:
      h

def owned_lit(ws: +List<G.Tile>, +k: Nat, +ns: +List<Nat>, +own: +List<Nat>, +rs: +List<B.Row>, +o: M.Yes(owned(ws, k, own))) -> M.Yes(Li.all_lit(ws, G.lit_first(ws, k, ns, own, rs))):
  match ws:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +u = Li.needs(t)
      +a = B.has_nat(ns, k) && Nat.is_lt(B.rlen(B.row_at(rs, k)), G.slots(G.block_of(t)))
      Li.both(Li.imp(u, a || B.has_nat(own, k)), Li.all_lit(r, G.lit_first(r, 1n+k, ns, own, rs)), or_later(u, B.has_nat(own, k), a, M.left(Li.imp(u, B.has_nat(own, k)), owned(r, 1n+k, own), o)),
        owned_lit(r, 1n+k, ns, own, rs, M.right(Li.imp(u, B.has_nat(own, k)), owned(r, 1n+k, own), o)))

# ts by what is on in the end, ws by what was on from the start.
def both_lit(ts: +List<G.Tile>, +ws: +List<G.Tile>, +k: Nat, +ns: +List<Nat>, +own: +List<Nat>, +rs: +List<B.Row>, on: +List<Bool>, +h: M.Yes(Li.all_lit(ts, on)),
  +f: M.Yes(Li.fewer(G.lit_first(Li.joined(ts, ws), k, ns, own, rs), on)), +o: M.Yes(owned(ws, Nat.add(G.tlen(ts), k), own))) -> M.Yes(Li.all_lit(Li.joined(ts, ws), on)):
  match ts on:
    case Nil{} v:
      Li.all_more(ws, G.lit_first(ws, k, ns, own, rs), v, f, owned_lit(ws, k, ns, own, rs, o))
    case Con{t, r} Nil{}:
      Empty.absurd(M.Yes(Li.all_lit(Li.joined(t <> r, ws), Nil{})), M.clash(f))
    case Con{+t, +r} Con{+v, +vs}:
      +u = Li.needs(t)
      +a = (B.has_nat(ns, k) && Nat.is_lt(B.rlen(B.row_at(rs, k)), G.slots(G.block_of(t)))) || B.has_nat(own, k)
      Li.both(Li.imp(u, v), Li.all_lit(Li.joined(r, ws), vs), M.left(Li.imp(u, v), Li.all_lit(r, vs), h),
        both_lit(r, ws, 1n+k, ns, own, rs, vs, M.right(Li.imp(u, v), Li.all_lit(r, vs), h), M.right(Li.imp(a, v), Li.fewer(G.lit_first(Li.joined(r, ws), 1n+k, ns, own, rs), vs), f),
          (%Equal.sym(Nat, Nat.add(G.tlen(r), 1n+k), 1n+Nat.add(G.tlen(r), k), A.add_succ(G.tlen(r), k)) : M.Yes(owned(ws, _, own)); o)))

def app_nil(ts: +List<G.Tile>) -> {Li.joined(ts, Nil{}) == ts : +List<G.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      Equal.cong(+List<G.Tile>, +List<G.Tile>, z => t <> z, Li.joined(r, Nil{}), r, app_nil(r))

# What has power keeps it.
def stays_on(+ps: +List<G.Tile>, +n: Nat, +rs: +List<B.Row>, +on: +List<Bool>, +f: M.Yes(Li.fits(on, ps))) -> M.Yes(Li.fewer(on, G.spread(n, ps, rs, on))):
  %app_nil(ps) : M.Yes(Li.fewer(on, G.spread(n, _, rs, on)))
  Li.spread_keeps(n, ps, Nil{}, rs, on, on, f, Li.fewer_self(on))

# ---- The law ----

# With the links rs every block of the print that needs power has it, from the grid
# at gs. A node that the grid is linked to needs a free slot for that.
def lit_with(+ts: +List<G.Tile>, +gs: +List<Game.Link>, +rs: +List<B.Row>) -> Bool:
  Li.all_lit(ts, G.spread(G.members(ts), ts, rs, G.lit_first(ts, 0n, G.grid_nodes(gs, ts), Nil{}, rs)))

law all_powered:
  for +ts: +List<G.Tile>
  for +gs: +List<Game.Link>
  for +ws: +List<G.Tile>
  for +own: +List<Nat>
  for +h: M.Yes(lit_with(ts, gs, links_of(ts)))
  for +g: M.Yes(lands(ts, ts))
  for +n: M.Yes(nodeless(ws))
  for +o: M.Yes(owned(ws, G.tlen(ts), own))
  M.Yes(Li.all_lit(Li.joined(ts, ws), G.power(Li.joined(ts, ws), G.grid_nodes(gs, ts), own)))

def all_powered(ts, gs, ws, own, h, g, n, o):
  +ps = Li.joined(ts, ws)
  +ns = G.grid_nodes(gs, ts)
  +rs = links_of(ts)
  +big = and_more(rs, ws)
  +a = G.lit_first(ts, 0n, ns, Nil{}, rs)
  +b = G.lit_first(ps, 0n, ns, own, big)
  +end = G.spread(G.members(ps), ps, big, b)
  %Equal.sym(+List<B.Row>, links_of(ps), big, links_app(ts, ws, g, n)) : M.Yes(Li.all_lit(ps, G.spread(G.members(ps), ps, _, G.lit_first(ps, 0n, ns, own, _))))
  both_lit(ts, ws, 0n, ns, own, big, end,
    Li.lit_more(G.members(ts), G.members(ps), ts, ws, rs, big, a, b, members_app(ts, ws), first_fits(ts, 0n, ns, Nil{}, rs), first_app(ts, 0n, ns, own, rs, ws), rows_in_app(rs, ws), h),
    stays_on(ps, G.members(ps), big, b, first_fits(ps, 0n, ns, own, big)),
    (%Equal.sym(Nat, Nat.add(G.tlen(ts), 0n), G.tlen(ts), A.add_zero(G.tlen(ts))) : M.Yes(owned(ws, _, own)); o))
