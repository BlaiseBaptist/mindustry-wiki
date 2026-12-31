import Base
import ../Objective.bend as Obj
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Final.bend as F
import ./GenBest.bend as Best
import ./GenBlocks.bend as G
import ./GenCopies.bend as C
import ./GenLaw.bend as L
import ./GenLiquids.bend as W
import ./GenPour.bend as Po
import ./GenSprings.bend as Sp
import ./GenUp.bend as Up
import ./Machine.bend as M
import ./Rate.bend as R

# The law for prints in which one maker makes a liquid that another one drinks:
# oil from a spore press for a coal centrifuge or a plastanium compressor, slag
# from a melter for a separator. Springs and liquid from outside may be there too, so
# this is GenSprings with gifts. The goal is an item: no maker of Serpulo needs a
# liquid from another maker to make a liquid (GenGiftRecipes).
#
# The items run in GenBlocks as if every drinker always had its liquid. The law asks:
#   1. The item print meets GenLaw.works. The recipe has all makers; those that give
#      a liquid are none of its toils.
#   2. Each maker that gives finishes the crafts that the goal needs (Gives). A ruling
#      by crafts and not by ticks, for the reason in GenPour: those of the melter and the
#      press now and then take a tick less, and then give that much less.
#   3. The liquid gets there: see fair. It is a computation.
#
# fair: that all givers together make enough doesn't say which of them do. So
# however the work falls on them, each at most at full speed, it must be possible to
# share the liquid out so that all of it is drunk. If every giver reaches every
# drinker that is so. Two pairs of a press and a centrifuge that don't touch each
# other are refused, though in the game they can work: put each in a copy of its own.
#
# What is taken for granted, besides what GenSprings says about pipes:
#   - A maker that gets just enough on average keeps the pace of the item print, and
#     the other way round: a giver whose tank is full stands still, and that costs no
#     more than what is in the tanks. explore/recipe/gifts tested both.
#   - A craft gives its full batch: 1 part in 419430 or less is missing.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- The request ----

# name: of the maker (GenBlocks.Maker) that gives the liquid.
# full: what it gives a second at full speed. batch: what one craft gives.
# crafts: how many it has to do for one item of the goal.
type Gift is Data:
  Gift{liquid: Nat, name: Nat, full: R.Rate, batch: R.Rate, crafts: R.Rate}

# order, full, ground: as in GenSprings.Call, whose goal is an item here.
type Deal is Data:
  Deal{order: W.Order, full: +List<R.Rate>, ground: +List<Nat>, gifts: +List<Gift>}

def request_of(c: Deal) -> L.Request:
  match c:
    case Deal{o, fs, gs, hs}:
      W.request_of(o)

def gifts_of(c: Deal) -> +List<Gift>:
  match c:
    case Deal{o, fs, gs, hs}:
      hs

# ---- Where the liquids get ----

def named(b: G.Block, +name: Nat) -> Bool:
  match b:
    case G.Factory{k}:
      Nat.is_eq(G.name_of(k), name)
    case o:
      False{}

def spout_if(yes: Bool, +liquid: Nat, +full: R.Rate, t: G.Tile, +ps: +List<W.Pipes>, rest: +List<Sp.Spout>) -> +List<Sp.Spout>:
  match yes:
    case True{}:
      Sp.Spout{liquid, full, Po.poured(t, ps)} <> rest
    case False{}:
      rest

# All makers of this name, and all that they reach.
def from_makers(ts: +List<G.Tile>, +liquid: Nat, +name: Nat, +full: R.Rate, +ps: +List<W.Pipes>) -> +List<Sp.Spout>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{G.Tile{+b, +x, +y, +rot, item, to, links}, r}:
      spout_if(named(b, name), liquid, full, G.Tile{b, x, y, rot, item, to, links}, ps, from_makers(r, liquid, name, full, ps))

def given(hs: +List<Gift>, +ts: +List<G.Tile>, +ps: +List<W.Pipes>) -> +List<Sp.Spout>:
  match hs:
    case Nil{}:
      Nil{}
    case Con{Gift{liquid, name, full, batch, crafts}, r}:
      List.append(&2, Sp.Spout, from_makers(ts, liquid, name, full, ps), given(r, ts, ps))

# As GenSprings.laid, with what the makers give: also that one makes no puddle and
# shares no pipe with another liquid.
def laid(+ds: +List<W.Drink>, +ground: +List<Nat>, +hs: +List<Gift>, w: Sp.Own) -> Bool:
  match w:
    case Sp.Own{+d, +ps, +ts, +ss, dr}:
      Sp.in_order(False{}, dr, ds, ground, d, ps, ts, ss, List.append(&2, Sp.Spout, Sp.spouts(ts, ss, ps), given(hs, G.tiles_of(d), ps)),
        List.append(&2, G.Tile, W.feet(ps), Sp.stands(ss)), W.around_all(ps, Sp.around_springs(ss, L.bounds(G.tiles_of(d)))))

# ---- Enough for all ----

