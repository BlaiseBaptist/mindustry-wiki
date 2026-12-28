import Base
import ./Arith.bend as A
import ./Behind.bend as H
import ./BlockFile.bend as File
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R
import ./Supply.bend as Supply
import ./Table.bend as Tb
import ./Timing.bend as T
import ./Yield.bend as Y

# From one claim about one print to the law for every request, for any print
# with one coal inlet and then one sand inlet.
#
# The claim, KeepUp(p, top): at every rate r up to top, every supply c >= r of
# coal and s >= 2 r of sand that the two inlet blocks carry, and every luck, the
# print gives Behind.Steady. It is asked for once.
#
# keep_up: with Good(k, p) and TwoPorts(p), RunsOf(k, p, q) for every request q
# that wants something and fits. row_run: Runs(k, q) for the table's row.
# copies_keep_up: any largest rate top, and any number of copies n that shares
# the request down to top or less.
#
# To use it: prove `def mine() -> KeepUp(p, top)` and write ~mine(). copies_run,
# good_run and row_run take the claim twice instead (mine(), mine()), so there it
# may also be an assumption; the kernel refuses a ~ argument with no proof.

# ---- The claim ----

# What the two inlets may bring where r silicon a second is asked for.
def Enough(+d: B.Design, +r: R.Rate, +c: R.Rate, +s: R.Rate) -> Data:
  M.Both(M.Both(R.Le(r, c), R.Le(R.scale(2n, r), s)), M.Both(R.Le(c, Tb.first_cap(d)), R.Le(s, Tb.second_cap(d))))

def begin(+p: Tb.Print, +c: R.Rate, +s: R.Rate, +t: M.Timing, +l: B.Luck) -> B.Live:
  L.start(L.Filed{}, B.Job{Tb.made(p, c, s), t, l})

def KeepUp(+p: Tb.Print, +top: R.Rate) -> Type:
  @+r:R.Rate -> @+some:Tb.positive(r) -> @+le:R.Le(r, top) -> @+c:R.Rate -> @+s:R.Rate -> @+h:Enough(Tb.base_of(p), r, c, s) -> @+l:B.Luck ->
    H.Steady(begin(p, c, s, M.Nominal{}, l), begin(p, c, s, M.Float{}, l), r)

# ---- Two ports: a coal inlet and then a sand inlet ----

def x_of(i: P.Inlet) -> Nat:
  match i:
    case P.Inlet{x, y, from, item, rate}:
      x

def y_of(i: P.Inlet) -> Nat:
  match i:
    case P.Inlet{x, y, from, item, rate}:
      y

def from_of(i: P.Inlet) -> Game.Rot:
  match i:
    case P.Inlet{x, y, from, item, rate}:
      from

def rate_of(i: P.Inlet) -> R.Rate:
  match i:
    case P.Inlet{x, y, from, item, rate}:
      rate

def first_in(ins: +List<P.Inlet>) -> P.Inlet:
  match ins:
    case Nil{}:
      P.Inlet{0n, 0n, Game.East{}, M.Coal{}, R.Rate{0n, 0n}}
    case Con{i, rest}:
      i

def after(ins: +List<P.Inlet>) -> +List<P.Inlet>:
  match ins:
    case Nil{}:
      Nil{}
    case Con{i, rest}:
      rest

def port(+i: P.Inlet, +item: M.Item) -> P.Inlet:
  P.Inlet{x_of(i), y_of(i), from_of(i), item, rate_of(i)}

def two_in(+ins: +List<P.Inlet>) -> +List<P.Inlet>:
  [port(first_in(ins), M.Coal{}), port(first_in(after(ins)), M.Sand{})]

def feeds_in(s: B.Site) -> +List<B.Feed>:
  match s:
    case B.Site{places, feeds, nodes, own}:
      feeds

def first_fed(fs: +List<B.Feed>) -> B.Feed:
  match fs:
    case Nil{}:
      B.Feed{None{}, Game.East{}, 0n, M.Coal{}, R.Rate{0n, 0n}}
    case Con{f, rest}:
      f

def after_fed(fs: +List<B.Feed>) -> +List<B.Feed>:
  match fs:
    case Nil{}:
      Nil{}
    case Con{f, rest}:
      rest

def entry_of(f: B.Feed) -> Maybe<&2, Nat>:
  match f:
    case B.Feed{to, dir, back, item, rate}:
      to

def dir_of(f: B.Feed) -> Game.Rot:
  match f:
    case B.Feed{to, dir, back, item, rate}:
      dir

