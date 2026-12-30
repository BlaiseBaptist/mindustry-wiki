import Base
import ./Arith.bend as A
import ./BlockPlace.bend as Pl
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Home.bend as H
import ./Law.bend as L
import ./Machine.bend as M
import ./PasteGame.bend as G
import ./PasteLight.bend as Li
import ./PasteLinks.bend as K
import ./PasteNode.bend as No
import ./PastePower.bend as Po
import ./PasteRows.bend as Ro
import ./PasteSame.bend as Sa
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Rule.bend as Rule

# A print with one node, whatever links that node has in the end.
#
# `Allowed(ts, a, xs)`: node a of the tiles ts can be linked to exactly the
# buildings xs: each once, each a power user in reach, a slot left for the grid,
# and every smelter and linked bridge end that doesn't touch the node is one of
# them. `relit` is the print with those links.
#
# `any_links`: it works exactly like the file's.

# Building j can be linked to node a.
def can(+p: B.Tile, +q: B.Tile, +a: Nat, +j: Nat, +n: Nat) -> Bool:
  Bool.and(Nat.is_lt(j, n), Bool.and(Bool.not(Nat.is_eq(a, j)), Bool.and(B.has_power(B.block_of(q)), Bool.and(B.laser(p, q), Bool.not(B.is_node(B.block_of(q)))))))

def each(xs: +List<Nat>, +ts: +List<B.Tile>, +a: Nat, +seen: +List<Nat>) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{+j, r}:
      Bool.and(Bool.and(can(G.at(ts, a), G.at(ts, j), a, j, B.tlen(ts)), No.new_one(j, seen)), each(r, ts, a, List.append(&2, Nat, seen, [j])))

def allowed(+ts: +List<B.Tile>, +a: Nat, +xs: +List<Nat>) -> Bool:
  Bool.and(each(xs, ts, a, Nil{}), Bool.and(Nat.is_lt(B.rlen(xs), 10n), Li.reached(ts, H.ways(ts, ts), 0n, ts, a, Nil{}, xs)))

def Allowed(+ts: +List<B.Tile>, +a: Nat, +xs: +List<Nat>) -> Data:
  M.Yes(allowed(ts, a, xs))

def node_gets(ts: +List<B.Tile>, +ks: +List<Game.Link>) -> +List<B.Tile>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{t, r}:
      G.with_links(t, ks) <> node_gets(r, ks)

def relit(+ts: +List<B.Tile>, +xs: +List<Nat>) -> +List<B.Tile>:
  node_gets(ts, G.places_of(xs, ts))

# ---- On the site ----

# The link l, moved onto the site, finds building j of it.
def found(l: Game.Link, +ps: +List<B.Tile>, +j: Nat, +a: Nat, +n: Nat) -> Bool:
  match l:
    case Game.Link{+x, +y}:
      No.spot_is(B.find(ps, 0n, 4n+x, 4n+y), j, a, G.at(ps, a), n)

def sound_at(+ts: +List<B.Tile>, +ps: +List<B.Tile>, +a: Nat, +n: Nat, +j: Nat) -> Bool:
  Po.imp(can(G.at(ts, a), G.at(ts, j), a, j, B.tlen(ts)), found(G.own_place(G.at(ts, j)), ps, j, a, n))

def sound(m: Nat, +ts: +List<B.Tile>, +ps: +List<B.Tile>, +a: Nat, +n: Nat) -> Bool:
  match m:
    case 0n:
      True{}
    case 1n+k:
      +j = k
      Bool.and(sound_at(ts, ps, a, n, j), sound(j, ts, ps, a, n))

def not_lt0(p: Nat, h: M.Yes(Nat.is_lt(p, 0n))) -> Empty:
  match p:
    case 0n:
      M.clash(h)
    case 1n+q:
      M.clash(h)

def below(+j: Nat, +k: Nat, +l: M.Yes(Nat.is_lt(j, 1n+k)), +e: {Nat.is_eq(j, k) == False{} : Bool}) -> M.Yes(Nat.is_lt(j, k)):
  match j k:
    case 0n 0n:
      Empty.absurd(M.Yes(Nat.is_lt(0n, 0n)), A.true_false(e))
    case 0n 1n+q:
      {==}
    case 1n+p 0n:
      Empty.absurd(M.Yes(Nat.is_lt(1n+p, 0n)), not_lt0(p, l))
    case 1n+p 1n+q:
      below(p, q, l, e)

