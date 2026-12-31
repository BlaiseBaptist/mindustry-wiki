import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Built.bend as Bu
import ./Game.bend as Game
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Swap.bend as Sw
import ./SwapNear.bend as Nr
import ./SwapParts.bend as Pa
import ./SwapSite.bend as Si
import ./SwapStart.bend as Sr
import ./SwapStep.bend as St

# Two neighbours in the file change places. The site: what stands outside the
# ports, the feeds and the grid. Then the machine at its start, start_at.

# ---- The order of building ----

def count_no(+z: Nat, xs: +List<Nat>, +j: Nat) -> {L.count(St.eL_Nat(z, xs), Sw.no(z, j)) == L.count(xs, j) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      %Equal.sym(Bool, Nat.is_eq(Sw.no(z, x), Sw.no(z, j)), Nat.is_eq(x, j), Sw.eq_no(z, x, j)) : {Nat.add(M.ones(_), L.count(St.eL_Nat(z, r), Sw.no(z, j))) == Nat.add(M.ones(Nat.is_eq(x, j)), L.count(r, j)) : Nat}
      Equal.cong(Nat, Nat, n => Nat.add(M.ones(Nat.is_eq(x, j)), n), L.count(St.eL_Nat(z, r), Sw.no(z, j)), L.count(r, j), count_no(z, r, j))

def count_back(+z: Nat, +xs: +List<Nat>, +x: Nat) -> {L.count(St.eL_Nat(z, xs), x) == L.count(xs, Sw.no(z, x)) : Nat}:
  %Sw.no_no(z, x) : {L.count(St.eL_Nat(z, xs), _) == L.count(xs, Sw.no(z, x)) : Nat}
  count_no(z, xs, Sw.no(z, x))

def count_order(+z: Nat, +ts: +List<B.Tile>, +j: Nat, +f: M.Yes(Sw.fits(z, B.Tile, ts))) -> {L.count(B.order(Sw.at(z, B.Tile, ts), 0n), j) == L.count(St.eL_Nat(z, B.order(ts, 0n)), j) : Nat}:
  %Nr.from_zero(z) : {L.count(B.order(Sw.at(z, B.Tile, ts), 0n), j) == L.count(St.eL_Nat(_, B.order(ts, 0n)), j) : Nat}
  Sr.order_at(z, ts, 0n, j, f)

def same_count(+z: Nat, +ts: +List<B.Tile>, +ks: +List<Nat>, +x: Nat, +f: M.Yes(Sw.fits(z, B.Tile, ts)), +s: M.Yes(L.shuffled(ks, B.order(Sw.at(z, B.Tile, ts), 0n)))) ->
    {L.count(St.eL_Nat(z, ks), x) == L.count(B.order(ts, 0n), x) : Nat}:
  +y = Sw.no(z, x)
  +o = B.order(ts, 0n)
  +oe = B.order(Sw.at(z, B.Tile, ts), 0n)
  Equal.trans(Nat, L.count(St.eL_Nat(z, ks), x), L.count(ks, y), L.count(o, x), count_back(z, ks, x),
    Equal.trans(Nat, L.count(ks, y), L.count(oe, y), L.count(o, x), Bu.count_same(ks, oe, y, s),
      Equal.trans(Nat, L.count(oe, y), L.count(St.eL_Nat(z, o), y), L.count(o, x), count_order(z, ts, y, f), count_no(z, o, x))))

def within_new(xs: +List<Nat>, +z: Nat, +ts: +List<B.Tile>, +ks: +List<Nat>, +f: M.Yes(Sw.fits(z, B.Tile, ts)), +s: M.Yes(L.shuffled(ks, B.order(Sw.at(z, B.Tile, ts), 0n)))) ->
    M.Yes(L.within(xs, St.eL_Nat(z, ks), B.order(ts, 0n))):
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      M.joined(Nat.is_eq(L.count(St.eL_Nat(z, ks), x), L.count(B.order(ts, 0n), x)), L.within(r, St.eL_Nat(z, ks), B.order(ts, 0n)),
        A.is_eq_of_eq(L.count(St.eL_Nat(z, ks), x), L.count(B.order(ts, 0n), x), same_count(z, ts, ks, x, f, s)), within_new(r, z, ts, ks, f, s))

def within_old(xs: +List<Nat>, +z: Nat, +ts: +List<B.Tile>, +ks: +List<Nat>, +f: M.Yes(Sw.fits(z, B.Tile, ts)), +s: M.Yes(L.shuffled(ks, B.order(Sw.at(z, B.Tile, ts), 0n)))) ->
    M.Yes(L.within(xs, B.order(ts, 0n), St.eL_Nat(z, ks))):
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      M.joined(Nat.is_eq(L.count(B.order(ts, 0n), x), L.count(St.eL_Nat(z, ks), x)), L.within(r, B.order(ts, 0n), St.eL_Nat(z, ks)),
        A.is_eq_of_eq(L.count(B.order(ts, 0n), x), L.count(St.eL_Nat(z, ks), x), Equal.sym(Nat, L.count(St.eL_Nat(z, ks), x), L.count(B.order(ts, 0n), x), same_count(z, ts, ks, x, f, s))),
        within_old(r, z, ts, ks, f, s))

# An order of the new file's blocks is one of the old file's with the numbers changed.
def shuffled_at(+z: Nat, +ts: +List<B.Tile>, +ks: +List<Nat>, +f: M.Yes(Sw.fits(z, B.Tile, ts)), +s: M.Yes(L.shuffled(ks, B.order(Sw.at(z, B.Tile, ts), 0n)))) ->
    M.Yes(L.shuffled(St.eL_Nat(z, ks), B.order(ts, 0n))):
  M.joined(L.within(St.eL_Nat(z, ks), St.eL_Nat(z, ks), B.order(ts, 0n)), L.within(B.order(ts, 0n), B.order(ts, 0n), St.eL_Nat(z, ks)),
    within_new(St.eL_Nat(z, ks), z, ts, ks, f, s), within_old(B.order(ts, 0n), z, ts, ks, f, s))

def nos_nos(+z: Nat, ks: +List<Nat>) -> {St.eL_Nat(z, St.eL_Nat(z, ks)) == ks : +List<Nat>}:
  match ks:
    case Nil{}:
      {==}
    case Con{+k, +r}:
      %Equal.sym(Nat, Sw.no(z, Sw.no(z, k)), k, Sw.no_no(z, k)) : {_ <> St.eL_Nat(z, St.eL_Nat(z, r)) == k <> r : +List<Nat>}
      Equal.cong(+List<Nat>, +List<Nat>, t => k <> t, St.eL_Nat(z, St.eL_Nat(z, r)), r, nos_nos(z, r))

# ---- The print within the site ----

def shift_at(z: Nat, ts: +List<B.Tile>) -> {B.shift(Sw.at(z, B.Tile, ts)) == Sw.at(z, B.Tile, B.shift(ts)) : +List<B.Tile>}:
  match z ts:
    case 0n Nil{}:
      {==}
    case 0n Con{B.Tile{b, x, y, r, i, t, l}, Nil{}}:
      {==}
    case 0n Con{B.Tile{b, x, y, r, i, t, l}, Con{B.Tile{b2, x2, y2, r2, i2, t2, l2}, r3}}:
      {==}
    case 1n+z Nil{}:
      {==}
    case 1n++z Con{B.Tile{+b, +x, +y, +rot, +i, +t, +l}, +r}:
      Equal.cong(+List<B.Tile>, +List<B.Tile>, u => B.Tile{b, 4n+x, 4n+y, rot, i, B.shift_to(t), B.shift_links(l)} <> u, B.shift(Sw.at(z, B.Tile, r)), Sw.at(z, B.Tile, B.shift(r)), shift_at(z, r))

def app(+a: +List<B.Tile>, +b: +List<B.Tile>) -> +List<B.Tile>:
  List.append(&2, B.Tile, a, b)

def app_at(z: Nat, ts: +List<B.Tile>, +us: +List<B.Tile>, f: M.Yes(Sw.fits(z, B.Tile, ts))) -> {app(Sw.at(z, B.Tile, ts), us) == Sw.at(z, B.Tile, app(ts, us)) : +List<B.Tile>}:
  match z ts:
    case 0n Nil{}:
      Empty.absurd({us == Sw.at(0n, B.Tile, us) : +List<B.Tile>}, M.clash(f))
    case 0n Con{+a, Nil{}}:
      Empty.absurd({a <> us == Sw.at(0n, B.Tile, a <> us) : +List<B.Tile>}, M.clash(f))
    case 0n Con{a, Con{b, r}}:
      {==}
    case 1n++z Nil{}:
      Empty.absurd({us == Sw.at(1n+z, B.Tile, us) : +List<B.Tile>}, M.clash(f))
    case 1n++z Con{+a, +r}:
      Equal.cong(+List<B.Tile>, +List<B.Tile>, t => a <> t, app(Sw.at(z, B.Tile, r), us), Sw.at(z, B.Tile, app(r, us)), app_at(z, r, us, f))

def app_fits(z: Nat, ts: +List<B.Tile>, +us: +List<B.Tile>, f: M.Yes(Sw.fits(z, B.Tile, ts))) -> M.Yes(Sw.fits(z, B.Tile, app(ts, us))):
  match z ts:
    case 0n Nil{}:
      Empty.absurd(M.Yes(Sw.fits(0n, B.Tile, us)), M.clash(f))
    case 0n Con{+a, Nil{}}:
      Empty.absurd(M.Yes(Sw.fits(0n, B.Tile, a <> us)), M.clash(f))
    case 0n Con{a, Con{b, r}}:
      {==}
    case 1n++z Nil{}:
      Empty.absurd(M.Yes(Sw.fits(1n+z, B.Tile, us)), M.clash(f))
    case 1n+z Con{a, r}:
      app_fits(z, r, us, f)

def app_parted(z: Nat, ts: +List<B.Tile>, +us: +List<B.Tile>, f: M.Yes(Sw.fits(z, B.Tile, ts)), p: M.Yes(Nr.parted(z, ts))) -> M.Yes(Nr.parted(z, app(ts, us))):
  match z ts:
    case 0n Nil{}:
      Empty.absurd(M.Yes(Nr.parted(0n, us)), M.clash(f))
    case 0n Con{+a, Nil{}}:
      Empty.absurd(M.Yes(Nr.parted(0n, a <> us)), M.clash(f))
    case 0n Con{a, Con{b, r}}:
      p
    case 1n++z Nil{}:
      Empty.absurd(M.Yes(Nr.parted(1n+z, us)), M.clash(f))
    case 1n+z Con{a, r}:
      app_parted(z, r, us, f, p)

def app_calm(z: Nat, ts: +List<B.Tile>, +us: +List<B.Tile>, f: M.Yes(Sw.fits(z, B.Tile, ts)), p: M.Yes(Si.calm(z, ts))) -> M.Yes(Si.calm(z, app(ts, us))):
  match z ts:
    case 0n Nil{}:
      Empty.absurd(M.Yes(Si.calm(0n, us)), M.clash(f))
    case 0n Con{+a, Nil{}}:
      Empty.absurd(M.Yes(Si.calm(0n, a <> us)), M.clash(f))
    case 0n Con{a, Con{b, r}}:
      p
    case 1n++z Nil{}:
      Empty.absurd(M.Yes(Si.calm(1n+z, us)), M.clash(f))
    case 1n+z Con{a, r}:
      app_calm(z, r, us, f, p)

def long(z: Nat, ts: +List<B.Tile>, +m: Nat, f: M.Yes(Sw.fits(z, B.Tile, ts))) -> M.Yes(Nat.is_le(2n+z, Nat.add(B.tlen(ts), m))):
  match z ts:
    case 0n Nil{}:
      Empty.absurd(M.Yes(Nat.is_le(2n, m)), M.clash(f))
    case 0n Con{a, Nil{}}:
      Empty.absurd(M.Yes(Nat.is_le(1n, m)), M.clash(f))
    case 0n Con{a, Con{b, +r}}:
      A.zero_le(Nat.add(B.tlen(r), m))
    case 1n++z Nil{}:
      Empty.absurd(M.Yes(Nat.is_le(3n+z, m)), M.clash(f))
    case 1n+z Con{a, r}:
      long(z, r, m, f)

# ---- Outside the ports ----

def e_Lead(z: Nat, l: B.Lead) -> B.Lead:
  match l:
    case B.Lead{item, entry, at, dir, rate}:
      B.Lead{item, St.eM_Nat(z, entry), at, dir, rate}

def eL_Lead(+z: Nat, ls: +List<B.Lead>) -> +List<B.Lead>:
  match ls:
    case Nil{}:
      Nil{}
    case Con{l, r}:
      e_Lead(z, l) <> eL_Lead(z, r)

def e_Led(z: Nat, l: B.Led) -> B.Led:
  match l:
    case B.Led{extra, lead, own}:
      B.Led{extra, e_Lead(z, lead), own}

def e_Leads(+z: Nat, l: B.Leads) -> B.Leads:
  match l:
    case B.Leads{es, ls, gs}:
      B.Leads{es, eL_Lead(z, ls), St.eL_Nat(z, gs)}

def kind_at(+z: Nat, s: Maybe<&2, B.Spot>, +from: Game.Rot, +rate: Rate.Rate) -> {B.entry_kind(Pa.eM_Spot(z, s), from, rate) == B.entry_kind(s, from, rate) : B.Entry}:
  match s:
    case None{}:
      {==}
    case Some{B.Spot{k, B.Tile{b, x, y, rot, item, to, links}}}:
      {==}

def index_at(+z: Nat, s: Maybe<&2, B.Spot>) -> {B.spot_index(Pa.eM_Spot(z, s)) == St.eM_Nat(z, B.spot_index(s)) : Maybe<&2, Nat>}:
  match s:
    case None{}:
      {==}
    case Some{B.Spot{k, t}}:
      {==}

def led_at(+z: Nat, e: B.Entry, +s: Maybe<&2, B.Spot>, +k: Nat, +x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +rate: Rate.Rate, +h: {Sw.no(z, k) == k : Nat}) ->
    {B.led(e, Pa.eM_Spot(z, s), k, x, y, from, item, rate) == e_Led(z, B.led(e, s, k, x, y, from, item, rate)) : B.Led}:
  match e:
    case B.Direct{}:
      Equal.cong(Maybe<&2, Nat>, B.Led, i => B.Led{None{}, B.Lead{item, i, B.ahead(x, y, from, 1n), B.back(from), rate}, False{}}, B.spot_index(Pa.eM_Spot(z, s)), St.eM_Nat(z, B.spot_index(s)), index_at(z, s))
    case B.Pushed{+b}:
      Equal.cong(Nat, B.Led, i => B.Led{Some{B.outside(b, B.ahead(x, y, from, 1n), B.back(from), None{})}, B.Lead{item, Some{i}, B.ahead(x, y, from, 2n), B.back(from), rate}, False{}}, k, Sw.no(z, k), Equal.sym(Nat, Sw.no(z, k), k, h))
    case B.Beamed{+b}:
      Equal.cong(Nat, B.Led, i => B.Led{Some{B.outside(b, B.ahead(x, y, from, 2n), B.back(from), Some{Game.Link{x, y}})}, B.Lead{item, Some{i}, B.ahead(x, y, from, 3n), B.back(from), rate}, B.is_phase(b)}, k, Sw.no(z, k), Equal.sym(Nat, Sw.no(z, k), k, h))

def next_at(+z: Nat, l: B.Led, +k: Nat) -> {B.next(e_Led(z, l), k) == B.next(l, k) : Nat}:
  match l:
    case B.Led{None{}, lead, own}:
      {==}
    case B.Led{Some{t}, lead, own}:
      {==}

def next_far(+z: Nat, l: B.Led, +k: Nat, +h: M.Yes(Nat.is_le(2n+z, k))) -> M.Yes(Nat.is_le(2n+z, B.next(l, k))):
  match l:
    case B.Led{None{}, lead, own}:
      h
    case B.Led{Some{t}, lead, own}:
      Si.next_le(z, k, h)

def join_at(+z: Nat, l: B.Led, +k: Nat, rest: B.Leads, +h: {Sw.no(z, k) == k : Nat}) -> {B.join(e_Led(z, l), k, e_Leads(z, rest)) == e_Leads(z, B.join(l, k, rest)) : B.Leads}:
  match l rest:
    case B.Led{+extra, +lead, True{}} B.Leads{+es, +ls, +gs}:
      Equal.cong(Nat, B.Leads, i => B.Leads{B.cons_tile(extra, es), e_Lead(z, lead) <> eL_Lead(z, ls), i <> St.eL_Nat(z, gs)}, k, Sw.no(z, k), Equal.sym(Nat, Sw.no(z, k), k, h))
    case B.Led{extra, lead, False{}} B.Leads{es, ls, gs}:
      {==}

def leads_at(+z: Nat, ins: +List<P.Inlet>, +ts: +List<B.Tile>, +k: Nat, +h: M.Yes(Pa.fitsL_Tile(z, ts)), +l: M.Yes(Nat.is_le(2n+z, k))) ->
    {B.leads(ins, Pa.eL_Tile(z, ts), k) == e_Leads(z, B.leads(ins, ts, k)) : B.Leads}:
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +rate}, +r}:
      +s = B.find(ts, 0n, 4n+x, 4n+y)
      +te = Pa.eL_Tile(z, ts)
      +ld = B.led(B.entry_kind(s, from, rate), s, k, 4n+x, 4n+y, from, item, rate)
      +e = {Nr.high(z, k, l) : {Sw.no(z, k) == k : Nat}}
      +end = e_Leads(z, B.join(ld, k, B.leads(r, ts, B.next(ld, k))))
      %Equal.sym(Maybe<&2, B.Spot>, B.find(te, 0n, 4n+x, 4n+y), Pa.eM_Spot(z, s), Pa.same_find(z, ts, 4n+x, 4n+y, h)) :
        {B.join(B.led(B.entry_kind(_, from, rate), _, k, 4n+x, 4n+y, from, item, rate), k, B.leads(r, te, B.next(B.led(B.entry_kind(_, from, rate), _, k, 4n+x, 4n+y, from, item, rate), k))) == end : B.Leads}
      %Equal.sym(B.Entry, B.entry_kind(Pa.eM_Spot(z, s), from, rate), B.entry_kind(s, from, rate), kind_at(z, s, from, rate)) :
        {B.join(B.led(_, Pa.eM_Spot(z, s), k, 4n+x, 4n+y, from, item, rate), k, B.leads(r, te, B.next(B.led(_, Pa.eM_Spot(z, s), k, 4n+x, 4n+y, from, item, rate), k))) == end : B.Leads}
      %Equal.sym(B.Led, B.led(B.entry_kind(s, from, rate), Pa.eM_Spot(z, s), k, 4n+x, 4n+y, from, item, rate), e_Led(z, ld), led_at(z, B.entry_kind(s, from, rate), s, k, 4n+x, 4n+y, from, item, rate, e)) :
        {B.join(_, k, B.leads(r, te, B.next(_, k))) == end : B.Leads}
      %Equal.sym(Nat, B.next(e_Led(z, ld), k), B.next(ld, k), next_at(z, ld, k)) : {B.join(e_Led(z, ld), k, B.leads(r, te, _)) == end : B.Leads}
      %Equal.sym(B.Leads, B.leads(r, te, B.next(ld, k)), e_Leads(z, B.leads(r, ts, B.next(ld, k))), leads_at(z, r, ts, B.next(ld, k), h, next_far(z, ld, k, l))) : {B.join(e_Led(z, ld), k, _) == end : B.Leads}
      join_at(z, ld, k, B.leads(r, ts, B.next(ld, k)), e)