def back_of(f: B.Feed) -> Nat:
  match f:
    case B.Feed{to, dir, back, item, rate}:
      back

def fed_by(+f: B.Feed, +item: M.Item, +r: R.Rate) -> B.Feed:
  B.Feed{entry_of(f), dir_of(f), back_of(f), item, R.per_tick(r)}

def two_fed(+fs: +List<B.Feed>, +c: R.Rate, +s: R.Rate) -> +List<B.Feed>:
  [fed_by(first_fed(fs), M.Coal{}, c), fed_by(first_fed(after_fed(fs)), M.Sand{}, s)]

# The print has one coal inlet, then one sand inlet, and feeds in that order.
# For a print given in full the proof is ({==}, c => s => {==}).
def TwoPorts(+p: Tb.Print) -> Type:
  {L.inlets(Tb.base_of(p)) == two_in(L.inlets(Tb.base_of(p))) : +List<P.Inlet>} &
    (@+c:R.Rate -> @+s:R.Rate -> {feeds_in(B.site(Tb.made(p, c, s))) == two_fed(feeds_in(B.site(Tb.base_of(p))), c, s) : +List<B.Feed>})

# ---- What the print draws ----

def parts_in(m: B.Plant) -> +List<B.Part>:
  match m:
    case B.Plant{parts, feeds}:
      parts

def plant_feeds(s: B.Site, +t: M.Timing, l: B.Luck) -> {B.plant_of(s, t, l) == B.Plant{parts_in(B.plant_of(s, t, l)), feeds_in(s)} : B.Plant}:
  match s l:
    case B.Site{places, feeds, nodes, own} B.Luck{orders, used}:
      {==}

def frugal_at(+d: B.Design, +fs: +List<B.Feed>, +r: R.Rate, +l: B.Luck,
  +e: {feeds_in(B.site(d)) == two_fed(fs, r, R.scale(2n, r)) : +List<B.Feed>}) -> H.Frugal(L.start(L.Filed{}, B.Job{d, M.Nominal{}, l}), r):
  +s = {B.site(d) : B.Site}
  +m = {B.plant_of(s, M.Nominal{}, l) : B.Plant}
  +st = {B.start(s, l, Bool.not(B.placed(d)) || B.dock_short(s, l)) : B.State}
  +f = {first_fed(fs) : B.Feed}
  +g = {first_fed(after_fed(fs)) : B.Feed}
  %Equal.sym(B.Plant, m, B.Plant{parts_in(m), feeds_in(s)}, plant_feeds(s, M.Nominal{}, l)) : H.Frugal(B.Live{_, st}, r)
  %Equal.sym(+List<B.Feed>, feeds_in(s), two_fed(fs, r, R.scale(2n, r)), e) : H.Frugal(B.Live{B.Plant{parts_in(m), _}, st}, r)
  H.frugal_fed(parts_in(m), entry_of(f), dir_of(f), back_of(f), entry_of(g), dir_of(g), back_of(g), r, st)

# ---- The supplies that Law.keeps offers ----

def no_more(+u: R.Rate, r: R.Rate, h: R.Le(u, R.add(r, R.Rate{0n, 0n}))) -> R.Le(u, r):
  %Tb.add_nil(r) : R.Le(u, _)
  h

def either(a: Bool, -b: Bool, h: M.Yes(a || b)) -> M.Yes(a) | M.Yes(b):
  match a:
    case True{}:
      Inl{{==}}
    case False{}:
      Inr{h}

def pick(+u: R.Rate, +r: R.Rate, h: R.Le(u, r) | R.Le(u, R.add(r, R.Rate{0n, 0n}))) -> R.Le(u, r):
  match h:
    case Inl{x}:
      x
    case Inr{x}:
      no_more(u, r, x)

def takes_in(s: Maybe<&2, B.Spot>, +r: R.Rate, h: M.Yes(L.takes(s, r))) -> R.Le(r, Tb.carried(s)):
  match s:
    case None{}:
      Empty.absurd(R.Le(r, R.Rate{0n, 0n}), M.clash(h))
    case Some{B.Spot{k, B.Tile{b, x, y, rot, item, to, links}}}:
      h

# What Law.offer asks of one inlet that brought u and is offered r.
def Asks(+u: R.Rate, +r: R.Rate, +at: Maybe<&2, B.Spot>, +rest: Bool) -> Data:
  M.Yes(L.takes(at, r) && ((R.is_le(u, r) || R.is_le(u, R.add(r, R.Rate{0n, 0n}))) && rest))

