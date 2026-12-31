import Base
import ../Inventory.bend as I
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./ChainCrew.bend as Crew
import ./ChainLaw.bend as Ch
import ./FloorNeed.bend as N
import ./GenBlocks.bend as G
import ./GenGifts.bend as Gf
import ./GenLaw.bend as L
import ./GenPour.bend as Po
import ./GenSprings.bend as Sp
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# ChainLaw.crews counts the machines that a request asks work of. Those that give a
# liquid to others (GenGifts) are asked for crafts instead. The same law for them, for
# any request of GenGifts:
#   givers   who serves the request has enough machines of every kind that gives.
# Written by explore/plastoil/crew.py from ChainLaw.bend (claude/bend2-chains2 35ea4c77).

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def one_end(+n: Nat, +k: Nat, +name: Nat, +b: Bool, y: Yes(Nat.is_eq(1n+n, k))) -> Yes(Nat.is_le(M.ones(Nat.is_eq(n, name) && b), M.ones(Nat.is_eq(k, 1n+name)))):
  %A.eq_of_is_eq(1n+n, k, y) : Yes(Nat.is_le(M.ones(Nat.is_eq(n, name) && b), M.ones(Nat.is_eq(_, 1n+name))))
  Ch.ones_and(Nat.is_eq(n, name), b)

def ends_le(xs: +List<G.Cell>, +ys: +List<L.Turn>, +ks: +List<Nat>, +name: Nat, +y: Yes(Crew.clean(xs, ks))) -> Yes(Nat.is_le(Po.finished(L.turns(xs), ys, name), Ch.marked(ks, name))):
  match xs:
    case Nil{}:
      Ch.none_le(Ch.marked(ks, name))
    case Con{G.Craft{+m, held, +p, turn}, +r}:
      match ys:
        case Nil{}:
          Ch.none_le(Ch.marked(ks, name))
        case Con{L.Turn{k2, +p2}, +s}:
          +b = {U32.is_lt(p2, p) : Bool}
          +a = {Crew.allowed(1n+G.name_of(m), P.head0(ks)) : Bool}
          %Equal.sym(Nat, Ch.marked(ks, name), Nat.add(M.ones(Nat.is_eq(P.head0(ks), 1n+name)), Ch.marked(P.tail0(ks), name)), Ch.marked_split(ks, name)) :
            Yes(Nat.is_le(Nat.add(M.ones(Nat.is_eq(G.name_of(m), name) && b), Po.finished(L.turns(r), s, name)), _))
          A.add_le_add(M.ones(Nat.is_eq(G.name_of(m), name) && b), M.ones(Nat.is_eq(P.head0(ks), 1n+name)), Po.finished(L.turns(r), s, name), Ch.marked(P.tail0(ks), name),
            one_end(G.name_of(m), P.head0(ks), name, b, Ch.left(a, Crew.clean(r, P.tail0(ks)), y)), ends_le(r, s, P.tail0(ks), name, Ch.right(a, Crew.clean(r, P.tail0(ks)), y)))
    case Con{G.Belt{l, w, n}, +r}:
      A.le_trans(Po.finished(L.turns(r), ys, name), Ch.marked(P.tail0(ks), name), Ch.marked(ks, name), ends_le(r, ys, P.tail0(ks), name, y), Ch.marked_tail(ks, name))
    case Con{G.Held{a, b, c, d, e}, +r}:
      A.le_trans(Po.finished(L.turns(r), ys, name), Ch.marked(P.tail0(ks), name), Ch.marked(ks, name), ends_le(r, ys, P.tail0(ks), name, y), Ch.marked_tail(ks, name))
    case Con{G.Lanes{a, b, c, d, e}, +r}:
      A.le_trans(Po.finished(L.turns(r), ys, name), Ch.marked(P.tail0(ks), name), Ch.marked(ks, name), ends_le(r, ys, P.tail0(ks), name, y), Ch.marked_tail(ks, name))
    case Con{G.Stock{a, b, c, d, e, f}, +r}:
      A.le_trans(Po.finished(L.turns(r), ys, name), Ch.marked(P.tail0(ks), name), Ch.marked(ks, name), ends_le(r, ys, P.tail0(ks), name, y), Ch.marked_tail(ks, name))
    case Con{G.Flips{a, b, c, d}, +r}:
      A.le_trans(Po.finished(L.turns(r), ys, name), Ch.marked(P.tail0(ks), name), Ch.marked(ks, name), ends_le(r, ys, P.tail0(ks), name, y), Ch.marked_tail(ks, name))
    case Con{G.Lift{a, b, c}, +r}:
      A.le_trans(Po.finished(L.turns(r), ys, name), Ch.marked(P.tail0(ks), name), Ch.marked(ks, name), ends_le(r, ys, P.tail0(ks), name, y), Ch.marked_tail(ks, name))
    case Con{G.Tray{a, b, c, d, e, f}, +r}:
      A.le_trans(Po.finished(L.turns(r), ys, name), Ch.marked(P.tail0(ks), name), Ch.marked(ks, name), ends_le(r, ys, P.tail0(ks), name, y), Ch.marked_tail(ks, name))
    case Con{G.Still{}, +r}:
      A.le_trans(Po.finished(L.turns(r), ys, name), Ch.marked(P.tail0(ks), name), Ch.marked(ks, name), ends_le(r, ys, P.tail0(ks), name, y), Ch.marked_tail(ks, name))

