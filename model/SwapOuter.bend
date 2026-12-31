import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Swap.bend as Sw
import ./SwapBegin.bend as Be
import ./SwapInit.bend as In
import ./SwapLaw.bend as La
import ./SwapLegal.bend as Le
import ./SwapNear.bend as Nr
import ./SwapParts.bend as Pa
import ./SwapRun.bend as Ru
import ./SwapSite.bend as Si
import ./SwapStep.bend as St

# Two neighbouring outlets of a design change places: only the blocks outside them get
# each other's numbers. A print that works in every order in which it may be built
# still does (outlet_swap).
# Written by explore/rename/make_outer.py.

# ---- Numbers a swap leaves alone ----

def clear(z: Nat, k: Nat) -> Bool:
  match z k:
    case 0n 0n:
      False{}
    case 0n 1n:
      False{}
    case 0n 2n+k:
      True{}
    case 1n+z 0n:
      True{}
    case 1n+z 1n+k:
      clear(z, k)

def no_clear(z: Nat, k: Nat, h: M.Yes(clear(z, k))) -> {Sw.no(z, k) == k : Nat}:
  match z k:
    case 0n 0n:
      Empty.absurd({1n == 0n : Nat}, M.clash(h))
    case 0n 1n:
      Empty.absurd({0n == 1n : Nat}, M.clash(h))
    case 0n 2n+k:
      {==}
    case 1n+z 0n:
      {==}
    case 1n++z 1n++k:
      Equal.cong(Nat, Nat, n => 1n+n, Sw.no(z, k), k, no_clear(z, k, h))

def clear_low(z: Nat, k: Nat, h: M.Yes(Nat.is_lt(k, z))) -> M.Yes(clear(z, k)):
  match z k:
    case 0n 0n:
      h
    case 0n 1n+k:
      Empty.absurd(M.Yes(clear(0n, 1n+k)), M.clash(h))
    case 1n+z 0n:
      {==}
    case 1n++z 1n++k:
      clear_low(z, k, h)

def clear_high(z: Nat, k: Nat, h: M.Yes(Nat.is_le(2n+z, k))) -> M.Yes(clear(z, k)):
  match z k:
    case 0n 0n:
      h
    case 0n 1n:
      h
    case 0n 2n+k:
      {==}
    case 1n+z 0n:
      {==}
    case 1n++z 1n++k:
      clear_high(z, k, h)

def low(b: Nat, k: Maybe<&2, Nat>) -> Bool:
  match k:
    case None{}:
      True{}
    case Some{k}:
      Nat.is_lt(k, b)

def low_all(+b: Nat, ks: +List<Nat>) -> Bool:
  match ks:
    case Nil{}:
      True{}
    case Con{k, r}:
      Nat.is_lt(k, b) && low_all(b, r)

def entry_of(l: B.Lead) -> Maybe<&2, Nat>:
  match l:
    case B.Lead{item, entry, at, dir, rate}:
      entry

def low_leads(+b: Nat, ls: +List<B.Lead>) -> Bool:
  match ls:
    case Nil{}:
      True{}
    case Con{l, r}:
      low(b, entry_of(l)) && low_leads(b, r)

def some_fixed(+w: Nat, +b: Nat, k: Maybe<&2, Nat>, +le: M.Yes(Nat.is_le(b, w)), h: M.Yes(low(b, k))) -> {St.eM_Nat(w, k) == k : Maybe<&2, Nat>}:
  match k:
    case None{}:
      {==}
    case Some{+k}:
      Equal.cong(Nat, Maybe<&2, Nat>, n => Some{n}, Sw.no(w, k), k, no_clear(w, k, clear_low(w, k, A.lt_le_trans(k, b, w, h, le))))

def nats_fixed(+w: Nat, +b: Nat, ks: +List<Nat>, +le: M.Yes(Nat.is_le(b, w)), +h: M.Yes(low_all(b, ks))) -> {St.eL_Nat(w, ks) == ks : +List<Nat>}:
  match ks:
    case Nil{}:
      {==}
    case Con{+k, +r}:
      %nats_fixed(w, b, r, le, M.right(Nat.is_lt(k, b), low_all(b, r), h)) : {Sw.no(w, k) <> St.eL_Nat(w, r) == k <> _ : +List<Nat>}
      Equal.cong(Nat, +List<Nat>, n => n <> St.eL_Nat(w, r), Sw.no(w, k), k, no_clear(w, k, clear_low(w, k, A.lt_le_trans(k, b, w, M.left(Nat.is_lt(k, b), low_all(b, r), h), le))))

def feed_con(+w: Nat, +b: Nat, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +k: Nat, +item: M.Item, +rate: Rate.Rate, +r: +List<B.Feed>, +le: M.Yes(Nat.is_le(b, w)), +h: M.Yes(low(b, entry)), +ck: {Sw.no(w, k) == k : Nat},
  +e: {St.eL_Feed(w, r) == r : +List<B.Feed>}) -> {B.Feed{St.eM_Nat(w, entry), dir, Sw.no(w, k), item, rate} <> St.eL_Feed(w, r) == B.Feed{entry, dir, k, item, rate} <> r : +List<B.Feed>}:
  %e : {B.Feed{St.eM_Nat(w, entry), dir, Sw.no(w, k), item, rate} <> St.eL_Feed(w, r) == B.Feed{entry, dir, k, item, rate} <> _ : +List<B.Feed>}
  %Equal.sym(Nat, Sw.no(w, k), k, ck) : {B.Feed{St.eM_Nat(w, entry), dir, _, item, rate} <> St.eL_Feed(w, r) == B.Feed{entry, dir, k, item, rate} <> St.eL_Feed(w, r) : +List<B.Feed>}
  Equal.cong(Maybe<&2, Nat>, +List<B.Feed>, m => B.Feed{m, dir, k, item, rate} <> St.eL_Feed(w, r), St.eM_Nat(w, entry), entry, some_fixed(w, b, entry, le, h))

# The supply belts have the numbers k, k + 1, ...: all below w or all above w + 1.
def feeds_fixed(+w: Nat, +b: Nat, ls: +List<B.Lead>, +k: Nat, +le: M.Yes(Nat.is_le(b, w)), +h: M.Yes(low_leads(b, ls)), far: M.Yes(Nat.is_le(Nat.add(k, List.length(&2, B.Lead, ls)), w)) | M.Yes(Nat.is_le(2n+w, k))) ->
    {St.eL_Feed(w, B.feeds_of(ls, k)) == B.feeds_of(ls, k) : +List<B.Feed>}:
  match ls far:
    case Nil{} far:
      {==}
    case Con{B.Lead{+item, +entry, +at, +dir, +rate}, +r} Inl{+f}:
      +n = List.length(&2, B.Lead, r)
      +g = {(%A.add_succ(k, n) : M.Yes(Nat.is_le(_, w)); f) : M.Yes(Nat.is_le(1n+Nat.add(k, n), w))}
      +ck = {no_clear(w, k, clear_low(w, k, A.lt_of_succ_le(k, w, A.le_trans(1n+k, 1n+Nat.add(k, n), w, A.le_add_r(k, n), g)))) : {Sw.no(w, k) == k : Nat}}
      feed_con(w, b, entry, dir, k, item, Rate.per_tick(rate), B.feeds_of(r, 1n+k), le, M.left(low(b, entry), low_leads(b, r), h), ck, feeds_fixed(w, b, r, 1n+k, le, M.right(low(b, entry), low_leads(b, r), h), Inl{g}))
    case Con{B.Lead{+item, +entry, +at, +dir, +rate}, +r} Inr{+f}:
      feed_con(w, b, entry, dir, k, item, Rate.per_tick(rate), B.feeds_of(r, 1n+k), le, M.left(low(b, entry), low_leads(b, r), h), no_clear(w, k, clear_high(w, k, f)),
        feeds_fixed(w, b, r, 1n+k, le, M.right(low(b, entry), low_leads(b, r), h), Inr{A.le_trans(2n+w, k, 1n+k, f, A.le_succ(k))}))

# ---- The entries and the grid's nodes are numbers of the print or of a block outside an inlet ----

def spot_low(b: Nat, s: Maybe<&2, B.Spot>) -> Bool:
  low(b, B.spot_index(s))

def hit_low(yes: Bool, +b: Nat, +k: Nat, +t: B.Tile, +r: +List<B.Tile>, +x: Nat, +y: Nat, +h: M.Yes(Nat.is_lt(k, b)), more: M.Yes(spot_low(b, B.find(r, 1n+k, x, y)))) -> M.Yes(spot_low(b, B.hit(yes, k, t, u => B.find(r, 1n+k, x, y)))):
  match yes:
    case True{}:
      h
    case False{}:
      more