def one_more(+u: R.Rate, +r: R.Rate, +at: Maybe<&2, B.Spot>, -rest: Bool, +h: Asks(u, r, at, rest)) -> M.Both(R.Le(u, r), R.Le(r, Tb.carried(at))):
  +a = {L.takes(at, r) : Bool}
  +b = {R.is_le(u, r) || R.is_le(u, R.add(r, R.Rate{0n, 0n})) : Bool}
  (pick(u, r, either(R.is_le(u, r), R.is_le(u, R.add(r, R.Rate{0n, 0n})), M.left(b, rest, M.right(a, b && rest, h)))),
    takes_in(at, r, M.left(a, b && rest, h)))

def after_one(+u: R.Rate, +r: R.Rate, +at: Maybe<&2, B.Spot>, -rest: Bool, h: Asks(u, r, at, rest)) -> M.Yes(rest):
  M.right(R.is_le(u, r) || R.is_le(u, R.add(r, R.Rate{0n, 0n})), rest,
    M.right(L.takes(at, r), (R.is_le(u, r) || R.is_le(u, R.add(r, R.Rate{0n, 0n}))) && rest, h))

def Fit(+u: R.Rate, +c: R.Rate, +s: R.Rate, +c1: R.Rate, +c2: R.Rate) -> Data:
  M.Both(M.Both(R.Le(u, c), R.Le(R.scale(2n, u), s)), M.Both(R.Le(c, c1), R.Le(s, c2)))

def both_fit(+u: R.Rate, +c: R.Rate, +s: R.Rate, +c1: R.Rate, +c2: R.Rate, a: M.Both(R.Le(u, c), R.Le(c, c1)),
  b: M.Both(R.Le(R.scale(2n, u), s), R.Le(s, c2))) -> Fit(u, c, s, c1, c2):
  (x, y) = a
  (z, w) = b
  ((x, z), (y, w))

# Whatever is offered to the print that brings what u silicon a second uses, it
# is the same print with two other rates that hold as much.
def Offered(+d: B.Design, +u: R.Rate, +rs: +List<R.Rate>) -> Type:
  &c:R.Rate -> &s:R.Rate ->
    ({L.supplied(L.supplied(d, [u, R.scale(2n, u)]), rs) == L.supplied(d, [c, s]) : B.Design} & Enough(d, u, c, s))

# A design with these two inlets.
def with_two(+la: B.Layout, +i: P.Inlet, +j: P.Inlet, +outs: +List<P.Outlet>, +grid: +List<Game.Link>) -> B.Design:
  B.Design{la, [port(i, M.Coal{}), port(j, M.Sand{})], outs, grid}

def offered_two(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +i: P.Inlet, +j: P.Inlet, +outs: +List<P.Outlet>, +grid: +List<Game.Link>,
  +u: R.Rate, +cb: R.Rate, +sb: R.Rate, rs: +List<R.Rate>,
  +x: R.Le(u, Tb.carried(B.find(tiles, 0n, x_of(i), y_of(i)))), +y: R.Le(R.scale(2n, u), Tb.carried(B.find(tiles, 0n, x_of(j), y_of(j)))),
  +ok: M.Yes(L.offers(L.supplied(with_two(B.Layout{w, h, tiles}, i, j, outs, grid), [u, R.scale(2n, u)]), rs, R.Request{u, cb, sb}))) ->
    Offered(with_two(B.Layout{w, h, tiles}, i, j, outs, grid), u, rs):
  match rs:
    case Nil{}:
      (u, (R.scale(2n, u), ({==}, ((R.refl(u), R.refl(R.scale(2n, u))), (x, y)))))
    case Con{+r1, +more}:
      match more:
        case Nil{}:
          +a1 = {B.find(tiles, 0n, x_of(i), y_of(i)) : Maybe<&2, B.Spot>}
          +a2 = {B.find(tiles, 0n, x_of(j), y_of(j)) : Maybe<&2, B.Spot>}
          (r1, (R.scale(2n, u), ({==}, both_fit(u, r1, R.scale(2n, u), Tb.carried(a1), Tb.carried(a2), one_more(u, r1, a1, True{}, ok),
            (R.refl(R.scale(2n, u)), y)))))
        case Con{+r2, +rest}:
          +a1 = {B.find(tiles, 0n, x_of(i), y_of(i)) : Maybe<&2, B.Spot>}
          +a2 = {B.find(tiles, 0n, x_of(j), y_of(j)) : Maybe<&2, B.Spot>}
          +z = {R.scale(2n, u) : R.Rate}
          +tail = {L.takes(a2, r2) && ((R.is_le(z, r2) || R.is_le(z, R.add(r2, R.Rate{0n, 0n}))) && True{}) : Bool}
          (r1, (r2, ({==}, both_fit(u, r1, r2, Tb.carried(a1), Tb.carried(a2), one_more(u, r1, a1, tail, ok),
            one_more(z, r2, a2, True{}, after_one(u, r1, a1, tail, ok))))))

