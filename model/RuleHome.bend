import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Every.bend as E
import ./Finite.bend as F
import ./Game.bend as Game
import ./Home.bend as H
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Rule.bend as Rule
import ./Timing.bend as T

# The search over all designs under the official law (Rule.works).
#
# Home.best_by_rule finds the best of all designs for any rule K with four
# properties. Here K is Rule.works itself, and all four are proved:
# - strict:  Rule.works implies Law.keeps (AnySupply.any_keeps);
# - decide:  AnySupply.any_decided;
# - same:    keeps_any carries over to a design that is Same (any_same);
# - settles: it survives settling the inlet rates (any_settled).
# So best_by_works has no open argument: from one working answer, the best one.

# ---- What a feed brings a tick tells the rate of its inlet ----

def ticked(rs: +List<Rate.Rate>) -> +List<Rate.Rate>:
  match rs:
    case Nil{}:
      Nil{}
    case Con{r, rest}:
      Rate.per_tick(r) <> ticked(rest)

def head_rate(rs: +List<Rate.Rate>) -> Rate.Rate:
  match rs:
    case Nil{}:
      Rate.Rate{0n, 0n}
    case Con{r, rest}:
      r

def tail_rates(rs: +List<Rate.Rate>) -> +List<Rate.Rate>:
  match rs:
    case Nil{}:
      Nil{}
    case Con{r, rest}:
      rest

def empty_rates(rs: +List<Rate.Rate>) -> Bool:
  match rs:
    case Nil{}:
      True{}
    case Con{r, rest}:
      False{}

def sixty(+a: Nat, +b: Nat, +e: {Nat.mul(60n, 1n+a) == Nat.mul(60n, 1n+b) : Nat}) -> {1n+a == 1n+b : Nat}:
  +f = {(%A.mul_comm(60n, 1n+a) : {_ == Nat.mul(1n+b, 60n) : Nat}; %A.mul_comm(60n, 1n+b) : {Nat.mul(60n, 1n+a) == _ : Nat}; e) : {Nat.mul(1n+a, 60n) == Nat.mul(1n+b, 60n) : Nat}}
  +x = {Nat.mul(1n+a, 60n) : Nat}
  +y = {Nat.mul(1n+b, 60n) : Nat}
  Rate.le_antisym(1n+a, 1n+b, Rate.le_mul_cancel(1n+a, 1n+b, 59n, A.le_of_eq(x, y, f)),
    Rate.le_mul_cancel(1n+b, 1n+a, 59n, A.le_of_eq(y, x, Equal.sym(Nat, x, y, f))))

def tick_one(r: Rate.Rate, s: Rate.Rate, +e: {Rate.per_tick(r) == Rate.per_tick(s) : Rate.Rate}) -> {r == s : Rate.Rate}:
  match r s:
    case Rate.Rate{+n, +p} Rate.Rate{+m, +q}:
      +u = {Rate.per_tick(Rate.Rate{n, p}) : Rate.Rate}
      +v = {Rate.per_tick(Rate.Rate{m, q}) : Rate.Rate}
      %Equal.cong(Rate.Rate, Nat, z => Rate.num(z), u, v, e) : {Rate.Rate{n, p} == Rate.Rate{_, q} : Rate.Rate}
      %A.succ_inj(p, q, sixty(p, q, Equal.cong(Rate.Rate, Nat, z => Rate.den(z), u, v, e))) : {Rate.Rate{n, p} == Rate.Rate{n, _} : Rate.Rate}
      {==}

def ticked_one(xs: +List<Rate.Rate>, ys: +List<Rate.Rate>, +e: {ticked(xs) == ticked(ys) : +List<Rate.Rate>}) -> {xs == ys : +List<Rate.Rate>}:
  match xs ys:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{+s, +more}:
      Empty.absurd({Nil{} == s <> more : +List<Rate.Rate>}, M.clash(Equal.sym(Bool, True{}, False{},
        Equal.cong(+List<Rate.Rate>, Bool, z => empty_rates(z), Nil{}, ticked(s <> more), e))))
    case Con{+r, +rest} Nil{}:
      Empty.absurd({r <> rest == Nil{} : +List<Rate.Rate>}, M.clash(
        Equal.cong(+List<Rate.Rate>, Bool, z => empty_rates(z), ticked(r <> rest), Nil{}, e)))
    case Con{+r, +rest} Con{+s, +more}:
      %tick_one(r, s, Equal.cong(+List<Rate.Rate>, Rate.Rate, z => head_rate(z), ticked(r <> rest), ticked(s <> more), e)) :
        {r <> rest == _ <> more : +List<Rate.Rate>}
      Equal.cong(+List<Rate.Rate>, +List<Rate.Rate>, z => r <> z, rest, more,
        ticked_one(rest, more, Equal.cong(+List<Rate.Rate>, +List<Rate.Rate>, z => tail_rates(z), ticked(r <> rest), ticked(s <> more), e)))

# ---- The rates of the leads, and in which order the feeds take them ----

def items_of(ls: +List<B.Lead>) -> +List<M.Item>:
  match ls:
    case Nil{}:
      Nil{}
    case Con{l, rest}:
      B.lead_item(l) <> items_of(rest)

def rates_of(ls: +List<B.Lead>) -> +List<Rate.Rate>:
  match ls:
    case Nil{}:
      Nil{}
    case Con{l, rest}:
      E.lead_rate(l) <> rates_of(rest)

def in_items(xs: +List<P.Inlet>) -> +List<M.Item>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{P.Inlet{x, y, from, item, r}, rest}:
      item <> in_items(rest)

def in_rates(xs: +List<P.Inlet>) -> +List<Rate.Rate>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{P.Inlet{x, y, from, item, r}, rest}:
      r <> in_rates(rest)

def head_item(xs: +List<M.Item>) -> M.Item:
  match xs:
    case Nil{}:
      M.Coal{}
    case Con{i, rest}:
      i

def put(yes: Bool, r: Rate.Rate, rest: +List<Rate.Rate>) -> +List<Rate.Rate>:
  match yes:
    case True{}:
      r <> rest
    case False{}:
      rest

