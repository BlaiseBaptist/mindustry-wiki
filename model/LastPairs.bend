import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./LastCanon.bend as K
import ./LastLoose.bend as Z
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# The linked pairs of a print, block by block: how to see that two prints have the same ones without working out where a link leads.

def Yes(b: Bool) -> Data:
  M.Yes(b)

# ---- The blocks outside are no bridges when no inlet enters one ----

def bare(ts: +List<B.Tile>) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{t, r}:
      Bool.not(K.bridges(B.block_of(t))) && bare(r)

def bare_cat(a: +List<B.Tile>, +b: +List<B.Tile>, +x: Yes(bare(a)), +y: Yes(bare(b))) -> Yes(bare(Z.cat(a, b))):
  match a:
    case Nil{}:
      y
    case Con{+t, +r}:
      +n = {Bool.not(K.bridges(B.block_of(t))) : Bool}
      M.joined(n, bare(Z.cat(r, b)), M.left(n, bare(r), x), bare_cat(r, b, M.right(n, bare(r), x), y))

def outside_bare(b: B.Block, at: Game.Link, r: Game.Rot, to: Maybe<&2, Game.Link>) -> {B.block_of(B.outside(b, at, r, to)) == b : B.Block}:
  match at:
    case Game.Link{x, y}:
      {==}

def plain_entry(e: B.Entry) -> Bool:
  match e:
    case B.Direct{}:
      True{}
    case B.Pushed{b}:
      Bool.not(K.bridges(b))
    case B.Beamed{b}:
      False{}

def belt_plain(a: Bool, +b: B.Block, +h: Yes(Bool.not(K.bridges(b)))) -> Yes(plain_entry(B.belt_entry(a, b))):
  match a:
    case True{}:
      {==}
    case False{}:
      h

def kind_plain(s: Maybe<&2, B.Spot>, +from: Game.Rot, +rate: Rate.Rate, +h: Yes(Z.dry_spot(s))) -> Yes(plain_entry(B.entry_kind(s, from, rate))):
  match s:
    case None{}:
      {==}
    case Some{B.Spot{+k, B.Tile{b, +x, +y, +r, +i, +to, +ls}}}:
      match b:
        case B.Smelter{}:
          {==}
        case B.Node{}:
          {==}
        case B.Conveyor{}:
          belt_plain(P.same_rot(r, B.back(from)), B.Conveyor{}, {==})
        case B.Titanium{}:
          belt_plain(P.same_rot(r, B.back(from)), B.Titanium{}, {==})
        case B.Armored{}:
          belt_plain(P.same_rot(r, B.back(from)), B.Armored{}, {==})
        case B.Plastanium{}:
          {==}
        case B.Junction{}:
          {==}
        case B.Bridge{}:
          Empty.absurd(Yes(plain_entry(B.entry_kind(Some{B.Spot{k, B.Tile{B.Bridge{}, x, y, r, i, to, ls}}}, from, rate))), M.clash(h))
        case B.Phase{}:
          Empty.absurd(Yes(plain_entry(B.entry_kind(Some{B.Spot{k, B.Tile{B.Phase{}, x, y, r, i, to, ls}}}, from, rate))), M.clash(h))
        case B.Sorter{}:
          {==}
        case B.Inverted{}:
          {==}
        case B.Router{}:
          {==}
        case B.Distributor{}:
          {==}
        case B.Overflow{}:
          {==}
        case B.Underflow{}:
          {==}
        case B.Unloader{}:
          {==}
        case B.Driver{}:
          {==}
        case B.Void{}:
          {==}