def design_in(+la: B.Layout, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>) -> B.Design:
  B.Design{la, ins, outs, grid}

def first_moves(+la: B.Layout, +a: +List<P.Inlet>, +b: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +u: R.Rate,
  e: {a == b : +List<P.Inlet>}, x: R.Le(u, Tb.first_cap(design_in(la, a, outs, grid)))) -> R.Le(u, Tb.first_cap(design_in(la, b, outs, grid))):
  %e : R.Le(u, Tb.first_cap(design_in(la, _, outs, grid)))
  x

def second_moves(+la: B.Layout, +a: +List<P.Inlet>, +b: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +u: R.Rate,
  e: {a == b : +List<P.Inlet>}, x: R.Le(u, Tb.second_cap(design_in(la, a, outs, grid)))) -> R.Le(u, Tb.second_cap(design_in(la, b, outs, grid))):
  %e : R.Le(u, Tb.second_cap(design_in(la, _, outs, grid)))
  x

def offers_move(+la: B.Layout, +a: +List<P.Inlet>, +b: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +us: +List<R.Rate>,
  +rs: +List<R.Rate>, +q: R.Request, e: {a == b : +List<P.Inlet>}, x: M.Yes(L.offers(L.supplied(design_in(la, a, outs, grid), us), rs, q))) ->
    M.Yes(L.offers(L.supplied(design_in(la, b, outs, grid), us), rs, q)):
  %e : M.Yes(L.offers(L.supplied(design_in(la, _, outs, grid), us), rs, q))
  x

def offered(d: B.Design, +u: R.Rate, +cb: R.Rate, +sb: R.Rate, +rs: +List<R.Rate>, +two: {L.inlets(d) == two_in(L.inlets(d)) : +List<P.Inlet>},
  +x: R.Le(u, Tb.first_cap(d)), +y: R.Le(R.scale(2n, u), Tb.second_cap(d)),
  +ok: M.Yes(L.offers(L.supplied(d, [u, R.scale(2n, u)]), rs, R.Request{u, cb, sb}))) -> Offered(d, u, rs):
  match d:
    case B.Design{B.Layout{+w, +h, +tiles}, +ins, +outs, +grid}:
      +la = {B.Layout{w, h, tiles} : B.Layout}
      +z = {R.scale(2n, u) : R.Rate}
      %Equal.sym(+List<P.Inlet>, ins, two_in(ins), two) : Offered(design_in(la, _, outs, grid), u, rs)
      offered_two(w, h, tiles, first_in(ins), first_in(after(ins)), outs, grid, u, cb, sb, rs,
        first_moves(la, ins, two_in(ins), outs, grid, u, two, x), second_moves(la, ins, two_in(ins), outs, grid, z, two, y),
        offers_move(la, ins, two_in(ins), outs, grid, [u, z], rs, R.Request{u, cb, sb}, two, ok))

# ---- From the claim to the law ----

# The inlet blocks carry what the largest rate uses.
def Caps(+p: Tb.Print, +top: R.Rate) -> Data:
  M.Both(R.Le(top, Tb.first_cap(Tb.base_of(p))), R.Le(R.scale(2n, top), Tb.second_cap(Tb.base_of(p))))

def cap_coal(+p: Tb.Print, +top: R.Rate, +r: R.Rate, +le: R.Le(r, top), caps: Caps(p, top)) -> R.Le(r, Tb.first_cap(Tb.base_of(p))):
  (a, b) = caps
  R.trans(r, top, Tb.first_cap(Tb.base_of(p)), le, a)

def cap_sand(+p: Tb.Print, +top: R.Rate, +r: R.Rate, +le: R.Le(r, top), caps: Caps(p, top)) -> R.Le(R.scale(2n, r), Tb.second_cap(Tb.base_of(p))):
  (a, b) = caps
  R.trans(R.scale(2n, r), R.scale(2n, top), Tb.second_cap(Tb.base_of(p)), R.scale_mono(2n, r, top, le), b)

def own(+p: Tb.Print, +top: R.Rate, +r: R.Rate, +le: R.Le(r, top), +caps: Caps(p, top)) -> Enough(Tb.base_of(p), r, r, R.scale(2n, r)):
  ((R.refl(r), R.refl(R.scale(2n, r))), (cap_coal(p, top, r, le, caps), cap_sand(p, top, r, le, caps)))