def done_le(a: G.State, b: G.State, +ks: +List<Nat>, +name: Nat, +y: Yes(Crew.clean(Crew.state_cells(a), ks))) -> Yes(Nat.is_le(Po.done(a, b, name), Ch.marked(ks, name))):
  match a b:
    case G.State{+xs, o1, l1, c1, w1, f1} G.State{+ys, o2, l2, c2, w2, f2}:
      Ch.less_out(f2, Po.finished(L.turns(xs), L.turns(ys), name), Ch.marked(ks, name), ends_le(xs, L.turns(ys), ks, name, y))

# Whatever arrives.
def batches_le(w: +List<S.Haul>, +parts: +List<G.Part>, +feeds: +List<G.Feed>, +name: Nat, +s: G.State, +ks: +List<Nat>, +y: Yes(Crew.clean(Crew.state_cells(s), ks))) ->
    Yes(Nat.is_le(L.gained(~(z => Po.crafts(z)), w, G.Plant{parts, feeds, name}, s), Nat.mul(S.ticks(w), Ch.marked(ks, name)))):
  match w:
    case Nil{}:
      {==}
    case Con{+h, +r}:
      +m = {G.Plant{parts, feeds, name} : G.Plant}
      A.add_le_add(Po.done(s, L.live_state(G.step(L.fed(m, h, s))), name), Ch.marked(ks, name), L.gained(~(z => Po.crafts(z)), r, m, L.after(m, h, s)), Nat.mul(S.ticks(r), Ch.marked(ks, name)),
        done_le(s, L.live_state(G.step(L.fed(m, h, s))), ks, name, y), batches_le(r, parts, feeds, name, L.after(m, h, s), ks, Crew.step_clean(m, h, s, ks, y)))

# n copies of a print that finishes r crafts a tick, with at most the machines ks each.
def keeps_givers(x: G.Live, +r: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, +name: Nat, +ks: +List<Nat>, +sl: Yes(N.all_slow(gs)), +y: Yes(Crew.clean(Crew.state_cells(L.live_state(x)), ks)),
  h: L.sure_from(~(z => Po.crafts(z)), r, n, gs, G.aim(name, x))) -> Yes(Nat.is_le(Rate.num(r), Nat.mul(Rate.den(r), Nat.mul(n, Ch.marked(ks, name))))):
  match x:
    case G.Live{G.Plant{+parts, +feeds, old}, +s}:
      (+c, f) = h
      +m = {G.Plant{parts, feeds, name} : G.Plant}
      +w = {N.flood(1n+c, N.ones(gs)) : +List<S.Haul>}
      +t = {N.flood_ticks(1n+c, N.ones(gs)) : {S.ticks(w) == 1n+c : Nat}}
      +g = {L.gained(~(z => Po.crafts(z)), w, m, s) : Nat}
      +k = {Ch.marked(ks, name) : Nat}
      +d = {Rate.den(r) : Nat}
      +z = {A.le_of_covers(Nat.mul(Rate.num(r), S.ticks(w)), Nat.add(Nat.mul(d, Nat.mul(n, g)), c), f(w, N.fair(1n+c, gs, m, s, sl))) :
        Yes(Nat.is_le(Nat.mul(Rate.num(r), S.ticks(w)), Nat.add(Nat.mul(d, Nat.mul(n, g)), c)))}
      +u = {A.mul_le_mul_l(d, Nat.mul(n, g), Nat.mul(n, Nat.mul(S.ticks(w), k)), A.mul_le_mul_l(n, g, Nat.mul(S.ticks(w), k), batches_le(w, parts, feeds, name, s, ks, y))) :
        Yes(Nat.is_le(Nat.mul(d, Nat.mul(n, g)), Nat.mul(d, Nat.mul(n, Nat.mul(S.ticks(w), k)))))}
      +v = {A.le_trans(Nat.mul(Rate.num(r), S.ticks(w)), Nat.add(Nat.mul(d, Nat.mul(n, g)), c), Nat.add(Nat.mul(d, Nat.mul(n, Nat.mul(S.ticks(w), k))), c), z,
          A.add_le_add(Nat.mul(d, Nat.mul(n, g)), Nat.mul(d, Nat.mul(n, Nat.mul(S.ticks(w), k))), c, c, u, A.le_refl(c))) :
        Yes(Nat.is_le(Nat.mul(Rate.num(r), S.ticks(w)), Nat.add(Nat.mul(d, Nat.mul(n, Nat.mul(S.ticks(w), k))), c)))}
      Ch.margin(Rate.num(r), Nat.mul(d, Nat.mul(n, k)), c,
        (%Ch.swap(d, n, 1n+c, k) : Yes(Nat.is_le(Nat.mul(Rate.num(r), 1n+c), Nat.add(_, c)))
         %t : Yes(Nat.is_le(Nat.mul(Rate.num(r), _), Nat.add(Nat.mul(d, Nat.mul(n, Nat.mul(_, k))), c)))
         v))