def join_bare(e: B.Entry, +s: Maybe<&2, B.Spot>, +k: Nat, +x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +rate: Rate.Rate, rest: B.Leads, +p: Yes(plain_entry(e)), +h: Yes(bare(B.extra_of(rest)))) ->
    Yes(bare(B.extra_of(B.join(B.led(e, s, k, x, y, from, item, rate), k, rest)))):
  match e rest:
    case B.Direct{} B.Leads{es, ls, gs}:
      h
    case B.Pushed{+b} B.Leads{+es, ls, gs}:
      M.joined(Bool.not(K.bridges(B.block_of(B.outside(b, B.ahead(x, y, from, 1n), B.back(from), None{})))), bare(es),
        {%Equal.sym(B.Block, B.block_of(B.outside(b, B.ahead(x, y, from, 1n), B.back(from), None{})), b, outside_bare(b, B.ahead(x, y, from, 1n), B.back(from), None{})) : Yes(Bool.not(K.bridges(_)))
          p : Yes(Bool.not(K.bridges(B.block_of(B.outside(b, B.ahead(x, y, from, 1n), B.back(from), None{})))))}, h)
    case B.Beamed{b} B.Leads{es, ls, gs}:
      Empty.absurd(Yes(bare(B.extra_of(B.join(B.led(B.Beamed{b}, s, k, x, y, from, item, rate), k, B.Leads{es, ls, gs})))), M.clash(p))

def leads_bare(ins: +List<P.Inlet>, +ts: +List<B.Tile>, +k: Nat, +h: Yes(Z.dry(ins, ts))) -> Yes(bare(B.extra_of(B.leads(ins, ts, k)))):
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +rate}, +r}:
      +s = {B.find(ts, 0n, 4n+x, 4n+y) : Maybe<&2, B.Spot>}
      +e = {B.entry_kind(s, from, rate) : B.Entry}
      +k2 = {B.next(B.led(e, s, k, 4n+x, 4n+y, from, item, rate), k) : Nat}
      join_bare(e, s, k, 4n+x, 4n+y, from, item, rate, B.leads(r, ts, k2), kind_plain(s, from, rate, M.left(Z.dry_spot(s), Z.dry(r, ts), h)), leads_bare(r, ts, k2, M.right(Z.dry_spot(s), Z.dry(r, ts), h)))

def out_bare(+b: B.Block, +at: Game.Link, +d: Game.Rot, +ts: +List<B.Tile>, +h: Yes(Bool.not(K.bridges(b))), +r: Yes(bare(ts))) -> Yes(bare(B.outside(b, at, d, None{}) <> ts)):
  M.joined(Bool.not(K.bridges(B.block_of(B.outside(b, at, d, None{})))), bare(ts), {%Equal.sym(B.Block, B.block_of(B.outside(b, at, d, None{})), b, outside_bare(b, at, d, None{})) : Yes(Bool.not(K.bridges(_)))
    h : Yes(Bool.not(K.bridges(B.block_of(B.outside(b, at, d, None{})))))}, r)

def drain_extra_bare(e: Bool, +x: Nat, +y: Nat, +d: Game.Rot, r: B.Drains, +h: Yes(bare(B.drain_extra(r)))) -> Yes(bare(B.drain_extra(B.drain(e, x, y, d, r)))):
  match e r:
    case True{} B.Drains{es, vs}:
      h
    case False{} B.Drains{+es, vs}:
      out_bare(B.Conveyor{}, B.ahead(x, y, d, 1n), d, es, {==}, h)

def drain_void_bare(e: Bool, +x: Nat, +y: Nat, +d: Game.Rot, r: B.Drains, +h: Yes(bare(B.voids_of(r)))) -> Yes(bare(B.voids_of(B.drain(e, x, y, d, r)))):
  match e r:
    case True{} B.Drains{es, +vs}:
      out_bare(B.Void{}, B.ahead(x, y, d, 1n), d, vs, {==}, h)
    case False{} B.Drains{es, +vs}:
      out_bare(B.Void{}, B.ahead(x, y, d, 2n), d, vs, {==}, h)

def extras_bare(outs: +List<P.Outlet>, +ts: +List<B.Tile>) -> Yes(bare(B.drain_extra(B.drains(outs, ts)))):
  match outs:
    case Nil{}:
      {==}
    case Con{P.Outlet{+x, +y, +d}, +r}:
      drain_extra_bare(B.faces_out(B.find(ts, 0n, 4n+x, 4n+y), d), 4n+x, 4n+y, d, B.drains(r, ts), extras_bare(r, ts))

