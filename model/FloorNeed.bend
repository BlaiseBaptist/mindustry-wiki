import Base
import ../Inventory.bend as I
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorRoom.bend as R
import ./FloorTouch.bend as T
import ./FloorWork.bend as W
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# What GenLaw.works asks of the number of machines: a print that keeps a request
# has enough machines that something hands to (needs). The way: let every inlet
# bring an item every tick. That is a fair supply, since no inlet guarantees
# more, and then the work done is at most a tick's for each such machine.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- An item every tick at every inlet ----

def slow(r: Rate.Rate) -> Bool:
  match r:
    case Rate.Rate{n, p}:
      Nat.is_le(n, 1n+p)

def all_slow(gs: +List<Rate.Rate>) -> Bool:
  match gs:
    case Nil{}:
      True{}
    case Con{r, rest}:
      Bool.and(slow(r), all_slow(rest))

def ones(gs: +List<Rate.Rate>) -> +List<Bool>:
  match gs:
    case Nil{}:
      Nil{}
    case Con{r, rest}:
      True{} <> ones(rest)

def flood(n: Nat, +bs: +List<Bool>) -> +List<S.Haul>:
  match n:
    case 0n:
      Nil{}
    case 1n+p:
      S.Haul{bs} <> flood(p, bs)

def flood_ticks(n: Nat, +bs: +List<Bool>) -> {S.ticks(flood(n, bs)) == n : Nat}:
  match n:
    case 0n:
      {==}
    case 1n+p:
      A.succ_cong(S.ticks(flood(p, bs)), p, flood_ticks(p, bs))

# An inlet that brings an item a tick, or guarantees none, owes nothing.
def free(r: Rate.Rate, came: Bool) -> Bool:
  match r came:
    case Rate.Rate{n, p} True{}:
      Nat.is_le(n, 1n+p)
    case Rate.Rate{n, p} False{}:
      Nat.is_eq(n, 0n)

def sub_le(a: Nat, b: Nat, y: Yes(Nat.is_le(a, b))) -> {Nat.sub(a, b) == 0n : Nat}:
  match a b:
    case 0n b:
      S.sub_zero(b)
    case 1n+x 0n:
      Empty.absurd({Nat.sub(1n+x, 0n) == 0n : Nat}, M.clash(y))
    case 1n+x 1n+z:
      sub_le(x, z, y)

def owes_none(full: Bool, r: Rate.Rate, came: Bool, y: Yes(free(r, came))) -> {S.owed(full, r, came, 0n) == 0n : Nat}:
  match full:
    case True{}:
      {==}
    case False{}:
      match r came:
        case Rate.Rate{+n, +p} True{}:
          %Equal.sym(Nat, Nat.add(n, 0n), n, A.add_zero(n)) : {Nat.sub(_, 1n+p) == 0n : Nat}
          sub_le(n, 1n+p, y)
        case Rate.Rate{+n, +p} False{}:
          Equal.trans(Nat, Nat.add(n, 0n), n, 0n, A.add_zero(n), A.eq_of_is_eq(n, 0n, y))

def slow_free(r: Rate.Rate, y: Yes(slow(r))) -> Yes(free(r, True{})):
  match r:
    case Rate.Rate{n, p}:
      y

def frees(gs: +List<Rate.Rate>, i: Nat, y: Yes(all_slow(gs))) -> Yes(free(S.nth_rate(gs, i), S.nth_bool(ones(gs), i))):
  match gs i:
    case Nil{} i:
      {==}
    case Con{+r, +rest} 0n:
      slow_free(r, M.left(slow(r), all_slow(rest), y))
    case Con{+r, +rest} 1n+k:
      frees(rest, k, M.right(slow(r), all_slow(rest), y))

def settled(n: Nat, +bs: +List<Bool>, +i: Nat, +r: Rate.Rate, +m: G.Plant, +s: G.State, +y: Yes(free(r, S.nth_bool(bs, i)))) -> Yes(S.settles(L.seen(flood(n, bs), i, m, s), r, 0n)):
  match n:
    case 0n:
      {==}
    case 1n++p:
      +z = {L.after(m, S.Haul{bs}, s) : G.State}
      +full = {Nat.is_le(5n, S.nth_nat(L.levels_of(z), i)) : Bool}
      %Equal.sym(Nat, S.owed(full, r, S.nth_bool(bs, i), 0n), 0n, owes_none(full, r, S.nth_bool(bs, i), y)) :
        Yes(Bool.and(Nat.is_le(_, S.part_max(r)), S.settles(L.seen(flood(p, bs), i, m, z), r, _)))
      M.joined(Nat.is_le(0n, S.part_max(r)), S.settles(L.seen(flood(p, bs), i, m, z), r, 0n), A.zero_le(S.part_max(r)), settled(p, bs, i, r, m, z, y))