# The rates of the item i, or of all others.
def picked(xs: +List<M.Item>, rs: +List<Rate.Rate>, +i: M.Item, +want: Bool) -> +List<Rate.Rate>:
  match xs rs:
    case Nil{} _:
      Nil{}
    case Con{x, rest} Nil{}:
      Nil{}
    case Con{x, rest} Con{r, more}:
      put(Bool.not(Bool.xor(M.same_item(x, i), want)), r, picked(rest, more, i, want))

def ordered(+xs: +List<M.Item>, +rs: +List<Rate.Rate>) -> +List<Rate.Rate>:
  List.append(&2, Rate.Rate, picked(xs, rs, head_item(xs), True{}), picked(xs, rs, head_item(xs), False{}))

def feeds_rates(ls: +List<B.Lead>, +k: Nat) -> {S.feed_rates(B.feeds_of(ls, k)) == ticked(rates_of(ls)) : +List<Rate.Rate>}:
  match ls:
    case Nil{}:
      {==}
    case Con{B.Lead{item, entry, at, dir, +rate}, +rest}:
      Equal.cong(+List<Rate.Rate>, +List<Rate.Rate>, z => Rate.per_tick(rate) <> z, S.feed_rates(B.feeds_of(rest, 1n+k)), ticked(rates_of(rest)), feeds_rates(rest, 1n+k))

def keep_rates(yes: Bool, +l: B.Lead, +rest: +List<B.Lead>) -> {rates_of(B.keep(yes, l, rest)) == put(yes, E.lead_rate(l), rates_of(rest)) : +List<Rate.Rate>}:
  match yes:
    case True{}:
      {==}
    case False{}:
      {==}

def group_rates(ls: +List<B.Lead>, +i: M.Item, +want: Bool) -> {rates_of(B.group(ls, i, want)) == picked(items_of(ls), rates_of(ls), i, want) : +List<Rate.Rate>}:
  match ls:
    case Nil{}:
      {==}
    case Con{+l, +rest}:
      +b = Bool.not(Bool.xor(M.same_item(B.lead_item(l), i), want))
      %Equal.sym(+List<Rate.Rate>, rates_of(B.keep(b, l, B.group(rest, i, want))), put(b, E.lead_rate(l), rates_of(B.group(rest, i, want))), keep_rates(b, l, B.group(rest, i, want))) :
        {_ == put(b, E.lead_rate(l), picked(items_of(rest), rates_of(rest), i, want)) : +List<Rate.Rate>}
      Equal.cong(+List<Rate.Rate>, +List<Rate.Rate>, z => put(b, E.lead_rate(l), z), rates_of(B.group(rest, i, want)), picked(items_of(rest), rates_of(rest), i, want), group_rates(rest, i, want))

def append_rates(xs: +List<B.Lead>, +ys: +List<B.Lead>) -> {rates_of(List.append(&2, B.Lead, xs, ys)) == List.append(&2, Rate.Rate, rates_of(xs), rates_of(ys)) : +List<Rate.Rate>}:
  match xs:
    case Nil{}:
      {==}
    case Con{+l, +rest}:
      Equal.cong(+List<Rate.Rate>, +List<Rate.Rate>, z => E.lead_rate(l) <> z, rates_of(List.append(&2, B.Lead, rest, ys)), List.append(&2, Rate.Rate, rates_of(rest), rates_of(ys)), append_rates(rest, ys))

def first_head(ls: +List<B.Lead>) -> {B.first_item(ls) == head_item(items_of(ls)) : M.Item}:
  match ls:
    case Nil{}:
      {==}
    case Con{l, rest}:
      {==}

def grouped_rates(+ls: +List<B.Lead>) -> {rates_of(B.grouped(ls)) == ordered(items_of(ls), rates_of(ls)) : +List<Rate.Rate>}:
  +i = B.first_item(ls)
  +a = B.group(ls, i, True{})
  +b = B.group(ls, i, False{})
  +xs = items_of(ls)
  +rs = rates_of(ls)
  %first_head(ls) : {rates_of(B.grouped(ls)) == List.append(&2, Rate.Rate, picked(xs, rs, _, True{}), picked(xs, rs, _, False{})) : +List<Rate.Rate>}
  %group_rates(ls, i, True{}) : {rates_of(B.grouped(ls)) == List.append(&2, Rate.Rate, _, picked(xs, rs, i, False{})) : +List<Rate.Rate>}
  %group_rates(ls, i, False{}) : {rates_of(B.grouped(ls)) == List.append(&2, Rate.Rate, rates_of(a), _) : +List<Rate.Rate>}
  append_rates(a, b)

def leads_rates(xs: +List<P.Inlet>, +ts: +List<B.Tile>, +k: Nat) -> {rates_of(B.leads_of(B.leads(xs, ts, k))) == in_rates(xs) : +List<Rate.Rate>}:
  match xs:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +r}, +rest}:
      +s = B.find(ts, 0n, 4n+x, 4n+y)
      +a = B.led(B.entry_kind(s, from, r), s, k, 4n+x, 4n+y, from, item, r)
      +la = B.leads(rest, ts, B.next(a, k))
      %Equal.sym(+List<B.Lead>, B.leads_of(B.join(a, k, la)), E.lead_in(a) <> B.leads_of(la), E.join_leads(a, k, la)) : {rates_of(_) == r <> in_rates(rest) : +List<Rate.Rate>}
      %E.second_of({item == B.lead_item(E.lead_in(a)) : M.Item}, {r == E.lead_rate(E.lead_in(a)) : Rate.Rate}, E.led_brings(B.entry_kind(s, from, r), s, k, 4n+x, 4n+y, from, item, r)) :
        {_ <> rates_of(B.leads_of(la)) == r <> in_rates(rest) : +List<Rate.Rate>}
      Equal.cong(+List<Rate.Rate>, +List<Rate.Rate>, z => r <> z, rates_of(B.leads_of(la)), in_rates(rest), leads_rates(rest, ts, B.next(a, k)))