def voids_bare(outs: +List<P.Outlet>, +ts: +List<B.Tile>) -> Yes(bare(B.voids_of(B.drains(outs, ts)))):
  match outs:
    case Nil{}:
      {==}
    case Con{P.Outlet{+x, +y, +d}, +r}:
      drain_void_bare(B.faces_out(B.find(ts, 0n, 4n+x, 4n+y), d), 4n+x, 4n+y, d, B.drains(r, ts), voids_bare(r, ts))

def backs_bare(ls: +List<B.Lead>) -> Yes(bare(B.backs(ls))):
  match ls:
    case Nil{}:
      {==}
    case Con{B.Lead{item, entry, +at, +dir, rate}, +r}:
      out_bare(B.Conveyor{}, at, dir, B.backs(r), {==}, backs_bare(r))

# The belts outside a print with the tiles ts, at their places on the site.
def tail_of(+ts: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>) -> +List<B.Tile>:
  Z.outer(B.leads(ins, ts, B.tlen(ts)), B.drains(outs, ts))

def tail_bare(+ts: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +h: Yes(Z.dry(ins, ts))) -> Yes(bare(tail_of(ts, ins, outs))):
  +ld = {B.leads(ins, ts, B.tlen(ts)) : B.Leads}
  +dr = {B.drains(outs, ts) : B.Drains}
  +v = {B.voids_of(dr) : +List<B.Tile>}
  +b = {B.backs(B.grouped(B.leads_of(ld))) : +List<B.Tile>}
  bare_cat(B.extra_of(ld), Z.cat(B.drain_extra(dr), Z.cat(b, v)), leads_bare(ins, ts, B.tlen(ts), h),
    bare_cat(B.drain_extra(dr), Z.cat(b, v), extras_bare(outs, ts), bare_cat(b, v, backs_bare(B.grouped(B.leads_of(ld))), voids_bare(outs, ts))))

# ---- One link ----

def apart_by(+b: B.Block, +x: Nat, +y: Nat, t: B.Tile) -> Bool:
  match t:
    case B.Tile{q, qx, qy, r, i, to, ls}:
      B.same_span(b, q) && B.points_at(to, x, y)

# Two lists of tiles with the same blocks at the same places, in which the same bridges point at x, y.
def Alike(ps: +List<B.Tile>, qs: +List<B.Tile>, +b: B.Block, +x: Nat, +y: Nat) -> Data:
  match ps qs:
    case Nil{} Nil{}:
      Unit
    case Con{+t, r} Con{+u, s}:
      M.Both({Z.cut(t) == Z.cut(u) : B.Tile}, M.Both({apart_by(b, x, y, t) == apart_by(b, x, y, u) : Bool}, Alike(r, s, b, x, y)))
    case Nil{} Con{u, s}:
      Empty
    case Con{t, r} Nil{}:
      Empty

def alike_self(ps: +List<B.Tile>, +b: B.Block, +x: Nat, +y: Nat) -> Alike(ps, ps, b, x, y):
  match ps:
    case Nil{}:
      Unit{}
    case Con{+t, +r}:
      ({==}, ({==}, alike_self(r, b, x, y)))

# link_hit with the way back given.
def hit_with(s: Maybe<&2, B.Spot>, +b: B.Block, +x: Nat, +y: Nat, +tx: Nat, +ty: Nat, +back: Bool) -> Maybe<&2, B.Way>:
  match s:
    case None{}:
      None{}
    case Some{B.Spot{k, B.Tile{+qb, +qx, +qy, r, i, to, ls}}}:
      B.way_or(B.same_span(b, qb) && (Nat.is_eq(qx, tx) && (Nat.is_eq(qy, ty) &&
        ((Nat.is_eq(x, tx) || Nat.is_eq(y, ty)) && (Nat.is_le(B.dist(x, tx), B.reach(b)) &&
        (Nat.is_le(B.dist(y, ty), B.reach(b)) && Bool.not(back)))))), B.Way{k, B.link_dir(x, y, tx, ty)})