def at_offer(+p: Tb.Print, +top: R.Rate, claim: KeepUp(p, top), +r: R.Rate, +some: Tb.positive(r), +le: R.Le(r, top), +rs: +List<R.Rate>, +l: B.Luck,
  h: Offered(Tb.base_of(p), r, rs)) ->
    H.Steady(L.start(L.Filed{}, B.Job{L.supplied(Tb.made(p, r, R.scale(2n, r)), rs), M.Nominal{}, l}),
      L.start(L.Filed{}, B.Job{L.supplied(Tb.made(p, r, R.scale(2n, r)), rs), M.Float{}, l}), r):
  (+c, h1) = h
  (+s, h2) = h1
  (+e, +en) = h2
  %Equal.sym(B.Design, L.supplied(Tb.made(p, r, R.scale(2n, r)), rs), L.supplied(Tb.base_of(p), [c, s]), e) :
    H.Steady(L.start(L.Filed{}, B.Job{_, M.Nominal{}, l}), L.start(L.Filed{}, B.Job{_, M.Float{}, l}), r)
  claim(r, some, le, c, s, en, l)

def run_copies(+p: Tb.Print, +top: R.Rate, one: KeepUp(p, top), all: KeepUp(p, top), two: TwoPorts(p), +caps: Caps(p, top),
  +w: R.Rate, +cb: R.Rate, +sb: R.Rate, +j: Nat, +want: Y.Wants(R.Request{w, cb, sb}), +afford: H.Affords(R.Request{w, cb, sb}), +le: R.Le(M.share(w, j), top)) ->
    L.runs(L.Filed{}, R.Request{w, cb, sb}, Tb.made(p, M.share(w, j), R.scale(2n, M.share(w, j))), 1n+j) &
      L.keeps(L.Filed{}, R.Request{w, cb, sb}, Tb.made(p, M.share(w, j), R.scale(2n, M.share(w, j))), 1n+j):
  (+ins, fed) = two
  +some = {Tb.shared_pos(w, j, want) : Tb.positive(M.share(w, j))}
  +r = {M.share(w, j) : R.Rate}
  +q = {R.Request{w, cb, sb} : R.Request}
  +d = {Tb.made(p, r, R.scale(2n, r)) : B.Design}
  +e = fed(r, R.scale(2n, r))
  (H.runs_behind(L.Filed{}, q, d, j, afford, +l => one(r, some, le, r, R.scale(2n, r), own(p, top, r, le, caps), l),
      +l => frugal_at(d, feeds_in(B.site(Tb.base_of(p))), r, l, e)),
    H.keeps_behind(L.Filed{}, q, d, j, +rs => +ok => +l => at_offer(p, top, all, r, some, le, rs, l,
      offered(Tb.base_of(p), r, M.share(cb, j), M.share(sb, j), rs, ins, cap_coal(p, top, r, le, caps), cap_sand(p, top, r, le, caps), ok))))

# n copies are enough: each has to make top or less.
def Shared(+q: R.Request, +n: Nat, +top: R.Rate) -> Data:
  R.Le(T.wanted_of(q), R.scale(n, top))

# w / n <= top
def share_top(w: R.Rate, top: R.Rate, +j: Nat, h: R.Le(w, R.scale(1n+j, top))) -> R.Le(M.share(w, j), top):
  match w top:
    case R.Rate{+a, +p} R.Rate{+b, +q}:
      +n = {1n+j : Nat}
      %A.mul_assoc(b, n, 1n+p) : T.Le(Nat.mul(a, 1n+q), _)
      %A.mul_comm(n, b) : T.Le(Nat.mul(a, 1n+q), Nat.mul(_, 1n+p))
      h

def no_copy(w: R.Rate, top: R.Rate, some: Tb.positive(w), h: R.Le(w, R.scale(0n, top))) -> Empty:
  match w top:
    case R.Rate{0n, p} t:
      A.false_true(some)
    case R.Rate{1n+a, p} R.Rate{b, q}:
      A.false_true(h)