def find_low(+b: Nat, ts: +List<B.Tile>, +k: Nat, +x: Nat, +y: Nat, +h: M.Yes(Nat.is_le(Nat.add(k, B.tlen(ts)), b))) -> M.Yes(spot_low(b, B.find(ts, k, x, y))):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +g = {(%A.add_succ(k, B.tlen(r)) : M.Yes(Nat.is_le(_, b)); h) : M.Yes(Nat.is_le(1n+Nat.add(k, B.tlen(r)), b))}
      hit_low(B.covers(t, x, y), b, k, t, r, x, y, A.lt_of_succ_le(k, b, A.le_trans(1n+k, 1n+Nat.add(k, B.tlen(r)), b, A.le_add_r(k, B.tlen(r)), g)), find_low(b, r, 1n+k, x, y, g))

def node_low(+b: Nat, s: Maybe<&2, B.Spot>, +ks: +List<Nat>, h: M.Yes(spot_low(b, s)), +g: M.Yes(low_all(b, ks))) -> M.Yes(low_all(b, B.cons_some(B.is_node_spot(s), ks))):
  match s:
    case None{}:
      g
    case Some{B.Spot{+k, B.Tile{b1, x, y, rot, item, to, links}}}:
      match b1:
        case B.Smelter{}:
          g
        case B.Node{}:
          M.joined(Nat.is_lt(k, b), low_all(b, ks), h, g)
        case B.Conveyor{}:
          g
        case B.Titanium{}:
          g
        case B.Armored{}:
          g
        case B.Plastanium{}:
          g
        case B.Junction{}:
          g
        case B.Bridge{}:
          g
        case B.Phase{}:
          g
        case B.Sorter{}:
          g
        case B.Inverted{}:
          g
        case B.Router{}:
          g
        case B.Distributor{}:
          g
        case B.Overflow{}:
          g
        case B.Underflow{}:
          g
        case B.Unloader{}:
          g
        case B.Driver{}:
          g
        case B.Void{}:
          g

def grid_low(+b: Nat, gs: +List<Game.Link>, +ts: +List<B.Tile>, +h: M.Yes(Nat.is_le(B.tlen(ts), b))) -> M.Yes(low_all(b, B.grid_nodes(gs, ts))):
  match gs:
    case Nil{}:
      {==}
    case Con{Game.Link{+x, +y}, +r}:
      node_low(b, B.find(ts, 0n, 4n+x, 4n+y), B.grid_nodes(r, ts), find_low(b, ts, 0n, 4n+x, 4n+y, h), grid_low(b, r, ts, h))

def leads_fine(+b: Nat, l: B.Leads) -> Bool:
  match l:
    case B.Leads{es, ls, gs}:
      low_leads(b, ls) && low_all(b, gs)

def own_low(yes: Bool, +b: Nat, +k: Nat, +gs: +List<Nat>, +h: M.Yes(Nat.is_lt(k, b)), +g: M.Yes(low_all(b, gs))) -> M.Yes(low_all(b, B.cons_if(yes, k, gs))):
  match yes:
    case True{}:
      M.joined(Nat.is_lt(k, b), low_all(b, gs), h, g)
    case False{}:
      g

def join_low(e: B.Entry, +b: Nat, +s: Maybe<&2, B.Spot>, +k: Nat, +x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +rate: Rate.Rate, rest: B.Leads, +sl: M.Yes(spot_low(b, s)),
  +h: M.Yes(Nat.is_le(Nat.add(k, B.tlen(B.extra_of(B.join(B.led(e, s, k, x, y, from, item, rate), k, rest)))), b)),
  more: M.Yes(Nat.is_le(Nat.add(B.next(B.led(e, s, k, x, y, from, item, rate), k), B.tlen(B.extra_of(rest))), b)) -> M.Yes(leads_fine(b, rest))) ->
    M.Yes(leads_fine(b, B.join(B.led(e, s, k, x, y, from, item, rate), k, rest))):
  match e rest:
    case B.Direct{} B.Leads{+es, +ls, +gs}:
      +m = {more(h) : M.Yes(low_leads(b, ls) && low_all(b, gs))}
      M.joined(low(b, B.spot_index(s)) && low_leads(b, ls), low_all(b, gs), M.joined(low(b, B.spot_index(s)), low_leads(b, ls), sl, M.left(low_leads(b, ls), low_all(b, gs), m)), M.right(low_leads(b, ls), low_all(b, gs), m))
    case B.Pushed{+c} B.Leads{+es, +ls, +gs}:
      +g = {(%A.add_succ(k, B.tlen(es)) : M.Yes(Nat.is_le(_, b)); h) : M.Yes(Nat.is_le(1n+Nat.add(k, B.tlen(es)), b))}
      +m = {more(g) : M.Yes(low_leads(b, ls) && low_all(b, gs))}
      +l = {A.lt_of_succ_le(k, b, A.le_trans(1n+k, 1n+Nat.add(k, B.tlen(es)), b, A.le_add_r(k, B.tlen(es)), g)) : M.Yes(Nat.is_lt(k, b))}
      M.joined(Nat.is_lt(k, b) && low_leads(b, ls), low_all(b, gs), M.joined(Nat.is_lt(k, b), low_leads(b, ls), l, M.left(low_leads(b, ls), low_all(b, gs), m)), M.right(low_leads(b, ls), low_all(b, gs), m))
    case B.Beamed{+c} B.Leads{+es, +ls, +gs}:
      +g = {(%A.add_succ(k, B.tlen(es)) : M.Yes(Nat.is_le(_, b)); h) : M.Yes(Nat.is_le(1n+Nat.add(k, B.tlen(es)), b))}
      +m = {more(g) : M.Yes(low_leads(b, ls) && low_all(b, gs))}
      +l = {A.lt_of_succ_le(k, b, A.le_trans(1n+k, 1n+Nat.add(k, B.tlen(es)), b, A.le_add_r(k, B.tlen(es)), g)) : M.Yes(Nat.is_lt(k, b))}
      M.joined(Nat.is_lt(k, b) && low_leads(b, ls), low_all(b, B.cons_if(B.is_phase(c), k, gs)), M.joined(Nat.is_lt(k, b), low_leads(b, ls), l, M.left(low_leads(b, ls), low_all(b, gs), m)),
        own_low(B.is_phase(c), b, k, gs, l, M.right(low_leads(b, ls), low_all(b, gs), m)))

def leads_low(+b: Nat, ins: +List<P.Inlet>, +ts: +List<B.Tile>, +k: Nat, +n: M.Yes(Nat.is_le(B.tlen(ts), b)), +h: M.Yes(Nat.is_le(Nat.add(k, B.tlen(B.extra_of(B.leads(ins, ts, k)))), b))) -> M.Yes(leads_fine(b, B.leads(ins, ts, k))):
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +rate}, +r}:
      +s = B.find(ts, 0n, 4n+x, 4n+y)
      +e = B.entry_kind(s, from, rate)
      +j = B.next(B.led(e, s, k, 4n+x, 4n+y, from, item, rate), k)
      join_low(e, b, s, k, 4n+x, 4n+y, from, item, rate, B.leads(r, ts, j), find_low(b, ts, 0n, 4n+x, 4n+y, n), h, g => leads_low(b, r, ts, j, n, g))

def keep_low(yes: Bool, +b: Nat, +l: B.Lead, +r: +List<B.Lead>, +h: M.Yes(low(b, entry_of(l))), +g: M.Yes(low_leads(b, r))) -> M.Yes(low_leads(b, B.keep(yes, l, r))):
  match yes:
    case True{}:
      M.joined(low(b, entry_of(l)), low_leads(b, r), h, g)
    case False{}:
      g

def group_low(+b: Nat, ls: +List<B.Lead>, +item: M.Item, +want: Bool, +h: M.Yes(low_leads(b, ls))) -> M.Yes(low_leads(b, B.group(ls, item, want))):
  match ls:
    case Nil{}:
      {==}
    case Con{+l, +r}:
      keep_low(Bool.not(Bool.xor(M.same_item(B.lead_item(l), item), want)), b, l, B.group(r, item, want), M.left(low(b, entry_of(l)), low_leads(b, r), h), group_low(b, r, item, want, M.right(low(b, entry_of(l)), low_leads(b, r), h)))

def join_leads(+b: Nat, xs: +List<B.Lead>, +ys: +List<B.Lead>, +h: M.Yes(low_leads(b, xs)), +g: M.Yes(low_leads(b, ys))) -> M.Yes(low_leads(b, List.append(&2, B.Lead, xs, ys))):
  match xs:
    case Nil{}:
      g
    case Con{+l, +r}:
      M.joined(low(b, entry_of(l)), low_leads(b, List.append(&2, B.Lead, r, ys)), M.left(low(b, entry_of(l)), low_leads(b, r), h), join_leads(b, r, ys, M.right(low(b, entry_of(l)), low_leads(b, r), h), g))

