import Base
import ../Inventory.bend as I
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./ChainCrew.bend as Crew
import ./FloorNeed.bend as N
import ./FloorSite.bend as V
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenUp.bend as U
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# A REQUEST FOR A WHOLE CHAIN. It names the raw items and the final item. Its recipe
# (GenRecipes, CHAINS in explore/recipe/recipes.py) lists every machine that can take
# part, so a print may make what is between with any of them, in any numbers and
# joined in any way; no rule looks at a middle item but this: no inlet may bring one.
#   To serve such a request is GenLaw.works, to be the best answer GenBest.Best and
#   GenBest.Least, as for one kind of machine. Nothing new is defined for them.
#   ChainWays shows for each chain that no machine without liquids is missing from the
#   list, and that a print with one that needs liquids can't be as small.
# What is new here is a law for all chains, from which the size limits follow:
#   crews   who serves the request has enough machines of every kind that has to work.
# Written by explore/chains2/law.py.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def left(a: Bool, -b: Bool, e: Yes(a && b)) -> Yes(a):
  match a:
    case True{}:
      {==}
    case False{}:
      e

def right(a: Bool, -b: Bool, e: Yes(a && b)) -> Yes(b):
  match a:
    case True{}:
      e
    case False{}:
      Empty.absurd(Yes(b), M.clash(e))

def both(-a: Bool, -b: Bool, x: Yes(a), y: Yes(b)) -> Yes(a && b):
  M.joined(a, b, x, y)

# ---- How many machines of a kind there are ----

def is_name(b: G.Block, +name: Nat) -> Bool:
  match b:
    case G.Factory{m}:
      Nat.is_eq(G.name_of(m), name)
    case o:
      False{}

# The machines of this kind among the tiles of a print.
def crew(ts: +List<G.Tile>, +name: Nat) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{t, r}:
      Nat.add(M.ones(is_name(G.block_of(t), name)), crew(r, name))

# The same among the marks of ChainCrew.
def marked(ks: +List<Nat>, +name: Nat) -> Nat:
  match ks:
    case Nil{}:
      0n
    case Con{k, r}:
      Nat.add(M.ones(Nat.is_eq(k, 1n+name)), marked(r, name))

def marks(cs: +List<G.Cell>) -> +List<Nat>:
  match cs:
    case Nil{}:
      Nil{}
    case Con{c, r}:
      Crew.mark(c) <> marks(r)

def marked_split(ks: +List<Nat>, +name: Nat) -> {marked(ks, name) == Nat.add(M.ones(Nat.is_eq(P.head0(ks), 1n+name)), marked(P.tail0(ks), name)) : Nat}:
  match ks:
    case Nil{}:
      {==}
    case Con{k, r}:
      {==}

def marked_tail(ks: +List<Nat>, +name: Nat) -> Yes(Nat.is_le(marked(P.tail0(ks), name), marked(ks, name))):
  match ks:
    case Nil{}:
      {==}
    case Con{+k, +r}:
      %A.add_comm(marked(r, name), M.ones(Nat.is_eq(k, 1n+name))) : Yes(Nat.is_le(marked(r, name), _))
      A.le_add_r(marked(r, name), M.ones(Nat.is_eq(k, 1n+name)))

# ---- A tick does no more work of a kind than there are machines of it ----

def none_le(n: Nat) -> Yes(Nat.is_le(0n, n)):
  match n:
    case 0n:
      {==}
    case 1n+m:
      {==}

def over(n: Nat, x: Nat, e: {Nat.is_le(n, x) == False{} : Bool}) -> Yes(Nat.is_le(1n+x, n)):
  match n x:
    case 0n x:
      Empty.absurd(Yes(Nat.is_le(1n+x, 0n)), A.true_false(Equal.trans(Bool, True{}, Nat.is_le(0n, x), False{}, Equal.sym(Bool, Nat.is_le(0n, x), True{}, none_le(x)), e)))
    case 1n+m 0n:
      none_le(m)
    case 1n+m 1n+y:
      over(m, y, e)

def ones_and(a: Bool, b: Bool) -> Yes(Nat.is_le(M.ones(a && b), M.ones(a))):
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} b:
      {==}