def faces_at(+z: Nat, s: Maybe<&2, B.Spot>, +dir: Game.Rot) -> {B.faces_out(Pa.eM_Spot(z, s), dir) == B.faces_out(s, dir) : Bool}:
  match s:
    case None{}:
      {==}
    case Some{B.Spot{k, B.Tile{b, x, y, rot, item, to, links}}}:
      {==}

def drains_at(+z: Nat, outs: +List<P.Outlet>, +ts: +List<B.Tile>, +h: M.Yes(Pa.fitsL_Tile(z, ts))) -> {B.drains(outs, Pa.eL_Tile(z, ts)) == B.drains(outs, ts) : B.Drains}:
  match outs:
    case Nil{}:
      {==}
    case Con{P.Outlet{+x, +y, +dir}, +r}:
      +s = B.find(ts, 0n, 4n+x, 4n+y)
      +te = Pa.eL_Tile(z, ts)
      +end = B.drain(B.faces_out(s, dir), 4n+x, 4n+y, dir, B.drains(r, ts))
      %Equal.sym(Maybe<&2, B.Spot>, B.find(te, 0n, 4n+x, 4n+y), Pa.eM_Spot(z, s), Pa.same_find(z, ts, 4n+x, 4n+y, h)) : {B.drain(B.faces_out(_, dir), 4n+x, 4n+y, dir, B.drains(r, te)) == end : B.Drains}
      %Equal.sym(Bool, B.faces_out(Pa.eM_Spot(z, s), dir), B.faces_out(s, dir), faces_at(z, s, dir)) : {B.drain(_, 4n+x, 4n+y, dir, B.drains(r, te)) == end : B.Drains}
      Equal.cong(B.Drains, B.Drains, t => B.drain(B.faces_out(s, dir), 4n+x, 4n+y, dir, t), B.drains(r, te), B.drains(r, ts), drains_at(z, r, ts, h))