def back_bit(a: Bool, x1: Bool, x2: Bool, x3: Bool, x4: Bool, x5: Bool, +p: Bool) -> {a && (x1 && (x2 && (x3 && (x4 && (x5 && Bool.not(p)))))) == a && (x1 && (x2 && (x3 && (x4 && (x5 && Bool.not(a && p)))))) : Bool}:
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def hit_is(+k: Nat, t: B.Tile, +b: B.Block, +x: Nat, +y: Nat, +tx: Nat, +ty: Nat) -> {B.link_hit(Some{B.Spot{k, t}}, b, x, y, tx, ty) == hit_with(Some{B.Spot{k, Z.cut(t)}}, b, x, y, tx, ty, apart_by(b, x, y, t)) : Maybe<&2, B.Way>}:
  match t:
    case B.Tile{+qb, +qx, +qy, r, i, +to, ls}:
      +a = {B.same_span(b, qb) : Bool}
      +p = {B.points_at(to, x, y) : Bool}
      Equal.cong(Bool, Maybe<&2, B.Way>, z => B.way_or(z, B.Way{k, B.link_dir(x, y, tx, ty)}),
        a && (Nat.is_eq(qx, tx) && (Nat.is_eq(qy, ty) && ((Nat.is_eq(x, tx) || Nat.is_eq(y, ty)) && (Nat.is_le(B.dist(x, tx), B.reach(b)) && (Nat.is_le(B.dist(y, ty), B.reach(b)) && Bool.not(p)))))),
        a && (Nat.is_eq(qx, tx) && (Nat.is_eq(qy, ty) && ((Nat.is_eq(x, tx) || Nat.is_eq(y, ty)) && (Nat.is_le(B.dist(x, tx), B.reach(b)) && (Nat.is_le(B.dist(y, ty), B.reach(b)) && Bool.not(a && p)))))),
        back_bit(a, Nat.is_eq(qx, tx), Nat.is_eq(qy, ty), Nat.is_eq(x, tx) || Nat.is_eq(y, ty), Nat.is_le(B.dist(x, tx), B.reach(b)), Nat.is_le(B.dist(y, ty), B.reach(b)), p))

def spot_same(+k: Nat, +t: B.Tile, +u: B.Tile, +b: B.Block, +x: Nat, +y: Nat, +tx: Nat, +ty: Nat, +c: {Z.cut(t) == Z.cut(u) : B.Tile}, +p: {apart_by(b, x, y, t) == apart_by(b, x, y, u) : Bool}) ->
    {B.link_hit(Some{B.Spot{k, t}}, b, x, y, tx, ty) == B.link_hit(Some{B.Spot{k, u}}, b, x, y, tx, ty) : Maybe<&2, B.Way>}:
  +l = {B.link_hit(Some{B.Spot{k, t}}, b, x, y, tx, ty) : Maybe<&2, B.Way>}
  %Equal.sym(Maybe<&2, B.Way>, B.link_hit(Some{B.Spot{k, u}}, b, x, y, tx, ty), hit_with(Some{B.Spot{k, Z.cut(u)}}, b, x, y, tx, ty, apart_by(b, x, y, u)), hit_is(k, u, b, x, y, tx, ty)) : {l == _ : Maybe<&2, B.Way>}
  %c : {l == hit_with(Some{B.Spot{k, _}}, b, x, y, tx, ty, apart_by(b, x, y, u)) : Maybe<&2, B.Way>}
  %p : {l == hit_with(Some{B.Spot{k, Z.cut(t)}}, b, x, y, tx, ty, _) : Maybe<&2, B.Way>}
  hit_is(k, t, b, x, y, tx, ty)