def one_turn(+n: Nat, +k: Nat, +name: Nat, +b: Bool, y: Yes(Nat.is_eq(1n+n, k))) -> Yes(Nat.is_le(M.ones(Nat.is_eq(n, name) && b), M.ones(Nat.is_eq(k, 1n+name)))):
  %A.eq_of_is_eq(1n+n, k, y) : Yes(Nat.is_le(M.ones(Nat.is_eq(n, name) && b), M.ones(Nat.is_eq(_, 1n+name))))
  ones_and(Nat.is_eq(n, name), b)

def turns_le(xs: +List<G.Cell>, +ys: +List<L.Turn>, +ks: +List<Nat>, +name: Nat, +y: Yes(Crew.clean(xs, ks))) -> Yes(Nat.is_le(L.worked(L.turns(xs), ys, name), marked(ks, name))):
  match xs:
    case Nil{}:
      none_le(marked(ks, name))
    case Con{G.Craft{+m, held, +p, turn}, +r}:
      match ys:
        case Nil{}:
          none_le(marked(ks, name))
        case Con{L.Turn{k2, +p2}, +s}:
          +b = {U32.is_eq(p2, L.paced(G.gain_of(m), G.whole_of(m), p)) : Bool}
          +a = {Crew.allowed(1n+G.name_of(m), P.head0(ks)) : Bool}
          %Equal.sym(Nat, marked(ks, name), Nat.add(M.ones(Nat.is_eq(P.head0(ks), 1n+name)), marked(P.tail0(ks), name)), marked_split(ks, name)) :
            Yes(Nat.is_le(Nat.add(M.ones(Nat.is_eq(G.name_of(m), name) && b), L.worked(L.turns(r), s, name)), _))
          A.add_le_add(M.ones(Nat.is_eq(G.name_of(m), name) && b), M.ones(Nat.is_eq(P.head0(ks), 1n+name)), L.worked(L.turns(r), s, name), marked(P.tail0(ks), name),
            one_turn(G.name_of(m), P.head0(ks), name, b, left(a, Crew.clean(r, P.tail0(ks)), y)), turns_le(r, s, P.tail0(ks), name, right(a, Crew.clean(r, P.tail0(ks)), y)))
    case Con{G.Belt{l, w, n}, +r}:
      A.le_trans(L.worked(L.turns(r), ys, name), marked(P.tail0(ks), name), marked(ks, name), turns_le(r, ys, P.tail0(ks), name, y), marked_tail(ks, name))
    case Con{G.Held{a, b, c, d, e}, +r}:
      A.le_trans(L.worked(L.turns(r), ys, name), marked(P.tail0(ks), name), marked(ks, name), turns_le(r, ys, P.tail0(ks), name, y), marked_tail(ks, name))
    case Con{G.Lanes{a, b, c, d, e}, +r}:
      A.le_trans(L.worked(L.turns(r), ys, name), marked(P.tail0(ks), name), marked(ks, name), turns_le(r, ys, P.tail0(ks), name, y), marked_tail(ks, name))
    case Con{G.Stock{a, b, c, d, e, f}, +r}:
      A.le_trans(L.worked(L.turns(r), ys, name), marked(P.tail0(ks), name), marked(ks, name), turns_le(r, ys, P.tail0(ks), name, y), marked_tail(ks, name))
    case Con{G.Flips{a, b, c, d}, +r}:
      A.le_trans(L.worked(L.turns(r), ys, name), marked(P.tail0(ks), name), marked(ks, name), turns_le(r, ys, P.tail0(ks), name, y), marked_tail(ks, name))
    case Con{G.Lift{a, b, c}, +r}:
      A.le_trans(L.worked(L.turns(r), ys, name), marked(P.tail0(ks), name), marked(ks, name), turns_le(r, ys, P.tail0(ks), name, y), marked_tail(ks, name))
    case Con{G.Tray{a, b, c, d, e, f}, +r}:
      A.le_trans(L.worked(L.turns(r), ys, name), marked(P.tail0(ks), name), marked(ks, name), turns_le(r, ys, P.tail0(ks), name, y), marked_tail(ks, name))
    case Con{G.Still{}, +r}:
      A.le_trans(L.worked(L.turns(r), ys, name), marked(P.tail0(ks), name), marked(ks, name), turns_le(r, ys, P.tail0(ks), name, y), marked_tail(ks, name))

def less_out(f: Bool, +n: Nat, +k: Nat, e: Yes(Nat.is_le(n, k))) -> Yes(Nat.is_le(M.deliver(f, n), k)):
  match f:
    case True{}:
      none_le(k)
    case False{}:
      e