def sound_go(c: Bool, +k: Nat, +ts: +List<B.Tile>, +ps: +List<B.Tile>, +a: Nat, +n: Nat, +j: Nat, +e: {Nat.is_eq(j, k) == c : Bool}, +l: M.Yes(Nat.is_lt(j, 1n+k)),
  +h: M.Yes(sound_at(ts, ps, a, n, k)), r: @+y:M.Yes(Nat.is_lt(j, k)) -> M.Yes(sound_at(ts, ps, a, n, j))) -> M.Yes(sound_at(ts, ps, a, n, j)):
  match c:
    case True{}:
      %Equal.sym(Nat, j, k, A.eq_of_is_eq(j, k, e)) : M.Yes(sound_at(ts, ps, a, n, _))
      h
    case False{}:
      r(below(j, k, l, e))

def sound_all(m: Nat, +ts: +List<B.Tile>, +ps: +List<B.Tile>, +a: Nat, +n: Nat, +j: Nat, +h: M.Yes(sound(m, ts, ps, a, n)), +l: M.Yes(Nat.is_lt(j, m))) -> M.Yes(sound_at(ts, ps, a, n, j)):
  match m:
    case 0n:
      Empty.absurd(M.Yes(sound_at(ts, ps, a, n, j)), not_lt0(j, l))
    case 1n+k:
      +i = k
      +h1 = sound_at(ts, ps, a, n, i)
      +h2 = sound(i, ts, ps, a, n)
      sound_go(Nat.is_eq(j, i), i, ts, ps, a, n, j, {==}, l, M.left(h1, h2, h), +y => sound_all(i, ts, ps, a, n, j, M.right(h1, h2, h), y))

def pair_one(l: Game.Link, +ks: +List<Game.Link>, +j: Nat, +xs: +List<Nat>, +ps: +List<B.Tile>, +a: Nat, +n: Nat, +seen: +List<Nat>, +f: M.Yes(found(l, ps, j, a, n)), +w: M.Yes(No.new_one(j, seen)),
  +r: M.Yes(No.pairs(ks, xs, ps, a, G.at(ps, a), n, List.append(&2, Nat, seen, [j])))) -> M.Yes(No.pairs(B.shift_link(l) <> ks, j <> xs, ps, a, G.at(ps, a), n, seen)):
  match l:
    case Game.Link{+x, +y}:
      +s = No.spot_is(B.find(ps, 0n, 4n+x, 4n+y), j, a, G.at(ps, a), n)
      +d = No.new_one(j, seen)
      Po.both(s && d, No.pairs(ks, xs, ps, a, G.at(ps, a), n, List.append(&2, Nat, seen, [j])), Po.both(s, d, f, w), r)

def pairs_of(xs: +List<Nat>, +ts: +List<B.Tile>, +ps: +List<B.Tile>, +a: Nat, +n: Nat, +seen: +List<Nat>, +s: M.Yes(sound(B.tlen(ts), ts, ps, a, n)), +h: M.Yes(each(xs, ts, a, seen))) ->
    M.Yes(No.pairs(B.shift_links(G.places_of(xs, ts)), xs, ps, a, G.at(ps, a), n, seen)):
  match xs:
    case Nil{}:
      {==}
    case Con{+j, +r}:
      +p = G.at(ts, a)
      +q = G.at(ts, j)
      +c = can(p, q, a, j, B.tlen(ts))
      +d = No.new_one(j, seen)
      +more = each(r, ts, a, List.append(&2, Nat, seen, [j]))
      +cd = {M.left(c && d, more, h) : M.Yes(c && d)}
      +yes = {M.left(c, d, cd) : M.Yes(c)}
      +l = G.own_place(q)
      pair_one(l, B.shift_links(G.places_of(r, ts)), j, r, ps, a, n, seen,
        Ro.apply(c, found(l, ps, j, a, n), sound_all(B.tlen(ts), ts, ps, a, n, j, s, M.left(Nat.is_lt(j, B.tlen(ts)), Bool.not(Nat.is_eq(a, j)) && (B.has_power(B.block_of(q)) && (B.laser(p, q) && Bool.not(B.is_node(B.block_of(q))))), yes)), yes),
        M.right(c, d, cd), pairs_of(r, ts, ps, a, n, List.append(&2, Nat, seen, [j]), s, M.right(c && d, more, h)))