def run_many(+p: Tb.Print, +top: R.Rate, one: KeepUp(p, top), all: KeepUp(p, top), two: TwoPorts(p), +caps: Caps(p, top),
  +w: R.Rate, +cb: R.Rate, +sb: R.Rate, n: Nat, +want: Y.Wants(R.Request{w, cb, sb}), +afford: H.Affords(R.Request{w, cb, sb}),
  +shared: Shared(R.Request{w, cb, sb}, n, top)) ->
    L.runs(L.Filed{}, R.Request{w, cb, sb}, Tb.design_of(p, R.Request{w, cb, sb}, n), n) & L.keeps(L.Filed{}, R.Request{w, cb, sb}, Tb.design_of(p, R.Request{w, cb, sb}, n), n):
  match n:
    case 0n:
      Empty.absurd(L.runs(L.Filed{}, R.Request{w, cb, sb}, Tb.design_of(p, R.Request{w, cb, sb}, 0n), 0n) & L.keeps(L.Filed{}, R.Request{w, cb, sb}, Tb.design_of(p, R.Request{w, cb, sb}, 0n), 0n), no_copy(w, top, want, shared))
    case 1n++j:
      %Equal.sym(Nat, Nat.sub(1n+j, 1n), j, Tb.pred_of(j)) :
        L.runs(L.Filed{}, R.Request{w, cb, sb}, Tb.made(p, M.share(w, _), R.scale(2n, M.share(w, _))), 1n+j) & L.keeps(L.Filed{}, R.Request{w, cb, sb}, Tb.made(p, M.share(w, _), R.scale(2n, M.share(w, _))), 1n+j)
      run_copies(p, top, one, all, two, caps, w, cb, sb, j, want, afford, share_top(w, top, j, shared))

# Any print with two ports, any largest rate its inlets carry, any number of
# copies that is enough. The claim is asked for twice, so that it may also be an
# assumption; see copies_keep_up.
law copies_run:
  for +p: Tb.Print
  for +top: R.Rate
  for one: KeepUp(p, top)
  for all: KeepUp(p, top)
  for two: TwoPorts(p)
  for +caps: Caps(p, top)
  for +q: R.Request
  for +n: Nat
  for +want: Y.Wants(q)
  for fit: Supply.Fits(q)
  for +shared: Shared(q, n, top)
  L.runs(L.Filed{}, q, Tb.design_of(p, q, n), n) & L.keeps(L.Filed{}, q, Tb.design_of(p, q, n), n)

def copies_run(p, top, one, all, two, caps, q, n, want, fit, shared):
  match q:
    case R.Request{+w, +cb, +sb}:
      (+a, +b) = fit
      run_many(p, top, one, all, two, caps, w, cb, sb, n, want, (a, b), shared)

# Good(k, p): the inlets carry what k smelters use, so any top up to that.
def caps_good(+k: Nat, +p: Tb.Print, +top: R.Rate, g: Tb.Good(k, p), +le: R.Le(top, Tb.most(k))) -> Caps(p, top):
  (t, more) = g
  (a, t1) = t
  (c, t2) = t1
  (r, t3) = t2
  (b, carry) = t3
  (cc, cs) = carry
  (R.trans(top, Tb.most(k), Tb.first_cap(Tb.base_of(p)), le, cc),
    R.trans(R.scale(2n, top), R.scale(2n, Tb.most(k)), Tb.second_cap(Tb.base_of(p)), R.scale_mono(2n, top, Tb.most(k), le), cs))

def top_share(w: R.Rate, top: R.Rate, +j: Nat, h: R.Le(M.share(w, j), top)) -> R.Le(w, R.scale(1n+j, top)):
  match w top:
    case R.Rate{+a, +p} R.Rate{+b, +q}:
      +n = {1n+j : Nat}
      %A.mul_comm(b, n) : T.Le(Nat.mul(a, 1n+q), Nat.mul(_, 1n+p))
      %Equal.sym(Nat, Nat.mul(Nat.mul(b, n), 1n+p), Nat.mul(b, Nat.mul(n, 1n+p)), A.mul_assoc(b, n, 1n+p)) : T.Le(Nat.mul(a, 1n+q), _)
      h

# Table.Covers, in Shared's words.
def shared_enough(q: R.Request, n: Nat, +u: Nat, +want: Y.Wants(q), +h: Tb.Covers(q, Nat.mul(n, u))) -> Shared(q, n, Tb.rate(u)):
  match q n:
    case R.Request{+w, +c, +s} 0n:
      Empty.absurd(R.Le(w, R.scale(0n, Tb.rate(u))), Tb.no_copies(w, c, s, want, h))
    case R.Request{+w, +c, +s} 1n++j:
      top_share(w, Tb.rate(u), j, Tb.capped_rate(w, c, s, j, u, h))

def caps_core(+u: Nat, +m: Nat, +p: Tb.Print, g: Tb.Core(u, m, p)) -> Caps(p, Tb.rate(u)):
  (a, t1) = g
  (c, t2) = t1
  (r, t3) = t2
  (b, t4) = t3
  (caps, rest) = t4
  (cc, cs) = caps
  (cc, cs)