def grouped_low(+b: Nat, +ls: +List<B.Lead>, +h: M.Yes(low_leads(b, ls))) -> M.Yes(low_leads(b, B.grouped(ls))):
  join_leads(b, B.group(ls, B.first_item(ls), True{}), B.group(ls, B.first_item(ls), False{}), group_low(b, ls, B.first_item(ls), True{}, h), group_low(b, ls, B.first_item(ls), False{}, h))

def low_of(+b: Nat, l: B.Leads, +h: M.Yes(leads_fine(b, l))) -> M.Yes(low_leads(b, B.leads_of(l))):
  match l:
    case B.Leads{+es, +ls, +gs}:
      M.left(low_leads(b, ls), low_all(b, gs), h)

def own_of(+b: Nat, l: B.Leads, +h: M.Yes(leads_fine(b, l))) -> M.Yes(low_all(b, B.grid_of(l))):
  match l:
    case B.Leads{+es, +ls, +gs}:
      M.right(low_leads(b, ls), low_all(b, gs), h)

# ---- A swap further down a list ----

def deep_at(as: +List<B.Tile>, +j: Nat, +bs: +List<B.Tile>) -> {Sw.at(Nat.add(B.tlen(as), j), B.Tile, In.app(as, bs)) == In.app(as, Sw.at(j, B.Tile, bs)) : +List<B.Tile>}:
  match as:
    case Nil{}:
      {==}
    case Con{+a, +r}:
      Equal.cong(+List<B.Tile>, +List<B.Tile>, t => a <> t, Sw.at(Nat.add(B.tlen(r), j), B.Tile, In.app(r, bs)), In.app(r, Sw.at(j, B.Tile, bs)), deep_at(r, j, bs))

def deep_fits(as: +List<B.Tile>, +j: Nat, +bs: +List<B.Tile>, h: M.Yes(Sw.fits(j, B.Tile, bs))) -> M.Yes(Sw.fits(Nat.add(B.tlen(as), j), B.Tile, In.app(as, bs))):
  match as:
    case Nil{}:
      h
    case Con{+a, +r}:
      deep_fits(r, j, bs, h)

def deep_calm(as: +List<B.Tile>, +j: Nat, +bs: +List<B.Tile>, h: M.Yes(Si.calm(j, bs))) -> M.Yes(Si.calm(Nat.add(B.tlen(as), j), In.app(as, bs))):
  match as:
    case Nil{}:
      h
    case Con{+a, +r}:
      deep_calm(r, j, bs, h)

def deep_parted(as: +List<B.Tile>, +j: Nat, +bs: +List<B.Tile>, h: M.Yes(Nr.parted(j, bs))) -> M.Yes(Nr.parted(Nat.add(B.tlen(as), j), In.app(as, bs))):
  match as:
    case Nil{}:
      h
    case Con{+a, +r}:
      deep_parted(r, j, bs, h)

# No node among them.
def free(ts: +List<B.Tile>) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{t, r}:
      Bool.not(Si.is_one(B.node_of(t))) && free(r)

def one_free(a: Bool, +b: Bool, h: M.Yes(Bool.not(a))) -> M.Yes(Bool.not(a && b)):
  match a:
    case True{}:
      Empty.absurd(M.Yes(Bool.not(b)), M.clash(h))
    case False{}:
      {==}

def free_calm(z: Nat, ts: +List<B.Tile>, h: M.Yes(free(ts))) -> M.Yes(Si.calm(z, ts)):
  match z ts:
    case 0n Nil{}:
      {==}
    case 0n Con{a, Nil{}}:
      {==}
    case 0n Con{+a, Con{+b, +r}}:
      one_free(Si.is_one(B.node_of(a)), Si.is_one(B.node_of(b)), M.left(Bool.not(Si.is_one(B.node_of(a))), free(b <> r), h))
    case 1n+z Nil{}:
      {==}
    case 1n++z Con{+a, +r}:
      free_calm(z, r, M.right(Bool.not(Si.is_one(B.node_of(a))), free(r), h))

def void_free(at: Game.Link, +rot: Game.Rot, +r: +List<B.Tile>, +g: M.Yes(free(r))) -> M.Yes(free(B.outside(B.Void{}, at, rot, None{}) <> r)):
  match at:
    case Game.Link{x, y}:
      g

def belt_free(at: Game.Link, +rot: Game.Rot, +r: +List<B.Tile>, +g: M.Yes(free(r))) -> M.Yes(free(B.outside(B.Conveyor{}, at, rot, None{}) <> r)):
  match at:
    case Game.Link{x, y}:
      g

def drain_free(direct: Bool, +x: Nat, +y: Nat, +dir: Game.Rot, rest: B.Drains, +h: M.Yes(free(B.drain_extra(rest))), +g: M.Yes(free(B.voids_of(rest)))) ->
    M.Both(M.Yes(free(B.drain_extra(B.drain(direct, x, y, dir, rest)))), M.Yes(free(B.voids_of(B.drain(direct, x, y, dir, rest))))):
  match direct rest:
    case True{} B.Drains{+es, +vs}:
      (h, void_free(B.ahead(x, y, dir, 1n), dir, vs, g))
    case False{} B.Drains{+es, +vs}:
      (belt_free(B.ahead(x, y, dir, 1n), dir, es, h), void_free(B.ahead(x, y, dir, 2n), dir, vs, g))

def free_step(+direct: Bool, +x: Nat, +y: Nat, +dir: Game.Rot, +rest: B.Drains, h: M.Both(M.Yes(free(B.drain_extra(rest))), M.Yes(free(B.voids_of(rest))))) ->
    M.Both(M.Yes(free(B.drain_extra(B.drain(direct, x, y, dir, rest)))), M.Yes(free(B.voids_of(B.drain(direct, x, y, dir, rest))))):
  (+a, +b) = h
  drain_free(direct, x, y, dir, rest, a, b)

def drains_free(outs: +List<P.Outlet>, +ts: +List<B.Tile>) -> M.Both(M.Yes(free(B.drain_extra(B.drains(outs, ts)))), M.Yes(free(B.voids_of(B.drains(outs, ts))))):
  match outs:
    case Nil{}:
      ({==}, {==})
    case Con{P.Outlet{+x, +y, +dir}, +r}:
      free_step(B.faces_out(B.find(ts, 0n, 4n+x, 4n+y), dir), 4n+x, 4n+y, dir, B.drains(r, ts), drains_free(r, ts))

# ---- Two outlets change places ----

# The two blocks outside that change places too, if both outlets have one.
def later(direct: Bool, m: Maybe<&2, Nat>) -> Maybe<&2, Nat>:
  match direct m:
    case False{} Some{j}:
      Some{1n+j}
    case direct m:
      m

def both(a: Bool, b: Bool) -> Maybe<&2, Nat>:
  match a b:
    case False{} False{}:
      Some{0n}
    case a b:
      None{}

def out_of(o: P.Outlet, +ts: +List<B.Tile>) -> Bool:
  match o:
    case P.Outlet{+x, +y, +dir}:
      B.faces_out(B.find(ts, 0n, 4n+x, 4n+y), dir)

def pair(z: Nat, outs: +List<P.Outlet>, +ts: +List<B.Tile>) -> Maybe<&2, Nat>:
  match z outs:
    case 0n Con{a, Con{b, r}}:
      both(out_of(a, ts), out_of(b, ts))
    case 0n outs:
      None{}
    case 1n+z Nil{}:
      None{}
    case 1n+z Con{a, r}:
      later(out_of(a, ts), pair(z, r, ts))

def may_at(m: Maybe<&2, Nat>, xs: +List<B.Tile>) -> +List<B.Tile>:
  match m:
    case None{}:
      xs
    case Some{j}:
      Sw.at(j, B.Tile, xs)

def may_fit(m: Maybe<&2, Nat>, xs: +List<B.Tile>) -> Bool:
  match m:
    case None{}:
      True{}
    case Some{j}:
      Sw.fits(j, B.Tile, xs)

def may_part(m: Maybe<&2, Nat>, xs: +List<B.Tile>) -> Bool:
  match m:
    case None{}:
      True{}
    case Some{j}:
      Nr.parted(j, xs)

def swapped(m: Maybe<&2, Nat>, z: Nat, d: B.Drains) -> B.Drains:
  match d:
    case B.Drains{es, vs}:
      B.Drains{may_at(m, es), Sw.at(z, B.Tile, vs)}