def hit_same(c: Bool, +k: Nat, +t: B.Tile, +u: B.Tile, -f: Maybe<&2, B.Spot>, -g: Maybe<&2, B.Spot>, +b: B.Block, +x: Nat, +y: Nat, +tx: Nat, +ty: Nat,
    +e: {B.link_hit(Some{B.Spot{k, t}}, b, x, y, tx, ty) == B.link_hit(Some{B.Spot{k, u}}, b, x, y, tx, ty) : Maybe<&2, B.Way>}, +r: {B.link_hit(f, b, x, y, tx, ty) == B.link_hit(g, b, x, y, tx, ty) : Maybe<&2, B.Way>}) ->
    {B.link_hit(B.hit(c, k, t, _ => f), b, x, y, tx, ty) == B.link_hit(B.hit(c, k, u, _ => g), b, x, y, tx, ty) : Maybe<&2, B.Way>}:
  match c:
    case True{}:
      e
    case False{}:
      r

def covers_same(+t: B.Tile, +u: B.Tile, +x: Nat, +y: Nat, +c: {Z.cut(t) == Z.cut(u) : B.Tile}) -> {B.covers(t, x, y) == B.covers(u, x, y) : Bool}:
  Equal.trans(Bool, B.covers(t, x, y), B.covers(Z.cut(t), x, y), B.covers(u, x, y), Z.covers_cut(t, x, y),
    Equal.trans(Bool, B.covers(Z.cut(t), x, y), B.covers(Z.cut(u), x, y), B.covers(u, x, y), Equal.cong(B.Tile, Bool, z => B.covers(z, x, y), Z.cut(t), Z.cut(u), c),
      Equal.sym(Bool, B.covers(u, x, y), B.covers(Z.cut(u), x, y), Z.covers_cut(u, x, y))))

def fst(-A: Data, -B: Data, h: M.Both(A, B)) -> A:
  (a, b) = h
  a

def snd(-A: Data, -B: Data, h: M.Both(A, B)) -> B:
  (a, b) = h
  b

def Heads(+t: B.Tile, +u: B.Tile, +b: B.Block, +x: Nat, +y: Nat) -> Data:
  {apart_by(b, x, y, t) == apart_by(b, x, y, u) : Bool}

def found_same(ps: +List<B.Tile>, qs: +List<B.Tile>, +k: Nat, +b: B.Block, +x: Nat, +y: Nat, +tx: Nat, +ty: Nat, +h: Alike(ps, qs, b, x, y)) ->
    {B.link_hit(B.find(ps, k, tx, ty), b, x, y, tx, ty) == B.link_hit(B.find(qs, k, tx, ty), b, x, y, tx, ty) : Maybe<&2, B.Way>}:
  match ps qs:
    case Nil{} Nil{}:
      {==}
    case Con{+t, +r} Con{+u, +s}:
      +c = {fst({Z.cut(t) == Z.cut(u) : B.Tile}, M.Both(Heads(t, u, b, x, y), Alike(r, s, b, x, y)), h) : {Z.cut(t) == Z.cut(u) : B.Tile}}
      +m = {snd({Z.cut(t) == Z.cut(u) : B.Tile}, M.Both(Heads(t, u, b, x, y), Alike(r, s, b, x, y)), h) : M.Both(Heads(t, u, b, x, y), Alike(r, s, b, x, y))}
      %covers_same(t, u, tx, ty, c) : {B.link_hit(B.find(t <> r, k, tx, ty), b, x, y, tx, ty) == B.link_hit(B.hit(_, k, u, _ => B.find(s, 1n+k, tx, ty)), b, x, y, tx, ty) : Maybe<&2, B.Way>}
      hit_same(B.covers(t, tx, ty), k, t, u, B.find(r, 1n+k, tx, ty), B.find(s, 1n+k, tx, ty), b, x, y, tx, ty,
        spot_same(k, t, u, b, x, y, tx, ty, c, fst(Heads(t, u, b, x, y), Alike(r, s, b, x, y), m)), found_same(r, s, 1n+k, b, x, y, tx, ty, snd(Heads(t, u, b, x, y), Alike(r, s, b, x, y), m)))
    case Nil{} Con{u, s}:
      Empty.absurd({B.link_hit(B.find(Nil{}, k, tx, ty), b, x, y, tx, ty) == B.link_hit(B.find(u <> s, k, tx, ty), b, x, y, tx, ty) : Maybe<&2, B.Way>}, h)
    case Con{t, r} Nil{}:
      Empty.absurd({B.link_hit(B.find(t <> r, k, tx, ty), b, x, y, tx, ty) == B.link_hit(B.find(Nil{}, k, tx, ty), b, x, y, tx, ty) : Maybe<&2, B.Way>}, h)