def between_le(a: G.State, b: G.State, +ks: +List<Nat>, +name: Nat, +y: Yes(Crew.clean(Crew.state_cells(a), ks))) -> Yes(Nat.is_le(L.between(a, b, name), marked(ks, name))):
  match a b:
    case G.State{+xs, o1, l1, c1, w1, f1} G.State{+ys, o2, l2, c2, w2, f2}:
      less_out(f2, L.worked(L.turns(xs), L.turns(ys), name), marked(ks, name), turns_le(xs, L.turns(ys), ks, name, y))

# Whatever arrives.
def gained_le(w: +List<S.Haul>, +parts: +List<G.Part>, +feeds: +List<G.Feed>, +name: Nat, +s: G.State, +ks: +List<Nat>, +y: Yes(Crew.clean(Crew.state_cells(s), ks))) ->
    Yes(Nat.is_le(L.gained(~(z => L.work(z)), w, G.Plant{parts, feeds, name}, s), Nat.mul(S.ticks(w), marked(ks, name)))):
  match w:
    case Nil{}:
      {==}
    case Con{+h, +r}:
      +m = {G.Plant{parts, feeds, name} : G.Plant}
      A.add_le_add(L.between(s, L.live_state(G.step(L.fed(m, h, s))), name), marked(ks, name), L.gained(~(z => L.work(z)), r, m, L.after(m, h, s)), Nat.mul(S.ticks(r), marked(ks, name)),
        between_le(s, L.live_state(G.step(L.fed(m, h, s))), ks, name, y), gained_le(r, parts, feeds, name, L.after(m, h, s), ks, Crew.step_clean(m, h, s, ks, y)))

# ---- In the long run ----

def margin_go(b: Bool, +n: Nat, +x: Nat, +c: Nat, +e: {Nat.is_le(n, x) == b : Bool}, +y: Yes(Nat.is_le(Nat.mul(n, 1n+c), Nat.add(Nat.mul(x, 1n+c), c)))) -> Yes(b):
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(Yes(False{}), A.lt_not_le(Nat.add(Nat.mul(x, 1n+c), c), Nat.mul(1n+x, 1n+c),
        (%A.add_comm(Nat.mul(x, 1n+c), 1n+c) : Yes(Nat.is_lt(Nat.add(Nat.mul(x, 1n+c), c), _))
         %Equal.sym(Nat, Nat.add(Nat.mul(x, 1n+c), 1n+c), 1n+Nat.add(Nat.mul(x, 1n+c), c), A.add_succ(Nat.mul(x, 1n+c), c)) : Yes(Nat.is_lt(Nat.add(Nat.mul(x, 1n+c), c), _))
         A.lt_succ(Nat.add(Nat.mul(x, 1n+c), c))),
        A.le_trans(Nat.mul(1n+x, 1n+c), Nat.mul(n, 1n+c), Nat.add(Nat.mul(x, 1n+c), c), A.mul_le_mul_r(1n+x, n, 1n+c, over(n, x, e)), y)))

def margin(+n: Nat, +x: Nat, +c: Nat, +y: Yes(Nat.is_le(Nat.mul(n, 1n+c), Nat.add(Nat.mul(x, 1n+c), c)))) -> Yes(Nat.is_le(n, x)):
  margin_go(Nat.is_le(n, x), n, x, c, {==}, y)

def swap(+d: Nat, +n: Nat, +t: Nat, +k: Nat) -> {Nat.mul(d, Nat.mul(n, Nat.mul(t, k))) == Nat.mul(Nat.mul(d, Nat.mul(n, k)), t) : Nat}:
  %A.mul_comm(k, t) : {Nat.mul(d, Nat.mul(n, _)) == Nat.mul(Nat.mul(d, Nat.mul(n, k)), t) : Nat}
  %A.mul_assoc(n, k, t) : {Nat.mul(d, _) == Nat.mul(Nat.mul(d, Nat.mul(n, k)), t) : Nat}
  Equal.sym(Nat, Nat.mul(Nat.mul(d, Nat.mul(n, k)), t), Nat.mul(d, Nat.mul(Nat.mul(n, k), t)), A.mul_assoc(d, Nat.mul(n, k), t))