def item_at(+z: Nat, l: B.Lead) -> {B.lead_item(e_Lead(z, l)) == B.lead_item(l) : M.Item}:
  match l:
    case B.Lead{item, entry, at, dir, rate}:
      {==}

def keep_at(yes: Bool, +z: Nat, +l: B.Lead, +r: +List<B.Lead>) -> {B.keep(yes, e_Lead(z, l), eL_Lead(z, r)) == eL_Lead(z, B.keep(yes, l, r)) : +List<B.Lead>}:
  match yes:
    case True{}:
      {==}
    case False{}:
      {==}

def group_at(+z: Nat, ls: +List<B.Lead>, +item: M.Item, +want: Bool) -> {B.group(eL_Lead(z, ls), item, want) == eL_Lead(z, B.group(ls, item, want)) : +List<B.Lead>}:
  match ls:
    case Nil{}:
      {==}
    case Con{+l, +r}:
      +b = Bool.not(Bool.xor(M.same_item(B.lead_item(l), item), want))
      %Equal.sym(M.Item, B.lead_item(e_Lead(z, l)), B.lead_item(l), item_at(z, l)) :
        {B.keep(Bool.not(Bool.xor(M.same_item(_, item), want)), e_Lead(z, l), B.group(eL_Lead(z, r), item, want)) == eL_Lead(z, B.keep(b, l, B.group(r, item, want))) : +List<B.Lead>}
      %Equal.sym(+List<B.Lead>, B.group(eL_Lead(z, r), item, want), eL_Lead(z, B.group(r, item, want)), group_at(z, r, item, want)) : {B.keep(b, e_Lead(z, l), _) == eL_Lead(z, B.keep(b, l, B.group(r, item, want))) : +List<B.Lead>}
      keep_at(b, z, l, B.group(r, item, want))