# What the spouts of this liquid that aren't marked give at full speed.
def missed(xs: +List<Sp.Spout>, seen: +List<Bool>, +i: Nat) -> R.Rate:
  match xs seen:
    case Nil{} _:
      R.Rate{0n, 0n}
    case Con{Sp.Spout{liquid, rate, js}, r} Nil{}:
      Sp.rate_if(Nat.is_eq(liquid, i), rate, missed(r, Nil{}, i))
    case Con{Sp.Spout{liquid, rate, js}, r} Con{b, s}:
      Sp.rate_if(Nat.is_eq(liquid, i) && Bool.not(b), rate, missed(r, s, i))

# need: what is used a second, all of it from these makers. For every choice of
# drinkers: the makers that reach none of them may do all the work they can, and
# still the other drinkers can take that (or all that is needed). Just then the
# liquid can be shared out however the work falls on the makers.
# seen: the makers that reach the chosen, rest: what the others use at full speed.
def fair(rs: +List<+List<Bool>>, +xs: +List<Sp.Spout>, +i: Nat, +one: R.Rate, +seen: +List<Bool>, +rest: R.Rate, +need: R.Rate) -> Bool:
  match rs:
    case Nil{}:
      R.is_le(missed(xs, seen, i), rest) || R.is_le(need, rest)
    case Con{b, +r}:
      fair(r, xs, i, one, seen, Sp.plus(one, rest), need) && fair(r, xs, i, one, Sp.either(b, seen), rest, need)

# Whether a maker of the print gives this liquid.
def is_given(hs: +List<Gift>, +i: Nat) -> Bool:
  match hs:
    case Nil{}:
      False{}
    case Con{Gift{liquid, name, full, batch, crafts}, r}:
      Nat.is_eq(liquid, i) || is_given(r, i)

# The crafts of each maker that gives it are enough for all of it.
def covered(hs: +List<Gift>, +i: Nat, +per: R.Rate) -> Bool:
  match hs:
    case Nil{}:
      True{}
    case Con{Gift{liquid, name, full, batch, crafts}, r}:
      (Bool.not(Nat.is_eq(liquid, i)) || R.is_le(per, L.times(batch, crafts))) && covered(r, i, per)

# own: by GenSprings, or by the makers that give.
def served(given: Bool, +rs: +List<+List<Bool>>, +qs: +List<+List<Bool>>, +xs: +List<Sp.Spout>, +ys: +List<Sp.Spout>, +i: Nat, +one: R.Rate, +need: R.Rate) -> Bool:
  match given:
    case True{}:
      fair(qs, ys, i, one, Nil{}, R.Rate{0n, 0n}, need)
    case False{}:
      Sp.cuts(rs, xs, one, Nil{}, R.Rate{0n, 0n}, need)

# xs: what comes from outside and springs, ys: from makers. w: what a copy is asked for.
def fed(ds: +List<W.Drink>, fs: +List<R.Rate>, +hs: +List<Gift>, +xs: +List<Sp.Spout>, +ys: +List<Sp.Spout>, +tiles: +List<G.Tile>, +w: R.Rate) -> Bool:
  match ds fs:
    case Nil{} _:
      True{}
    case Con{W.Drink{+i, +per, +names}, more} Con{+one, rest}:
      (served(is_given(hs, i), Sp.rows(tiles, names, xs, i), Sp.rows(tiles, names, ys, i), xs, ys, i, one, L.times(per, w)) && covered(hs, i, per)) &&
        fed(more, rest, hs, xs, ys, tiles, w)
    case _ _:
      False{}

def fed_in(ds: +List<W.Drink>, fs: +List<R.Rate>, +hs: +List<Gift>, x: Sp.Own, +w: R.Rate) -> Bool:
  match x:
    case Sp.Own{+d, +ps, ts, ss, dr}:
      fed(ds, fs, hs, Sp.spouts(ts, ss, ps), given(hs, G.tiles_of(d), ps), G.tiles_of(d), w)

# ---- The law ----

# The pipes, for n copies: a computation. It looks only at places and names of
# makers, so a law with another machine for the items can use it as it is.
def plumbed(c: Deal, +w: Sp.Own, +n: Nat) -> Bool:
  match c:
    case Deal{W.Order{L.Request{r, +want, bs}, +ds, there}, fs, gs, +hs}:
      (laid(ds, gs, hs, w) && fed_in(ds, fs, hs, w, M.share(want, Nat.sub(n, 1n)))) && Sp.taps_ok(ds, there, Sp.taps_of(w), Nat.sub(n, 1n))

# n copies finish the crafts for w of the goal a second, up to a constant.
def Gives(hs: +List<Gift>, +w: R.Rate, +n: Nat, +gs: +List<R.Rate>, +y: G.Live) -> Type:
  match hs:
    case Nil{}:
      Unit
    case Con{Gift{liquid, +name, full, batch, +crafts}, rest}:
      L.sure_from(~(z => Po.crafts(z)), R.per_tick(L.times(crafts, w)), n, gs, G.aim(name, y)) & Gives(rest, w, n, gs, y)