def swap_fits(m: Maybe<&2, Nat>, z: Nat, d: B.Drains) -> Bool:
  match d:
    case B.Drains{es, vs}:
      may_fit(m, es) && Sw.fits(z, B.Tile, vs)

def two_drains(a: Bool, b: Bool, +x: Nat, +y: Nat, +dir: Game.Rot, +u: Nat, +v: Nat, +to: Game.Rot, rest: B.Drains) ->
    M.Both({B.drain(b, u, v, to, B.drain(a, x, y, dir, rest)) == swapped(both(a, b), 0n, B.drain(a, x, y, dir, B.drain(b, u, v, to, rest))) : B.Drains},
      M.Yes(swap_fits(both(a, b), 0n, B.drain(a, x, y, dir, B.drain(b, u, v, to, rest))))):
  match a b rest:
    case True{} True{} B.Drains{es, vs}:
      ({==}, {==})
    case True{} False{} B.Drains{es, vs}:
      ({==}, {==})
    case False{} True{} B.Drains{es, vs}:
      ({==}, {==})
    case False{} False{} B.Drains{es, vs}:
      ({==}, {==})

def down_drains(direct: Bool, m: Maybe<&2, Nat>, +z: Nat, +x: Nat, +y: Nat, +dir: Game.Rot, d: B.Drains) -> {B.drain(direct, x, y, dir, swapped(m, z, d)) == swapped(later(direct, m), 1n+z, B.drain(direct, x, y, dir, d)) : B.Drains}:
  match direct m d:
    case True{} None{} B.Drains{es, vs}:
      {==}
    case True{} Some{j} B.Drains{es, vs}:
      {==}
    case False{} None{} B.Drains{es, vs}:
      {==}
    case False{} Some{j} B.Drains{es, vs}:
      {==}

def down_fits(direct: Bool, m: Maybe<&2, Nat>, +z: Nat, +x: Nat, +y: Nat, +dir: Game.Rot, d: B.Drains, h: M.Yes(swap_fits(m, z, d))) -> M.Yes(swap_fits(later(direct, m), 1n+z, B.drain(direct, x, y, dir, d))):
  match direct m d:
    case True{} None{} B.Drains{es, vs}:
      h
    case True{} Some{j} B.Drains{es, vs}:
      h
    case False{} None{} B.Drains{es, vs}:
      h
    case False{} Some{j} B.Drains{es, vs}:
      h

def down_both(+direct: Bool, +m: Maybe<&2, Nat>, +z: Nat, +x: Nat, +y: Nat, +dir: Game.Rot, +d: B.Drains, +e: B.Drains, h: M.Both({e == swapped(m, z, d) : B.Drains}, M.Yes(swap_fits(m, z, d)))) ->
    M.Both({B.drain(direct, x, y, dir, e) == swapped(later(direct, m), 1n+z, B.drain(direct, x, y, dir, d)) : B.Drains}, M.Yes(swap_fits(later(direct, m), 1n+z, B.drain(direct, x, y, dir, d)))):
  (+a, +b) = h
  ((%Equal.sym(B.Drains, e, swapped(m, z, d), a) : {B.drain(direct, x, y, dir, _) == swapped(later(direct, m), 1n+z, B.drain(direct, x, y, dir, d)) : B.Drains}; down_drains(direct, m, z, x, y, dir, d)), down_fits(direct, m, z, x, y, dir, d, b))

def drains_swap(z: Nat, outs: +List<P.Outlet>, +ts: +List<B.Tile>, +f: M.Yes(Sw.fits(z, P.Outlet, outs))) ->
    M.Both({B.drains(Sw.at(z, P.Outlet, outs), ts) == swapped(pair(z, outs, ts), z, B.drains(outs, ts)) : B.Drains}, M.Yes(swap_fits(pair(z, outs, ts), z, B.drains(outs, ts)))):
  match z outs:
    case 0n Nil{}:
      Empty.absurd(M.Both({B.Drains{Nil{}, Nil{}} == B.Drains{Nil{}, Nil{}} : B.Drains}, M.Yes(False{})), M.clash(f))
    case 0n Con{+a, Nil{}}:
      Empty.absurd(M.Both({B.drains([a], ts) == swapped(None{}, 0n, B.drains([a], ts)) : B.Drains}, M.Yes(swap_fits(None{}, 0n, B.drains([a], ts)))), M.clash(f))
    case 0n Con{P.Outlet{+x, +y, +dir}, Con{P.Outlet{+u, +v, +to}, +r}}:
      two_drains(B.faces_out(B.find(ts, 0n, 4n+x, 4n+y), dir), B.faces_out(B.find(ts, 0n, 4n+u, 4n+v), to), 4n+x, 4n+y, dir, 4n+u, 4n+v, to, B.drains(r, ts))
    case 1n++z Nil{}:
      Empty.absurd(M.Both({B.Drains{Nil{}, Nil{}} == swapped(None{}, 1n+z, B.Drains{Nil{}, Nil{}}) : B.Drains}, M.Yes(swap_fits(None{}, 1n+z, B.Drains{Nil{}, Nil{}}))), M.clash(f))
    case 1n++z Con{P.Outlet{+x, +y, +dir}, +r}:
      down_both(B.faces_out(B.find(ts, 0n, 4n+x, 4n+y), dir), pair(z, r, ts), z, 4n+x, 4n+y, dir, B.drains(r, ts), B.drains(Sw.at(z, P.Outlet, r), ts), drains_swap(z, r, ts, f))

# ---- The site ----

# A site from the print, the blocks outside its inlets and outlets and the voids.
def built(+ts: +List<B.Tile>, +ld: B.Leads, +es: +List<B.Tile>, +vs: +List<B.Tile>, +nd: +List<Nat>) -> B.Site:
  In.sited(ts, B.tlen(ts), ld, B.Drains{es, vs}, nd)

def belts(+ld: B.Leads) -> +List<B.Tile>:
  B.backs(B.grouped(B.leads_of(ld)))

def backs_len(ls: +List<B.Lead>) -> {B.tlen(B.backs(ls)) == List.length(&2, B.Lead, ls) : Nat}:
  match ls:
    case Nil{}:
      {==}
    case Con{B.Lead{item, entry, at, dir, rate}, +r}:
      Equal.cong(Nat, Nat, n => 1n+n, B.tlen(B.backs(r)), List.length(&2, B.Lead, r), backs_len(r))

# All numbers but the supply belts' are below b.
def lows(+b: Nat, +ld: B.Leads, +nd: +List<Nat>) -> Bool:
  leads_fine(b, ld) && low_all(b, nd)

def same_site(+w: Nat, +b: Nat, +ps: +List<B.Tile>, +qs: +List<B.Tile>, +ld: B.Leads, +k: Nat, +nd: +List<Nat>, +e: {Sw.at(w, B.Tile, ps) == qs : +List<B.Tile>}, +le: M.Yes(Nat.is_le(b, w)), +h: M.Yes(lows(b, ld, nd)),
  far: M.Yes(Nat.is_le(Nat.add(k, List.length(&2, B.Lead, B.grouped(B.leads_of(ld)))), w)) | M.Yes(Nat.is_le(2n+w, k))) ->
    {B.Site{qs, B.feeds_of(B.grouped(B.leads_of(ld)), k), nd, B.grid_of(ld)} == In.e_Site(w, B.Site{ps, B.feeds_of(B.grouped(B.leads_of(ld)), k), nd, B.grid_of(ld)}) : B.Site}:
  +fs = B.feeds_of(B.grouped(B.leads_of(ld)), k)
  +own = B.grid_of(ld)
  +lf = {M.left(leads_fine(b, ld), low_all(b, nd), h) : M.Yes(leads_fine(b, ld))}
  %e : {B.Site{_, fs, nd, own} == B.Site{Sw.at(w, B.Tile, ps), St.eL_Feed(w, fs), St.eL_Nat(w, nd), St.eL_Nat(w, own)} : B.Site}
  %Equal.sym(+List<B.Feed>, St.eL_Feed(w, fs), fs, feeds_fixed(w, b, B.grouped(B.leads_of(ld)), k, le, grouped_low(b, B.leads_of(ld), low_of(b, ld, lf)), far)) : {B.Site{Sw.at(w, B.Tile, ps), fs, nd, own} == B.Site{Sw.at(w, B.Tile, ps), _, St.eL_Nat(w, nd), St.eL_Nat(w, own)} : B.Site}
  %Equal.sym(+List<Nat>, St.eL_Nat(w, nd), nd, nats_fixed(w, b, nd, le, M.right(leads_fine(b, ld), low_all(b, nd), h))) : {B.Site{Sw.at(w, B.Tile, ps), fs, nd, own} == B.Site{Sw.at(w, B.Tile, ps), fs, _, St.eL_Nat(w, own)} : B.Site}
  %Equal.sym(+List<Nat>, St.eL_Nat(w, own), own, nats_fixed(w, b, own, le, own_of(b, ld, lf))) : {B.Site{Sw.at(w, B.Tile, ps), fs, nd, own} == B.Site{Sw.at(w, B.Tile, ps), fs, nd, _} : B.Site}
  {==}