def first_at(+z: Nat, ls: +List<B.Lead>) -> {B.first_item(eL_Lead(z, ls)) == B.first_item(ls) : M.Item}:
  match ls:
    case Nil{}:
      {==}
    case Con{l, r}:
      item_at(z, l)

def app_lead(+z: Nat, xs: +List<B.Lead>, +ys: +List<B.Lead>) -> {List.append(&2, B.Lead, eL_Lead(z, xs), eL_Lead(z, ys)) == eL_Lead(z, List.append(&2, B.Lead, xs, ys)) : +List<B.Lead>}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      Equal.cong(+List<B.Lead>, +List<B.Lead>, t => e_Lead(z, x) <> t, List.append(&2, B.Lead, eL_Lead(z, r), eL_Lead(z, ys)), eL_Lead(z, List.append(&2, B.Lead, r, ys)), app_lead(z, r, ys))

def grouped_at(+z: Nat, +ls: +List<B.Lead>) -> {B.grouped(eL_Lead(z, ls)) == eL_Lead(z, B.grouped(ls)) : +List<B.Lead>}:
  +i = B.first_item(ls)
  +le = eL_Lead(z, ls)
  +end = eL_Lead(z, B.grouped(ls))
  %Equal.sym(M.Item, B.first_item(le), i, first_at(z, ls)) : {List.append(&2, B.Lead, B.group(le, _, True{}), B.group(le, _, False{})) == end : +List<B.Lead>}
  %Equal.sym(+List<B.Lead>, B.group(le, i, True{}), eL_Lead(z, B.group(ls, i, True{})), group_at(z, ls, i, True{})) : {List.append(&2, B.Lead, _, B.group(le, i, False{})) == end : +List<B.Lead>}
  %Equal.sym(+List<B.Lead>, B.group(le, i, False{}), eL_Lead(z, B.group(ls, i, False{})), group_at(z, ls, i, False{})) : {List.append(&2, B.Lead, eL_Lead(z, B.group(ls, i, True{})), _) == end : +List<B.Lead>}
  app_lead(z, B.group(ls, i, True{}), B.group(ls, i, False{}))