# For all that the outside may bring, as GenLaw.keeps_any.
def keeps_giving(+hs: +List<Gift>, +q: L.Request, +d: G.Design, +n: Nat) -> Type:
  @rs:+List<R.Rate> -> @gs:+List<R.Rate> ->
    M.Yes(L.offers(d, rs, L.split(q, Nat.sub(n, 1n)))) -> M.Yes(L.offers(d, gs, L.split(q, Nat.sub(n, 1n)))) ->
    M.Yes(L.suits(L.inlets(L.supplied(d, rs)), L.inlets(L.supplied(d, gs)))) -> @l:B.Luck ->
      Gives(hs, L.wanted_of(q), n, L.asked(L.supplied(d, gs)), L.start(G.Job{L.recipe_of(q), L.supplied(d, rs), M.Float{}, l}))

# n copies of w serve c.
def works(+c: Deal, +w: Sp.Own, +n: Nat) -> Type:
  M.Yes(plumbed(c, w, n)) & (L.works(request_of(c), Sp.dry_of(w), n) & keeps_giving(gifts_of(c), request_of(c), Sp.dry_of(w), n))

# ---- What is to be proved about a print ----

# Next to GenUp.AnyUp, which is about the goal and the toils: the makers that give
# finish their crafts at every rate r up to top.
def AnyGive(+hs: +List<Gift>, +rec: G.Recipe, +p: Up.Print, +top: R.Rate) -> Type:
  @+r:R.Rate -> @+some:Up.positive(r) -> @+le:R.Le(r, top) ->
    @+rs:+List<R.Rate> -> @+h:Up.Enough(L.inlets(Up.base_of(p)), rs, rec, r, G.tiles_of(Up.base_of(p))) ->
    @+gs:+List<R.Rate> -> @+g:Up.Enough(L.inlets(Up.base_of(p)), gs, rec, r, G.tiles_of(Up.base_of(p))) ->
    @+fit:M.Yes(L.suits(L.inlets(L.supplied(Up.base_of(p), rs)), L.inlets(L.supplied(Up.base_of(p), gs)))) -> @+l:B.Luck ->
      Gives(hs, r, 1n, L.asked(L.supplied(Up.base_of(p), gs)), Up.begin(rec, p, rs, M.Float{}, l))

# ---- Copies ----

def shared_gives(hs: +List<Gift>, +w: R.Rate, +j: Nat, +gs: +List<R.Rate>, +y: G.Live, h: Gives(hs, M.share(w, j), 1n, gs, y)) -> Gives(hs, w, 1n+j, gs, y):
  match hs:
    case Nil{}:
      h
    case Con{Gift{liquid, +name, full, batch, +crafts}, +rest}:
      (a, b) = h
      (C.shared_sure(~(z => Po.crafts(z)), L.times(crafts, w), j, gs, G.aim(name, y),
        (%C.times_share(crafts, w, j) : L.sure_from(~(z => Po.crafts(z)), R.per_tick(_), 1n, gs, G.aim(name, y)); a)),
        shared_gives(rest, w, j, gs, y, b))

def gives_go(+hs: +List<Gift>, +rec: G.Recipe, +p: Up.Print, +top: R.Rate, claim: AnyGive(hs, rec, p, top), +r: R.Rate, +some: Up.positive(r), +le: R.Le(r, top),
  +rs: +List<R.Rate>, +gs: +List<R.Rate>, +l: B.Luck,
  a: M.Both({L.supplied(C.made(rec, p, r), rs) == L.supplied(Up.base_of(p), C.complete(L.inlets(Up.base_of(p)), rs, rec, r)) : G.Design},
    Up.Enough(L.inlets(Up.base_of(p)), C.complete(L.inlets(Up.base_of(p)), rs, rec, r), rec, r, G.tiles_of(Up.base_of(p)))),
  b: M.Both({L.supplied(C.made(rec, p, r), gs) == L.supplied(Up.base_of(p), C.complete(L.inlets(Up.base_of(p)), gs, rec, r)) : G.Design},
    Up.Enough(L.inlets(Up.base_of(p)), C.complete(L.inlets(Up.base_of(p)), gs, rec, r), rec, r, G.tiles_of(Up.base_of(p)))),
  +su: M.Yes(L.suits(L.inlets(L.supplied(C.made(rec, p, r), rs)), L.inlets(L.supplied(C.made(rec, p, r), gs))))) ->
    Gives(hs, r, 1n, L.asked(L.supplied(C.made(rec, p, r), gs)), L.start(G.Job{rec, L.supplied(C.made(rec, p, r), rs), M.Float{}, l})):
  (+e, +en) = a
  (+f, +gn) = b
  +cs = {C.complete(L.inlets(Up.base_of(p)), rs, rec, r) : +List<R.Rate>}
  +ds = {C.complete(L.inlets(Up.base_of(p)), gs, rec, r) : +List<R.Rate>}
  +dr = {L.supplied(C.made(rec, p, r), rs) : G.Design}
  +dg = {L.supplied(C.made(rec, p, r), gs) : G.Design}
  +br = {L.supplied(Up.base_of(p), cs) : G.Design}
  +bg = {L.supplied(Up.base_of(p), ds) : G.Design}
  %Equal.sym(G.Design, dr, br, e) : Gives(hs, r, 1n, L.asked(dg), L.start(G.Job{rec, _, M.Float{}, l}))
  %Equal.sym(G.Design, dg, bg, f) : Gives(hs, r, 1n, L.asked(_), Up.begin(rec, p, cs, M.Float{}, l))
  claim(r, some, le, cs, en, ds, gn, (%e : M.Yes(L.suits(L.inlets(_), L.inlets(bg))); %f : M.Yes(L.suits(L.inlets(dr), L.inlets(_))); su), l)