# The flood is fair for every print whose inlets guarantee at most an item a tick.
def fair(+n: Nat, +gs: +List<Rate.Rate>, +m: G.Plant, +s: G.State, +y: Yes(all_slow(gs))) -> L.Fair(gs, flood(n, ones(gs)), m, s):
  +i => S.settled_enough(S.nth_rate(gs, i), L.seen(flood(n, ones(gs)), i, m, s), settled(n, ones(gs), i, S.nth_rate(gs, i), m, s, frees(gs, i, y)))

# ---- No inlet of a legal print guarantees more ----

def calm(r: Rate.Rate) -> Bool:
  slow(Rate.per_tick(r))

def den_one(b: G.Block) -> {Rate.den(L.carries(b)) == 1n : Nat}:
  match b:
    case G.Factory{k}:
      {==}
    case G.Node{}:
      {==}
    case G.Large{}:
      {==}
    case G.Conveyor{}:
      {==}
    case G.Titanium{}:
      {==}
    case G.Armored{}:
      {==}
    case G.Plastanium{}:
      {==}
    case G.Junction{}:
      {==}
    case G.Bridge{}:
      {==}
    case G.Phase{}:
      {==}
    case G.Sorter{}:
      {==}
    case G.Inverted{}:
      {==}
    case G.Router{}:
      {==}
    case G.Distributor{}:
      {==}
    case G.Overflow{}:
      {==}
    case G.Underflow{}:
      {==}
    case G.Unloader{}:
      {==}
    case G.Driver{}:
      {==}
    case G.Void{}:
      {==}

def most(b: G.Block) -> Yes(Nat.is_le(Rate.num(L.carries(b)), 60n)):
  match b:
    case G.Factory{k}:
      {==}
    case G.Node{}:
      {==}
    case G.Large{}:
      {==}
    case G.Conveyor{}:
      {==}
    case G.Titanium{}:
      {==}
    case G.Armored{}:
      {==}
    case G.Plastanium{}:
      {==}
    case G.Junction{}:
      {==}
    case G.Bridge{}:
      {==}
    case G.Phase{}:
      {==}
    case G.Sorter{}:
      {==}
    case G.Inverted{}:
      {==}
    case G.Router{}:
      {==}
    case G.Distributor{}:
      {==}
    case G.Overflow{}:
      {==}
    case G.Underflow{}:
      {==}
    case G.Unloader{}:
      {==}
    case G.Driver{}:
      {==}
    case G.Void{}:
      {==}

def carried_go(+b: G.Block, +n: Nat, +p: Nat, y: Yes(Rate.is_le(Rate.Rate{n, p}, L.carries(b)))) -> Yes(Nat.is_le(n, Nat.mul(Rate.num(L.carries(b)), 1n+p))):
  %A.mul_one(n) : Yes(Nat.is_le(_, Nat.mul(Rate.num(L.carries(b)), 1n+p)))
  %den_one(b) : Yes(Nat.is_le(Nat.mul(n, _), Nat.mul(Rate.num(L.carries(b)), 1n+p)))
  y

def carried_calm(+b: G.Block, r: Rate.Rate, y: Yes(Rate.is_le(r, L.carries(b)))) -> Yes(calm(r)):
  match r:
    case Rate.Rate{+n, +p}:
      A.le_trans(n, Nat.mul(Rate.num(L.carries(b)), 1n+p), Nat.mul(60n, 1n+p), carried_go(b, n, p, y),
        A.mul_le_mul_r(Rate.num(L.carries(b)), 60n, 1n+p, most(b)))

def calm_ins(ins: +List<G.Inlet>) -> Bool:
  match ins:
    case Nil{}:
      True{}
    case Con{G.Inlet{x, y, from, item, rate}, rest}:
      Bool.and(calm(rate), calm_ins(rest))