# Any print with Core that keeps up to its largest rate, u units, for its own
# number of copies.
law core_run:
  for +u: Nat
  for +m: Nat
  for +p: Tb.Print
  for g: Tb.Core(u, m, p)
  for one: KeepUp(p, Tb.rate(u))
  for all: KeepUp(p, Tb.rate(u))
  for two: TwoPorts(p)
  for +q: R.Request
  for pu: M.Yes(Nat.is_lt(0n, u))
  for +want: Y.Wants(q)
  for fit: Supply.Fits(q)
  Tb.RunsAt(u, p, q)

def core_run(u, m, p, g, one, all, two, q, pu, want, fit):
  copies_run(p, Tb.rate(u), one, all, two, caps_core(u, m, p, g), q, Tb.times(u, q), want, fit,
    shared_enough(q, Tb.times(u, q), u, want, Tb.times_enough(u, q, pu, want)))

# A claim up to a rate is one up to any lower rate.
def lower(+p: Tb.Print, +a: R.Rate, +b: R.Rate, +le: R.Le(a, b), h: KeepUp(p, b)) -> KeepUp(p, a):
  +r => +some => +top => h(r, some, R.trans(r, a, b, top, le))

def some_units(k: Nat, ok: M.Yes(Tb.listed(k))) -> M.Yes(Nat.is_lt(0n, Nat.mul(k, 10n))):
  match k:
    case 0n:
      ok
    case 1n+j:
      {==}

# The same for a print with Good, from the claim up to 1.5 a second a smelter.
law good_run:
  for +k: Nat
  for +p: Tb.Print
  for g: Tb.Good(k, p)
  for one: KeepUp(p, Tb.most(k))
  for all: KeepUp(p, Tb.most(k))
  for two: TwoPorts(p)
  for +q: R.Request
  for +ok: M.Yes(Tb.listed(k))
  for +want: Y.Wants(q)
  for fit: Supply.Fits(q)
  Tb.RunsOf(k, p, q)

def good_run(k, p, g, one, all, two, q, ok, want, fit):
  core_run(Nat.mul(k, 10n), k, p, Tb.core_of(k, p, g),
    lower(p, Tb.rate(Nat.mul(k, 10n)), Tb.most(k), Tb.full_rate(k), one),
    lower(p, Tb.rate(Nat.mul(k, 10n)), Tb.most(k), Tb.full_rate(k), all), two, q, some_units(k, ok), want, fit)

# ---- The same, with the claim asked for once ----

law copies_keep_up:
  for ~p: Tb.Print
  for ~top: R.Rate
  for ~claim: KeepUp(p, top)
  for two: TwoPorts(p)
  for +caps: Caps(p, top)
  for +q: R.Request
  for +n: Nat
  for +want: Y.Wants(q)
  for fit: Supply.Fits(q)
  for +shared: Shared(q, n, top)
  L.runs(L.Filed{}, q, Tb.design_of(p, q, n), n) & L.keeps(L.Filed{}, q, Tb.design_of(p, q, n), n)

def copies_keep_up(p, top, claim, two, caps, q, n, want, fit, shared):
  copies_run(p, top, claim, claim, two, caps, q, n, want, fit, shared)

law keep_up:
  for ~k: Nat
  for ~p: Tb.Print
  for ~claim: KeepUp(p, Tb.most(k))
  for g: Tb.Good(k, p)
  for two: TwoPorts(p)
  for +q: R.Request
  for +ok: M.Yes(Tb.listed(k))
  for +want: Y.Wants(q)
  for fit: Supply.Fits(q)
  Tb.RunsOf(k, p, q)

def keep_up(k, p, claim, g, two, q, ok, want, fit):
  good_run(k, p, g, claim, claim, two, q, ok, want, fit)

# ---- The table's own rows ----

def ports_1() -> TwoPorts(Tb.chosen(1n)):
  ({==}, c => s => {==})

def ports_2() -> TwoPorts(Tb.chosen(2n)):
  ({==}, c => s => {==})

def ports_3() -> TwoPorts(Tb.chosen(3n)):
  ({==}, c => s => {==})

def ports_4() -> TwoPorts(Tb.chosen(4n)):
  ({==}, c => s => {==})

def ports_5() -> TwoPorts(Tb.chosen(5n)):
  ({==}, c => s => {==})

def ports_6() -> TwoPorts(Tb.chosen(6n)):
  ({==}, c => s => {==})

def ports_7() -> TwoPorts(Tb.chosen(7n)):
  ({==}, c => s => {==})