def gives_copies(+hs: +List<Gift>, +rec: G.Recipe, +p: Up.Print, +top: R.Rate, +core: C.Core(rec, p, top), claim: AnyGive(hs, rec, p, top), +w: R.Rate, +bs: +List<R.Rate>,
  +j: Nat, +want: Up.positive(w), +le: R.Le(M.share(w, j), top)) ->
    @rs:+List<R.Rate> -> @gs:+List<R.Rate> ->
      M.Yes(L.offers(C.made(rec, p, M.share(w, j)), rs, L.split(L.Request{rec, w, bs}, j))) -> M.Yes(L.offers(C.made(rec, p, M.share(w, j)), gs, L.split(L.Request{rec, w, bs}, j))) ->
      M.Yes(L.suits(L.inlets(L.supplied(C.made(rec, p, M.share(w, j)), rs)), L.inlets(L.supplied(C.made(rec, p, M.share(w, j)), gs)))) -> @l:B.Luck ->
        Gives(hs, w, 1n+j, L.asked(L.supplied(C.made(rec, p, M.share(w, j)), gs)), L.start(G.Job{rec, L.supplied(C.made(rec, p, M.share(w, j)), rs), M.Float{}, l})):
  +r = {M.share(w, j) : R.Rate}
  +rs => +gs => +oa => +ob => +su => +l =>
    shared_gives(hs, w, j, L.asked(L.supplied(C.made(rec, p, r), gs)), L.start(G.Job{rec, L.supplied(C.made(rec, p, r), rs), M.Float{}, l}),
      gives_go(hs, rec, p, top, claim, r, C.shared_pos(w, j, want), le, rs, gs, l,
        C.offered(rec, p, top, core, r, L.shares(bs, j), le, rs, oa), C.offered(rec, p, top, core, r, L.shares(bs, j), le, gs, ob), su))

def giving(+hs: +List<Gift>, +q: L.Request, +p: Up.Print, +top: R.Rate, +core: C.Core(L.recipe_of(q), p, top), claim: AnyGive(hs, L.recipe_of(q), p, top), n: Nat,
  +want: Up.positive(L.wanted_of(q)), +enough: C.Shared(q, n, top)) -> keeps_giving(hs, q, C.made(L.recipe_of(q), p, M.share(L.wanted_of(q), Nat.sub(n, 1n))), n):
  match q n:
    case L.Request{+rec, +w, +bs} 0n:
      Empty.absurd(keeps_giving(hs, L.Request{rec, w, bs}, C.made(rec, p, M.share(w, Nat.sub(0n, 1n))), 0n), C.no_copy(w, top, want, enough))
    case L.Request{+rec, +w, +bs} 1n++j:
      +q2 = {L.Request{rec, w, bs} : L.Request}
      %C.pred_of(j) : (@rs:+List<R.Rate> -> @gs:+List<R.Rate> -> M.Yes(L.offers(C.made(rec, p, M.share(w, _)), rs, L.split(q2, _))) -> M.Yes(L.offers(C.made(rec, p, M.share(w, _)), gs, L.split(q2, _))) ->
        M.Yes(L.suits(L.inlets(L.supplied(C.made(rec, p, M.share(w, _)), rs)), L.inlets(L.supplied(C.made(rec, p, M.share(w, _)), gs)))) -> @l:B.Luck ->
          Gives(hs, w, 1n+j, L.asked(L.supplied(C.made(rec, p, M.share(w, _)), gs)), L.start(G.Job{rec, L.supplied(C.made(rec, p, M.share(w, _)), rs), M.Float{}, l})))
      gives_copies(hs, rec, p, top, core, claim, w, bs, j, want, C.share_top(w, top, j, enough))

# Enough for need is enough for less.
def or_right(a: Bool, x: Bool, y: Bool, h: Yes(a || x), f: Yes(x) -> Yes(y)) -> Yes(a || y):
  match a:
    case True{}:
      {==}
    case False{}:
      f(h)