def up(a: Nat, +x: Nat, +y: Nat, h: M.Yes(Nat.is_le(x, y))) -> M.Yes(Nat.is_le(Nat.add(a, x), Nat.add(a, y))):
  match a:
    case 0n:
      h
    case 1n++p:
      up(p, x, y, h)

def up2(a: Nat, +x: Nat, +y: Nat, h: M.Yes(Nat.is_le(2n+x, y))) -> M.Yes(Nat.is_le(2n+Nat.add(a, x), Nat.add(a, y))):
  match a:
    case 0n:
      h
    case 1n++p:
      up2(p, x, y, h)

# The place of the j-th block outside an outlet and of the z-th void; e, o, b: how many
# blocks stand outside inlets and outlets, and how many supply belts.
def extra_place(+n: Nat, +e: Nat, +j: Nat) -> Nat:
  Nat.add(n, Nat.add(e, j))

def void_place(+n: Nat, +e: Nat, +o: Nat, +b: Nat, +z: Nat) -> Nat:
  Nat.add(n, Nat.add(e, Nat.add(o, Nat.add(b, z))))

def void_spot(+ts: +List<B.Tile>, +ld: B.Leads, +es: +List<B.Tile>, +z: Nat) -> Nat:
  void_place(B.tlen(ts), B.tlen(B.extra_of(ld)), B.tlen(es), B.tlen(belts(ld)), z)

def extra_spot(+ts: +List<B.Tile>, +ld: B.Leads, +j: Nat) -> Nat:
  extra_place(B.tlen(ts), B.tlen(B.extra_of(ld)), j)

def void_places(+ts: +List<B.Tile>, +ld: B.Leads, +es: +List<B.Tile>, +vs: +List<B.Tile>, +nd: +List<Nat>, +z: Nat) ->
    {Sw.at(void_spot(ts, ld, es, z), B.Tile, B.places_of(built(ts, ld, es, vs, nd))) == B.places_of(built(ts, ld, es, Sw.at(z, B.Tile, vs), nd)) : +List<B.Tile>}:
  +ex = B.extra_of(ld)
  +bk = belts(ld)
  +c = Nat.add(B.tlen(bk), z)
  +b = Nat.add(B.tlen(es), c)
  +a = Nat.add(B.tlen(ex), b)
  +end = In.app(ts, In.app(ex, In.app(es, In.app(bk, Sw.at(z, B.Tile, vs)))))
  %Equal.sym(+List<B.Tile>, Sw.at(Nat.add(B.tlen(ts), a), B.Tile, In.app(ts, In.app(ex, In.app(es, In.app(bk, vs))))), In.app(ts, Sw.at(a, B.Tile, In.app(ex, In.app(es, In.app(bk, vs))))), deep_at(ts, a, In.app(ex, In.app(es, In.app(bk, vs))))) : {_ == end : +List<B.Tile>}
  %Equal.sym(+List<B.Tile>, Sw.at(a, B.Tile, In.app(ex, In.app(es, In.app(bk, vs)))), In.app(ex, Sw.at(b, B.Tile, In.app(es, In.app(bk, vs)))), deep_at(ex, b, In.app(es, In.app(bk, vs)))) : {In.app(ts, _) == end : +List<B.Tile>}
  %Equal.sym(+List<B.Tile>, Sw.at(b, B.Tile, In.app(es, In.app(bk, vs))), In.app(es, Sw.at(c, B.Tile, In.app(bk, vs))), deep_at(es, c, In.app(bk, vs))) : {In.app(ts, In.app(ex, _)) == end : +List<B.Tile>}
  %Equal.sym(+List<B.Tile>, Sw.at(c, B.Tile, In.app(bk, vs)), In.app(bk, Sw.at(z, B.Tile, vs)), deep_at(bk, z, vs)) : {In.app(ts, In.app(ex, In.app(es, _))) == end : +List<B.Tile>}
  {==}

def extra_places(+ts: +List<B.Tile>, +ld: B.Leads, +es: +List<B.Tile>, +vs: +List<B.Tile>, +nd: +List<Nat>, +j: Nat, +f: M.Yes(Sw.fits(j, B.Tile, es))) ->
    {Sw.at(extra_spot(ts, ld, j), B.Tile, B.places_of(built(ts, ld, es, vs, nd))) == B.places_of(built(ts, ld, Sw.at(j, B.Tile, es), vs, nd)) : +List<B.Tile>}:
  +ex = B.extra_of(ld)
  +re = In.app(belts(ld), vs)
  +a = Nat.add(B.tlen(ex), j)
  +end = In.app(ts, In.app(ex, In.app(Sw.at(j, B.Tile, es), re)))
  %Equal.sym(+List<B.Tile>, Sw.at(Nat.add(B.tlen(ts), a), B.Tile, In.app(ts, In.app(ex, In.app(es, re)))), In.app(ts, Sw.at(a, B.Tile, In.app(ex, In.app(es, re)))), deep_at(ts, a, In.app(ex, In.app(es, re)))) : {_ == end : +List<B.Tile>}
  %Equal.sym(+List<B.Tile>, Sw.at(a, B.Tile, In.app(ex, In.app(es, re))), In.app(ex, Sw.at(j, B.Tile, In.app(es, re))), deep_at(ex, j, In.app(es, re))) : {In.app(ts, _) == end : +List<B.Tile>}
  %In.app_at(j, es, re, f) : {In.app(ts, In.app(ex, _)) == end : +List<B.Tile>}
  {==}

def base(+ts: +List<B.Tile>, +ld: B.Leads) -> Nat:
  Nat.add(B.tlen(ts), B.tlen(B.extra_of(ld)))

def void_site(+ts: +List<B.Tile>, +ld: B.Leads, +es: +List<B.Tile>, +vs: +List<B.Tile>, +nd: +List<Nat>, +z: Nat, +h: M.Yes(lows(base(ts, ld), ld, nd))) ->
    {built(ts, ld, es, Sw.at(z, B.Tile, vs), nd) == In.e_Site(void_spot(ts, ld, es, z), built(ts, ld, es, vs, nd)) : B.Site}:
  +n = B.tlen(ts)
  +e = B.tlen(B.extra_of(ld))
  +o = B.tlen(es)
  +b = B.tlen(belts(ld))
  +w = void_spot(ts, ld, es, z)
  +le = {up(n, e, Nat.add(e, Nat.add(o, Nat.add(b, z))), A.le_add_r(e, Nat.add(o, Nat.add(b, z)))) : M.Yes(Nat.is_le(Nat.add(n, e), w))}
  +far = {%backs_len(B.grouped(B.leads_of(ld))) : M.Yes(Nat.is_le(Nat.add(Nat.add(n, Nat.add(e, o)), _), w))
    (%Equal.sym(Nat, Nat.add(Nat.add(n, Nat.add(e, o)), b), Nat.add(n, Nat.add(Nat.add(e, o), b)), A.add_assoc(n, Nat.add(e, o), b)) : M.Yes(Nat.is_le(_, w))
     (%Equal.sym(Nat, Nat.add(Nat.add(e, o), b), Nat.add(e, Nat.add(o, b)), A.add_assoc(e, o, b)) : M.Yes(Nat.is_le(Nat.add(n, _), w))
      up(n, Nat.add(e, Nat.add(o, b)), Nat.add(e, Nat.add(o, Nat.add(b, z))), up(e, Nat.add(o, b), Nat.add(o, Nat.add(b, z)), up(o, b, Nat.add(b, z), A.le_add_r(b, z)))))) :
    M.Yes(Nat.is_le(Nat.add(Nat.add(n, Nat.add(e, o)), List.length(&2, B.Lead, B.grouped(B.leads_of(ld)))), w))}
  same_site(w, base(ts, ld), B.places_of(built(ts, ld, es, vs, nd)), B.places_of(built(ts, ld, es, Sw.at(z, B.Tile, vs), nd)), ld, Nat.add(n, Nat.add(e, o)), nd, void_places(ts, ld, es, vs, nd, z), le, h, Inl{far})

