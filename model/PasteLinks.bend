import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Home.bend as H
import ./Law.bend as L
import ./Machine.bend as M
import ./PastePower.bend as Po
import ./PasteSame.bend as Sa
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Rule.bend as Rule

# Two prints that differ only in the power links of their nodes, `plains` equal:
#
# - all_lit: if every smelter and every linked bridge end has power in both, one
#   works exactly if the other does.
# - more_links: it is enough to know that of the first, if the second has all its
#   links and the node that takes the grid still has a slot.
#
# So for such a print the links that the game adds are a free choice.

def plain(t: B.Tile) -> B.Tile:
  match t:
    case B.Tile{b, x, y, rot, item, to, links}:
      B.Tile{b, x, y, rot, item, to, Nil{}}

def plains(ts: +List<B.Tile>) -> +List<B.Tile>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{t, r}:
      plain(t) <> plains(r)

def plain_spot(s: Maybe<&2, B.Spot>) -> Maybe<&2, B.Spot>:
  match s:
    case None{}:
      None{}
    case Some{B.Spot{k, t}}:
      Some{B.Spot{k, plain(t)}}

def covers_plain(t: B.Tile, +x: Nat, +y: Nat) -> {B.covers(t, x, y) == B.covers(plain(t), x, y) : Bool}:
  match t:
    case B.Tile{b, tx, ty, rot, item, to, links}:
      {==}

def hit_plain(yes: Bool, k: Nat, t: B.Tile, -f: Maybe<&2, B.Spot>, -g: Maybe<&2, B.Spot>, h: {plain_spot(f) == g : Maybe<&2, B.Spot>}) ->
    {plain_spot(B.hit(yes, k, t, u => f)) == B.hit(yes, k, plain(t), u => g) : Maybe<&2, B.Spot>}:
  match yes:
    case True{}:
      {==}
    case False{}:
      h

def find_plain(ts: +List<B.Tile>, +k: Nat, +x: Nat, +y: Nat) -> {plain_spot(B.find(ts, k, x, y)) == B.find(plains(ts), k, x, y) : Maybe<&2, B.Spot>}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %covers_plain(t, x, y) : {plain_spot(B.find(t <> r, k, x, y)) == B.hit(_, k, plain(t), u => B.find(plains(r), 1n+k, x, y)) : Maybe<&2, B.Spot>}
      hit_plain(B.covers(t, x, y), k, t, B.find(r, 1n+k, x, y), B.find(plains(r), 1n+k, x, y), find_plain(r, 1n+k, x, y))

def link_hit_plain(s: Maybe<&2, B.Spot>, +b: B.Block, +x: Nat, +y: Nat, +tx: Nat, +ty: Nat) ->
    {B.link_hit(s, b, x, y, tx, ty) == B.link_hit(plain_spot(s), b, x, y, tx, ty) : Maybe<&2, B.Way>}:
  match s:
    case None{}:
      {==}
    case Some{B.Spot{k, B.Tile{qb, qx, qy, qrot, qitem, qto, qlinks}}}:
      {==}

def way_plain(+ps: +List<B.Tile>, t: B.Tile) -> {B.link_way(ps, t) == B.link_way(plains(ps), plain(t)) : Maybe<&2, B.Way>}:
  match t:
    case B.Tile{+b, +x, +y, rot, item, to, links}:
      match to:
        case None{}:
          {==}
        case Some{Game.Link{+tx, +ty}}:
          %find_plain(ps, 0n, tx, ty) : {B.link_hit(B.find(ps, 0n, tx, ty), b, x, y, tx, ty) == B.link_hit(_, b, x, y, tx, ty) : Maybe<&2, B.Way>}
          link_hit_plain(B.find(ps, 0n, tx, ty), b, x, y, tx, ty)

def ways_plain(qs: +List<B.Tile>, +ps: +List<B.Tile>) -> {H.ways(qs, ps) == H.ways(plains(qs), plains(ps)) : +List<Maybe<&2, B.Way>>}:
  match qs:
    case Nil{}:
      {==}
    case Con{+q, +r}:
      %ways_plain(r, ps) : {H.ways(q <> r, ps) == B.link_way(plains(ps), plain(q)) <> _ : +List<Maybe<&2, B.Way>>}
      %way_plain(ps, q) : {H.ways(q <> r, ps) == _ <> H.ways(r, ps) : +List<Maybe<&2, B.Way>>}
      {==}