def inlet_calm(s: Maybe<&2, G.Spot>, +r: G.Recipe, +b: B.Bounds, +x: Nat, +y: Nat, +from: Game.Rot, +item: Nat, +rate: Rate.Rate, h: Yes(L.inlet_at(s, r, b, x, y, from, item, rate))) -> Yes(calm(rate)):
  match s:
    case None{}:
      Empty.absurd(Yes(calm(rate)), M.clash(h))
    case Some{G.Spot{k, G.Tile{+blk, tx, ty, rot, set, to, links}}}:
      carried_calm(blk, rate, M.right(L.is_input(r, item), Rate.is_le(rate, L.carries(blk)),
        M.right(B.looks_out(b, x, y, from), L.is_input(r, item) && Rate.is_le(rate, L.carries(blk)),
          M.right(L.is_port(blk), B.looks_out(b, x, y, from) && (L.is_input(r, item) && Rate.is_le(rate, L.carries(blk))), h))))

def inlets_calm(ins: +List<G.Inlet>, +r: G.Recipe, +tiles: +List<G.Tile>, +b: B.Bounds, +h: Yes(L.inlets_ok(ins, r, tiles, b))) -> Yes(calm_ins(ins)):
  match ins:
    case Nil{}:
      {==}
    case Con{G.Inlet{+x, +y, +from, +item, +rate}, +rest}:
      +a = {L.inlet_at(G.find(tiles, 0n, x, y), r, b, x, y, from, item, rate) : Bool}
      M.joined(calm(rate), calm_ins(rest), inlet_calm(G.find(tiles, 0n, x, y), r, b, x, y, from, item, rate, M.left(a, L.inlets_ok(rest, r, tiles, b), h)),
        inlets_calm(rest, r, tiles, b, M.right(a, L.inlets_ok(rest, r, tiles, b), h)))

def lead_rate(l: G.Lead) -> Rate.Rate:
  match l:
    case G.Lead{item, entry, at, dir, rate}:
      rate

def calm_leads(ls: +List<G.Lead>) -> Bool:
  match ls:
    case Nil{}:
      True{}
    case Con{l, r}:
      Bool.and(calm(lead_rate(l)), calm_leads(r))

def led_calm(e: G.Entry, s: Maybe<&2, G.Spot>, +k: Nat, +x: Nat, +y: Nat, +from: Game.Rot, +item: Nat, +rate: Rate.Rate, +rest: G.Leads, +k2: Nat, +a: Yes(calm(rate)), +b: Yes(calm_leads(G.leads_of(rest)))) ->
    Yes(calm_leads(G.leads_of(G.join(G.led(e, s, k, x, y, from, item, rate), k2, rest)))):
  match e rest:
    case G.Direct{} G.Leads{+es, +ls, +gs}:
      M.joined(calm(rate), calm_leads(ls), a, b)
    case G.Pushed{c} G.Leads{+es, +ls, +gs}:
      M.joined(calm(rate), calm_leads(ls), a, b)
    case G.Beamed{+c} G.Leads{+es, +ls, +gs}:
      M.joined(calm(rate), calm_leads(ls), a, b)

def leads_calm(ins: +List<G.Inlet>, +tiles: +List<G.Tile>, +k: Nat, +h: Yes(calm_ins(ins))) -> Yes(calm_leads(G.leads_of(G.leads(ins, tiles, k)))):
  match ins:
    case Nil{}:
      {==}
    case Con{G.Inlet{+x, +y, +from, +item, +rate}, +rest}:
      +sp = {G.find(tiles, 0n, 4n+x, 4n+y) : Maybe<&2, G.Spot>}
      +l = {G.led(G.entry_kind(sp, from, rate), sp, k, 4n+x, 4n+y, from, item, rate) : G.Led}
      led_calm(G.entry_kind(sp, from, rate), sp, k, 4n+x, 4n+y, from, item, rate, G.leads(rest, tiles, G.next(l, k)), k,
        M.left(calm(rate), calm_ins(rest), h), leads_calm(rest, tiles, G.next(l, k), M.right(calm(rate), calm_ins(rest), h)))

def keep_calm(yes: Bool, +l: G.Lead, +rest: +List<G.Lead>, a: Yes(calm(lead_rate(l))), +b: Yes(calm_leads(rest))) -> Yes(calm_leads(G.keep(yes, l, rest))):
  match yes:
    case True{}:
      M.joined(calm(lead_rate(l)), calm_leads(rest), a, b)
    case False{}:
      b