def backs_at(+z: Nat, ls: +List<B.Lead>) -> {B.backs(eL_Lead(z, ls)) == B.backs(ls) : +List<B.Tile>}:
  match ls:
    case Nil{}:
      {==}
    case Con{B.Lead{item, entry, +at, +dir, rate}, +r}:
      Equal.cong(+List<B.Tile>, +List<B.Tile>, t => B.outside(B.Conveyor{}, at, dir, None{}) <> t, B.backs(eL_Lead(z, r)), B.backs(r), backs_at(z, r))

def feeds_at(+z: Nat, ls: +List<B.Lead>, +k: Nat, +l: M.Yes(Nat.is_le(2n+z, k))) -> {B.feeds_of(eL_Lead(z, ls), k) == St.eL_Feed(z, B.feeds_of(ls, k)) : +List<B.Feed>}:
  match ls:
    case Nil{}:
      {==}
    case Con{B.Lead{+item, +entry, at, +dir, +rate}, +r}:
      %Equal.sym(Nat, Sw.no(z, k), k, Nr.high(z, k, l)) :
        {B.Feed{St.eM_Nat(z, entry), dir, k, item, Rate.per_tick(rate)} <> B.feeds_of(eL_Lead(z, r), 1n+k) == B.Feed{St.eM_Nat(z, entry), dir, _, item, Rate.per_tick(rate)} <> St.eL_Feed(z, B.feeds_of(r, 1n+k)) : +List<B.Feed>}
      Equal.cong(+List<B.Feed>, +List<B.Feed>, t => B.Feed{St.eM_Nat(z, entry), dir, k, item, Rate.per_tick(rate)} <> t, B.feeds_of(eL_Lead(z, r), 1n+k), St.eL_Feed(z, B.feeds_of(r, 1n+k)), feeds_at(z, r, 1n+k, Si.next_le(z, k, l)))

