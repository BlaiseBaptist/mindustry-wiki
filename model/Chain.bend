import Base
import ../Inventory.bend as I
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./ChainKind.bend as K
import ./FloorFlood.bend as FL
import ./FloorNeed.bend as N
import ./FloorRoom.bend as R
import ./FloorSite.bend as V
import ./Game.bend as Game
import ./GenBest.bend as X
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenUp.bend as U
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# CHAINS: prints that make inside what lies between, for any recipe with more than one kind of
# machine. Three things are said here, once for all of them.
#
#   A REQUEST for a chain is the recipe with all its machines (Chain), the rate that is wanted of
#   the last item, and what there is of each item a second (ask). What lies between isn't asked
#   for and isn't offered: it has the use 0, so no inlet may bring it (inside).
#
#   WHAT WORKS is GenLaw.works, unchanged. For a chain it says: for every supply that keeps the
#   guarantee, every luck and every order, the print sells the last item at the rate that is wanted
#   (exact clocks), and under the game's floats every kind of machine that the floats make late does
#   the work that the rate needs of it (the recipe's toils, one for each such kind; see GEN.md).
#   A kind that is never late has no toil: the kiln of metaglass from scrap.
#
#   A RIVAL is any design in any number of copies that works for the same request. It needn't look
#   like a chain: that it holds a machine of every kind with a toil is proved (every_kind). For a
#   kind without a toil (the kiln) that is not proved here and needs an argument of its own.
#
# So the best answer is GenBest.Best of this request. Two things are left to each chain: that its
# print keeps up (GenUp.AnyUp), and a bound on designs that hold every such kind (Bound, size_of).

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- The request ----

def ask(+r: G.Recipe, +w: Rate.Rate, +bs: +List<Rate.Rate>) -> L.Request:
  L.Request{r, w, bs}

# A machine of the list makes the item.
def made(ks: +List<G.Maker>, +item: Nat) -> Bool:
  match ks:
    case Nil{}:
      False{}
    case Con{+k, r}:
      Nat.is_eq(G.makes_of(k), item) || made(r, item)

# Every item that is needed (ns, from item i on) comes from outside or is made inside.
def fed(ns: +List<Nat>, +i: Nat, +r: G.Recipe) -> Bool:
  match ns:
    case Nil{}:
      True{}
    case Con{n, rest}:
      (Nat.is_eq(n, 0n) || (L.is_input(r, i) || made(G.makers_of(r), i))) && fed(rest, 1n+i, r)

# Of each machine: what it makes doesn't come from outside, and it is fed.
def linked(ks: +List<G.Maker>, +r: G.Recipe) -> Bool:
  match ks:
    case Nil{}:
      True{}
    case Con{+k, rest}:
      (Bool.not(L.is_input(r, G.makes_of(k))) && fed(G.needs_of(k), 0n, r)) && linked(rest, r)

def two_or_more(ks: +List<G.Maker>) -> Bool:
  match ks:
    case Con{a, Con{b, r}}:
      True{}
    case o:
      False{}

# The recipe r is a chain: two kinds of machine or more, one of which makes the goal.
def Chain(+r: G.Recipe) -> Data:
  Yes(two_or_more(G.makers_of(r)) && (made(G.makers_of(r), G.goal_of(r)) && linked(G.makers_of(r), r)))

# WHAT LIES BETWEEN STAYS INSIDE. An item that the recipe doesn't take from outside has no inlet in
# any design that is legal for the request.
law inside:
  for +r: G.Recipe
  for +w: Rate.Rate
  for +bs: +List<Rate.Rate>
  for +d: G.Design
  for +item: Nat
  for +not_in: Yes(Bool.not(L.is_input(r, item)))
  for legal: Yes(L.legal(d, ask(r, w, bs)))
  Yes(FL.ins_other(L.inlets(d), item))

def inside(r, w, bs, d, item, not_in, legal):
  FL.legal_other(d, ask(r, w, bs), item, legal, not_in)

# ---- No machine, no work ----