def group_calm(ls: +List<G.Lead>, +item: Nat, +want: Bool, +h: Yes(calm_leads(ls))) -> Yes(calm_leads(G.group(ls, item, want))):
  match ls:
    case Nil{}:
      {==}
    case Con{+l, +rest}:
      keep_calm(Bool.not(Bool.xor(Nat.is_eq(G.lead_item(l), item), want)), l, G.group(rest, item, want), M.left(calm(lead_rate(l)), calm_leads(rest), h),
        group_calm(rest, item, want, M.right(calm(lead_rate(l)), calm_leads(rest), h)))

def both_calm(a: +List<G.Lead>, +b: +List<G.Lead>, +x: Yes(calm_leads(a)), +y: Yes(calm_leads(b))) -> Yes(calm_leads(List.append(&2, G.Lead, a, b))):
  match a:
    case Nil{}:
      y
    case Con{+l, +r}:
      M.joined(calm(lead_rate(l)), calm_leads(List.append(&2, G.Lead, r, b)), M.left(calm(lead_rate(l)), calm_leads(r), x), both_calm(r, b, M.right(calm(lead_rate(l)), calm_leads(r), x), y))

def feeds_slow(ls: +List<G.Lead>, +k: Nat, +h: Yes(calm_leads(ls))) -> Yes(all_slow(L.feed_rates(G.feeds_of(ls, k)))):
  match ls:
    case Nil{}:
      {==}
    case Con{G.Lead{item, entry, at, dir, +rate}, +rest}:
      M.joined(calm(rate), all_slow(L.feed_rates(G.feeds_of(rest, 1n+k))), M.left(calm(rate), calm_leads(rest), h), feeds_slow(rest, 1n+k, M.right(calm(rate), calm_leads(rest), h)))

def asked_slow(d: G.Design, h: Yes(calm_ins(L.inlets(d)))) -> Yes(all_slow(L.asked(d))):
  match d:
    case G.Design{G.Layout{w, h0, +tiles}, +ins, +outs, grid}:
      +ts = {G.shift(tiles) : +List<G.Tile>}
      +ld = {G.leads(ins, ts, G.tlen(ts)) : G.Leads}
      +ls = {G.leads_of(ld) : +List<G.Lead>}
      +c = {leads_calm(ins, ts, G.tlen(ts), h) : Yes(calm_leads(ls))}
      feeds_slow(G.grouped(ls), Nat.add(G.tlen(ts), Nat.add(G.tlen(G.extra_of(ld)), G.tlen(G.drain_extra(G.drains(outs, ts))))),
        both_calm(G.group(ls, G.first_item(ls), True{}), G.group(ls, G.first_item(ls), False{}), group_calm(ls, G.first_item(ls), True{}, c), group_calm(ls, G.first_item(ls), False{}, c)))

def legal_calm(d: G.Design, +q: L.Request, +h: Yes(L.legal(d, q))) -> Yes(calm_ins(L.inlets(d))):
  match d:
    case G.Design{G.Layout{+w, +h0, +tiles}, +ins, +outs, +grid}:
      +d0 = {G.Design{G.Layout{w, h0, tiles}, ins, outs, grid} : G.Design}
      +b = {L.bounds(tiles) : B.Bounds}
      +r = {L.recipe_of(q) : G.Recipe}
      +e = {(B.some_link(grid) || Bool.not(L.needs_power(tiles))) && (P.distinct(grid) && L.all_nodes(grid, tiles)) : Bool}
      +o = {L.outlets_ok(outs, tiles, b) && e : Bool}
      +i = {L.inlets_ok(ins, r, tiles, b) && o : Bool}
      +p = {M.left(L.ports_ok(d0, q), L.supplied_ok(G.kinds_of(r), 0n, ins, q), M.right(L.all_known(tiles, r) && G.placed(d0), L.ports_ok(d0, q) && L.supplied_ok(G.kinds_of(r), 0n, ins, q), h)) : Yes(L.ports_ok(d0, q))}
      inlets_calm(ins, r, tiles, b, M.left(L.inlets_ok(ins, r, tiles, b), o,
        M.right(B.some_outlet(outs), i, M.right(Nat.is_lt(0n, L.makers(tiles)), B.some_outlet(outs) && i,
          M.right(B.box_ok(b), Nat.is_lt(0n, L.makers(tiles)) && (B.some_outlet(outs) && i), p)))))

# ---- The design's own rates are an offer ----