# A linked bridge: its way is the same in both lists.
def link_same(+ps: +List<B.Tile>, +qs: +List<B.Tile>, +b: B.Block, +x: Nat, +y: Nat, r: Game.Rot, i: Maybe<&2, M.Item>, r2: Game.Rot, i2: Maybe<&2, M.Item>, to: Game.Link, ls: +List<Game.Link>, ls2: +List<Game.Link>, +h: Alike(ps, qs, b, x, y)) ->
    {B.link_way(ps, B.Tile{b, x, y, r, i, Some{to}, ls}) == B.link_way(qs, B.Tile{b, x, y, r2, i2, Some{to}, ls2}) : Maybe<&2, B.Way>}:
  match to:
    case Game.Link{+tx, +ty}:
      found_same(ps, qs, 0n, b, x, y, tx, ty, h)

# ---- A link that leads nowhere ----

# q isn't a bridge at tx, ty that takes a link from x, y.
def misses(+b: B.Block, +x: Nat, +y: Nat, +tx: Nat, +ty: Nat, q: B.Tile) -> Bool:
  match q:
    case B.Tile{qb, qx, qy, r, i, to, ls}:
      Bool.not(B.same_span(b, qb) && (Nat.is_eq(qx, tx) && (Nat.is_eq(qy, ty) && Bool.not(B.points_at(to, x, y)))))

def all_miss(+b: B.Block, +x: Nat, +y: Nat, +tx: Nat, +ty: Nat, qs: +List<B.Tile>) -> Bool:
  match qs:
    case Nil{}:
      True{}
    case Con{q, r}:
      misses(b, x, y, tx, ty, q) && all_miss(b, x, y, tx, ty, r)

def no_hit(a: Bool, e1: Bool, e2: Bool, x3: Bool, x4: Bool, x5: Bool, p: Bool, w: B.Way, +h: Yes(Bool.not(a && (e1 && (e2 && Bool.not(p)))))) -> {B.way_or(a && (e1 && (e2 && (x3 && (x4 && (x5 && Bool.not(p)))))), w) == None{} : Maybe<&2, B.Way>}:
  match a e1 e2 x3 x4 x5 p:
    case False{} e1 e2 x3 x4 x5 p:
      {==}
    case True{} False{} e2 x3 x4 x5 p:
      {==}
    case True{} True{} False{} x3 x4 x5 p:
      {==}
    case True{} True{} True{} False{} x4 x5 p:
      {==}
    case True{} True{} True{} True{} False{} x5 p:
      {==}
    case True{} True{} True{} True{} True{} False{} p:
      {==}
    case True{} True{} True{} True{} True{} True{} True{}:
      {==}
    case True{} True{} True{} True{} True{} True{} False{}:
      Empty.absurd({Some{w} == None{} : Maybe<&2, B.Way>}, M.clash(h))