def fair_less(rs: +List<+List<Bool>>, +xs: +List<Sp.Spout>, +i: Nat, +one: R.Rate, +seen: +List<Bool>, +rest: R.Rate, +a: R.Rate, +b: R.Rate, +le: R.Le(a, b),
  +h: Yes(fair(rs, xs, i, one, seen, rest, b))) -> Yes(fair(rs, xs, i, one, seen, rest, a)):
  match rs:
    case Nil{}:
      or_right(R.is_le(missed(xs, seen, i), rest), R.is_le(b, rest), R.is_le(a, rest), h, k => R.trans(a, b, rest, le, k))
    case Con{+m, +r}:
      +x = {fair(r, xs, i, one, seen, Sp.plus(one, rest), b) : Bool}
      +y = {fair(r, xs, i, one, Sp.either(m, seen), rest, b) : Bool}
      M.joined(fair(r, xs, i, one, seen, Sp.plus(one, rest), a), fair(r, xs, i, one, Sp.either(m, seen), rest, a),
        fair_less(r, xs, i, one, seen, Sp.plus(one, rest), a, b, le, M.left(x, y, h)),
        fair_less(r, xs, i, one, Sp.either(m, seen), rest, a, b, le, M.right(x, y, h)))

def served_less(given: Bool, +rs: +List<+List<Bool>>, +qs: +List<+List<Bool>>, +xs: +List<Sp.Spout>, +ys: +List<Sp.Spout>, +i: Nat, +one: R.Rate, +a: R.Rate, +b: R.Rate, +le: R.Le(a, b),
  +h: Yes(served(given, rs, qs, xs, ys, i, one, b))) -> Yes(served(given, rs, qs, xs, ys, i, one, a)):
  match given:
    case True{}:
      fair_less(qs, ys, i, one, Nil{}, R.Rate{0n, 0n}, a, b, le, h)
    case False{}:
      Sp.cuts_less(rs, xs, one, Nil{}, R.Rate{0n, 0n}, a, b, le, h)

def fed_less(ds: +List<W.Drink>, fs: +List<R.Rate>, +hs: +List<Gift>, +xs: +List<Sp.Spout>, +ys: +List<Sp.Spout>, +tiles: +List<G.Tile>, +w: R.Rate, +top: R.Rate, +le: R.Le(w, top),
  +h: Yes(fed(ds, fs, hs, xs, ys, tiles, top))) -> Yes(fed(ds, fs, hs, xs, ys, tiles, w)):
  match ds fs:
    case Nil{} _:
      {==}
    case Con{W.Drink{+i, +per, +names}, +more} Con{+one, +rest}:
      +rs = {Sp.rows(tiles, names, xs, i) : +List<+List<Bool>>}
      +qs = {Sp.rows(tiles, names, ys, i) : +List<+List<Bool>>}
      +g = {is_given(hs, i) : Bool}
      +x = {served(g, rs, qs, xs, ys, i, one, L.times(per, top)) : Bool}
      +z = {served(g, rs, qs, xs, ys, i, one, L.times(per, w)) : Bool}
      +c = {covered(hs, i, per) : Bool}
      +m = {fed(more, rest, hs, xs, ys, tiles, top) : Bool}
      M.joined(z && c, fed(more, rest, hs, xs, ys, tiles, w),
        M.joined(z, c, served_less(g, rs, qs, xs, ys, i, one, L.times(per, w), L.times(per, top), C.times_le(per, w, top, le), M.left(x, c, M.left(x && c, m, h))),
          M.right(x, c, M.left(x && c, m, h))),
        fed_less(more, rest, hs, xs, ys, tiles, w, top, le, M.right(x && c, m, h)))
    case Con{d, more} Nil{}:
      h

def fed_in_less(+ds: +List<W.Drink>, +fs: +List<R.Rate>, +hs: +List<Gift>, x: Sp.Own, +w: R.Rate, +top: R.Rate, +le: R.Le(w, top), h: Yes(fed_in(ds, fs, hs, x, top))) ->
    Yes(fed_in(ds, fs, hs, x, w)):
  match x:
    case Sp.Own{+d, +ps, +ts, +ss, dr}:
      fed_less(ds, fs, hs, Sp.spouts(ts, ss, ps), given(hs, G.tiles_of(d), ps), G.tiles_of(d), w, top, le, h)

# A print as in GenSprings, without a drain.
def design_of(c: Deal, p: Sp.Print, +n: Nat) -> Sp.Own:
  match c:
    case Deal{W.Order{L.Request{+rec, w, bs}, ds, there}, fs, gs, hs}:
      Sp.made(rec, p, M.share(w, Nat.sub(n, 1n)))

# All is in order at every rate, and there is enough at the rate top. For a print
# that has its numbers: r => {==}.
def Laid(c: Deal, +p: Sp.Print, +top: R.Rate) -> Type:
  match c:
    case Deal{W.Order{L.Request{+rec, w, bs}, +ds, there}, +fs, +gs, +hs}:
      @+r:R.Rate -> M.Yes(laid(ds, gs, hs, Sp.made(rec, p, r)) && fed_in(ds, fs, hs, Sp.made(rec, p, r), top))

# What the taps take, in n copies. For numbers: {==}.
def Water(c: Deal, p: Sp.Print, +n: Nat) -> Data:
  match c:
    case Deal{W.Order{q, +ds, there}, fs, gs, hs}:
      Yes(Sp.taps_ok(ds, there, Sp.print_taps(p), Nat.sub(n, 1n)))