def leads_items(xs: +List<P.Inlet>, +ts: +List<B.Tile>, +k: Nat) -> {items_of(B.leads_of(B.leads(xs, ts, k))) == in_items(xs) : +List<M.Item>}:
  match xs:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +r}, +rest}:
      +s = B.find(ts, 0n, 4n+x, 4n+y)
      +a = B.led(B.entry_kind(s, from, r), s, k, 4n+x, 4n+y, from, item, r)
      +la = B.leads(rest, ts, B.next(a, k))
      %Equal.sym(+List<B.Lead>, B.leads_of(B.join(a, k, la)), E.lead_in(a) <> B.leads_of(la), E.join_leads(a, k, la)) : {items_of(_) == item <> in_items(rest) : +List<M.Item>}
      %E.first_of({item == B.lead_item(E.lead_in(a)) : M.Item}, {r == E.lead_rate(E.lead_in(a)) : Rate.Rate}, E.led_brings(B.entry_kind(s, from, r), s, k, 4n+x, 4n+y, from, item, r)) :
        {_ <> items_of(B.leads_of(la)) == item <> in_items(rest) : +List<M.Item>}
      Equal.cong(+List<M.Item>, +List<M.Item>, z => item <> z, items_of(B.leads_of(la)), in_items(rest), leads_items(rest, ts, B.next(a, k)))

# What the inlets of a design bring a tick, from its items and rates alone.
def asked_is(d: B.Design) -> {S.asked(d) == ticked(ordered(in_items(L.inlets(d)), in_rates(L.inlets(d)))) : +List<Rate.Rate>}:
  match d:
    case B.Design{B.Layout{+w, +h, +tiles}, +ins, +outs, +grid}:
      +ts = B.shift(tiles)
      +dr = B.drains(outs, ts)
      +ld = B.leads(ins, ts, B.tlen(ts))
      +ls = B.leads_of(ld)
      +k = Nat.add(B.tlen(ts), Nat.add(B.tlen(B.extra_of(ld)), B.tlen(B.drain_extra(dr))))
      %leads_items(ins, ts, B.tlen(ts)) : {S.feed_rates(B.feeds_of(B.grouped(ls), k)) == ticked(ordered(_, in_rates(ins))) : +List<Rate.Rate>}
      %leads_rates(ins, ts, B.tlen(ts)) : {S.feed_rates(B.feeds_of(B.grouped(ls), k)) == ticked(ordered(items_of(ls), _)) : +List<Rate.Rate>}
      %grouped_rates(ls) : {S.feed_rates(B.feeds_of(B.grouped(ls), k)) == ticked(_) : +List<Rate.Rate>}
      feeds_rates(B.grouped(ls), k)

# ---- AnySupply.suits looks at the rates only, in any order ----

def suit(r: Rate.Rate, g: Rate.Rate) -> Bool:
  Bool.not(B.fast(r)) || Rate.is_le(S.eleven(), g)

def suit_all(rs: +List<Rate.Rate>, gs: +List<Rate.Rate>) -> Bool:
  match rs gs:
    case Con{r, rest} Con{g, more}:
      suit(r, g) && suit_all(rest, more)
    case _ _:
      True{}

def suits_rates(xs: +List<P.Inlet>, ys: +List<P.Inlet>) -> {S.suits(xs, ys) == suit_all(in_rates(xs), in_rates(ys)) : Bool}:
  match xs ys:
    case Nil{} ys:
      {==}
    case Con{P.Inlet{x, y, from, item, r}, rest} Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +r}, +rest} Con{P.Inlet{+x2, +y2, +from2, +item2, +g}, +more}:
      Equal.cong(Bool, Bool, z => suit(r, g) && z, S.suits(rest, more), suit_all(in_rates(rest), in_rates(more)), suits_rates(rest, more))

# One rate for each item.
def Lined(xs: +List<M.Item>, rs: +List<Rate.Rate>) -> Data:
  match xs rs:
    case Nil{} Nil{}:
      Unit
    case Con{x, rest} Con{r, more}:
      Lined(rest, more)
    case _ _:
      Empty

def lined(xs: +List<P.Inlet>) -> Lined(in_items(xs), in_rates(xs)):
  match xs:
    case Nil{}:
      Unit{}
    case Con{P.Inlet{x, y, from, item, r}, rest}:
      lined(rest)

def and_swap(p: Bool, a: Bool, +b: Bool) -> {a && (p && b) == p && (a && b) : Bool}:
  match p a:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def and_assoc(p: Bool, +a: Bool, +b: Bool) -> {(p && a) && b == p && (a && b) : Bool}:
  match p:
    case True{}:
      {==}
    case False{}:
      {==}

def both_put(same: Bool, +r: Rate.Rate, +g: Rate.Rate, +a: +List<Rate.Rate>, +b: +List<Rate.Rate>, +c: +List<Rate.Rate>, +d: +List<Rate.Rate>) ->
    {suit_all(put(Bool.not(Bool.xor(same, True{})), r, a), put(Bool.not(Bool.xor(same, True{})), g, b)) && suit_all(put(Bool.not(Bool.xor(same, False{})), r, c), put(Bool.not(Bool.xor(same, False{})), g, d)) ==
      suit(r, g) && (suit_all(a, b) && suit_all(c, d)) : Bool}:
  match same:
    case True{}:
      and_assoc(suit(r, g), suit_all(a, b), suit_all(c, d))
    case False{}:
      and_swap(suit(r, g), suit_all(a, b), suit_all(c, d))