def skels_plain(ts: +List<B.Tile>) -> {H.skels(ts) == H.skels(plains(ts)) : +List<B.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+b, +x, +y, +rot, +item, +to, links}, +r}:
      %skels_plain(r) : {H.skels(B.Tile{b, x, y, rot, item, to, Nil{}} <> r) == H.skel(B.Tile{b, x, y, rot, item, to, Nil{}}) <> _ : +List<B.Tile>}
      {==}

def shift_plain(ts: +List<B.Tile>) -> {plains(B.shift(ts)) == B.shift(plains(ts)) : +List<B.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+b, +x, +y, +rot, +item, +to, links}, +r}:
      %shift_plain(r) : {plains(B.shift(B.Tile{b, x, y, rot, item, to, links} <> r)) == plain(B.shift_one(B.Tile{b, x, y, rot, item, to, links})) <> _ : +List<B.Tile>}
      {==}

def append_plain(as: +List<B.Tile>, +bs: +List<B.Tile>) -> {plains(List.append(&2, B.Tile, as, bs)) == List.append(&2, B.Tile, plains(as), plains(bs)) : +List<B.Tile>}:
  match as:
    case Nil{}:
      {==}
    case Con{+a, +r}:
      %append_plain(r, bs) : {plains(List.append(&2, B.Tile, a <> r, bs)) == plain(a) <> _ : +List<B.Tile>}
      {==}

# ---- Only the links differ ----

def Plain_same(+us: +List<B.Tile>, +vs: +List<B.Tile>) -> Data:
  {plains(us) == plains(vs) : +List<B.Tile>}

def same_skels(+us: +List<B.Tile>, +vs: +List<B.Tile>, +e: Plain_same(us, vs)) -> {H.skels(us) == H.skels(vs) : +List<B.Tile>}:
  %Equal.sym(+List<B.Tile>, H.skels(us), H.skels(plains(us)), skels_plain(us)) : {_ == H.skels(vs) : +List<B.Tile>}
  %Equal.sym(+List<B.Tile>, H.skels(vs), H.skels(plains(vs)), skels_plain(vs)) : {H.skels(plains(us)) == _ : +List<B.Tile>}
  %e : {H.skels(plains(us)) == H.skels(_) : +List<B.Tile>}
  {==}

def plain_stand(+us: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>) ->
    {plains(H.standing(us, ins, outs)) == List.append(&2, B.Tile, B.shift(plains(us)), plains(H.around(H.skels(B.shift(us)), ins, outs))) : +List<B.Tile>}:
  %shift_plain(us) : {plains(H.standing(us, ins, outs)) == List.append(&2, B.Tile, _, plains(H.around(H.skels(B.shift(us)), ins, outs))) : +List<B.Tile>}
  append_plain(B.shift(us), H.around(H.skels(B.shift(us)), ins, outs))

def same_stand(+us: +List<B.Tile>, +vs: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +e: Plain_same(us, vs)) ->
    {plains(H.standing(us, ins, outs)) == plains(H.standing(vs, ins, outs)) : +List<B.Tile>}:
  %Equal.sym(+List<B.Tile>, plains(H.standing(us, ins, outs)), List.append(&2, B.Tile, B.shift(plains(us)), plains(H.around(H.skels(B.shift(us)), ins, outs))), plain_stand(us, ins, outs)) :
    {_ == plains(H.standing(vs, ins, outs)) : +List<B.Tile>}
  %Equal.sym(+List<B.Tile>, plains(H.standing(vs, ins, outs)), List.append(&2, B.Tile, B.shift(plains(vs)), plains(H.around(H.skels(B.shift(vs)), ins, outs))), plain_stand(vs, ins, outs)) :
    {List.append(&2, B.Tile, B.shift(plains(us)), plains(H.around(H.skels(B.shift(us)), ins, outs))) == _ : +List<B.Tile>}
  %e : {List.append(&2, B.Tile, B.shift(plains(us)), plains(H.around(H.skels(B.shift(us)), ins, outs))) ==
    List.append(&2, B.Tile, B.shift(_), plains(H.around(H.skels(B.shift(vs)), ins, outs))) : +List<B.Tile>}
  %H.skels_shift(us, vs, same_skels(us, vs, e)) : {List.append(&2, B.Tile, B.shift(plains(us)), plains(H.around(H.skels(B.shift(us)), ins, outs))) ==
    List.append(&2, B.Tile, B.shift(plains(us)), plains(H.around(_, ins, outs))) : +List<B.Tile>}
  {==}