# The part about pipes, whatever the items do: a law with another machine for them
# (random draws) can use this.
law pipes_go:
  for +p: Sp.Print
  for +top: R.Rate
  for c: Deal
  for order: Laid(c, p, top)
  for +n: Nat
  for water: Water(c, p, n)
  for +le: R.Le(M.share(L.wanted_of(request_of(c)), Nat.sub(n, 1n)), top)
  M.Yes(plumbed(c, design_of(c, p, n), n))

def pipes_go(p, top, c, order, n, water, le):
  match c:
    case Deal{W.Order{L.Request{+rec, +w, +bs}, +ds, +there}, +fs, +gs, +hs}:
      +k = {Nat.sub(n, 1n) : Nat}
      +x = {Sp.made(rec, p, M.share(w, k)) : Sp.Own}
      +a = {laid(ds, gs, hs, x) : Bool}
      +all = {order(M.share(w, k)) : M.Yes(a && fed_in(ds, fs, hs, x, top))}
      M.joined(a && fed_in(ds, fs, hs, x, M.share(w, k)), Sp.taps_ok(ds, there, Sp.taps_of(x), k),
        M.joined(a, fed_in(ds, fs, hs, x, M.share(w, k)), M.left(a, fed_in(ds, fs, hs, x, top), all),
          fed_in_less(ds, fs, hs, x, M.share(w, k), top, le, M.right(a, fed_in(ds, fs, hs, x, top), all))),
        (%Sp.made_taps(rec, p, M.share(w, k)) : M.Yes(Sp.taps_ok(ds, there, _, k)); water))

def deal_dry(c: Deal, p: Sp.Print, +n: Nat) -> {C.made(L.recipe_of(request_of(c)), Sp.dry_print(p), M.share(L.wanted_of(request_of(c)), Nat.sub(n, 1n))) == Sp.dry_of(design_of(c, p, n)) : G.Design}:
  match c:
    case Deal{W.Order{L.Request{+rec, w, bs}, ds, there}, fs, gs, hs}:
      Sp.made_dry(rec, p, M.share(w, Nat.sub(n, 1n)))

# ENOUGH COPIES WORK. As GenCopies.copies_work. claim: the goal and the toils,
# gives: the crafts of the makers that give a liquid.
law copies_work:
  for +p: Sp.Print
  for +top: R.Rate
  for +c: Deal
  for +core: C.Core(L.recipe_of(request_of(c)), Sp.dry_print(p), top)
  for still: C.Placed(L.recipe_of(request_of(c)), Sp.dry_print(p))
  for order: Laid(c, p, top)
  for claim: Up.AnyUp(L.recipe_of(request_of(c)), Sp.dry_print(p), top)
  for gives: AnyGive(gifts_of(c), L.recipe_of(request_of(c)), Sp.dry_print(p), top)
  for +n: Nat
  for +want: Up.positive(L.wanted_of(request_of(c)))
  for +fit: C.Fits(request_of(c))
  for +water: Water(c, p, n)
  for +enough: C.Shared(request_of(c), n, top)
  works(c, design_of(c, p, n), n)

def copies_work(p, top, c, core, still, order, claim, gives, n, want, fit, water, enough):
  +q = {request_of(c) : L.Request}
  +hs = {gifts_of(c) : +List<Gift>}
  (pipes_go(p, top, c, order, n, water, Sp.share_n(q, top, n, want, enough)),
    %deal_dry(c, p, n) : L.works(q, _, n) & keeps_giving(hs, q, _, n)
    ((%Sp.dry_made(q, Sp.dry_print(p), n) : L.works(q, _, n)
      C.copies_work(Sp.dry_print(p), top, q, core, still, claim, n, want, fit, enough)),
      giving(hs, q, Sp.dry_print(p), top, core, gives, n, want, enough)))

# ---- Nothing scores lower ----

def Floor(+o: Deal, +p: F.Plan) -> Type:
  @+e:Sp.Own -> @+c:Nat -> Yes(Nat.is_lt(0n, c)) -> works(o, e, c) -> F.Beats(p, F.Plan{Sp.area(e), c})

def items_work(-P: Data, -T: Type, +q: L.Request, +d: G.Design, +n: Nat, h: P & (L.works(q, d, n) & T)) -> L.works(q, d, n):
  (ok, rest) = h
  (items, gives) = rest
  items

# What no item print of the recipe beats, no print with pipes beats.
law dry_floor:
  for +c: Deal
  for +p: F.Plan
  for dry: Best.Floor(request_of(c), p)
  Floor(c, p)

def dry_floor(o, p, dry):
  e => c => pc => w =>
    F.beats_trans(p, F.Plan{Best.area(Sp.dry_of(e)), c}, F.Plan{Sp.area(e), c},
      dry(Sp.dry_of(e), c, pc, items_work(M.Yes(plumbed(o, e, c)), keeps_giving(gifts_of(o), request_of(o), Sp.dry_of(e), c), request_of(o), Sp.dry_of(e), c, w)),
      F.bigger(Best.area(Sp.dry_of(e)), Sp.area(e), c, Sp.dry_area(e)))