def suit_split(xs: +List<M.Item>, rs: +List<Rate.Rate>, gs: +List<Rate.Rate>, +i: M.Item, a: Lined(xs, rs), b: Lined(xs, gs)) ->
    {suit_all(picked(xs, rs, i, True{}), picked(xs, gs, i, True{})) && suit_all(picked(xs, rs, i, False{}), picked(xs, gs, i, False{})) == suit_all(rs, gs) : Bool}:
  match xs rs gs:
    case Nil{} Nil{} Nil{}:
      {==}
    case Nil{} Nil{} Con{g, more}:
      {==}
    case Nil{} Con{+r, +rest} +gs:
      Empty.absurd({True{} == suit_all(r <> rest, gs) : Bool}, a)
    case Con{+x, +xr} Nil{} +gs:
      Empty.absurd({suit_all(picked(x <> xr, Nil{}, i, True{}), picked(x <> xr, gs, i, True{})) && suit_all(picked(x <> xr, Nil{}, i, False{}), picked(x <> xr, gs, i, False{})) == suit_all(Nil{}, gs) : Bool}, a)
    case Con{+x, +xr} Con{+r, +rest} Nil{}:
      Empty.absurd({suit_all(picked(x <> xr, r <> rest, i, True{}), picked(x <> xr, Nil{}, i, True{})) && suit_all(picked(x <> xr, r <> rest, i, False{}), picked(x <> xr, Nil{}, i, False{})) == suit_all(r <> rest, Nil{}) : Bool}, b)
    case Con{+x, +xr} Con{+r, +rest} Con{+g, +more}:
      +p = {suit_all(picked(xr, rest, i, True{}), picked(xr, more, i, True{})) && suit_all(picked(xr, rest, i, False{}), picked(xr, more, i, False{})) : Bool}
      Equal.trans(Bool, suit_all(picked(x <> xr, r <> rest, i, True{}), picked(x <> xr, g <> more, i, True{})) && suit_all(picked(x <> xr, r <> rest, i, False{}), picked(x <> xr, g <> more, i, False{})),
        suit(r, g) && p, suit(r, g) && suit_all(rest, more),
        both_put(M.same_item(x, i), r, g, picked(xr, rest, i, True{}), picked(xr, more, i, True{}), picked(xr, rest, i, False{}), picked(xr, more, i, False{})),
        Equal.cong(Bool, Bool, z => suit(r, g) && z, p, suit_all(rest, more), suit_split(xr, rest, more, i, a, b)))

# Two lists of the same length.
def Even(rs: +List<Rate.Rate>, gs: +List<Rate.Rate>) -> Data:
  match rs gs:
    case Nil{} Nil{}:
      Unit
    case Con{r, rest} Con{g, more}:
      Even(rest, more)
    case _ _:
      Empty

def even_put(yes: Bool, +r: Rate.Rate, +g: Rate.Rate, +a: +List<Rate.Rate>, +b: +List<Rate.Rate>, h: Even(a, b)) -> Even(put(yes, r, a), put(yes, g, b)):
  match yes:
    case True{}:
      h
    case False{}:
      h

def even_picked(xs: +List<M.Item>, rs: +List<Rate.Rate>, gs: +List<Rate.Rate>, +i: M.Item, +want: Bool, a: Lined(xs, rs), b: Lined(xs, gs)) ->
    Even(picked(xs, rs, i, want), picked(xs, gs, i, want)):
  match xs rs gs:
    case Nil{} rs gs:
      Unit{}
    case Con{+x, +xr} Nil{} +gs:
      Empty.absurd(Even(Nil{}, picked(x <> xr, gs, i, want)), a)
    case Con{+x, +xr} Con{+r, +rest} Nil{}:
      Empty.absurd(Even(picked(x <> xr, r <> rest, i, want), Nil{}), b)
    case Con{+x, +xr} Con{+r, +rest} Con{+g, +more}:
      even_put(Bool.not(Bool.xor(M.same_item(x, i), want)), r, g, picked(xr, rest, i, want), picked(xr, more, i, want), even_picked(xr, rest, more, i, want, a, b))

def suit_append(a: +List<Rate.Rate>, b: +List<Rate.Rate>, +c: +List<Rate.Rate>, +d: +List<Rate.Rate>, h: Even(a, b)) ->
    {suit_all(List.append(&2, Rate.Rate, a, c), List.append(&2, Rate.Rate, b, d)) == suit_all(a, b) && suit_all(c, d) : Bool}:
  match a b:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{+g, +more}:
      Empty.absurd({suit_all(c, g <> List.append(&2, Rate.Rate, more, d)) == suit_all(c, d) : Bool}, h)
    case Con{+r, +rest} Nil{}:
      Empty.absurd({suit_all(r <> List.append(&2, Rate.Rate, rest, c), d) == suit_all(c, d) : Bool}, h)
    case Con{+r, +rest} Con{+g, +more}:
      +u = {suit_all(rest, more) : Bool}
      +v = {suit_all(c, d) : Bool}
      Equal.trans(Bool, suit_all(r <> List.append(&2, Rate.Rate, rest, c), g <> List.append(&2, Rate.Rate, more, d)), suit(r, g) && (u && v), (suit(r, g) && u) && v,
        Equal.cong(Bool, Bool, z => suit(r, g) && z, suit_all(List.append(&2, Rate.Rate, rest, c), List.append(&2, Rate.Rate, more, d)), u && v, suit_append(rest, more, c, d, h)),
        Equal.sym(Bool, (suit(r, g) && u) && v, suit(r, g) && (u && v), and_assoc(suit(r, g), u, v)))

def suit_ordered(+xs: +List<M.Item>, +rs: +List<Rate.Rate>, +gs: +List<Rate.Rate>, +a: Lined(xs, rs), +b: Lined(xs, gs)) -> {suit_all(ordered(xs, rs), ordered(xs, gs)) == suit_all(rs, gs) : Bool}:
  +i = head_item(xs)
  +a1 = picked(xs, rs, i, True{})
  +b1 = picked(xs, gs, i, True{})
  +a2 = picked(xs, rs, i, False{})
  +b2 = picked(xs, gs, i, False{})
  Equal.trans(Bool, suit_all(ordered(xs, rs), ordered(xs, gs)), suit_all(a1, b1) && suit_all(a2, b2), suit_all(rs, gs),
    suit_append(a1, b1, a2, b2, even_picked(xs, rs, gs, i, True{}, a, b)), suit_split(xs, rs, gs, i, a, b))

def refit_items(ins: +List<P.Inlet>, rs: +List<Rate.Rate>) -> {in_items(L.refit(ins, rs)) == in_items(ins) : +List<M.Item>}:
  match ins rs:
    case Nil{} rs:
      {==}
    case Con{P.Inlet{x, y, from, item, r}, rest} Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +old}, +rest} Con{+r, +more}:
      Equal.cong(+List<M.Item>, +List<M.Item>, z => item <> z, in_items(L.refit(rest, more)), in_items(rest), refit_items(rest, more))