def spot_miss(+k: Nat, q: B.Tile, +b: B.Block, +x: Nat, +y: Nat, +tx: Nat, +ty: Nat, +h: Yes(misses(b, x, y, tx, ty, q))) -> {B.link_hit(Some{B.Spot{k, q}}, b, x, y, tx, ty) == None{} : Maybe<&2, B.Way>}:
  match q:
    case B.Tile{+qb, +qx, +qy, r, i, +to, ls}:
      no_hit(B.same_span(b, qb), Nat.is_eq(qx, tx), Nat.is_eq(qy, ty), Nat.is_eq(x, tx) || Nat.is_eq(y, ty), Nat.is_le(B.dist(x, tx), B.reach(b)), Nat.is_le(B.dist(y, ty), B.reach(b)), B.points_at(to, x, y), B.Way{k, B.link_dir(x, y, tx, ty)}, h)

def hit_miss(c: Bool, +k: Nat, +q: B.Tile, -f: Maybe<&2, B.Spot>, +b: B.Block, +x: Nat, +y: Nat, +tx: Nat, +ty: Nat, +h: Yes(misses(b, x, y, tx, ty, q)), +r: {B.link_hit(f, b, x, y, tx, ty) == None{} : Maybe<&2, B.Way>}) ->
    {B.link_hit(B.hit(c, k, q, _ => f), b, x, y, tx, ty) == None{} : Maybe<&2, B.Way>}:
  match c:
    case True{}:
      spot_miss(k, q, b, x, y, tx, ty, h)
    case False{}:
      r

def found_miss(qs: +List<B.Tile>, +k: Nat, +b: B.Block, +x: Nat, +y: Nat, +tx: Nat, +ty: Nat, +h: Yes(all_miss(b, x, y, tx, ty, qs))) -> {B.link_hit(B.find(qs, k, tx, ty), b, x, y, tx, ty) == None{} : Maybe<&2, B.Way>}:
  match qs:
    case Nil{}:
      {==}
    case Con{+q, +r}:
      hit_miss(B.covers(q, tx, ty), k, q, B.find(r, 1n+k, tx, ty), b, x, y, tx, ty, M.left(misses(b, x, y, tx, ty, q), all_miss(b, x, y, tx, ty, r), h), found_miss(r, 1n+k, b, x, y, tx, ty, M.right(misses(b, x, y, tx, ty, q), all_miss(b, x, y, tx, ty, r), h)))

# A bridge whose link meets no bridge: it is an end.
def link_miss(+qs: +List<B.Tile>, +b: B.Block, +x: Nat, +y: Nat, r: Game.Rot, i: Maybe<&2, M.Item>, +tx: Nat, +ty: Nat, ls: +List<Game.Link>, +h: Yes(all_miss(b, x, y, tx, ty, qs))) ->
    {B.link_way(qs, B.Tile{b, x, y, r, i, Some{Game.Link{tx, ty}}, ls}) == None{} : Maybe<&2, B.Way>}:
  found_miss(qs, 0n, b, x, y, tx, ty, h)