# As GenBest.Size, with pipes and springs in the box. one: what a maker makes a second.
def Size(+r: G.Recipe, +ds: +List<W.Drink>, +fs: +List<R.Rate>, +gs: +List<Nat>, +hs: +List<Gift>, +one: R.Rate, limit: Nat -> Nat) -> Type:
  @+w:R.Rate -> @+bs:+List<R.Rate> -> @+there:+List<R.Rate> -> @+d:Sp.Own -> @+n:Nat -> Up.positive(w) -> Yes(Nat.is_lt(0n, n)) ->
    works(Deal{W.Order{L.Request{r, w, bs}, ds, there}, fs, gs, hs}, d, n) -> Yes(Nat.is_le(limit(Best.makers_for(M.share(w, Nat.sub(n, 1n)), one)), Sp.area(d)))

def floor_go(~limit: Nat -> Nat, ~least: @m:Nat -> Yes(Nat.is_le(limit(1n), limit(1n+m))), +r: G.Recipe, +ds: +List<W.Drink>, +fs: +List<R.Rate>, +gs: +List<Nat>, +hs: +List<Gift>,
  +one: R.Rate, +w: R.Rate, +bs: +List<R.Rate>, +there: +List<R.Rate>, size: Size(r, ds, fs, gs, hs, one, limit), +some: Up.positive(one), +want: Up.positive(w), +d: Sp.Own, c: Nat,
  pc: Yes(Nat.is_lt(0n, c)), h: works(Deal{W.Order{L.Request{r, w, bs}, ds, there}, fs, gs, hs}, d, c)) -> F.Beats(F.lowest(~limit, Best.makers_for(w, one)), F.Plan{Sp.area(d), c}):
  match c:
    case 0n:
      Empty.absurd(F.Beats(F.lowest(~limit, Best.makers_for(w, one)), F.Plan{Sp.area(d), 0n}), A.false_true(pc))
    case 1n++k:
      +K = {Best.makers_for(w, one) : Nat}
      F.beats_trans(F.lowest(~limit, K), F.Plan{limit(F.ceil(K, k)), 1n+k}, F.Plan{Sp.area(d), 1n+k},
        F.lowest_holds(~limit, ~least, K, k, Best.some_maker(w, one, want)),
        F.bigger(limit(F.ceil(K, k)), Sp.area(d), 1n+k,
          (%Best.share_makers(w, one, k, some) : Yes(Nat.is_le(limit(_), Sp.area(d)))
            %F.less_one(k) : Yes(Nat.is_le(limit(Best.makers_for(M.share(w, _), one)), Sp.area(d)))
            size(w, bs, there, d, 1n+k, want, {==}, h))))

law floor:
  for ~limit: Nat -> Nat
  for ~least: @m:Nat -> Yes(Nat.is_le(limit(1n), limit(1n+m)))
  for +one: R.Rate
  for +some: Up.positive(one)
  for o: W.Order
  for +fs: +List<R.Rate>
  for +gs: +List<Nat>
  for +hs: +List<Gift>
  for want: Up.positive(L.wanted_of(W.request_of(o)))
  for size: Size(L.recipe_of(W.request_of(o)), W.drinks_of(o), fs, gs, hs, one, limit)
  Floor(Deal{o, fs, gs, hs}, F.lowest(~limit, Best.makers_for(L.wanted_of(W.request_of(o)), one)))

def floor(limit, least, one, some, o, fs, gs, hs, want, size):
  match o:
    case W.Order{L.Request{+r, +w, +bs}, +ds, +there}:
      +yes = {want : Up.positive(w)}
      e => c => pc => h => floor_go(~limit, ~least, r, ds, fs, gs, hs, one, w, bs, there, size, some, yes, e, c, pc, h)

# ---- The best answer ----

def Best(+c: Deal, +w: Sp.Own, +n: Nat) -> Type:
  M.Yes(Nat.is_lt(0n, n)) & (works(c, w, n) & Floor(c, F.Plan{Sp.area(w), n}))

def order_area(c: Deal, +p: Sp.Print, +n: Nat) -> {Sp.area(design_of(c, p, n)) == Sp.print_area(p) : Nat}:
  match c:
    case Deal{W.Order{L.Request{+rec, +w, bs}, ds, there}, fs, gs, j}:
      Sp.made_area(rec, p, M.share(w, Nat.sub(n, 1n)))

def lower_floor(+o: Deal, +p: F.Plan, +low: F.Plan, +h: Yes(F.wins(p, low)), f: Floor(o, low)) -> Floor(o, p):
  e => c => pc => w => F.beats_trans(p, low, F.Plan{Sp.area(e), c}, F.wins_true(p, low, h), f(e, c, pc, w))