def not_yes(b: Bool, +c: Bool, y: Yes(Bool.not(b))) -> {M.ones(b && c) == 0n : Nat}:
  match b:
    case True{}:
      Empty.absurd({M.ones(c) == 0n : Nat}, M.clash(y))
    case False{}:
      {==}

def no_turn(xs: +List<G.Cell>, ys: +List<L.Turn>, +k: Nat, +y: Yes(K.clean(xs, k))) -> {L.worked(L.turns(xs), ys, k) == 0n : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{G.Craft{+m, held, +p, turn}, +r}:
      match ys:
        case Nil{}:
          {==}
        case Con{L.Turn{k2, +p2}, +s}:
          %Equal.sym(Nat, M.ones(Nat.is_eq(G.name_of(m), k) && U32.is_eq(p2, L.paced(G.gain_of(m), G.whole_of(m), p))), 0n, not_yes(Nat.is_eq(G.name_of(m), k), U32.is_eq(p2, L.paced(G.gain_of(m), G.whole_of(m), p)), R.and_l(Bool.not(Nat.is_eq(G.name_of(m), k)), K.clean(r, k), y))) :
            {Nat.add(_, L.worked(L.turns(r), s, k)) == 0n : Nat}
          no_turn(r, s, k, R.and_r(Bool.not(Nat.is_eq(G.name_of(m), k)), K.clean(r, k), y))
    case Con{G.Belt{l, w, n}, +r}:
      no_turn(r, ys, k, y)
    case Con{G.Held{a, b, c, d, e}, +r}:
      no_turn(r, ys, k, y)
    case Con{G.Lanes{a, b, c, d, e}, +r}:
      no_turn(r, ys, k, y)
    case Con{G.Stock{a, b, c, d, e, f}, +r}:
      no_turn(r, ys, k, y)
    case Con{G.Flips{a, b, c, d}, +r}:
      no_turn(r, ys, k, y)
    case Con{G.Lift{a, b, c}, +r}:
      no_turn(r, ys, k, y)
    case Con{G.Tray{a, b, c, d, e, f}, +r}:
      no_turn(r, ys, k, y)
    case Con{G.Still{}, +r}:
      no_turn(r, ys, k, y)

def none_out(f: Bool, +n: Nat, e: {n == 0n : Nat}) -> {M.deliver(f, n) == 0n : Nat}:
  match f:
    case True{}:
      {==}
    case False{}:
      e

def no_between(a: G.State, b: G.State, +k: Nat, +y: Yes(K.clean(K.state_cells(a), k))) -> {L.between(a, b, k) == 0n : Nat}:
  match a b:
    case G.State{+xs, o1, l1, c1, w1, f1} G.State{+ys, o2, l2, c2, w2, f2}:
      none_out(f2, L.worked(L.turns(xs), L.turns(ys), k), no_turn(xs, L.turns(ys), k, y))

# Whatever arrives, no work of the kind k is done.
def no_gain(w: +List<S.Haul>, +parts: +List<G.Part>, +feeds: +List<G.Feed>, +k: Nat, +s: G.State, +y: Yes(K.clean(K.state_cells(s), k))) -> {L.gained(~(z => L.work(z)), w, G.Plant{parts, feeds, k}, s) == 0n : Nat}:
  match w:
    case Nil{}:
      {==}
    case Con{+h, +r}:
      +m = {G.Plant{parts, feeds, k} : G.Plant}
      %Equal.sym(Nat, L.between(s, L.live_state(G.step(L.fed(m, h, s))), k), 0n, no_between(s, L.live_state(G.step(L.fed(m, h, s))), k, y)) : {Nat.add(_, L.gained(~(z => L.work(z)), r, m, L.after(m, h, s))) == 0n : Nat}
      no_gain(r, parts, feeds, k, L.after(m, h, s), K.step_clean(m, h, s, k, y))

def zero_right(+a: Nat, +b: Nat) -> {Nat.mul(a, Nat.mul(b, 0n)) == 0n : Nat}:
  %Equal.sym(Nat, Nat.mul(b, 0n), 0n, A.mul_zero(b)) : {Nat.mul(a, _) == 0n : Nat}
  A.mul_zero(a)

def too_much(num: Nat, +c: Nat, +p: Yes(Nat.is_lt(0n, num)), +y: Yes(Nat.is_le(Nat.mul(num, 1n+c), c))) -> Empty:
  match num:
    case 0n:
      M.clash(p)
    case 1n++m:
      A.lt_not_le(c, 1n+c, A.lt_succ(c), A.le_trans(1n+c, Nat.mul(1n+m, 1n+c), c, A.le_add_r(1n+c, Nat.mul(m, 1n+c)), y))

# WITHOUT A MACHINE OF THE KIND k no work of that kind keeps up with any rate r.
def idle(x: G.Live, +r: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, +k: Nat, +sl: Yes(N.all_slow(gs)), +p: Yes(Nat.is_lt(0n, Rate.num(r))), +y: Yes(K.clean(K.state_cells(L.live_state(x)), k)),
  h: L.sure_from(~(z => L.work(z)), r, n, gs, G.aim(k, x))) -> Empty:
  match x:
    case G.Live{G.Plant{+parts, +feeds, old}, +s}:
      (+c, f) = h
      +m = {G.Plant{parts, feeds, k} : G.Plant}
      +w = {N.flood(1n+c, N.ones(gs)) : +List<S.Haul>}
      +t = {N.flood_ticks(1n+c, N.ones(gs)) : {S.ticks(w) == 1n+c : Nat}}
      +z = {A.le_of_covers(Nat.mul(Rate.num(r), S.ticks(w)), Nat.add(Nat.mul(Rate.den(r), Nat.mul(n, L.gained(~(z => L.work(z)), w, m, s))), c), f(w, N.fair(1n+c, gs, m, s, sl))) :
        Yes(Nat.is_le(Nat.mul(Rate.num(r), S.ticks(w)), Nat.add(Nat.mul(Rate.den(r), Nat.mul(n, L.gained(~(z => L.work(z)), w, m, s))), c)))}
      +z1 = {(%t : Yes(Nat.is_le(Nat.mul(Rate.num(r), _), Nat.add(Nat.mul(Rate.den(r), Nat.mul(n, L.gained(~(z => L.work(z)), w, m, s))), c))); z) : Yes(Nat.is_le(Nat.mul(Rate.num(r), 1n+c), Nat.add(Nat.mul(Rate.den(r), Nat.mul(n, L.gained(~(z => L.work(z)), w, m, s))), c)))}
      +z2 = {(%no_gain(w, parts, feeds, k, s, y) : Yes(Nat.is_le(Nat.mul(Rate.num(r), 1n+c), Nat.add(Nat.mul(Rate.den(r), Nat.mul(n, _)), c))); z1) : Yes(Nat.is_le(Nat.mul(Rate.num(r), 1n+c), Nat.add(Nat.mul(Rate.den(r), Nat.mul(n, 0n)), c)))}
      +z3 = {(%zero_right(Rate.den(r), n) : Yes(Nat.is_le(Nat.mul(Rate.num(r), 1n+c), Nat.add(_, c))); z2) : Yes(Nat.is_le(Nat.mul(Rate.num(r), 1n+c), c))}
      too_much(Rate.num(r), c, p, z3)

# ---- The start of a print ----

def not_named(b: G.Block, +k: Nat) -> Bool:
  match b:
    case G.Factory{m}:
      Bool.not(Nat.is_eq(G.name_of(m), k))
    case o:
      True{}

# No machine of the kind k among the tiles.
def lacks(ts: +List<G.Tile>, +k: Nat) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{t, r}:
      Bool.and(not_named(G.block_of(t), k), lacks(r, k))

def plain(b: G.Block, +k: Nat, y: Yes(Bool.not(V.is_fac(b)))) -> Yes(not_named(b, k)):
  match b:
    case G.Factory{m}:
      Empty.absurd(Yes(not_named(G.Factory{m}, k)), M.clash(y))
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

def none_lacks(b: +List<G.Tile>, +k: Nat, +y: Yes(V.no_fac(b))) -> Yes(lacks(b, k)):
  match b:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      R.and_i(not_named(G.block_of(t), k), lacks(r, k), plain(G.block_of(t), k, R.and_l(Bool.not(V.tile_fac(t)), V.no_fac(r), y)), none_lacks(r, k, R.and_r(Bool.not(V.tile_fac(t)), V.no_fac(r), y)))

def app_lacks(a: +List<G.Tile>, +b: +List<G.Tile>, +k: Nat, +x: Yes(lacks(a, k)), +y: Yes(V.no_fac(b))) -> Yes(lacks(V.app(a, b), k)):
  match a:
    case Nil{}:
      none_lacks(b, k, y)
    case Con{+t, +r}:
      R.and_i(not_named(G.block_of(t), k), lacks(V.app(r, b), k), R.and_l(not_named(G.block_of(t), k), lacks(r, k), x), app_lacks(r, b, k, R.and_r(not_named(G.block_of(t), k), lacks(r, k), x), y))

def shift_lacks(ts: +List<G.Tile>, +k: Nat, +x: Yes(lacks(ts, k))) -> Yes(lacks(G.shift(ts), k)):
  match ts:
    case Nil{}:
      {==}
    case Con{G.Tile{+b, x1, y1, rot, set, to, links}, +r}:
      R.and_i(not_named(b, k), lacks(G.shift(r), k), R.and_l(not_named(b, k), lacks(r, k), x), shift_lacks(r, k, R.and_r(not_named(b, k), lacks(r, k), x)))

def flips_bare(rot: Game.Rot, +k: Nat) -> Yes(K.bare(G.flips_of(rot), k)):
  match rot:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def cell_lacks(b: G.Block, +rot: Game.Rot, +r: G.Recipe, +ws: +List<B.Way>, +us: +List<Nat>, +k: Nat, y: Yes(not_named(b, k))) -> Yes(K.bare(G.fresh(b, rot, r, ws, us), k)):
  match b:
    case G.Factory{m}:
      y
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
      flips_bare(rot, k)
    case G.Inverted{}:
      flips_bare(rot, k)
    case G.Router{}:
      {==}
    case G.Distributor{}:
      {==}
    case G.Overflow{}:
      flips_bare(rot, k)
    case G.Underflow{}:
      flips_bare(rot, k)
    case G.Unloader{}:
      {==}
    case G.Driver{}:
      {==}
    case G.Void{}:
      {==}

def cells_lack(qs: +List<G.Tile>, +i: Nat, +r: G.Recipe, +ps: +List<G.Tile>, +os: +List<B.Row>, +us: +List<B.Row>, +k: Nat, +y: Yes(lacks(qs, k))) -> Yes(K.clean(G.cells(qs, i, r, ps, os, us), k)):
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      +ws = {B.permute(B.row_at(os, i), G.near(ps, 0n, t)) : +List<B.Way>}
      R.and_i(K.bare(G.fresh(G.block_of(t), G.rot_of(t), r, ws, B.row_at(us, i)), k), K.clean(G.cells(rest, 1n+i, r, ps, os, us), k),
        cell_lacks(G.block_of(t), G.rot_of(t), r, ws, B.row_at(us, i), k, R.and_l(not_named(G.block_of(t), k), lacks(rest, k), y)),
        cells_lack(rest, 1n+i, r, ps, os, us, k, R.and_r(not_named(G.block_of(t), k), lacks(rest, k), y)))

# A print without a machine of the kind k starts without one.
def start_lacks(+r: G.Recipe, d: G.Design, +tm: M.Timing, l: B.Luck, +k: Nat, +y: Yes(lacks(G.tiles_of(d), k))) -> Yes(K.clean(K.state_cells(L.live_state(L.start(G.Job{r, d, tm, l}))), k)):
  match d l:
    case G.Design{G.Layout{+w, +h, +tiles}, +ins, +outs, +grid} B.Luck{+os, +us}:
      +ts = {G.shift(tiles) : +List<G.Tile>}
      +ps = {V.app(ts, V.around(ins, outs, ts)) : +List<G.Tile>}
      cells_lack(ps, 0n, r, ps, os, us, k, app_lacks(ts, V.around(ins, outs, ts), k, shift_lacks(tiles, k, y), V.around_fac(ins, outs, ts)))

# ---- Every kind works ----

def second(-A: Type, -B: Type, h: A & B) -> B:
  (a, b) = h
  b

def yes_or(b: Bool, e: {b == False{} : Bool} -> Empty) -> Yes(b):
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(Yes(False{}), e({==}))

# The print has a machine of the kind k.
def has_kind(+ts: +List<G.Tile>, +k: Nat) -> Bool:
  Bool.not(lacks(ts, k))

# Work of t ticks an item asks for some work, when t isn't zero.
def some_ask(t: Rate.Rate, w: Rate.Rate, +pt: Yes(Nat.is_lt(0n, Rate.num(t))), +p: U.positive(w)) -> Yes(Nat.is_lt(0n, Rate.num(Rate.per_tick(L.times(t, w))))):
  match t w:
    case Rate.Rate{+n, +a} Rate.Rate{+m, +b}:
      A.mul_pos(n, m, pt, p)

# Toils that ask for no work ask for no machine.
def kinds_in(ts: +List<G.Toil>, +tiles: +List<G.Tile>) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{G.Toil{+k, +t}, r}:
      (Bool.not(Nat.is_lt(0n, Rate.num(t))) || has_kind(tiles, k)) && kinds_in(r, tiles)

# The print of the request at its start, under the game's floats.
def begun(+r: G.Recipe, +d: G.Design) -> G.Live:
  L.start(G.Job{r, d, M.Float{}, B.Luck{Nil{}, Nil{}}})

def lacking(c: Bool, +r: G.Recipe, +w: Rate.Rate, +d: G.Design, +n: Nat, +k: Nat, +t: Rate.Rate, +want: U.positive(w), +sl: Yes(N.all_slow(L.asked(d))), +pt: Yes(Nat.is_lt(0n, Rate.num(t))), +e: {lacks(G.tiles_of(d), k) == c : Bool},
  h: L.sure_from(~(y => L.work(y)), Rate.per_tick(L.times(t, w)), n, L.asked(d), G.aim(k, begun(r, d)))) -> Yes(Bool.not(c)):
  match c:
    case False{}:
      {==}
    case True{}:
      Empty.absurd(Yes(False{}), idle(begun(r, d), Rate.per_tick(L.times(t, w)), n, L.asked(d), k, sl, some_ask(t, w, pt, want), start_lacks(r, d, M.Float{}, B.Luck{Nil{}, Nil{}}, k, e), h))

def one_kind(c: Bool, +r: G.Recipe, +w: Rate.Rate, +d: G.Design, +n: Nat, +k: Nat, +t: Rate.Rate, +want: U.positive(w), +sl: Yes(N.all_slow(L.asked(d))), +e: {Nat.is_lt(0n, Rate.num(t)) == c : Bool},
  h: L.sure_from(~(y => L.work(y)), Rate.per_tick(L.times(t, w)), n, L.asked(d), G.aim(k, begun(r, d)))) -> Yes(Bool.not(c) || has_kind(G.tiles_of(d), k)):
  match c:
    case False{}:
      {==}
    case True{}:
      lacking(lacks(G.tiles_of(d), k), r, w, d, n, k, t, want, sl, e, {==}, h)

def all_kinds(ts: +List<G.Toil>, +r: G.Recipe, +w: Rate.Rate, +d: G.Design, +n: Nat, +want: U.positive(w), +sl: Yes(N.all_slow(L.asked(d))), h: L.Works(ts, w, n, L.asked(d), begun(r, d))) -> Yes(kinds_in(ts, G.tiles_of(d))):
  match ts:
    case Nil{}:
      {==}
    case Con{G.Toil{+k, +t}, +rest}:
      (a, b) = h
      M.joined(Bool.not(Nat.is_lt(0n, Rate.num(t))) || has_kind(G.tiles_of(d), k), kinds_in(rest, G.tiles_of(d)),
        one_kind(Nat.is_lt(0n, Rate.num(t)), r, w, d, n, k, t, want, sl, {==}, a), all_kinds(rest, r, w, d, n, want, sl, b))

def from_floats(ts: +List<G.Toil>, +r: G.Recipe, +w: Rate.Rate, +d: G.Design, +n: Nat, +want: U.positive(w), +sl: Yes(N.all_slow(L.asked(d))), h: L.Floats(ts, w, n, L.asked(d), begun(r, d))) -> Yes(kinds_in(ts, G.tiles_of(d))):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      all_kinds(Con{t, rest}, r, w, d, n, want, sl, h)

# EVERY RIVAL HOLDS A MACHINE OF EVERY KIND WITH A TOIL. w: any rate that is wanted, not zero; d in n copies works
# for the request; then d has a machine of each kind that the recipe asks work of.
law every_kind:
  for +r: G.Recipe
  for +w: Rate.Rate
  for +bs: +List<Rate.Rate>
  for +d: G.Design
  for +n: Nat
  for +want: U.positive(w)
  for h: L.works(ask(r, w, bs), d, n)
  Yes(kinds_in(G.toils_of(r), G.tiles_of(d)))

def every_kind(r, w, bs, d, n, want, h):
  (+le, kp) = h
  from_floats(G.toils_of(r), r, w, d, n, want, N.asked_slow(d, N.legal_calm(d, L.split(ask(r, w, bs), Nat.sub(n, 1n)), le)),
    second(L.sure_from(~G.report, Rate.per_tick(w), n, L.asked(d), L.start(G.Job{r, d, M.Nominal{}, B.Luck{Nil{}, Nil{}}})), L.Floats(G.toils_of(r), w, n, L.asked(d), begun(r, d)),
      N.kept(ask(r, w, bs), d, n, B.Luck{Nil{}, Nil{}}, kp)))

# ---- The size limit and the best answer ----

# A bound on designs alone: a legal design for one copy's share that holds a machine of every kind with a toil has
# at least limit(k) tiles, when the share needs k makers of the last kind (one: what one of them makes).
def Bound(+r: G.Recipe, +one: Rate.Rate, limit: Nat -> Nat) -> Type:
  @+w:Rate.Rate -> @+bs:+List<Rate.Rate> -> @+d:G.Design -> @+n:Nat -> U.positive(w) ->
    Yes(L.legal(d, L.split(ask(r, w, bs), Nat.sub(n, 1n)))) -> Yes(kinds_in(G.toils_of(r), G.tiles_of(d))) ->
      Yes(Nat.is_le(limit(X.makers_for(M.share(w, Nat.sub(n, 1n)), one)), X.area(d)))

def sized(+r: G.Recipe, +one: Rate.Rate, limit: Nat -> Nat, bound: Bound(r, one, limit), +w: Rate.Rate, +bs: +List<Rate.Rate>, +d: G.Design, +n: Nat, +want: U.positive(w), h: L.works(ask(r, w, bs), d, n)) ->
    Yes(Nat.is_le(limit(X.makers_for(M.share(w, Nat.sub(n, 1n)), one)), X.area(d))):
  (+le, kp) = h
  bound(w, bs, d, n, want, le, every_kind(r, w, bs, d, n, want, (le, kp)))

# A BOUND ON SUCH DESIGNS IS A SIZE LIMIT FOR ALL RIVALS (GenBest.Size). With it and
# GenUp.AnyUp of a print, GenBest.best_for gives the best answer: these two are what is left to
# prove for a chain.
law size_of:
  for +r: G.Recipe
  for +one: Rate.Rate
  for limit: Nat -> Nat
  for bound: Bound(r, one, limit)
  X.Size(r, one, limit)

def size_of(r, one, limit, bound):
  +w => +bs => +d => +n => want => pn => h =>
    +w2 = w
    +yes = {want : U.positive(w2)}
    sized(r, one, limit, bound, w2, bs, d, n, yes, h)