def offer_none(ins: +List<G.Inlet>, +before: +List<G.Inlet>, +tiles: +List<G.Tile>, +q: L.Request) -> Yes(L.offer(ins, Nil{}, before, tiles, q)):
  match ins:
    case Nil{}:
      {==}
    case Con{G.Inlet{x, y, from, item, old}, r}:
      {==}

def refit_none(ins: +List<G.Inlet>) -> {L.refit(ins, Nil{}) == ins : +List<G.Inlet>}:
  match ins:
    case Nil{}:
      {==}
    case Con{G.Inlet{x, y, from, item, old}, r}:
      {==}

def supplied_none(d: G.Design) -> {L.supplied(d, Nil{}) == d : G.Design}:
  match d:
    case G.Design{+l, +ins, +outs, +grid}:
      Equal.cong(+List<G.Inlet>, G.Design, z => G.Design{l, z, outs, grid}, L.refit(ins, Nil{}), ins, refit_none(ins))

def suits_self(ins: +List<G.Inlet>) -> Yes(L.suits(ins, ins)):
  match ins:
    case Nil{}:
      {==}
    case Con{G.Inlet{x, y, from, item, +r}, +rest}:
      M.joined(Bool.not(B.fast(r)) || Rate.is_le(S.eleven(), r), L.suits(rest, rest), S.fast_eleven(r, B.fast(r), {==}), suits_self(rest))

# ---- Enough machines ----

# The machines that may work at the start x. g: an item they don't need.
def busy_of(x: G.Live, +g: Nat) -> Nat:
  match x:
    case G.Live{G.Plant{+parts, +feeds, gauge}, +s}:
      W.busy(W.cells_of(s), G.Plant{parts, feeds, 0n}, W.cells_of(s), 0n, g)