def extra_site(+ts: +List<B.Tile>, +ld: B.Leads, +es: +List<B.Tile>, +vs: +List<B.Tile>, +nd: +List<Nat>, +j: Nat, +f: M.Yes(Sw.fits(j, B.Tile, es)), +h: M.Yes(lows(base(ts, ld), ld, nd))) ->
    {built(ts, ld, Sw.at(j, B.Tile, es), vs, nd) == In.e_Site(extra_spot(ts, ld, j), built(ts, ld, es, vs, nd)) : B.Site}:
  +n = B.tlen(ts)
  +e = B.tlen(B.extra_of(ld))
  +o = B.tlen(es)
  +w = extra_spot(ts, ld, j)
  +le = {up(n, e, Nat.add(e, j), A.le_add_r(e, j)) : M.Yes(Nat.is_le(Nat.add(n, e), w))}
  +long = {%A.add_zero(o) : M.Yes(Nat.is_le(2n+j, _))
    In.long(j, es, 0n, f) : M.Yes(Nat.is_le(2n+j, o))}
  %Equal.sym(Nat, B.tlen(Sw.at(j, B.Tile, es)), o, Sw.len_at(j, B.Tile, es)) :
    {B.Site{B.places_of(built(ts, ld, Sw.at(j, B.Tile, es), vs, nd)), B.feeds_of(B.grouped(B.leads_of(ld)), Nat.add(n, Nat.add(e, _))), nd, B.grid_of(ld)} == In.e_Site(w, built(ts, ld, es, vs, nd)) : B.Site}
  same_site(w, base(ts, ld), B.places_of(built(ts, ld, es, vs, nd)), B.places_of(built(ts, ld, Sw.at(j, B.Tile, es), vs, nd)), ld, Nat.add(n, Nat.add(e, o)), nd, extra_places(ts, ld, es, vs, nd, j, f), le, h,
    Inr{up2(n, Nat.add(e, j), Nat.add(e, o), up2(e, j, o, long))})

# ---- Such a place swap is a fine one ----

def sound(+ps: +List<B.Tile>) -> Bool:
  Bool.not(B.has_tray(ps))

def sound_at(+w: Nat, +ps: +List<B.Tile>, +h: M.Yes(sound(ps))) -> M.Yes(sound(Sw.at(w, B.Tile, ps))):
  %Equal.sym(Bool, B.has_tray(Sw.at(w, B.Tile, ps)), B.has_tray(ps), Be.tray_at(w, ps)) : M.Yes(Bool.not(_))
  h

def fine_if(+w: Nat, +ps: +List<B.Tile>, +h: M.Yes(sound(ps)), +f: M.Yes(Sw.fits(w, B.Tile, ps)), +c: M.Yes(Si.calm(w, ps)), +a: M.Yes(Nr.parted(w, ps))) -> M.Yes(Be.fine(w, ps)):
  M.joined(Pa.fitsL_Tile(w, ps), Si.calm(w, ps) && Bool.not(B.has_tray(ps)), M.joined(Sw.fits(w, B.Tile, ps), Nr.parted(w, ps), f, a),
    M.joined(Si.calm(w, ps), Bool.not(B.has_tray(ps)), c, h))

def void_fine(+ts: +List<B.Tile>, +ld: B.Leads, +es: +List<B.Tile>, +vs: +List<B.Tile>, +nd: +List<Nat>, +z: Nat, +h: M.Yes(sound(B.places_of(built(ts, ld, es, vs, nd)))), +f: M.Yes(Sw.fits(z, B.Tile, vs)), +r: M.Yes(free(vs)), +pv: M.Yes(Nr.parted(z, vs))) ->
    M.Yes(Be.fine(void_spot(ts, ld, es, z), B.places_of(built(ts, ld, es, vs, nd)))):
  +ex = B.extra_of(ld)
  +bk = belts(ld)
  +c = Nat.add(B.tlen(bk), z)
  +b = Nat.add(B.tlen(es), c)
  +a = Nat.add(B.tlen(ex), b)
  fine_if(void_spot(ts, ld, es, z), B.places_of(built(ts, ld, es, vs, nd)), h,
    deep_fits(ts, a, In.app(ex, In.app(es, In.app(bk, vs))), deep_fits(ex, b, In.app(es, In.app(bk, vs)), deep_fits(es, c, In.app(bk, vs), deep_fits(bk, z, vs, f)))),
    deep_calm(ts, a, In.app(ex, In.app(es, In.app(bk, vs))), deep_calm(ex, b, In.app(es, In.app(bk, vs)), deep_calm(es, c, In.app(bk, vs), deep_calm(bk, z, vs, free_calm(z, vs, r))))),
    deep_parted(ts, a, In.app(ex, In.app(es, In.app(bk, vs))), deep_parted(ex, b, In.app(es, In.app(bk, vs)), deep_parted(es, c, In.app(bk, vs), deep_parted(bk, z, vs, pv)))))

def extra_fine(+ts: +List<B.Tile>, +ld: B.Leads, +es: +List<B.Tile>, +vs: +List<B.Tile>, +nd: +List<Nat>, +j: Nat, +h: M.Yes(sound(B.places_of(built(ts, ld, es, vs, nd)))), +f: M.Yes(Sw.fits(j, B.Tile, es)), +r: M.Yes(free(es)), +pe: M.Yes(Nr.parted(j, es))) ->
    M.Yes(Be.fine(extra_spot(ts, ld, j), B.places_of(built(ts, ld, es, vs, nd)))):
  +ex = B.extra_of(ld)
  +re = In.app(belts(ld), vs)
  +a = Nat.add(B.tlen(ex), j)
  fine_if(extra_spot(ts, ld, j), B.places_of(built(ts, ld, es, vs, nd)), h,
    deep_fits(ts, a, In.app(ex, In.app(es, re)), deep_fits(ex, j, In.app(es, re), In.app_fits(j, es, re, f))),
    deep_calm(ts, a, In.app(ex, In.app(es, re)), deep_calm(ex, j, In.app(es, re), In.app_calm(j, es, re, f, free_calm(j, es, r)))),
    deep_parted(ts, a, In.app(ex, In.app(es, re)), deep_parted(ex, j, In.app(es, re), In.app_parted(j, es, re, f, pe))))

# ---- Running on a site ----

def runs_on(+q: Rate.Request, +n: Nat, +s: B.Site, +p: Bool, +ks: +List<Nat>) -> Type:
  @l:B.Luck -> L.serves(Be.going(s, M.Nominal{}, l, p, ks), q, n) & L.busy(Be.going(s, M.Float{}, l, p, ks), q, n)

def keeps_on(+q: Rate.Request, +n: Nat, +s: B.Site, +p: Bool, +ks: +List<Nat>) -> Type:
  @l:B.Luck -> L.delivers(Be.going(s, M.Nominal{}, l, p, ks), q, n) & L.busy(Be.going(s, M.Float{}, l, p, ks), q, n)

def ran_site(+z: Nat, +q: Rate.Request, +n: Nat, +s: B.Site, +p: Bool, +ks: +List<Nat>, +h: M.Yes(Be.fine(z, B.places_of(s))), w: runs_on(q, n, s, p, St.eL_Nat(z, ks))) -> runs_on(q, n, In.e_Site(z, s), p, ks):
  +l => (
    +ko = St.eL_Nat(z, ks)
    +l0 = Be.old_luck(z, B.places_of(s), l)
    La.ran(q, n, St.e_Live(z, Be.going(s, M.Nominal{}, l0, p, ko)), St.e_Live(z, Be.going(s, M.Float{}, l0, p, ko)), Be.going(In.e_Site(z, s), M.Nominal{}, l, p, ks), Be.going(In.e_Site(z, s), M.Float{}, l, p, ks),
      Equal.sym(B.Live, Be.going(In.e_Site(z, s), M.Nominal{}, l, p, ks), St.e_Live(z, Be.going(s, M.Nominal{}, l0, p, ko)), Be.going_at(z, s, M.Nominal{}, l, p, ks, h)),
      Equal.sym(B.Live, Be.going(In.e_Site(z, s), M.Float{}, l, p, ks), St.e_Live(z, Be.going(s, M.Float{}, l0, p, ko)), Be.going_at(z, s, M.Float{}, l, p, ks, h)),
      La.ran_e(z, q, n, Be.going(s, M.Nominal{}, l0, p, ko), Be.going(s, M.Float{}, l0, p, ko), Be.going_fits(z, s, M.Nominal{}, l0, p, ko, h), Be.going_fits(z, s, M.Float{}, l0, p, ko, h), w(l0))))