# The inlets' rates in the order of the feeds.
def feed_order(d: B.Design) -> +List<Rate.Rate>:
  match d:
    case B.Design{layout, +ins, outs, grid}:
      ordered(in_items(ins), in_rates(ins))

def asked_order(d: B.Design) -> {S.asked(d) == ticked(feed_order(d)) : +List<Rate.Rate>}:
  match d:
    case B.Design{+layout, +ins, +outs, +grid}:
      asked_is(B.Design{layout, ins, outs, grid})

def suits_order(d: B.Design, +rs: +List<Rate.Rate>, +gs: +List<Rate.Rate>) ->
    {S.suits(L.inlets(L.supplied(d, rs)), L.inlets(L.supplied(d, gs))) == suit_all(feed_order(L.supplied(d, rs)), feed_order(L.supplied(d, gs))) : Bool}:
  match d:
    case B.Design{layout, +ins, outs, grid}:
      +xs = in_items(ins)
      +a = L.refit(ins, rs)
      +b = L.refit(ins, gs)
      %Equal.sym(+List<M.Item>, in_items(a), xs, refit_items(ins, rs)) : {S.suits(a, b) == suit_all(ordered(_, in_rates(a)), ordered(in_items(b), in_rates(b))) : Bool}
      %Equal.sym(+List<M.Item>, in_items(b), xs, refit_items(ins, gs)) : {S.suits(a, b) == suit_all(ordered(xs, in_rates(a)), ordered(_, in_rates(b))) : Bool}
      Equal.trans(Bool, S.suits(a, b), suit_all(in_rates(a), in_rates(b)), suit_all(ordered(xs, in_rates(a)), ordered(xs, in_rates(b))), suits_rates(a, b),
        Equal.sym(Bool, suit_all(ordered(xs, in_rates(a)), ordered(xs, in_rates(b))), suit_all(in_rates(a), in_rates(b)),
          suit_ordered(xs, in_rates(a), in_rates(b), (%refit_items(ins, rs) : Lined(_, in_rates(a)); lined(a)), (%refit_items(ins, gs) : Lined(_, in_rates(b)); lined(b)))))

def order_same(+e: B.Design, +d: B.Design, +a: {S.asked(e) == S.asked(d) : +List<Rate.Rate>}) -> {feed_order(e) == feed_order(d) : +List<Rate.Rate>}:
  ticked_one(feed_order(e), feed_order(d), Equal.trans(+List<Rate.Rate>, ticked(feed_order(e)), S.asked(e), ticked(feed_order(d)),
    Equal.sym(+List<Rate.Rate>, S.asked(e), ticked(feed_order(e)), asked_order(e)), Equal.trans(+List<Rate.Rate>, S.asked(e), S.asked(d), ticked(feed_order(d)), a, asked_order(d))))

# Designs that ask the same of the outside suit the same.
def suits_move(+d: B.Design, +e: B.Design, +rs: +List<Rate.Rate>, +gs: +List<Rate.Rate>, +a: {S.asked(L.supplied(e, rs)) == S.asked(L.supplied(d, rs)) : +List<Rate.Rate>},
  +b: {S.asked(L.supplied(e, gs)) == S.asked(L.supplied(d, gs)) : +List<Rate.Rate>}, +h: M.Yes(S.suits(L.inlets(L.supplied(e, rs)), L.inlets(L.supplied(e, gs))))) ->
    M.Yes(S.suits(L.inlets(L.supplied(d, rs)), L.inlets(L.supplied(d, gs)))):
  +er = L.supplied(e, rs)
  +dr = L.supplied(d, rs)
  +eg = L.supplied(e, gs)
  +dg = L.supplied(d, gs)
  %Equal.sym(Bool, S.suits(L.inlets(dr), L.inlets(dg)), suit_all(feed_order(dr), feed_order(dg)), suits_order(d, rs, gs)) : M.Yes(_)
  %order_same(er, dr, a) : M.Yes(suit_all(_, feed_order(dg)))
  %order_same(eg, dg, b) : M.Yes(suit_all(feed_order(er), _))
  %suits_order(e, rs, gs) : M.Yes(_)
  h

# ---- keeps_any carries over between designs that are Same ----
# The proof that two designs are Same can be used once only. But each fact taken
# from it here can be tested: the proof is spent only where a test says no.

def spare(-P: Data, -S: Type, -Z: Type, t: P | (P -> Empty), s: S, f: S -> P, go: @+p:P -> S -> Z) -> Z:
  match t:
    case Inl{+p}:
      go(p, s)
    case Inr{no}:
      Empty.absurd(Z, no(f(s)))

def is_test(+b: Bool) -> M.Yes(b) | (M.Yes(b) -> Empty):
  E.legal_test(b, F.cases(b))

def live_test_go(+x: B.Live, +y: B.Live, t: M.Yes(B.same_live(x, y)) | {B.same_live(x, y) == False{} : Bool}) -> {x == y : B.Live} | ({x == y : B.Live} -> Empty):
  match t:
    case Inl{+yes}:
      Inl{B.live_sound(x, y, yes)}
    case Inr{+no}:
      Inr{e => F.clash(B.same_live(x, y), no, B.live_complete(x, y, e))}

def live_test(+x: B.Live, +y: B.Live) -> {x == y : B.Live} | ({x == y : B.Live} -> Empty):
  live_test_go(x, y, F.cases(B.same_live(x, y)))

def begins(+d: B.Design, +rs: +List<Rate.Rate>, +t: M.Timing, +l: B.Luck) -> B.Live:
  B.init(B.Job{L.supplied(d, rs), t, l})

def SameNom(+d: B.Design, +e: B.Design, +rs: +List<Rate.Rate>, +l: B.Luck) -> Data:
  {begins(e, rs, M.Nominal{}, l) == begins(d, rs, M.Nominal{}, l) : B.Live}

