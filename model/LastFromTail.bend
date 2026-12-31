import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./LastLoose.bend as Z
import ./LastPairs.bend as Q
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# The blocks outside a print are belts and item voids when no inlet enters a bridge. (As LastPairs, which only says that they are no bridges.)

def Yes(b: Bool) -> Data:
  M.Yes(b)

def out_b(b: B.Block) -> Bool:
  match b:
    case B.Conveyor{}:
      True{}
    case B.Titanium{}:
      True{}
    case B.Armored{}:
      True{}
    case B.Void{}:
      True{}
    case o:
      False{}

def bare(ts: +List<B.Tile>) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{t, r}:
      out_b((B.block_of(t))) && bare(r)

def bare_cat(a: +List<B.Tile>, +b: +List<B.Tile>, +x: Yes(bare(a)), +y: Yes(bare(b))) -> Yes(bare(Z.cat(a, b))):
  match a:
    case Nil{}:
      y
    case Con{+t, +r}:
      +n = {out_b((B.block_of(t))) : Bool}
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
      out_b((b))
    case B.Beamed{b}:
      False{}

def belt_plain(a: Bool, +b: B.Block, +h: Yes(out_b((b)))) -> Yes(plain_entry(B.belt_entry(a, b))):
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
      M.joined(out_b((B.block_of(B.outside(b, B.ahead(x, y, from, 1n), B.back(from), None{})))), bare(es),
        {%Equal.sym(B.Block, B.block_of(B.outside(b, B.ahead(x, y, from, 1n), B.back(from), None{})), b, outside_bare(b, B.ahead(x, y, from, 1n), B.back(from), None{})) : Yes(out_b((_)))
          p : Yes(out_b((B.block_of(B.outside(b, B.ahead(x, y, from, 1n), B.back(from), None{})))))}, h)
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

def out_bare(+b: B.Block, +at: Game.Link, +d: Game.Rot, +ts: +List<B.Tile>, +h: Yes(out_b((b))), +r: Yes(bare(ts))) -> Yes(bare(B.outside(b, at, d, None{}) <> ts)):
  M.joined(out_b((B.block_of(B.outside(b, at, d, None{})))), bare(ts), {%Equal.sym(B.Block, B.block_of(B.outside(b, at, d, None{})), b, outside_bare(b, at, d, None{})) : Yes(out_b((_)))
    h : Yes(out_b((B.block_of(B.outside(b, at, d, None{})))))}, r)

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

def tail_bare(+ts: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +h: Yes(Z.dry(ins, ts))) -> Yes(bare(Q.tail_of(ts, ins, outs))):
  +ld = {B.leads(ins, ts, B.tlen(ts)) : B.Leads}
  +dr = {B.drains(outs, ts) : B.Drains}
  +v = {B.voids_of(dr) : +List<B.Tile>}
  +b = {B.backs(B.grouped(B.leads_of(ld))) : +List<B.Tile>}
  bare_cat(B.extra_of(ld), Z.cat(B.drain_extra(dr), Z.cat(b, v)), leads_bare(ins, ts, B.tlen(ts), h),
    bare_cat(B.drain_extra(dr), Z.cat(b, v), extras_bare(outs, ts), bare_cat(b, v, backs_bare(B.grouped(B.leads_of(ld))), voids_bare(outs, ts))))