# ---- One print ----

# What has to hold of a print on its site, once per print and shape of the
# list of rates: all but the last is the outcome of a calculation.
def ready(+ts: +List<B.Tile>, +vs: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +gs: +List<Game.Link>, +a: Nat) -> Bool:
  +ps = H.standing(vs, ins, outs)
  +sk = Sa.all_of(H.skels(B.shift(vs)), ins, outs)
  +n = H.rows_len(B.no_rows(ps))
  Bool.and(sound(B.tlen(ts), ts, ps, a, n), Bool.and(Nat.is_lt(a, n), Bool.and(Nat.is_lt(0n, B.members(sk)), Bool.and(Li.numbered(sk, 0n, a),
    B.has_nat(B.grid_nodes(gs, H.skels(B.shift(vs))), a)))))

def lit_any(+ts: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +gs: +List<Game.Link>, +a: Nat, +xs: +List<Nat>, +ok: Allowed(ts, a, xs),
  +rd: M.Yes(ready(ts, relit(ts, xs), ins, outs, gs, a)),
  +z: {B.row_at(B.no_rows(H.standing(relit(ts, xs), ins, outs)), a) == Nil{} : +List<Nat>},
  +w: {B.node_links(B.shift_links(G.places_of(xs, ts)), H.standing(relit(ts, xs), ins, outs), B.no_rows(H.standing(relit(ts, xs), ins, outs)), a, G.at(H.standing(relit(ts, xs), ins, outs), a)) ==
    H.wires(H.standing(relit(ts, xs), ins, outs)) : +List<B.Row>},
  +r: {Li.reached(ts, H.ways(ts, ts), 0n, ts, a, Nil{}, xs) == Li.reached(Sa.all_of(H.skels(B.shift(relit(ts, xs))), ins, outs), H.ways(H.standing(relit(ts, xs), ins, outs), H.standing(relit(ts, xs), ins, outs)), 0n,
    Sa.all_of(H.skels(B.shift(relit(ts, xs))), ins, outs), a, B.grid_of(H.leads_in(H.skels(B.shift(relit(ts, xs))), ins)), xs) : Bool}) -> K.All_lit(relit(ts, xs), ins, outs, gs):
  +vs = relit(ts, xs)
  +ps = H.standing(vs, ins, outs)
  +su = H.skels(B.shift(vs))
  +sk = Sa.all_of(su, ins, outs)
  +n = H.rows_len(B.no_rows(ps))
  +ks = B.shift_links(G.places_of(xs, ts))
  +o1 = each(xs, ts, a, Nil{})
  +o2 = Nat.is_lt(B.rlen(xs), 10n)
  +o3 = Li.reached(ts, H.ways(ts, ts), 0n, ts, a, Nil{}, xs)
  +o23 = {M.right(o1, o2 && o3, ok) : M.Yes(o2 && o3)}
  +d1 = sound(B.tlen(ts), ts, ps, a, n)
  +d2 = Nat.is_lt(a, n)
  +d3 = Nat.is_lt(0n, B.members(sk))
  +d4 = Li.numbered(sk, 0n, a)
  +d5 = B.has_nat(B.grid_nodes(gs, su), a)
  +e2 = {M.right(d1, d2 && (d3 && (d4 && d5)), rd) : M.Yes(d2 && (d3 && (d4 && d5)))}
  +e3 = {M.right(d2, d3 && (d4 && d5), e2) : M.Yes(d3 && (d4 && d5))}
  +e4 = {M.right(d3, d4 && d5, e3) : M.Yes(d4 && d5)}
  %w : M.Yes(Po.full(sk, H.ways(ps, ps), 0n, Sa.lit(su, ins, outs, gs, _)))
  Li.links_light(ks, xs, ps, sk, H.ways(ps, ps), B.grid_nodes(gs, su), B.grid_of(H.leads_in(su, ins)), a, G.at(ps, a), n, (z, ({==}, {==})),
    M.left(d2, d3 && (d4 && d5), e2), pairs_of(xs, ts, ps, a, n, Nil{}, M.left(d1, d2 && (d3 && (d4 && d5)), rd), M.left(o1, o2 && o3, ok)),
    M.left(d3, d4 && d5, e3), M.left(d4, d5, e4), M.right(d4, d5, e4), M.left(o2, o3, o23),
    (%r : M.Yes(_)
     M.right(o2, o3, o23)))