def same_ways(+us: +List<B.Tile>, +vs: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +e: Plain_same(us, vs)) ->
    {H.ways(H.standing(us, ins, outs), H.standing(us, ins, outs)) == H.ways(H.standing(vs, ins, outs), H.standing(vs, ins, outs)) : +List<Maybe<&2, B.Way>>}:
  +p = H.standing(us, ins, outs)
  +q = H.standing(vs, ins, outs)
  %Equal.sym(+List<Maybe<&2, B.Way>>, H.ways(p, p), H.ways(plains(p), plains(p)), ways_plain(p, p)) : {_ == H.ways(q, q) : +List<Maybe<&2, B.Way>>}
  %Equal.sym(+List<Maybe<&2, B.Way>>, H.ways(q, q), H.ways(plains(q), plains(q)), ways_plain(q, q)) : {H.ways(plains(p), plains(p)) == _ : +List<Maybe<&2, B.Way>>}
  %same_stand(us, vs, ins, outs, e) : {H.ways(plains(p), plains(p)) == H.ways(_, _) : +List<Maybe<&2, B.Way>>}
  {==}

# ---- Every block that uses power has it ----

def lit_in(+us: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +gs: +List<Game.Link>, +rs: +List<B.Row>) -> Bool:
  +ps = H.standing(us, ins, outs)
  +sk = H.skels(B.shift(us))
  Po.full(Sa.all_of(sk, ins, outs), H.ways(ps, ps), 0n, Sa.lit(sk, ins, outs, gs, rs))

def All_lit(+us: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +gs: +List<Game.Link>) -> Data:
  M.Yes(lit_in(us, ins, outs, gs, H.wires(H.standing(us, ins, outs))))

def alike_lit(+us: +List<B.Tile>, +vs: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +gs: +List<Game.Link>,
  +e: Plain_same(us, vs), +f: All_lit(us, ins, outs, gs), +g: All_lit(vs, ins, outs, gs)) -> Sa.Alike(us, vs, ins, outs, gs):
  +p = H.standing(us, ins, outs)
  +q = H.standing(vs, ins, outs)
  +su = H.skels(B.shift(us))
  +sv = H.skels(B.shift(vs))
  +way = {same_ways(us, vs, ins, outs, e) : {H.ways(p, p) == H.ways(q, q) : +List<Maybe<&2, B.Way>>}}
  +sh = {H.skels_shift(us, vs, same_skels(us, vs, e)) : {su == sv : +List<B.Tile>}}
  +g2 = {(%Equal.sym(+List<B.Tile>, su, sv, sh) : M.Yes(Po.full(Sa.all_of(_, ins, outs), H.ways(p, p), 0n, Sa.lit(_, ins, outs, gs, H.wires(q))))
    %Equal.sym(+List<Maybe<&2, B.Way>>, H.ways(p, p), H.ways(q, q), way) : M.Yes(Po.full(Sa.all_of(sv, ins, outs), _, 0n, Sa.lit(sv, ins, outs, gs, H.wires(q))))
    g) : M.Yes(Po.full(Sa.all_of(su, ins, outs), H.ways(p, p), 0n, Sa.lit(su, ins, outs, gs, H.wires(q))))}
  (way,
   (%way : {Sa.users_lit(us, ins, outs, gs) == Sa.served(Sa.all_of(sv, ins, outs), _, 0n, Sa.lit(sv, ins, outs, gs, H.wires(q))) : +List<Bool>}
    %sh : {Sa.users_lit(us, ins, outs, gs) == Sa.served(Sa.all_of(_, ins, outs), H.ways(p, p), 0n, Sa.lit(_, ins, outs, gs, H.wires(q))) : +List<Bool>}
    Po.full_same(Sa.all_of(su, ins, outs), H.ways(p, p), 0n, Sa.lit(su, ins, outs, gs, H.wires(p)), Sa.lit(su, ins, outs, gs, H.wires(q)), f, g2)))

law all_lit:
  for +q: Rate.Request
  for +n: Nat
  for +w: Nat
  for +h: Nat
  for +us: +List<B.Tile>
  for +vs: +List<B.Tile>
  for +ins: +List<P.Inlet>
  for +outs: +List<P.Outlet>
  for +gs: +List<Game.Link>
  for +e: Plain_same(us, vs)
  for f: @+rs:+List<Rate.Rate> -> All_lit(us, L.refit(ins, rs), outs, gs)
  for g: @+rs:+List<Rate.Rate> -> All_lit(vs, L.refit(ins, rs), outs, gs)
  for k: Rule.works(q, H.mk(w, h, us, ins, outs, gs), n)
  Rule.works(q, H.mk(w, h, vs, ins, outs, gs), n)