def zeros_at(+z: Nat, fs: +List<B.Feed>) -> {B.zeros(St.eL_Feed(z, fs)) == B.zeros(fs) : +List<Nat>}:
  match fs:
    case Nil{}:
      {==}
    case Con{f, +r}:
      Equal.cong(+List<Nat>, +List<Nat>, t => 0n <> t, B.zeros(St.eL_Feed(z, r)), B.zeros(r), zeros_at(z, r))

def node_at(+z: Nat, s: Maybe<&2, B.Spot>) -> {B.is_node_spot(Pa.eM_Spot(z, s)) == St.eM_Nat(z, B.is_node_spot(s)) : Maybe<&2, Nat>}:
  match s:
    case None{}:
      {==}
    case Some{B.Spot{k, B.Tile{b, x, y, rot, item, to, links}}}:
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
          {==}
        case B.Phase{}:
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

def some_at(+z: Nat, k: Maybe<&2, Nat>, +ks: +List<Nat>) -> {B.cons_some(St.eM_Nat(z, k), St.eL_Nat(z, ks)) == St.eL_Nat(z, B.cons_some(k, ks)) : +List<Nat>}:
  match k:
    case None{}:
      {==}
    case Some{x}:
      {==}

def grid_at(+z: Nat, gs: +List<Game.Link>, +ts: +List<B.Tile>, +h: M.Yes(Pa.fitsL_Tile(z, ts))) -> {B.grid_nodes(gs, Pa.eL_Tile(z, ts)) == St.eL_Nat(z, B.grid_nodes(gs, ts)) : +List<Nat>}:
  match gs:
    case Nil{}:
      {==}
    case Con{Game.Link{+x, +y}, +r}:
      +s = B.find(ts, 0n, 4n+x, 4n+y)
      +te = Pa.eL_Tile(z, ts)
      +end = St.eL_Nat(z, B.cons_some(B.is_node_spot(s), B.grid_nodes(r, ts)))
      %Equal.sym(Maybe<&2, B.Spot>, B.find(te, 0n, 4n+x, 4n+y), Pa.eM_Spot(z, s), Pa.same_find(z, ts, 4n+x, 4n+y, h)) : {B.cons_some(B.is_node_spot(_), B.grid_nodes(r, te)) == end : +List<Nat>}
      %Equal.sym(Maybe<&2, Nat>, B.is_node_spot(Pa.eM_Spot(z, s)), St.eM_Nat(z, B.is_node_spot(s)), node_at(z, s)) : {B.cons_some(_, B.grid_nodes(r, te)) == end : +List<Nat>}
      %Equal.sym(+List<Nat>, B.grid_nodes(r, te), St.eL_Nat(z, B.grid_nodes(r, ts)), grid_at(z, r, ts, h)) : {B.cons_some(St.eM_Nat(z, B.is_node_spot(s)), _) == end : +List<Nat>}
      some_at(z, B.is_node_spot(s), B.grid_nodes(r, ts))