def same_legal(+d: B.Design, +e: B.Design, +r: Rate.Request, +ok: M.Yes(L.legal(d, r)), s: H.Same(d, e)) -> M.Yes(L.legal(e, r)):
  H.legal_same(r, d, e, s, ok)

def same_offers(+d: B.Design, +e: B.Design, +rs: +List<Rate.Rate>, +r: Rate.Request, +ok: M.Yes(L.offers(e, rs, r)), s: H.Same(d, e)) -> M.Yes(L.offers(d, rs, r)):
  (legal, offers, starts) = s
  %Equal.sym(Bool, L.offers(d, rs, r), L.offers(e, rs, r), offers(rs, r)) : M.Yes(_)
  ok

def first_start(+d: B.Design, +e: B.Design, +rs: +List<Rate.Rate>, +l: B.Luck, s: H.Starts(d, e, rs, l)) -> SameNom(d, e, rs, l):
  (a, b) = s
  a

def same_nom(+d: B.Design, +e: B.Design, +rs: +List<Rate.Rate>, +l: B.Luck, s: H.Same(d, e)) -> SameNom(d, e, rs, l):
  (legal, offers, starts) = s
  first_start(d, e, rs, l, starts(rs, l))

def same_starts(+d: B.Design, +e: B.Design, +rs: +List<Rate.Rate>, +l: B.Luck, s: H.Same(d, e)) -> H.Starts(d, e, rs, l):
  (legal, offers, starts) = s
  starts(rs, l)

# What the feeds of a plant bring.
def drawn(x: B.Live) -> +List<Rate.Rate>:
  match x:
    case B.Live{B.Plant{parts, feeds}, s}:
      S.feed_rates(feeds)

def no_luck() -> B.Luck:
  B.Luck{Nil{}, Nil{}}

def drawn_is(d: B.Design) -> {drawn(B.init(B.Job{d, M.Nominal{}, no_luck()})) == S.asked(d) : +List<Rate.Rate>}:
  match d:
    case B.Design{B.Layout{+w, +h, +tiles}, +ins, +outs, +grid}:
      {==}

def same_asked(+d: B.Design, +e: B.Design, +rs: +List<Rate.Rate>, +h: SameNom(d, e, rs, no_luck())) -> {S.asked(L.supplied(e, rs)) == S.asked(L.supplied(d, rs)) : +List<Rate.Rate>}:
  %drawn_is(L.supplied(e, rs)) : {_ == S.asked(L.supplied(d, rs)) : +List<Rate.Rate>}
  %drawn_is(L.supplied(d, rs)) : {drawn(begins(e, rs, M.Nominal{}, no_luck())) == _ : +List<Rate.Rate>}
  Equal.cong(B.Live, +List<Rate.Rate>, z => drawn(z), begins(e, rs, M.Nominal{}, no_luck()), begins(d, rs, M.Nominal{}, no_luck()), h)

def holds_move(+q: Rate.Request, +n: Nat, +d: B.Design, +e: B.Design, +rs: +List<Rate.Rate>, +as: +List<Rate.Rate>, +bs: +List<Rate.Rate>, +l: B.Luck,
  +g: {bs == as : +List<Rate.Rate>}, s: H.Starts(d, e, rs, l), h: S.holds(L.Filed{}, q, n, L.supplied(d, rs), as, l)) -> S.holds(L.Filed{}, q, n, L.supplied(e, rs), bs, l):
  (+a, +b) = s
  (x, y) = h
  +wr = {Rate.per_tick(T.wanted_of(q)) : Rate.Rate}
  +lr = {Rate.per_tick(T.labour(T.wanted_of(q))) : Rate.Rate}
  %Equal.sym(+List<Rate.Rate>, bs, as, g) : S.holds(L.Filed{}, q, n, L.supplied(e, rs), _, l)
  ((%Equal.sym(B.Live, begins(e, rs, M.Nominal{}, l), begins(d, rs, M.Nominal{}, l), a) : S.sure_from(~B.silicon, wr, n, as, _); x),
    (%Equal.sym(B.Live, begins(e, rs, M.Float{}, l), begins(d, rs, M.Float{}, l), b) : S.sure_from(~(x => T.work_on(~B.Live, ~B.step, ~L.dial, x)), lr, n, as, _); y))

def any_same_at(+q: Rate.Request, +d: B.Design, +e: B.Design, +n: Nat, +rs: +List<Rate.Rate>, +gs: +List<Rate.Rate>,
  +oa: M.Yes(L.offers(e, rs, M.split(q, Nat.sub(n, 1n)))), +ob: M.Yes(L.offers(e, gs, M.split(q, Nat.sub(n, 1n)))),
  +su: M.Yes(S.suits(L.inlets(L.supplied(e, rs)), L.inlets(L.supplied(e, gs)))), +l: B.Luck, s: H.Same(d, e), k: S.keeps_any(L.Filed{}, q, d, n)) ->
    S.holds(L.Filed{}, q, n, L.supplied(e, rs), S.asked(L.supplied(e, gs)), l):
  +r = M.split(q, Nat.sub(n, 1n))
  +ds = begins(d, rs, M.Nominal{}, no_luck())
  +es = begins(e, rs, M.Nominal{}, no_luck())
  +dg = begins(d, gs, M.Nominal{}, no_luck())
  +eg = begins(e, gs, M.Nominal{}, no_luck())
  -Z = S.holds(L.Filed{}, q, n, L.supplied(e, rs), S.asked(L.supplied(e, gs)), l)
  spare(M.Yes(L.offers(d, rs, r)), H.Same(d, e), Z, is_test(L.offers(d, rs, r)), s, x => same_offers(d, e, rs, r, oa, x), +a => s1 =>
    spare(M.Yes(L.offers(d, gs, r)), H.Same(d, e), Z, is_test(L.offers(d, gs, r)), s1, x => same_offers(d, e, gs, r, ob, x), +b => s2 =>
      spare(SameNom(d, e, rs, no_luck()), H.Same(d, e), Z, live_test(es, ds), s2, x => same_nom(d, e, rs, no_luck(), x), +c => s3 =>
        spare(SameNom(d, e, gs, no_luck()), H.Same(d, e), Z, live_test(eg, dg), s3, x => same_nom(d, e, gs, no_luck(), x), +f => s4 =>
          holds_move(q, n, d, e, rs, S.asked(L.supplied(d, gs)), S.asked(L.supplied(e, gs)), l, same_asked(d, e, gs, f), same_starts(d, e, rs, l, s4),
            k(rs, gs, a, b, suits_move(d, e, rs, gs, same_asked(d, e, rs, c), same_asked(d, e, gs, f), su), l))))))