def all_lit(q, n, w, h, us, vs, ins, outs, gs, e, f, g, k):
  Sa.works_powered(q, n, w, h, us, vs, ins, outs, gs, same_skels(us, vs, e),
    +rs => alike_lit(us, vs, L.refit(ins, rs), outs, gs, e, f(rs), g(rs)), k)

# ---- More links ----

# What has power before any link: the grid's nodes, if they have a slot free.
def first_lit(+us: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +gs: +List<Game.Link>, +rs: +List<B.Row>) -> +List<Bool>:
  +sk = H.skels(B.shift(us))
  B.lit_first(Sa.all_of(sk, ins, outs), 0n, B.grid_nodes(gs, sk), B.grid_of(H.leads_in(sk, ins)), rs)

# vs has every link of us, and each node that takes the grid can still take it.
def More(+us: +List<B.Tile>, +vs: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +gs: +List<Game.Link>) -> Data:
  +rs = H.wires(H.standing(us, ins, outs))
  +ss = H.wires(H.standing(vs, ins, outs))
  M.Yes(Bool.and(Po.rows_in(rs, ss), Po.fewer(first_lit(us, ins, outs, gs, rs), first_lit(us, ins, outs, gs, ss))))

def lit_more(+us: +List<B.Tile>, +vs: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +gs: +List<Game.Link>,
  +e: Plain_same(us, vs), +m: More(us, vs, ins, outs, gs), +f: All_lit(us, ins, outs, gs)) -> All_lit(vs, ins, outs, gs):
  +p = H.standing(us, ins, outs)
  +q = H.standing(vs, ins, outs)
  +rs = H.wires(p)
  +ss = H.wires(q)
  +su = H.skels(B.shift(us))
  +ps = Sa.all_of(su, ins, outs)
  +a = first_lit(us, ins, outs, gs, rs)
  +b = first_lit(us, ins, outs, gs, ss)
  %H.skels_shift(us, vs, same_skels(us, vs, e)) : M.Yes(Po.full(Sa.all_of(_, ins, outs), H.ways(q, q), 0n, Sa.lit(_, ins, outs, gs, ss)))
  %same_ways(us, vs, ins, outs, e) : M.Yes(Po.full(ps, _, 0n, Sa.lit(su, ins, outs, gs, ss)))
  Po.full_more(ps, H.ways(p, p), 0n, Sa.lit(su, ins, outs, gs, rs), Sa.lit(su, ins, outs, gs, ss),
    Po.spread_more(B.members(ps), ps, rs, ss, a, b, M.right(Po.rows_in(rs, ss), Po.fewer(a, b), m), M.left(Po.rows_in(rs, ss), Po.fewer(a, b), m)), f)

law more_links:
  for +q: Rate.Request
  for +n: Nat
  for +w: Nat
  for +h: Nat
  for +us: +List<B.Tile>
  for +vs: +List<B.Tile>
  for +ins: +List<P.Inlet>
  for +outs: +List<P.Outlet>
  for +gs: +List<Game.Link>
  for +e: Plain_same(us, vs)
  for f: @+rs:+List<Rate.Rate> -> All_lit(us, L.refit(ins, rs), outs, gs)
  for m: @+rs:+List<Rate.Rate> -> More(us, vs, L.refit(ins, rs), outs, gs)
  for k: Rule.works(q, H.mk(w, h, us, ins, outs, gs), n)
  Rule.works(q, H.mk(w, h, vs, ins, outs, gs), n)

def alike_more(+us: +List<B.Tile>, +vs: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +gs: +List<Game.Link>,
  +e: Plain_same(us, vs), +f: All_lit(us, ins, outs, gs), +m: More(us, vs, ins, outs, gs)) -> Sa.Alike(us, vs, ins, outs, gs):
  alike_lit(us, vs, ins, outs, gs, e, f, lit_more(us, vs, ins, outs, gs, e, m, f))

def more_links(q, n, w, h, us, vs, ins, outs, gs, e, f, m, k):
  Sa.works_powered(q, n, w, h, us, vs, ins, outs, gs, same_skels(us, vs, e),
    +rs => alike_more(us, vs, L.refit(ins, rs), outs, gs, e, f(rs), m(rs)), k)