# ---- The site ----

def e_Site(+z: Nat, s: B.Site) -> B.Site:
  match s:
    case B.Site{places, feeds, nodes, own}:
      B.Site{Pa.eL_Tile(z, places), St.eL_Feed(z, feeds), St.eL_Nat(z, nodes), St.eL_Nat(z, own)}

# What stands outside the print.
def around(+ld: B.Leads, +dr: B.Drains) -> +List<B.Tile>:
  app(B.extra_of(ld), app(B.drain_extra(dr), app(B.backs(B.grouped(B.leads_of(ld))), B.voids_of(dr))))

def around_at(+z: Nat, ld: B.Leads, +dr: B.Drains) -> {around(e_Leads(z, ld), dr) == around(ld, dr) : +List<B.Tile>}:
  match ld:
    case B.Leads{+es, +ls, +gs}:
      %Equal.sym(+List<B.Lead>, B.grouped(eL_Lead(z, ls)), eL_Lead(z, B.grouped(ls)), grouped_at(z, ls)) : {app(es, app(B.drain_extra(dr), app(B.backs(_), B.voids_of(dr)))) == app(es, app(B.drain_extra(dr), app(B.backs(B.grouped(ls)), B.voids_of(dr)))) : +List<B.Tile>}
      Equal.cong(+List<B.Tile>, +List<B.Tile>, t => app(es, app(B.drain_extra(dr), app(t, B.voids_of(dr)))), B.backs(eL_Lead(z, B.grouped(ls))), B.backs(B.grouped(ls)), backs_at(z, B.grouped(ls)))

def fed(+n: Nat, +ld: B.Leads, +dr: B.Drains) -> +List<B.Feed>:
  B.feeds_of(B.grouped(B.leads_of(ld)), Nat.add(n, Nat.add(B.tlen(B.extra_of(ld)), B.tlen(B.drain_extra(dr)))))

def fed_at(+z: Nat, +ts: +List<B.Tile>, ld: B.Leads, +dr: B.Drains, +f: M.Yes(Sw.fits(z, B.Tile, ts))) -> {fed(B.tlen(ts), e_Leads(z, ld), dr) == St.eL_Feed(z, fed(B.tlen(ts), ld, dr)) : +List<B.Feed>}:
  match ld:
    case B.Leads{+es, +ls, +gs}:
      +k = Nat.add(B.tlen(ts), Nat.add(B.tlen(es), B.tlen(B.drain_extra(dr))))
      %Equal.sym(+List<B.Lead>, B.grouped(eL_Lead(z, ls)), eL_Lead(z, B.grouped(ls)), grouped_at(z, ls)) : {B.feeds_of(_, k) == St.eL_Feed(z, B.feeds_of(B.grouped(ls), k)) : +List<B.Feed>}
      feeds_at(z, B.grouped(ls), k, long(z, ts, Nat.add(B.tlen(es), B.tlen(B.drain_extra(dr))), f))

def own_at(+z: Nat, ld: B.Leads) -> {B.grid_of(e_Leads(z, ld)) == St.eL_Nat(z, B.grid_of(ld)) : +List<Nat>}:
  match ld:
    case B.Leads{es, ls, gs}:
      {==}