# n copies of a print that works at r a tick, with at most the machines ks each.
def keeps_crew(x: G.Live, +r: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, +name: Nat, +ks: +List<Nat>, +sl: Yes(N.all_slow(gs)), +y: Yes(Crew.clean(Crew.state_cells(L.live_state(x)), ks)),
  h: L.sure_from(~(z => L.work(z)), r, n, gs, G.aim(name, x))) -> Yes(Nat.is_le(Rate.num(r), Nat.mul(Rate.den(r), Nat.mul(n, marked(ks, name))))):
  match x:
    case G.Live{G.Plant{+parts, +feeds, old}, +s}:
      (+c, f) = h
      +m = {G.Plant{parts, feeds, name} : G.Plant}
      +w = {N.flood(1n+c, N.ones(gs)) : +List<S.Haul>}
      +t = {N.flood_ticks(1n+c, N.ones(gs)) : {S.ticks(w) == 1n+c : Nat}}
      +g = {L.gained(~(z => L.work(z)), w, m, s) : Nat}
      +k = {marked(ks, name) : Nat}
      +d = {Rate.den(r) : Nat}
      +z = {A.le_of_covers(Nat.mul(Rate.num(r), S.ticks(w)), Nat.add(Nat.mul(d, Nat.mul(n, g)), c), f(w, N.fair(1n+c, gs, m, s, sl))) :
        Yes(Nat.is_le(Nat.mul(Rate.num(r), S.ticks(w)), Nat.add(Nat.mul(d, Nat.mul(n, g)), c)))}
      +u = {A.mul_le_mul_l(d, Nat.mul(n, g), Nat.mul(n, Nat.mul(S.ticks(w), k)), A.mul_le_mul_l(n, g, Nat.mul(S.ticks(w), k), gained_le(w, parts, feeds, name, s, ks, y))) :
        Yes(Nat.is_le(Nat.mul(d, Nat.mul(n, g)), Nat.mul(d, Nat.mul(n, Nat.mul(S.ticks(w), k)))))}
      +v = {A.le_trans(Nat.mul(Rate.num(r), S.ticks(w)), Nat.add(Nat.mul(d, Nat.mul(n, g)), c), Nat.add(Nat.mul(d, Nat.mul(n, Nat.mul(S.ticks(w), k))), c), z,
          A.add_le_add(Nat.mul(d, Nat.mul(n, g)), Nat.mul(d, Nat.mul(n, Nat.mul(S.ticks(w), k))), c, c, u, A.le_refl(c))) :
        Yes(Nat.is_le(Nat.mul(Rate.num(r), S.ticks(w)), Nat.add(Nat.mul(d, Nat.mul(n, Nat.mul(S.ticks(w), k))), c)))}
      margin(Rate.num(r), Nat.mul(d, Nat.mul(n, k)), c,
        (%swap(d, n, 1n+c, k) : Yes(Nat.is_le(Nat.mul(Rate.num(r), 1n+c), Nat.add(_, c)))
         %t : Yes(Nat.is_le(Nat.mul(Rate.num(r), _), Nat.add(Nat.mul(d, Nat.mul(n, Nat.mul(_, k))), c)))
         v))

# ---- The start of a print ----

def bare_self(c: G.Cell) -> Yes(Crew.bare(c, Crew.mark(c))):
  match c:
    case G.Craft{m, held, p, turn}:
      A.is_eq_refl(1n+G.name_of(m))
    case G.Belt{l, w, n}:
      {==}
    case G.Held{a, b, c, d, e}:
      {==}
    case G.Lanes{a, b, c, d, e}:
      {==}
    case G.Stock{a, b, c, d, e, f}:
      {==}
    case G.Flips{a, b, c, d}:
      {==}
    case G.Lift{a, b, c}:
      {==}
    case G.Tray{a, b, c, d, e, f}:
      {==}
    case G.Still{}:
      {==}

def clean_self(cs: +List<G.Cell>) -> Yes(Crew.clean(cs, marks(cs))):
  match cs:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      both(Crew.bare(c, Crew.mark(c)), Crew.clean(r, marks(r)), bare_self(c), clean_self(r))