law any_same:
  for +q: Rate.Request
  for +d: B.Design
  for +e: B.Design
  for +n: Nat
  for s: H.Same(d, e)
  for k: S.keeps_any(L.Filed{}, q, d, n)
  S.keeps_any(L.Filed{}, q, e, n)

def any_same(q, d, e, n, s, k):
  +rs => +gs => +oa => +ob => +su => +l => any_same_at(q, d, e, n, rs, gs, oa, ob, su, l, s, k)

# ---- keeps_any survives settling the inlet rates ----

def settled_at(+lw: Nat, +lh: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +q0: Rate.Request, +n: Nat,
  +s: H.Settles(ins, ts, H.share_of(q0, n)),
  +oc: M.Yes(L.enough(ins, M.Coal{}, L.use(H.share_of(q0, n), M.Coal{}))), +os: M.Yes(L.enough(ins, M.Sand{}, L.use(H.share_of(q0, n), M.Sand{}))),
  k: S.keeps_any(L.Filed{}, q0, B.Design{B.Layout{lw, lh, ts}, ins, outs, grid}, n)) ->
    S.keeps_any(L.Filed{}, q0, B.Design{B.Layout{lw, lh, ts}, H.settle(ins, H.share_of(q0, n)), outs, grid}, n):
  +q = H.share_of(q0, n)
  +ns = H.settle(ins, q)
  +kc = H.others(ins, M.Coal{})
  +ks = H.others(ins, M.Sand{})
  +la = {B.Layout{lw, lh, ts} : B.Layout}
  +rs => +gs => +oa => +ob => +su => +l =>
    +ra = L.refit(ins, H.taken(ns, rs))
    +ga = L.refit(ins, H.taken(ns, gs))
    +er = {H.refit_taken(ins, rs, q, kc, ks) : {ra == L.refit(ns, rs) : +List<P.Inlet>}}
    +eg = {H.refit_taken(ins, gs, q, kc, ks) : {ga == L.refit(ns, gs) : +List<P.Inlet>}}
    %er : S.holds(L.Filed{}, q0, n, B.Design{la, _, outs, grid}, S.asked(B.Design{la, L.refit(ns, gs), outs, grid}), l)
    %eg : S.holds(L.Filed{}, q0, n, B.Design{la, ra, outs, grid}, S.asked(B.Design{la, _, outs, grid}), l)
    k(H.taken(ns, rs), H.taken(ns, gs), H.settled_offers(ins, ts, q, s, oc, os, rs, oa), H.settled_offers(ins, ts, q, s, oc, os, gs, ob),
      (%Equal.sym(+List<P.Inlet>, ra, L.refit(ns, rs), er) : M.Yes(S.suits(_, ga));
       %Equal.sym(+List<P.Inlet>, ga, L.refit(ns, gs), eg) : M.Yes(S.suits(L.refit(ns, rs), _)); su), l)

law any_settled:
  for q: Rate.Request
  for d: B.Design
  for +n: Nat
  for +ok: M.Yes(L.legal(d, H.share_of(q, n)))
  for k: S.keeps_any(L.Filed{}, q, d, n)
  S.keeps_any(L.Filed{}, q, H.rates_settled(q, d, n), n)

def any_settled(q, d, n, ok, k):
  match q d:
    case Rate.Request{+wa, +cb, +sb} B.Design{B.Layout{+lw, +lh, +ts}, +ins, +outs, +grid}:
      +j = Nat.sub(n, 1n)
      +q0 = {Rate.Request{wa, cb, sb} : Rate.Request}
      +d0 = {B.Design{B.Layout{lw, lh, ts}, ins, outs, grid} : B.Design}
      +ec = L.enough(ins, M.Coal{}, M.share(wa, j))
      +es = L.enough(ins, M.Sand{}, Rate.scale(2n, M.share(wa, j)))
      +ok2 = M.right(B.legal(d0, H.share_of(q0, n)), ec && es, ok)
      settled_at(lw, lh, ts, ins, outs, grid, q0, n, H.settles(lw, lh, ts, ins, outs, grid, M.share(wa, j), M.share(cb, j), M.share(sb, j), ok),
        M.left(ec, es, ok2), M.right(ec, es, ok2), k)

# ---- The official law as a rule of the search ----

def Works(+q: Rate.Request, +d: B.Design, +n: Nat) -> Type:
  Rule.works(q, d, n)

def works_strict(+q: Rate.Request, +d: B.Design, +n: Nat, w: Works(q, d, n)) -> H.Lawful(q, d, n):
  (+ok, k) = w
  S.any_keeps(L.Filed{}, q, d, n, Rule.by_blocks(q, d, n, ok), k)

def works_same(+q: Rate.Request, +d: B.Design, +e: B.Design, +n: Nat, s: H.Same(d, e), w: Works(q, d, n)) -> Works(q, e, n):
  (+ok, k) = w
  +r = M.split(q, Nat.sub(n, 1n))
  spare(M.Yes(L.legal(e, r)), H.Same(d, e), Works(q, e, n), is_test(L.legal(e, r)), s, x => same_legal(d, e, r, ok, x), +ok2 => s1 => (ok2, any_same(q, d, e, n, s1, k)))

def legal_of(+q: Rate.Request, +d: B.Design, +n: Nat, w: H.Stands_by(H.Lawful, q, d, n)) -> M.Yes(L.legal(d, H.share_of(q, n))):
  (s, legal, more) = w
  legal