# works: from copies_work. floor: from floor or dry_floor.
# low: a computation from the print's area, n and limit.
law best_print:
  for +p: Sp.Print
  for +top: R.Rate
  for +c: Deal
  for +n: Nat
  for +want: Up.positive(L.wanted_of(request_of(c)))
  for +enough: C.Shared(request_of(c), n, top)
  for serves: works(c, design_of(c, p, n), n)
  for +limit: F.Plan
  for +low: Yes(F.wins(F.Plan{Sp.print_area(p), n}, limit))
  for floor: Floor(c, limit)
  Best(c, design_of(c, p, n), n)

def best_print(p, top, c, n, want, enough, serves, limit, low, floor):
  (Best.copies_pos(n, L.wanted_of(request_of(c)), top, want, enough), (serves,
    %Equal.sym(Nat, Sp.area(design_of(c, p, n)), Sp.print_area(p), order_area(c, p, n)) : Floor(c, F.Plan{_, n})
    lower_floor(c, F.Plan{Sp.print_area(p), n}, limit, low, floor)))

# ---- Cost ----

# A rival with the same score and copies has the same area, so what cost still
# needs is the least cost of a print of that one area.

def Cheapest(+q: Deal, +a: Nat, +n: Nat, +c: Nat) -> Type:
  @+e:Sp.Own -> works(q, e, n) -> {Sp.area(e) == a : Nat} -> Yes(Nat.is_le(c, Sp.cost(e)))

def cost_go(+q: Deal, +a: Nat, +n: Nat, +c: Nat, +e: Sp.Own, +k: Nat, +pn: Yes(Nat.is_lt(0n, n)), cheap: Cheapest(q, a, n, c),
  w: works(q, e, k), h: F.Beats(F.Plan{a, n}, F.Plan{Sp.area(e), k})) ->
    Obj.no_worse(a, n, Nat.mul(n, c), Sp.area(e), k, Nat.mul(k, Sp.cost(e))):
  match h:
    case Inl{lt}:
      Inl{lt}
    case Inr{(+eq, few)}:
      match few:
        case Inl{lt}:
          Inr{(eq, Inl{lt})}
        case Inr{(+same, z)}:
          +ea = {F.same_area(a, Sp.area(e), n, pn, (%Equal.sym(Nat, n, k, same) : {Obj.weight(a, n, _) == Obj.weight(Sp.area(e), _, n) : Nat}; eq)) : {a == Sp.area(e) : Nat}}
          Inr{(eq, Inr{(same,
            (%same : Yes(Nat.is_le(Nat.mul(n, c), Nat.mul(_, Sp.cost(e))))
             A.mul_le_mul_l(n, c, Sp.cost(e),
               cheap(e, (%Equal.sym(Nat, n, k, same) : works(q, e, _); w), Equal.sym(Nat, a, Sp.area(e), ea)))))})}

def cost_if(b: Bool, +q: Deal, +a: Nat, +n: Nat, +c: Nat, +e: Sp.Own, +k: Nat, +pn: Yes(Nat.is_lt(0n, n)), +pk: Yes(Nat.is_lt(0n, k)),
  cheap: Cheapest(q, a, n, c), floor: Floor(q, F.Plan{a, n}), w: works(q, e, k), +t: {F.wins(F.Plan{a, n}, F.Plan{Sp.area(e), k}) == b : Bool}) ->
    Obj.no_worse(a, n, Nat.mul(n, c), Sp.area(e), k, Nat.mul(k, Sp.cost(e))):
  match b:
    case True{}:
      cost_go(q, a, n, c, e, k, pn, cheap, w, F.wins_true(F.Plan{a, n}, F.Plan{Sp.area(e), k}, t))
    case False{}:
      Empty.absurd(Obj.no_worse(a, n, Nat.mul(n, c), Sp.area(e), k, Nat.mul(k, Sp.cost(e))),
        F.second(F.Beats(F.Plan{Sp.area(e), k}, F.Plan{a, n}), F.Beats(F.Plan{a, n}, F.Plan{Sp.area(e), k}) -> Empty,
          F.wins_false(F.Plan{a, n}, F.Plan{Sp.area(e), k}, t))(floor(e, k, pk, w)))

# The whole order: score, then copies, then total cost.
def Least(+q: Deal, +d: Sp.Own, +n: Nat) -> Type:
  @+e:Sp.Own -> @+k:Nat -> @+pk:Yes(Nat.is_lt(0n, k)) -> works(q, e, k) ->
    Obj.no_worse(Sp.area(d), n, Nat.mul(n, Sp.cost(d)), Sp.area(e), k, Nat.mul(k, Sp.cost(e)))

law best_cost:
  for +q: Deal
  for +d: Sp.Own
  for +n: Nat
  for +pn: Yes(Nat.is_lt(0n, n))
  for floor: Floor(q, F.Plan{Sp.area(d), n})
  for cheap: Cheapest(q, Sp.area(d), n, Sp.cost(d))
  Least(q, d, n)

def best_cost(q, d, n, pn, floor, cheap):
  e => k => +pk => w =>
    +e2 = e
    +k2 = k
    cost_if(F.wins(F.Plan{Sp.area(d), n}, F.Plan{Sp.area(e2), k2}), q, Sp.area(d), n, Sp.cost(d), e2, k2, pn, pk, cheap, floor, w, {==})