def flips_mark(rot: Game.Rot, +name: Nat) -> {M.ones(Nat.is_eq(Crew.mark(G.flips_of(rot)), 1n+name)) == 0n : Nat}:
  match rot:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def fresh_mark(b: G.Block, +rot: Game.Rot, +r: G.Recipe, +ws: +List<B.Way>, +us: +List<Nat>, +name: Nat) -> {M.ones(Nat.is_eq(Crew.mark(G.fresh(b, rot, r, ws, us)), 1n+name)) == M.ones(is_name(b, name)) : Nat}:
  match b:
    case G.Factory{m}:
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
      flips_mark(rot, name)
    case G.Inverted{}:
      flips_mark(rot, name)
    case G.Router{}:
      {==}
    case G.Distributor{}:
      {==}
    case G.Overflow{}:
      flips_mark(rot, name)
    case G.Underflow{}:
      flips_mark(rot, name)
    case G.Unloader{}:
      {==}
    case G.Driver{}:
      {==}
    case G.Void{}:
      {==}

def cells_crew(qs: +List<G.Tile>, +i: Nat, +r: G.Recipe, +ps: +List<G.Tile>, +os: +List<B.Row>, +us: +List<B.Row>, +name: Nat) -> {marked(marks(G.cells(qs, i, r, ps, os, us)), name) == crew(qs, name) : Nat}:
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      +ws = {B.permute(B.row_at(os, i), G.near(ps, 0n, t)) : +List<B.Way>}
      %fresh_mark(G.block_of(t), G.rot_of(t), r, ws, B.row_at(us, i), name) :
        {Nat.add(M.ones(Nat.is_eq(Crew.mark(G.fresh(G.block_of(t), G.rot_of(t), r, ws, B.row_at(us, i))), 1n+name)), marked(marks(G.cells(rest, 1n+i, r, ps, os, us)), name)) == Nat.add(_, crew(rest, name)) : Nat}
      %cells_crew(rest, 1n+i, r, ps, os, us, name) :
        {Nat.add(M.ones(Nat.is_eq(Crew.mark(G.fresh(G.block_of(t), G.rot_of(t), r, ws, B.row_at(us, i))), 1n+name)), marked(marks(G.cells(rest, 1n+i, r, ps, os, us)), name)) == Nat.add(M.ones(Nat.is_eq(Crew.mark(G.fresh(G.block_of(t), G.rot_of(t), r, ws, B.row_at(us, i))), 1n+name)), _) : Nat}
      {==}

def plain(b: G.Block, +name: Nat, y: Yes(Bool.not(V.is_fac(b)))) -> {M.ones(is_name(b, name)) == 0n : Nat}:
  match b:
    case G.Factory{m}:
      Empty.absurd({M.ones(is_name(G.Factory{m}, name)) == 0n : Nat}, M.clash(y))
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

def none_crew(b: +List<G.Tile>, +name: Nat, +y: Yes(V.no_fac(b))) -> {crew(b, name) == 0n : Nat}:
  match b:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %Equal.sym(Nat, M.ones(is_name(G.block_of(t), name)), 0n, plain(G.block_of(t), name, left(Bool.not(V.tile_fac(t)), V.no_fac(r), y))) : {Nat.add(_, crew(r, name)) == 0n : Nat}
      none_crew(r, name, right(Bool.not(V.tile_fac(t)), V.no_fac(r), y))

def app_crew(a: +List<G.Tile>, +b: +List<G.Tile>, +name: Nat, +y: Yes(V.no_fac(b))) -> {crew(V.app(a, b), name) == crew(a, name) : Nat}:
  match a:
    case Nil{}:
      none_crew(b, name, y)
    case Con{+t, +r}:
      %app_crew(r, b, name, y) : {Nat.add(M.ones(is_name(G.block_of(t), name)), crew(V.app(r, b), name)) == Nat.add(M.ones(is_name(G.block_of(t), name)), _) : Nat}
      {==}