def ports_8() -> TwoPorts(Tb.chosen(8n)):
  ({==}, c => s => {==})

def ports_9() -> TwoPorts(Tb.chosen(9n)):
  ({==}, c => s => {==})

def ports_10() -> TwoPorts(Tb.chosen(10n)):
  ({==}, c => s => {==})

def ports_11() -> TwoPorts(Tb.chosen(11n)):
  ({==}, c => s => {==})

def ports(k: Nat, +ok: M.Yes(Tb.listed(k))) -> TwoPorts(Tb.chosen(k)):
  match k:
    case 0n:
      Empty.absurd(TwoPorts(Tb.chosen(0n)), A.false_true(ok))
    case 1n:
      ports_1()
    case 2n:
      ports_2()
    case 3n:
      ports_3()
    case 4n:
      ports_4()
    case 5n:
      ports_5()
    case 6n:
      ports_6()
    case 7n:
      ports_7()
    case 8n:
      ports_8()
    case 9n:
      ports_9()
    case 10n:
      ports_10()
    case 11n:
      ports_11()
    case 12n+r:
      Empty.absurd(TwoPorts(Tb.chosen(12n+r)), A.false_true(ok))

# Row k runs for every request, from the claim about its print.
law row_run:
  for +k: Nat
  for one: KeepUp(Tb.chosen(k), Tb.rate(Tb.units_at(k)))
  for all: KeepUp(Tb.chosen(k), Tb.rate(Tb.units_at(k)))
  for +q: R.Request
  for +ok: M.Yes(Tb.listed(k))
  for +want: Y.Wants(q)
  for fit: Supply.Fits(q)
  Tb.Runs(k, q)

def row_run(k, one, all, q, ok, want, fit):
  core_run(Tb.units_at(k), Tb.smelters_at(k), Tb.chosen(k), Tb.core(k, ok), one, all, ports(k, ok), q, Tb.units_pos(k, ok), want, fit)

# A print without inlets: nothing can be asked of it, so the claim holds. The
# kernel wants to see one use of a ~ argument, with a claim that is proved.
def nowhere() -> Tb.Print:
  Tb.Print{0n, 0n, B.Design{B.Layout{0n, 0n, []}, [], [], []}}

def none(r: R.Rate, some: Tb.positive(r), h: R.Le(r, R.Rate{0n, 0n})) -> Empty:
  match r:
    case R.Rate{0n, p}:
      A.false_true(some)
    case R.Rate{1n+a, p}:
      A.false_true(h)

def none_here(+r: R.Rate, +some: Tb.positive(r), +c: R.Rate, +s: R.Rate, h: Enough(Tb.base_of(nowhere()), r, c, s)) -> Empty:
  (a, b) = h
  (rc, x) = a
  (cc, y) = b
  none(r, some, R.trans(r, c, R.Rate{0n, 0n}, rc, cc))

def nowhere_keeps() -> KeepUp(nowhere(), R.Rate{0n, 0n}):
  +r => +some => +le => +c => +s => +h => +l =>
    Empty.absurd(H.Steady(begin(nowhere(), c, s, M.Nominal{}, l), begin(nowhere(), c, s, M.Float{}, l), r),
      none_here(r, some, c, s, h))


def nowhere_keeps_most() -> KeepUp(nowhere(), Tb.most(0n)):
  +r => +some => +le => +c => +s => +h => +l =>
    Empty.absurd(H.Steady(begin(nowhere(), c, s, M.Nominal{}, l), begin(nowhere(), c, s, M.Float{}, l), r),
      none_here(r, some, c, s, h))

def used_once(two: TwoPorts(nowhere()), +q: R.Request, +n: Nat, +want: Y.Wants(q), fit: Supply.Fits(q), +shared: Shared(q, n, R.Rate{0n, 0n})) ->
    L.runs(L.Filed{}, q, Tb.design_of(nowhere(), q, n), n) & L.keeps(L.Filed{}, q, Tb.design_of(nowhere(), q, n), n):
  copies_keep_up(~nowhere(), ~R.Rate{0n, 0n}, ~nowhere_keeps(), two, ({==}, {==}), q, n, want, fit, shared)

def used_row(g: Tb.Good(0n, nowhere()), two: TwoPorts(nowhere()), +q: R.Request, +ok: M.Yes(Tb.listed(0n)), +want: Y.Wants(q), fit: Supply.Fits(q)) ->
    Tb.RunsOf(0n, nowhere(), q):
  keep_up(~0n, ~nowhere(), ~nowhere_keeps_most(), g, two, q, ok, want, fit)