def kept_site(+z: Nat, +q: Rate.Request, +n: Nat, +s: B.Site, +p: Bool, +ks: +List<Nat>, +h: M.Yes(Be.fine(z, B.places_of(s))), w: keeps_on(q, n, s, p, St.eL_Nat(z, ks))) -> keeps_on(q, n, In.e_Site(z, s), p, ks):
  +l => (
    +ko = St.eL_Nat(z, ks)
    +l0 = Be.old_luck(z, B.places_of(s), l)
    La.kept(q, n, St.e_Live(z, Be.going(s, M.Nominal{}, l0, p, ko)), St.e_Live(z, Be.going(s, M.Float{}, l0, p, ko)), Be.going(In.e_Site(z, s), M.Nominal{}, l, p, ks), Be.going(In.e_Site(z, s), M.Float{}, l, p, ks),
      Equal.sym(B.Live, Be.going(In.e_Site(z, s), M.Nominal{}, l, p, ks), St.e_Live(z, Be.going(s, M.Nominal{}, l0, p, ko)), Be.going_at(z, s, M.Nominal{}, l, p, ks, h)),
      Equal.sym(B.Live, Be.going(In.e_Site(z, s), M.Float{}, l, p, ks), St.e_Live(z, Be.going(s, M.Float{}, l0, p, ko)), Be.going_at(z, s, M.Float{}, l, p, ks, h)),
      La.kept_e(z, q, n, Be.going(s, M.Nominal{}, l0, p, ko), Be.going(s, M.Float{}, l0, p, ko), Be.going_fits(z, s, M.Nominal{}, l0, p, ko, h), Be.going_fits(z, s, M.Float{}, l0, p, ko, h), w(l0))))

# The numbers before the swap of the numbers ks after it.
def undo(m: Maybe<&2, Nat>, +n: Nat, +e: Nat, ks: +List<Nat>) -> +List<Nat>:
  match m:
    case None{}:
      ks
    case Some{+j}:
      St.eL_Nat(extra_place(n, e, j), ks)

def back(+m: Maybe<&2, Nat>, +n: Nat, +e: Nat, +o: Nat, +b: Nat, +z: Nat, +ks: +List<Nat>) -> +List<Nat>:
  St.eL_Nat(void_place(n, e, o, b, z), undo(m, n, e, ks))

def back_of(+m: Maybe<&2, Nat>, +ts: +List<B.Tile>, +ld: B.Leads, +es: +List<B.Tile>, +z: Nat, +ks: +List<Nat>) -> +List<Nat>:
  back(m, B.tlen(ts), B.tlen(B.extra_of(ld)), B.tlen(es), B.tlen(belts(ld)), z, ks)

def void_ran(+q: Rate.Request, +n: Nat, +p: Bool, +ts: +List<B.Tile>, +ld: B.Leads, +es: +List<B.Tile>, +vs: +List<B.Tile>, +nd: +List<Nat>, +z: Nat, +ks: +List<Nat>, +h: M.Yes(sound(B.places_of(built(ts, ld, es, vs, nd)))), +b: M.Yes(lows(base(ts, ld), ld, nd)),
  +g: M.Yes(Sw.fits(z, B.Tile, vs)), +fv: M.Yes(free(vs)), +pv: M.Yes(Nr.parted(z, vs)), w: runs_on(q, n, built(ts, ld, es, vs, nd), p, St.eL_Nat(void_spot(ts, ld, es, z), ks))) -> runs_on(q, n, built(ts, ld, es, Sw.at(z, B.Tile, vs), nd), p, ks):
  +v = void_spot(ts, ld, es, z)
  %Equal.sym(B.Site, built(ts, ld, es, Sw.at(z, B.Tile, vs), nd), In.e_Site(v, built(ts, ld, es, vs, nd)), void_site(ts, ld, es, vs, nd, z, b)) : runs_on(q, n, _, p, ks)
  ran_site(v, q, n, built(ts, ld, es, vs, nd), p, ks, void_fine(ts, ld, es, vs, nd, z, h, g, fv, pv), w)

def pass_ran(m: Maybe<&2, Nat>, +q: Rate.Request, +n: Nat, +p: Bool, +ts: +List<B.Tile>, +ld: B.Leads, +es: +List<B.Tile>, +vs: +List<B.Tile>, +nd: +List<Nat>, +z: Nat, +ks: +List<Nat>, +h: M.Yes(sound(B.places_of(built(ts, ld, es, vs, nd)))), +b: M.Yes(lows(base(ts, ld), ld, nd)),
  +f: M.Yes(may_fit(m, es)), +g: M.Yes(Sw.fits(z, B.Tile, vs)), +fv: M.Yes(free(vs)), +pv: M.Yes(Nr.parted(z, vs)), +fe: M.Yes(free(es)), +pe: M.Yes(may_part(m, es)), w: runs_on(q, n, built(ts, ld, es, vs, nd), p, back_of(m, ts, ld, es, z, ks))) ->
    runs_on(q, n, built(ts, ld, may_at(m, es), Sw.at(z, B.Tile, vs), nd), p, ks):
  match m:
    case None{}:
      void_ran(q, n, p, ts, ld, es, vs, nd, z, ks, h, b, g, fv, pv, w)
    case Some{+j}:
      +v2 = Sw.at(z, B.Tile, vs)
      +e = extra_spot(ts, ld, j)
      +hm = {%void_places(ts, ld, es, vs, nd, z) : M.Yes(sound(_))
        sound_at(void_spot(ts, ld, es, z), B.places_of(built(ts, ld, es, vs, nd)), h) : M.Yes(sound(B.places_of(built(ts, ld, es, v2, nd))))}
      %Equal.sym(B.Site, built(ts, ld, Sw.at(j, B.Tile, es), v2, nd), In.e_Site(e, built(ts, ld, es, v2, nd)), extra_site(ts, ld, es, v2, nd, j, f, b)) : runs_on(q, n, _, p, ks)
      ran_site(e, q, n, built(ts, ld, es, v2, nd), p, ks, extra_fine(ts, ld, es, v2, nd, j, hm, f, fe, pe), void_ran(q, n, p, ts, ld, es, vs, nd, z, St.eL_Nat(e, ks), h, b, g, fv, pv, w))

def void_kept(+q: Rate.Request, +n: Nat, +p: Bool, +ts: +List<B.Tile>, +ld: B.Leads, +es: +List<B.Tile>, +vs: +List<B.Tile>, +nd: +List<Nat>, +z: Nat, +ks: +List<Nat>, +h: M.Yes(sound(B.places_of(built(ts, ld, es, vs, nd)))), +b: M.Yes(lows(base(ts, ld), ld, nd)),
  +g: M.Yes(Sw.fits(z, B.Tile, vs)), +fv: M.Yes(free(vs)), +pv: M.Yes(Nr.parted(z, vs)), w: keeps_on(q, n, built(ts, ld, es, vs, nd), p, St.eL_Nat(void_spot(ts, ld, es, z), ks))) -> keeps_on(q, n, built(ts, ld, es, Sw.at(z, B.Tile, vs), nd), p, ks):
  +v = void_spot(ts, ld, es, z)
  %Equal.sym(B.Site, built(ts, ld, es, Sw.at(z, B.Tile, vs), nd), In.e_Site(v, built(ts, ld, es, vs, nd)), void_site(ts, ld, es, vs, nd, z, b)) : keeps_on(q, n, _, p, ks)
  kept_site(v, q, n, built(ts, ld, es, vs, nd), p, ks, void_fine(ts, ld, es, vs, nd, z, h, g, fv, pv), w)

def pass_kept(m: Maybe<&2, Nat>, +q: Rate.Request, +n: Nat, +p: Bool, +ts: +List<B.Tile>, +ld: B.Leads, +es: +List<B.Tile>, +vs: +List<B.Tile>, +nd: +List<Nat>, +z: Nat, +ks: +List<Nat>, +h: M.Yes(sound(B.places_of(built(ts, ld, es, vs, nd)))), +b: M.Yes(lows(base(ts, ld), ld, nd)),
  +f: M.Yes(may_fit(m, es)), +g: M.Yes(Sw.fits(z, B.Tile, vs)), +fv: M.Yes(free(vs)), +pv: M.Yes(Nr.parted(z, vs)), +fe: M.Yes(free(es)), +pe: M.Yes(may_part(m, es)), w: keeps_on(q, n, built(ts, ld, es, vs, nd), p, back_of(m, ts, ld, es, z, ks))) ->
    keeps_on(q, n, built(ts, ld, may_at(m, es), Sw.at(z, B.Tile, vs), nd), p, ks):
  match m:
    case None{}:
      void_kept(q, n, p, ts, ld, es, vs, nd, z, ks, h, b, g, fv, pv, w)
    case Some{+j}:
      +v2 = Sw.at(z, B.Tile, vs)
      +e = extra_spot(ts, ld, j)
      +hm = {%void_places(ts, ld, es, vs, nd, z) : M.Yes(sound(_))
        sound_at(void_spot(ts, ld, es, z), B.places_of(built(ts, ld, es, vs, nd)), h) : M.Yes(sound(B.places_of(built(ts, ld, es, v2, nd))))}
      %Equal.sym(B.Site, built(ts, ld, Sw.at(j, B.Tile, es), v2, nd), In.e_Site(e, built(ts, ld, es, v2, nd)), extra_site(ts, ld, es, v2, nd, j, f, b)) : keeps_on(q, n, _, p, ks)
      kept_site(e, q, n, built(ts, ld, es, v2, nd), p, ks, extra_fine(ts, ld, es, v2, nd, j, hm, f, fe, pe), void_kept(q, n, p, ts, ld, es, vs, nd, z, St.eL_Nat(e, ks), h, b, g, fv, pv, w))