# ---- The law ----

# For each kind that gives: the crafts that w of the goal a second takes are at most one
# a tick for each machine of this kind in n copies.
def Given(hs: +List<Gf.Gift>, +w: Rate.Rate, +n: Nat, +tiles: +List<G.Tile>) -> Data:
  match hs:
    case Nil{}:
      Unit
    case Con{Gf.Gift{liquid, +name, full, batch, +crafts}, rest}:
      M.Both(Yes(Nat.is_le(Rate.num(Rate.per_tick(L.times(crafts, w))), Nat.mul(Rate.den(Rate.per_tick(L.times(crafts, w))), Nat.mul(n, Ch.crew(tiles, name))))), Given(rest, w, n, tiles))

def givers_go(hs: +List<Gf.Gift>, +w: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, +r: G.Recipe, +d: G.Design, +l: B.Luck, +sl: Yes(N.all_slow(gs)),
  h: Gf.Gives(hs, w, n, gs, L.start(G.Job{r, d, M.Float{}, l}))) -> Given(hs, w, n, G.tiles_of(d)):
  match hs:
    case Nil{}:
      Unit{}
    case Con{Gf.Gift{liquid, +name, full, batch, +crafts}, +rest}:
      (one, more) = h
      +x = {L.start(G.Job{r, d, M.Float{}, l}) : G.Live}
      +q = {Rate.per_tick(L.times(crafts, w)) : Rate.Rate}
      ((%Ch.start_crew(r, d, M.Float{}, l, name) : Yes(Nat.is_le(Rate.num(q), Nat.mul(Rate.den(q), Nat.mul(n, _))));
        keeps_givers(x, q, n, gs, name, Ch.marks(Ch.cells_at(x)), sl, Ch.clean_self(Ch.cells_at(x)), one)), givers_go(rest, w, n, gs, r, d, l, sl, more))

# The crafts for the supply that the print names.
def named(+hs: +List<Gf.Gift>, +q: L.Request, +d: G.Design, +n: Nat, k: Gf.keeps_giving(hs, q, d, n)) -> Gf.Gives(hs, L.wanted_of(q), n, L.asked(d), L.start(G.Job{L.recipe_of(q), d, M.Float{}, Ch.luck()})):
  +e = {N.supplied_none(d) : {L.supplied(d, Nil{}) == d : G.Design}}
  +o = {N.offer_none(L.inlets(d), Nil{}, G.tiles_of(d), L.split(q, Nat.sub(n, 1n))) : M.Yes(L.offers(d, Nil{}, L.split(q, Nat.sub(n, 1n))))}
  %e : Gf.Gives(hs, L.wanted_of(q), n, L.asked(_), L.start(G.Job{L.recipe_of(q), _, M.Float{}, Ch.luck()}))
  k(Nil{}, Nil{}, o, o, N.suits_self(L.inlets(L.supplied(d, Nil{}))), Ch.luck())

# WHO SERVES A REQUEST HAS THE MACHINES THAT GIVE. d in n copies keeps the rules for q (le)
# and finishes the crafts (k), however it is built.
law givers:
  for +hs: +List<Gf.Gift>
  for +q: L.Request
  for +d: G.Design
  for +n: Nat
  for +le: Yes(L.legal(d, L.split(q, Nat.sub(n, 1n))))
  for k: Gf.keeps_giving(hs, q, d, n)
  Given(hs, L.wanted_of(q), n, G.tiles_of(d))

def givers(hs, q, d, n, le, k):
  givers_go(hs, L.wanted_of(q), n, L.asked(d), L.recipe_of(q), d, Ch.luck(), N.asked_slow(d, N.legal_calm(d, L.split(q, Nat.sub(n, 1n)), le)), named(hs, q, d, n, k))