def shift_crew(ts: +List<G.Tile>, +name: Nat) -> {crew(G.shift(ts), name) == crew(ts, name) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{G.Tile{+b, x1, y1, rot, set, to, links}, +r}:
      %shift_crew(r, name) : {Nat.add(M.ones(is_name(b, name)), crew(G.shift(r), name)) == Nat.add(M.ones(is_name(b, name)), _) : Nat}
      {==}

def cells_at(x: G.Live) -> +List<G.Cell>:
  Crew.state_cells(L.live_state(x))

# What a print starts with is what stands in it.
def start_crew(+r: G.Recipe, d: G.Design, +tm: M.Timing, l: B.Luck, +name: Nat) -> {marked(marks(cells_at(L.start(G.Job{r, d, tm, l}))), name) == crew(G.tiles_of(d), name) : Nat}:
  match d l:
    case G.Design{G.Layout{+w, +h, +tiles}, +ins, +outs, +grid} B.Luck{+os, +us}:
      +ts = {G.shift(tiles) : +List<G.Tile>}
      +ps = {V.app(ts, V.around(ins, outs, ts)) : +List<G.Tile>}
      Equal.trans(Nat, marked(marks(G.cells(ps, 0n, r, ps, os, us)), name), crew(ps, name), crew(tiles, name), cells_crew(ps, 0n, r, ps, os, us, name),
        Equal.trans(Nat, crew(ps, name), crew(ts, name), crew(tiles, name), app_crew(ts, V.around(ins, outs, ts), name, V.around_fac(ins, outs, ts)), shift_crew(tiles, name)))

# ---- The law ----

# For each kind of machine that has to work (the recipe's toils): the work that w of
# the goal a second takes is at most what the machines of this kind in n copies can do,
# a tick of work a tick each.
def Crewed(ts: +List<G.Toil>, +w: Rate.Rate, +n: Nat, +tiles: +List<G.Tile>) -> Data:
  match ts:
    case Nil{}:
      Unit
    case Con{G.Toil{+name, +ticks}, rest}:
      M.Both(Yes(Nat.is_le(Rate.num(Rate.per_tick(L.times(ticks, w))), Nat.mul(Rate.den(Rate.per_tick(L.times(ticks, w))), Nat.mul(n, crew(tiles, name))))), Crewed(rest, w, n, tiles))

def crews_go(ts: +List<G.Toil>, +w: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, +r: G.Recipe, +d: G.Design, +l: B.Luck, +sl: Yes(N.all_slow(gs)),
  h: L.Works(ts, w, n, gs, L.start(G.Job{r, d, M.Float{}, l}))) -> Crewed(ts, w, n, G.tiles_of(d)):
  match ts:
    case Nil{}:
      Unit{}
    case Con{G.Toil{+name, +ticks}, +rest}:
      (one, more) = h
      +x = {L.start(G.Job{r, d, M.Float{}, l}) : G.Live}
      +q = {Rate.per_tick(L.times(ticks, w)) : Rate.Rate}
      ((%start_crew(r, d, M.Float{}, l, name) : Yes(Nat.is_le(Rate.num(q), Nat.mul(Rate.den(q), Nat.mul(n, _))));
        keeps_crew(x, q, n, gs, name, marks(cells_at(x)), sl, clean_self(cells_at(x)), one)), crews_go(rest, w, n, gs, r, d, l, sl, more))

def floats(ts: +List<G.Toil>, +w: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, +r: G.Recipe, +d: G.Design, +l: B.Luck, +sl: Yes(N.all_slow(gs)),
  h: L.Floats(ts, w, n, gs, L.start(G.Job{r, d, M.Float{}, l}))) -> Crewed(ts, w, n, G.tiles_of(d)):
  match ts:
    case Nil{}:
      Unit{}
    case Con{+t, +rest}:
      crews_go(t <> rest, w, n, gs, r, d, l, sl, h)

def second(-A: Type, -B: Type, h: A & B) -> B:
  (a, b) = h
  b

def luck() -> B.Luck:
  B.Luck{Nil{}, Nil{}}

# WHO SERVES A REQUEST HAS THE MACHINES FOR IT. q: a request for any recipe, a chain
# or not; d in n copies keeps it, however it is built. Then for each kind of machine
# that has to work the n copies hold enough of them (Crewed). Nothing is left open.
law crews:
  for +q: L.Request
  for +d: G.Design
  for +n: Nat
  for h: L.works(q, d, n)
  Crewed(G.toils_of(L.recipe_of(q)), L.wanted_of(q), n, G.tiles_of(d))

def crews(q, d, n, h):
  (+le, kp) = h
  +r = {L.recipe_of(q) : G.Recipe}
  floats(G.toils_of(r), L.wanted_of(q), n, L.asked(d), r, d, luck(), N.asked_slow(d, N.legal_calm(d, L.split(q, Nat.sub(n, 1n)), le)),
    second(L.sure_from(~G.report, Rate.per_tick(L.wanted_of(q)), n, L.asked(d), L.start(G.Job{r, d, M.Nominal{}, luck()})),
      L.Floats(G.toils_of(r), L.wanted_of(q), n, L.asked(d), L.start(G.Job{r, d, M.Float{}, luck()})), N.kept(q, d, n, luck(), kp)))