def any_gauge(xs: +List<G.Cell>, +parts: +List<G.Part>, +feeds: +List<G.Feed>, +a: Nat, +cs: +List<G.Cell>, +k: Nat, +g: Nat) ->
    {W.busy(xs, G.Plant{parts, feeds, a}, cs, k, g) == W.busy(xs, G.Plant{parts, feeds, 0n}, cs, k, g) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{c, r}:
      Equal.cong(Nat, Nat, z => Nat.add(W.one(W.mark(G.Plant{parts, feeds, a}, cs, k, g)), z), W.busy(r, G.Plant{parts, feeds, a}, cs, 1n+k, g), W.busy(r, G.Plant{parts, feeds, 0n}, cs, 1n+k, g),
        any_gauge(r, parts, feeds, a, cs, 1n+k, g))

# r a tick, for n copies with u machines each.
def Fits(+r: Rate.Rate, +n: Nat, +u: Nat) -> Data:
  Yes(Nat.is_le(Rate.num(r), Nat.mul(Rate.den(r), Nat.mul(n, u))))

def over(+x: Nat, +c: Nat) -> Yes(Nat.is_lt(Nat.add(x, c), Nat.add(1n+c, x))):
  %A.add_comm(c, x) : Yes(Nat.is_lt(_, 1n+Nat.add(c, x)))
  A.lt_succ(Nat.add(c, x))

def steady_go(+a: Nat, +b: Nat, +c: Nat, t: Bool, e: {Nat.is_le(a, b) == t : Bool}, y: Yes(Nat.is_le(Nat.mul(a, 1n+c), Nat.add(Nat.mul(b, 1n+c), c)))) -> Yes(t):
  match t:
    case True{}:
      {==}
    case False{}:
      +l = {A.mul_le_mul_r(1n+b, a, 1n+c, A.succ_le_of_lt(b, a, A.lt_of_le_false(a, b, e))) : Yes(Nat.is_le(Nat.mul(1n+b, 1n+c), Nat.mul(a, 1n+c)))}
      Empty.absurd(Yes(False{}), A.lt_not_le(Nat.add(Nat.mul(b, 1n+c), c), Nat.mul(a, 1n+c),
        A.lt_le_trans(Nat.add(Nat.mul(b, 1n+c), c), Nat.mul(1n+b, 1n+c), Nat.mul(a, 1n+c), over(Nat.mul(b, 1n+c), c), l), y))

# If a ticks' worth is within b ticks' plus a constant for every length, a <= b.
def steady_le(+a: Nat, +b: Nat, +c: Nat, y: Yes(Nat.is_le(Nat.mul(a, 1n+c), Nat.add(Nat.mul(b, 1n+c), c)))) -> Yes(Nat.is_le(a, b)):
  steady_go(a, b, c, Nat.is_le(a, b), {==}, y)

def swap3(+d: Nat, +n: Nat, +t: Nat, +u: Nat) -> {Nat.mul(d, Nat.mul(n, Nat.mul(t, u))) == Nat.mul(Nat.mul(d, Nat.mul(n, u)), t) : Nat}:
  %A.mul_comm(u, t) : {Nat.mul(d, Nat.mul(n, _)) == Nat.mul(Nat.mul(d, Nat.mul(n, u)), t) : Nat}
  %A.mul_assoc(n, u, t) : {Nat.mul(d, _) == Nat.mul(Nat.mul(d, Nat.mul(n, u)), t) : Nat}
  Equal.sym(Nat, Nat.mul(Nat.mul(d, Nat.mul(n, u)), t), Nat.mul(d, Nat.mul(Nat.mul(n, u), t)), A.mul_assoc(d, Nat.mul(n, u), t))

# num T <= den n gained + c with gained <= T u and T = 1 + c.
def fits_at(+rt: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, +parts: +List<G.Part>, +feeds: +List<G.Feed>, +name: Nat, +s: G.State, +g: Nat, +c: Nat,
  y: I.covers(Nat.mul(Rate.num(rt), S.ticks(flood(1n+c, ones(gs)))), Nat.add(Nat.mul(Rate.den(rt), Nat.mul(n, L.gained(~(y => L.work(y)), flood(1n+c, ones(gs)), G.Plant{parts, feeds, name}, s))), c))) ->
    Fits(rt, n, busy_of(G.Live{G.Plant{parts, feeds, name}, s}, g)):
  +w = {flood(1n+c, ones(gs)) : +List<S.Haul>}
  +m = {G.Plant{parts, feeds, name} : G.Plant}
  +v = {L.gained(~(y => L.work(y)), w, m, s) : Nat}
  +cs = {W.cells_of(s) : +List<G.Cell>}
  +u = {W.busy(cs, m, cs, 0n, g) : Nat}
  +de = {Rate.den(rt) : Nat}
  +t = {flood_ticks(1n+c, ones(gs)) : {S.ticks(w) == 1n+c : Nat}}
  +a = {A.le_of_covers(Nat.mul(Rate.num(rt), S.ticks(w)), Nat.add(Nat.mul(de, Nat.mul(n, v)), c), y) : Yes(Nat.is_le(Nat.mul(Rate.num(rt), S.ticks(w)), Nat.add(Nat.mul(de, Nat.mul(n, v)), c)))}
  +b = {A.mul_le_mul_l(de, Nat.mul(n, v), Nat.mul(n, Nat.mul(S.ticks(w), u)), A.mul_le_mul_l(n, v, Nat.mul(S.ticks(w), u), W.only_busy(w, m, s, g))) :
    Yes(Nat.is_le(Nat.mul(de, Nat.mul(n, v)), Nat.mul(de, Nat.mul(n, Nat.mul(S.ticks(w), u)))))}
  +z = {A.le_trans(Nat.mul(Rate.num(rt), S.ticks(w)), Nat.add(Nat.mul(de, Nat.mul(n, v)), c), Nat.add(Nat.mul(de, Nat.mul(n, Nat.mul(S.ticks(w), u))), c), a,
    A.add_le_add_r(Nat.mul(de, Nat.mul(n, v)), Nat.mul(de, Nat.mul(n, Nat.mul(S.ticks(w), u))), c, b)) : Yes(Nat.is_le(Nat.mul(Rate.num(rt), S.ticks(w)), Nat.add(Nat.mul(de, Nat.mul(n, Nat.mul(S.ticks(w), u))), c)))}
  +z2 = {(%t : Yes(Nat.is_le(Nat.mul(Rate.num(rt), _), Nat.add(Nat.mul(de, Nat.mul(n, Nat.mul(_, u))), c))); z) : Yes(Nat.is_le(Nat.mul(Rate.num(rt), 1n+c), Nat.add(Nat.mul(de, Nat.mul(n, Nat.mul(1n+c, u))), c)))}
  %any_gauge(cs, parts, feeds, name, cs, 0n, g) : Yes(Nat.is_le(Rate.num(rt), Nat.mul(de, Nat.mul(n, _))))
  steady_le(Rate.num(rt), Nat.mul(de, Nat.mul(n, u)), c,
    (%swap3(de, n, 1n+c, u) : Yes(Nat.is_le(Nat.mul(Rate.num(rt), 1n+c), Nat.add(_, c))); z2))

def fits_go(+rt: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, +parts: +List<G.Part>, +feeds: +List<G.Feed>, +name: Nat, +s: G.State, +g: Nat, +sl: Yes(all_slow(gs)), h: L.sure(~(y => L.work(y)), rt, n, gs, G.Plant{parts, feeds, name}, s)) ->
    Fits(rt, n, busy_of(G.Live{G.Plant{parts, feeds, name}, s}, g)):
  (+c, f) = h
  fits_at(rt, n, gs, parts, feeds, name, s, g, c, f(flood(1n+c, ones(gs)), fair(1n+c, gs, G.Plant{parts, feeds, name}, s, sl)))

def fits_live(+rt: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, x: G.Live, +name: Nat, +g: Nat, +sl: Yes(all_slow(gs)), h: L.sure_from(~(y => L.work(y)), rt, n, gs, G.aim(name, x))) -> Fits(rt, n, busy_of(x, g)):
  match x:
    case G.Live{G.Plant{+parts, +feeds, gauge}, +s}:
      fits_go(rt, n, gs, parts, feeds, name, s, g, sl, h)

# Every kind of machine's share of the work, as in GenLaw.Works.
def Needs(ts: +List<G.Toil>, +w: Rate.Rate, +n: Nat, +u: Nat) -> Data:
  match ts:
    case Nil{}:
      Unit
    case Con{G.Toil{name, +ticks}, rest}:
      M.Both(Fits(Rate.per_tick(L.times(ticks, w)), n, u), Needs(rest, w, n, u))

def needs_all(ts: +List<G.Toil>, +w: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, +x: G.Live, +g: Nat, +sl: Yes(all_slow(gs)), h: L.Works(ts, w, n, gs, x)) -> Needs(ts, w, n, busy_of(x, g)):
  match ts:
    case Nil{}:
      Unit{}
    case Con{G.Toil{+name, +ticks}, +rest}:
      (a, b) = h
      (fits_live(Rate.per_tick(L.times(ticks, w)), n, gs, x, name, g, sl, a), needs_all(rest, w, n, gs, x, g, sl, b))

def second(-A: Type, -B: Type, h: A & B) -> B:
  (a, b) = h
  b

def kept(+q: L.Request, +d: G.Design, +n: Nat, +l: B.Luck, k: L.keeps_any(q, d, n)) -> L.holds(q, n, d, L.asked(d), l):
  +e = {supplied_none(d) : {L.supplied(d, Nil{}) == d : G.Design}}
  %e : L.holds(q, n, _, L.asked(_), l)
  k(Nil{}, Nil{}, offer_none(L.inlets(d), Nil{}, G.tiles_of(d), L.split(q, Nat.sub(n, 1n))), offer_none(L.inlets(d), Nil{}, G.tiles_of(d), L.split(q, Nat.sub(n, 1n))),
    suits_self(L.inlets(L.supplied(d, Nil{}))), l)

# The start of design d under Float timing.
def begin(+q: L.Request, +d: G.Design, +l: B.Luck) -> G.Live:
  L.start(G.Job{L.recipe_of(q), d, M.Float{}, l})

# ENOUGH MACHINES THAT GET SOMETHING. q: a request for any recipe; n copies of
# the design d keep it; l: any luck; g: an item that the machines don't need.
# Then a tick's work for what is wanted is at most n times the machines of d that
# may work.
law needs:
  for +q: L.Request
  for +d: G.Design
  for +n: Nat
  for +l: B.Luck
  for +g: Nat
  for h: L.works(q, d, n)
  Needs(G.toils_of(L.recipe_of(q)), L.wanted_of(q), n, busy_of(begin(q, d, l), g))

def needs(q, d, n, l, g, h):
  (+le, k) = h
  needs_all(G.toils_of(L.recipe_of(q)), L.wanted_of(q), n, L.asked(d), begin(q, d, l), g, asked_slow(d, legal_calm(d, L.split(q, Nat.sub(n, 1n)), le)),
    second(L.sure_from(~G.report, Rate.per_tick(L.wanted_of(q)), n, L.asked(d), L.start(G.Job{L.recipe_of(q), d, M.Nominal{}, l})), L.Works(G.toils_of(L.recipe_of(q)), L.wanted_of(q), n, L.asked(d), begin(q, d, l)), kept(q, d, n, l, k)))