def fine_fits(+w: Nat, +ps: +List<B.Tile>, +h: M.Yes(Be.fine(w, ps))) -> M.Yes(Sw.fits(w, B.Tile, ps)):
  Si.fit_of(w, ps, M.left(Pa.fitsL_Tile(w, ps), Si.calm(w, ps) && Bool.not(B.has_tray(ps)), h))

def void_order(+ts: +List<B.Tile>, +ld: B.Leads, +es: +List<B.Tile>, +vs: +List<B.Tile>, +nd: +List<Nat>, +z: Nat, +ks: +List<Nat>, +h: M.Yes(sound(B.places_of(built(ts, ld, es, vs, nd)))), +g: M.Yes(Sw.fits(z, B.Tile, vs)), +fv: M.Yes(free(vs)), +pv: M.Yes(Nr.parted(z, vs)),
  +s: M.Yes(L.shuffled(ks, B.order(B.places_of(built(ts, ld, es, Sw.at(z, B.Tile, vs), nd)), 0n)))) -> M.Yes(L.shuffled(St.eL_Nat(void_spot(ts, ld, es, z), ks), B.order(B.places_of(built(ts, ld, es, vs, nd)), 0n))):
  +w = void_spot(ts, ld, es, z)
  +ps = B.places_of(built(ts, ld, es, vs, nd))
  In.shuffled_at(w, ps, ks, fine_fits(w, ps, void_fine(ts, ld, es, vs, nd, z, h, g, fv, pv)),
    (%Equal.sym(+List<B.Tile>, Sw.at(w, B.Tile, ps), B.places_of(built(ts, ld, es, Sw.at(z, B.Tile, vs), nd)), void_places(ts, ld, es, vs, nd, z)) : M.Yes(L.shuffled(ks, B.order(_, 0n))); s))

def pass_order(m: Maybe<&2, Nat>, +ts: +List<B.Tile>, +ld: B.Leads, +es: +List<B.Tile>, +vs: +List<B.Tile>, +nd: +List<Nat>, +z: Nat, +ks: +List<Nat>, +h: M.Yes(sound(B.places_of(built(ts, ld, es, vs, nd)))),
  +f: M.Yes(may_fit(m, es)), +g: M.Yes(Sw.fits(z, B.Tile, vs)), +fv: M.Yes(free(vs)), +pv: M.Yes(Nr.parted(z, vs)), +fe: M.Yes(free(es)), +pe: M.Yes(may_part(m, es)), +s: M.Yes(L.shuffled(ks, B.order(B.places_of(built(ts, ld, may_at(m, es), Sw.at(z, B.Tile, vs), nd)), 0n)))) ->
    M.Yes(L.shuffled(back_of(m, ts, ld, es, z, ks), B.order(B.places_of(built(ts, ld, es, vs, nd)), 0n))):
  match m:
    case None{}:
      void_order(ts, ld, es, vs, nd, z, ks, h, g, fv, pv, s)
    case Some{+j}:
      +v2 = Sw.at(z, B.Tile, vs)
      +w = extra_spot(ts, ld, j)
      +mid = B.places_of(built(ts, ld, es, v2, nd))
      +hm = {%void_places(ts, ld, es, vs, nd, z) : M.Yes(sound(_))
        sound_at(void_spot(ts, ld, es, z), B.places_of(built(ts, ld, es, vs, nd)), h) : M.Yes(sound(mid))}
      void_order(ts, ld, es, vs, nd, z, St.eL_Nat(w, ks), h, g, fv, pv,
        In.shuffled_at(w, mid, ks, fine_fits(w, mid, extra_fine(ts, ld, es, v2, nd, j, hm, f, fe, pe)),
          (%Equal.sym(+List<B.Tile>, Sw.at(w, B.Tile, mid), B.places_of(built(ts, ld, Sw.at(j, B.Tile, es), v2, nd)), extra_places(ts, ld, es, v2, nd, j, f)) : M.Yes(L.shuffled(ks, B.order(_, 0n))); s)))

# ---- The port rules ----

def some_at(z: Nat, outs: +List<P.Outlet>) -> {B.some_outlet(Sw.at(z, P.Outlet, outs)) == B.some_outlet(outs) : Bool}:
  match z outs:
    case 0n Nil{}:
      {==}
    case 0n Con{a, Nil{}}:
      {==}
    case 0n Con{a, Con{b, r}}:
      {==}
    case 1n+z Nil{}:
      {==}
    case 1n+z Con{a, r}:
      {==}

def and_turn(a: Bool, b: Bool, +c: Bool) -> {(b && (a && c)) == (a && (b && c)) : Bool}:
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def leave_at(z: Nat, outs: +List<P.Outlet>, +ts: +List<B.Tile>, +b: B.Bounds) -> {B.outlets_ok(Sw.at(z, P.Outlet, outs), ts, b) == B.outlets_ok(outs, ts, b) : Bool}:
  match z outs:
    case 0n Nil{}:
      {==}
    case 0n Con{a, Nil{}}:
      {==}
    case 0n Con{P.Outlet{+x, +y, +dir}, Con{P.Outlet{+u, +v, +to}, +r}}:
      and_turn(B.outlet_at(B.find(ts, 0n, x, y), b, x, y, dir), B.outlet_at(B.find(ts, 0n, u, v), b, u, v, to), B.outlets_ok(r, ts, b))
    case 1n+z Nil{}:
      {==}
    case 1n++z Con{P.Outlet{+x, +y, +dir}, +r}:
      Equal.cong(Bool, Bool, t => B.outlet_at(B.find(ts, 0n, x, y), b, x, y, dir) && t, B.outlets_ok(Sw.at(z, P.Outlet, r), ts, b), B.outlets_ok(r, ts, b), leave_at(z, r, ts, b))

# The design with the two outlets changed.
def let_out(z: Nat, d: B.Design) -> B.Design:
  match d:
    case B.Design{layout, ins, outs, grid}:
      B.Design{layout, ins, Sw.at(z, P.Outlet, outs), grid}

def outs_of(d: B.Design) -> +List<P.Outlet>:
  match d:
    case B.Design{layout, ins, outs, grid}:
      outs

def rules_at(+z: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +c: Rate.Rate, +s: Rate.Rate) ->
    {Le.rules(B.bounds(ts), B.smelters(ts), ins, Sw.at(z, P.Outlet, outs), grid, c, s, B.inlets_ok(ins, ts, B.bounds(ts)), B.outlets_ok(Sw.at(z, P.Outlet, outs), ts, B.bounds(ts)), B.all_nodes(grid, ts)) ==
      Le.rules(B.bounds(ts), B.smelters(ts), ins, outs, grid, c, s, B.inlets_ok(ins, ts, B.bounds(ts)), B.outlets_ok(outs, ts, B.bounds(ts)), B.all_nodes(grid, ts)) : Bool}:
  +b = B.bounds(ts)
  +n = B.smelters(ts)
  +i = B.inlets_ok(ins, ts, b)
  +g = B.all_nodes(grid, ts)
  +o = B.outlets_ok(outs, ts, b)
  %Equal.sym(Bool, B.outlets_ok(Sw.at(z, P.Outlet, outs), ts, b), o, leave_at(z, outs, ts, b)) : {Le.rules(b, n, ins, Sw.at(z, P.Outlet, outs), grid, c, s, i, _, g) == Le.rules(b, n, ins, outs, grid, c, s, i, o, g) : Bool}
  Equal.cong(Bool, Bool, t => B.box_ok(b) && (Nat.is_lt(0n, n) && (t && (i && (o && (Rate.is_le(P.total(ins, M.Coal{}), c) && (Rate.is_le(P.total(ins, M.Sand{}), s) && (B.minimal(B.inlets_of(ins, M.Coal{}), c) && (B.minimal(B.inlets_of(ins, M.Sand{}), s) && (B.some_link(grid) && (P.distinct(grid) && g)))))))))),
    B.some_outlet(Sw.at(z, P.Outlet, outs)), B.some_outlet(outs), some_at(z, outs))