def sited(+ts: +List<B.Tile>, +n: Nat, +ld: B.Leads, +dr: B.Drains, +nodes: +List<Nat>) -> B.Site:
  B.Site{app(ts, around(ld, dr)), fed(n, ld, dr), nodes, B.grid_of(ld)}

# The design with the two tiles changed.
def turned(z: Nat, d: B.Design) -> B.Design:
  match d:
    case B.Design{B.Layout{w, h, tiles}, ins, outs, grid}:
      B.Design{B.Layout{w, h, Sw.at(z, B.Tile, tiles)}, ins, outs, grid}

# It has both places, the two don't overlap and at most one is a node.
def ready(+z: Nat, +d: B.Design) -> Bool:
  Pa.fitsL_Tile(z, B.shift(B.tiles_of(d))) && Si.calm(z, B.shift(B.tiles_of(d)))

law site_at:
  for +z: Nat
  for d: B.Design
  for +y: M.Yes(ready(z, d))
  {B.site(turned(z, d)) == e_Site(z, B.site(d)) : B.Site}

def site_at(z, d, y):
  match d:
    case B.Design{B.Layout{+w, +h, +tiles}, +ins, +outs, +grid}:
      +ts = B.shift(tiles)
      +fi = {M.left(Pa.fitsL_Tile(z, ts), Si.calm(z, ts), y) : M.Yes(Pa.fitsL_Tile(z, ts))}
      +f = {Si.fit_of(z, ts, fi) : M.Yes(Sw.fits(z, B.Tile, ts))}
      +te = Pa.eL_Tile(z, ts)
      +n = B.tlen(ts)
      +ld = B.leads(ins, ts, n)
      +dr = B.drains(outs, ts)
      +nd = B.grid_nodes(grid, ts)
      +end = e_Site(z, sited(ts, n, ld, dr, nd))
      +far = {%A.add_zero(n) : M.Yes(Nat.is_le(2n+z, _))
        long(z, ts, 0n, f) : M.Yes(Nat.is_le(2n+z, n))}
      %Equal.sym(+List<B.Tile>, B.shift(Sw.at(z, B.Tile, tiles)), te, shift_at(z, tiles)) : {sited(_, B.tlen(_), B.leads(ins, _, B.tlen(_)), B.drains(outs, _), B.grid_nodes(grid, _)) == end : B.Site}
      %Equal.sym(Nat, B.tlen(te), n, Sw.len_at(z, B.Tile, ts)) : {sited(te, _, B.leads(ins, te, _), B.drains(outs, te), B.grid_nodes(grid, te)) == end : B.Site}
      %Equal.sym(B.Leads, B.leads(ins, te, n), e_Leads(z, ld), leads_at(z, ins, ts, n, fi, far)) : {sited(te, n, _, B.drains(outs, te), B.grid_nodes(grid, te)) == end : B.Site}
      %Equal.sym(B.Drains, B.drains(outs, te), dr, drains_at(z, outs, ts, fi)) : {sited(te, n, e_Leads(z, ld), _, B.grid_nodes(grid, te)) == end : B.Site}
      %Equal.sym(+List<Nat>, B.grid_nodes(grid, te), St.eL_Nat(z, nd), grid_at(z, grid, ts, fi)) : {sited(te, n, e_Leads(z, ld), dr, _) == end : B.Site}
      %Equal.sym(+List<B.Tile>, around(e_Leads(z, ld), dr), around(ld, dr), around_at(z, ld, dr)) : {B.Site{app(te, _), fed(n, e_Leads(z, ld), dr), St.eL_Nat(z, nd), B.grid_of(e_Leads(z, ld))} == end : B.Site}
      %Equal.sym(+List<B.Tile>, app(te, around(ld, dr)), Pa.eL_Tile(z, app(ts, around(ld, dr))), app_at(z, ts, around(ld, dr), f)) : {B.Site{_, fed(n, e_Leads(z, ld), dr), St.eL_Nat(z, nd), B.grid_of(e_Leads(z, ld))} == end : B.Site}
      %Equal.sym(+List<B.Feed>, fed(n, e_Leads(z, ld), dr), St.eL_Feed(z, fed(n, ld, dr)), fed_at(z, ts, ld, dr, f)) : {B.Site{Pa.eL_Tile(z, app(ts, around(ld, dr))), _, St.eL_Nat(z, nd), B.grid_of(e_Leads(z, ld))} == end : B.Site}
      %Equal.sym(+List<Nat>, B.grid_of(e_Leads(z, ld)), St.eL_Nat(z, B.grid_of(ld)), own_at(z, ld)) : {B.Site{Pa.eL_Tile(z, app(ts, around(ld, dr))), St.eL_Feed(z, fed(n, ld, dr)), St.eL_Nat(z, nd), _} == end : B.Site}
      {==}