def span_bare(b: B.Block, q: B.Block, +h: Yes(Bool.not(K.bridges(q)))) -> {B.same_span(b, q) == False{} : Bool}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      match q:
        case B.Smelter{}:
          {==}
        case B.Node{}:
          {==}
        case B.Conveyor{}:
          {==}
        case B.Titanium{}:
          {==}
        case B.Armored{}:
          {==}
        case B.Plastanium{}:
          {==}
        case B.Junction{}:
          {==}
        case B.Bridge{}:
          Empty.absurd({B.same_span(B.Bridge{}, B.Bridge{}) == False{} : Bool}, M.clash(h))
        case B.Phase{}:
          Empty.absurd({B.same_span(B.Bridge{}, B.Phase{}) == False{} : Bool}, M.clash(h))
        case B.Sorter{}:
          {==}
        case B.Inverted{}:
          {==}
        case B.Router{}:
          {==}
        case B.Distributor{}:
          {==}
        case B.Overflow{}:
          {==}
        case B.Underflow{}:
          {==}
        case B.Unloader{}:
          {==}
        case B.Driver{}:
          {==}
        case B.Void{}:
          {==}
    case B.Phase{}:
      match q:
        case B.Smelter{}:
          {==}
        case B.Node{}:
          {==}
        case B.Conveyor{}:
          {==}
        case B.Titanium{}:
          {==}
        case B.Armored{}:
          {==}
        case B.Plastanium{}:
          {==}
        case B.Junction{}:
          {==}
        case B.Bridge{}:
          Empty.absurd({B.same_span(B.Phase{}, B.Bridge{}) == False{} : Bool}, M.clash(h))
        case B.Phase{}:
          Empty.absurd({B.same_span(B.Phase{}, B.Phase{}) == False{} : Bool}, M.clash(h))
        case B.Sorter{}:
          {==}
        case B.Inverted{}:
          {==}
        case B.Router{}:
          {==}
        case B.Distributor{}:
          {==}
        case B.Overflow{}:
          {==}
        case B.Underflow{}:
          {==}
        case B.Unloader{}:
          {==}
        case B.Driver{}:
          {==}
        case B.Void{}:
          {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def miss_bare(+b: B.Block, +x: Nat, +y: Nat, +tx: Nat, +ty: Nat, qs: +List<B.Tile>, +h: Yes(bare(qs))) -> Yes(all_miss(b, x, y, tx, ty, qs)):
  match qs:
    case Nil{}:
      {==}
    case Con{B.Tile{+qb, +qx, +qy, r, i, +to, ls}, +s}:
      +n = {Bool.not(K.bridges(qb)) : Bool}
      M.joined(misses(b, x, y, tx, ty, B.Tile{qb, qx, qy, r, i, to, ls}), all_miss(b, x, y, tx, ty, s),
        {%Equal.sym(Bool, B.same_span(b, qb), False{}, span_bare(b, qb, M.left(n, bare(s), h))) : Yes(Bool.not(_ && (Nat.is_eq(qx, tx) && (Nat.is_eq(qy, ty) && Bool.not(B.points_at(to, x, y))))))
          {==} : Yes(misses(b, x, y, tx, ty, B.Tile{qb, qx, qy, r, i, to, ls}))}, miss_bare(b, x, y, tx, ty, s, M.right(n, bare(s), h)))

# ---- The ways of the whole site ----

def ways_cat(a: +List<B.Tile>, +b: +List<B.Tile>, +ps: +List<B.Tile>) -> {Z.ways(Z.cat(a, b), ps) == List.append(&2, Maybe<&2, B.Way>, Z.ways(a, ps), Z.ways(b, ps)) : +List<Maybe<&2, B.Way>>}:
  match a:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      Equal.cong(+List<Maybe<&2, B.Way>>, +List<Maybe<&2, B.Way>>, z => B.link_way(ps, t) <> z, Z.ways(Z.cat(r, b), ps), List.append(&2, Maybe<&2, B.Way>, Z.ways(r, ps), Z.ways(b, ps)), ways_cat(r, b, ps))

# Blocks that are no bridges have none, wherever they stand.
def ways_bare(ts: +List<B.Tile>, +ps: +List<B.Tile>, +qs: +List<B.Tile>, +h: Yes(bare(ts))) -> {Z.ways(ts, ps) == Z.ways(ts, qs) : +List<Maybe<&2, B.Way>>}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +n = {Bool.not(K.bridges(B.block_of(t))) : Bool}
      +no = {K.no_true(K.bridges(B.block_of(t)), M.left(n, bare(r), h)) : {K.bridges(B.block_of(t)) == False{} : Bool}}
      +was = {Z.ways(t <> r, ps) : +List<Maybe<&2, B.Way>>}
      %Equal.sym(Maybe<&2, B.Way>, B.link_way(qs, t), None{}, K.link_none(qs, t, no)) : {was == _ <> Z.ways(r, qs) : +List<Maybe<&2, B.Way>>}
      %K.link_none(ps, t, no) : {was == _ <> Z.ways(r, qs) : +List<Maybe<&2, B.Way>>}
      %ways_bare(r, ps, qs, M.right(n, bare(r), h)) : {was == B.link_way(ps, t) <> _ : +List<Maybe<&2, B.Way>>}
      {==}