# The settled design is legal: H.settle_by shows it from L.keeps.
def legal_settled(+q: Rate.Request, +d: B.Design, +n: Nat, +ok: M.Yes(L.legal(d, H.share_of(q, n))), k: S.keeps_any(L.Filed{}, q, d, n)) ->
    M.Yes(L.legal(H.rates_settled(q, d, n), H.share_of(q, n))):
  legal_of(q, H.rates_settled(q, d, n), n, H.lawful_settle(q, d, n, H.wants(q, d, n, ok), ok, S.any_keeps(L.Filed{}, q, d, n, Rule.by_blocks(q, d, n, ok), k)))

def settled_pair(+q: Rate.Request, +d: B.Design, +n: Nat, +ok: M.Yes(L.legal(d, H.share_of(q, n))),
  p: S.keeps_any(L.Filed{}, q, d, n) & S.keeps_any(L.Filed{}, q, d, n)) -> Works(q, H.rates_settled(q, d, n), n):
  (a, b) = p
  (legal_settled(q, d, n, ok, a), any_settled(q, d, n, ok, b))

def works_settled(+q: Rate.Request, +d: B.Design, +n: Nat, +ok: M.Yes(L.legal(d, H.share_of(q, n))), w: Works(q, d, n)) -> Works(q, H.rates_settled(q, d, n), n):
  (o, k) = w
  settled_pair(q, d, n, ok, H.again(S.keeps_any(L.Filed{}, q, d, n), k, S.any_decided(q, d, n)))

def other_of(-X: Type, -Y: Type, p: X & Y) -> Y:
  (x, y) = p
  y

def works_if(+q: Rate.Request, +d: B.Design, +n: Nat, +ok: M.Yes(L.legal(d, H.share_of(q, n))),
  t: S.keeps_any(L.Filed{}, q, d, n) | (S.keeps_any(L.Filed{}, q, d, n) -> Empty)) -> Works(q, d, n) | (Works(q, d, n) -> Empty):
  match t:
    case Inl{k}:
      Inl{(ok, k)}
    case Inr{no}:
      Inr{w => no(other_of(M.Yes(L.legal(d, H.share_of(q, n))), S.keeps_any(L.Filed{}, q, d, n), w))}

def works_decided(g: Unit, +q: Rate.Request, +limit: Nat, +d: B.Design, +n: Nat) -> H.Rule_test(Works, q, limit, d, n):
  fits => settled => +ok => works_if(q, d, n, ok, S.any_decided(q, d, n))

# ---- The best of all designs, with nothing left open ----

# From an answer that works (or none, where nothing is wanted), the best one.
law best_by_works:
  for +q: Rate.Request
  for start: L.Answer
  for ok: H.Start_by(Works, q, start)
  H.Best_by(Works, q)

def best_by_works(q, start, ok):
  H.best_by_rule(~Works, ~works_strict, ~works_settled, ~works_same, ~Unit, ~(g => +q => +limit => +d => +n => works_decided(g, q, limit, d, n)), Unit{}, q, start, ok)

# In the words of Rule.bend. A Blank answer: nothing is wanted, and nothing counts.
def Answers(+q: Rate.Request, a: L.Answer) -> Type:
  match a:
    case L.Blank{}:
      M.Yes(Nat.is_eq(Rate.num(T.wanted_of(q)), 0n))
    case L.Print{+d, +n}:
      E.Pos(n) & Rule.works(q, d, n)

# No design in any positive number of copies that works has a lower score, or the
# same with fewer copies, or the same with both at a lower cost (E.no_worse).
def Unbeaten(+q: Rate.Request, +d: B.Design, +n: Nat) -> Type:
  @e:B.Design -> @m:Nat -> E.Pos(m) -> Rule.works(q, e, m) -> E.no_worse(d, n, e, m)

def Top(+q: Rate.Request, a: L.Answer) -> Type:
  match a:
    case L.Blank{}:
      @e:B.Design -> @m:Nat -> Rule.works(q, e, m) -> Empty
    case L.Print{+d, +n}:
      Unbeaten(q, d, n)

def Best(+q: Rate.Request) -> Type:
  &a:L.Answer -> Answers(q, a) & Top(q, a)

def starts_by(+q: Rate.Request, a: L.Answer, ok: Answers(q, a)) -> H.Start_by(Works, q, a):
  match a:
    case L.Blank{}:
      ok
    case L.Print{+d, +n}:
      (pos, +legal, k) = ok
      (pos, (legal, (legal, k)))

def answers_by(+q: Rate.Request, a: L.Answer, h: H.Answers_by(Works, q, a)) -> Answers(q, a):
  match a:
    case L.Blank{}:
      h
    case L.Print{+d, +n}:
      (pos, steady, w) = h
      (pos, w)

def no_other(+q: Rate.Request, +e: B.Design, +m: Nat, t: H.Top_by(Works, q, L.Blank{}), w: Rule.works(q, e, m)) -> Empty:
  (+legal, k) = w
  t(e, m, legal, (legal, k))

def no_better(+q: Rate.Request, +d: B.Design, +n: Nat, +e: B.Design, +m: Nat, p: E.Pos(m), t: H.Unbeaten_by(Works, q, d, n), w: Rule.works(q, e, m)) -> E.no_worse(d, n, e, m):
  (+legal, k) = w
  t(e, m, p, legal, (legal, k))

def top_by(+q: Rate.Request, a: L.Answer, t: H.Top_by(Works, q, a)) -> Top(q, a):
  match a:
    case L.Blank{}:
      +e => +m => w => no_other(q, e, m, t, w)
    case L.Print{+d, +n}:
      +e => +m => p => w => no_better(q, d, n, e, m, p, t, w)

def best_of(+q: Rate.Request, b: H.Best_by(Works, q)) -> Best(q):
  (+a, ok, top) = b
  (a, answers_by(q, a, ok), top_by(q, a, top))

# The closed theorem: every request, all designs, no open argument.
law best_of_all:
  for +q: Rate.Request
  for +start: L.Answer
  for ok: Answers(q, start)
  Best(q)

def best_of_all(q, start, ok):
  best_of(q, best_by_works(q, start, starts_by(q, start, ok)))
