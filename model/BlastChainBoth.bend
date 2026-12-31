import Base
import ../Inventory.bend as I
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./BlastChainSize.bend as Z
import ./BlastKind.bend as BK
import ./Blocks.bend as B
import ./FloorFlood.bend as FL
import ./FloorNeed.bend as N
import ./FloorRoom.bend as R
import ./FloorSite.bend as V
import ./Game.bend as Game
import ./GenBest.bend as X
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# A print that keeps a request for blast compound from coal, lead, sand and spore pods
# has a blast mixer and a pyratite mixer (both): the request asks for work of both
# kinds, and a print without a machine of a kind does no work of that kind (idle).
# BlastChainBest makes the SIZE LIMIT OF 12 TILES of it.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

# ---- No machine, no work ----

def not_yes(b: Bool, +c: Bool, y: Yes(Bool.not(b))) -> {M.ones(b && c) == 0n : Nat}:
  match b:
    case True{}:
      Empty.absurd({M.ones(c) == 0n : Nat}, M.clash(y))
    case False{}:
      {==}

def no_turn(xs: +List<G.Cell>, ys: +List<L.Turn>, +k: Nat, +y: Yes(BK.clean(xs, k))) -> {L.worked(L.turns(xs), ys, k) == 0n : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{G.Craft{+m, held, +p, turn}, +r}:
      match ys:
        case Nil{}:
          {==}
        case Con{L.Turn{k2, +p2}, +s}:
          %Equal.sym(Nat, M.ones(Nat.is_eq(G.name_of(m), k) && U32.is_eq(p2, L.paced(G.gain_of(m), G.whole_of(m), p))), 0n, not_yes(Nat.is_eq(G.name_of(m), k), U32.is_eq(p2, L.paced(G.gain_of(m), G.whole_of(m), p)), R.and_l(Bool.not(Nat.is_eq(G.name_of(m), k)), BK.clean(r, k), y))) :
            {Nat.add(_, L.worked(L.turns(r), s, k)) == 0n : Nat}
          no_turn(r, s, k, R.and_r(Bool.not(Nat.is_eq(G.name_of(m), k)), BK.clean(r, k), y))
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

def no_between(a: G.State, b: G.State, +k: Nat, +y: Yes(BK.clean(BK.state_cells(a), k))) -> {L.between(a, b, k) == 0n : Nat}:
  match a b:
    case G.State{+xs, o1, l1, c1, w1, f1} G.State{+ys, o2, l2, c2, w2, f2}:
      none_out(f2, L.worked(L.turns(xs), L.turns(ys), k), no_turn(xs, L.turns(ys), k, y))

# Whatever arrives, no work of the kind k is done.
def no_gain(w: +List<S.Haul>, +parts: +List<G.Part>, +feeds: +List<G.Feed>, +k: Nat, +s: G.State, +y: Yes(BK.clean(BK.state_cells(s), k))) -> {L.gained(~(z => L.work(z)), w, G.Plant{parts, feeds, k}, s) == 0n : Nat}:
  match w:
    case Nil{}:
      {==}
    case Con{+h, +r}:
      +m = {G.Plant{parts, feeds, k} : G.Plant}
      %Equal.sym(Nat, L.between(s, L.live_state(G.step(L.fed(m, h, s))), k), 0n, no_between(s, L.live_state(G.step(L.fed(m, h, s))), k, y)) : {Nat.add(_, L.gained(~(z => L.work(z)), r, m, L.after(m, h, s))) == 0n : Nat}
      no_gain(r, parts, feeds, k, L.after(m, h, s), BK.step_clean(m, h, s, k, y))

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
def idle(x: G.Live, +r: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, +k: Nat, +sl: Yes(N.all_slow(gs)), +p: Yes(Nat.is_lt(0n, Rate.num(r))), +y: Yes(BK.clean(BK.state_cells(L.live_state(x)), k)),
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

def flips_bare(rot: Game.Rot, +k: Nat) -> Yes(BK.bare(G.flips_of(rot), k)):
  match rot:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def cell_lacks(b: G.Block, +rot: Game.Rot, +r: G.Recipe, +ws: +List<B.Way>, +us: +List<Nat>, +k: Nat, y: Yes(not_named(b, k))) -> Yes(BK.bare(G.fresh(b, rot, r, ws, us), k)):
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

def cells_lack(qs: +List<G.Tile>, +i: Nat, +r: G.Recipe, +ps: +List<G.Tile>, +os: +List<B.Row>, +us: +List<B.Row>, +k: Nat, +y: Yes(lacks(qs, k))) -> Yes(BK.clean(G.cells(qs, i, r, ps, os, us), k)):
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      +ws = {B.permute(B.row_at(os, i), G.near(ps, 0n, t)) : +List<B.Way>}
      R.and_i(BK.bare(G.fresh(G.block_of(t), G.rot_of(t), r, ws, B.row_at(us, i)), k), BK.clean(G.cells(rest, 1n+i, r, ps, os, us), k),
        cell_lacks(G.block_of(t), G.rot_of(t), r, ws, B.row_at(us, i), k, R.and_l(not_named(G.block_of(t), k), lacks(rest, k), y)),
        cells_lack(rest, 1n+i, r, ps, os, us, k, R.and_r(not_named(G.block_of(t), k), lacks(rest, k), y)))

# A print without a machine of the kind k starts without one.
def start_lacks(+r: G.Recipe, d: G.Design, +tm: M.Timing, l: B.Luck, +k: Nat, +y: Yes(lacks(G.tiles_of(d), k))) -> Yes(BK.clean(BK.state_cells(L.live_state(L.start(G.Job{r, d, tm, l}))), k)):
  match d l:
    case G.Design{G.Layout{+w, +h, +tiles}, +ins, +outs, +grid} B.Luck{+os, +us}:
      +ts = {G.shift(tiles) : +List<G.Tile>}
      +ps = {V.app(ts, V.around(ins, outs, ts)) : +List<G.Tile>}
      cells_lack(ps, 0n, r, ps, os, us, k, app_lacks(ts, V.around(ins, outs, ts), k, shift_lacks(tiles, k, y), V.around_fac(ins, outs, ts)))

# ---- Blast compound with its own pyratite ----

def rec() -> G.Recipe:
  Rs.blast_from_coal()

# A machine of the recipe that isn't the first kind is the second.
def other_kind(a: Bool, b: Bool, y: Yes(a || (b || False{})), n: No(a)) -> Yes(b):
  match a b:
    case True{} b:
      Empty.absurd(Yes(b), A.true_false(n))
    case False{} True{}:
      {==}
    case False{} False{}:
      y

def the_other(a: Bool, b: Bool, y: Yes(a || (b || False{})), n: No(b)) -> Yes(a):
  match a b:
    case True{} b:
      {==}
    case False{} True{}:
      Empty.absurd(Yes(False{}), A.true_false(n))
    case False{} False{}:
      y

def or_no_l(a: Bool, b: Bool, n: No(a || b)) -> No(a):
  match a:
    case True{}:
      n
    case False{}:
      {==}

def or_no_r(a: Bool, b: Bool, n: No(a || b)) -> No(b):
  match a:
    case True{}:
      Empty.absurd(No(b), A.true_false(n))
    case False{}:
      n

def no_ten(+m: G.Maker, +y: Yes(L.one_of(G.makers_of(rec()), m)), +n: No(L.same_maker(m, Z.blaster()))) -> Yes(Bool.not(Nat.is_eq(G.name_of(m), 10n))):
  %Equal.sym(G.Maker, m, Z.igniter(), V.maker_sound(m, Z.igniter(), other_kind(L.same_maker(m, Z.blaster()), L.same_maker(m, Z.igniter()), y, n))) : Yes(Bool.not(Nat.is_eq(G.name_of(_), 10n)))
  {==}

def no_nine(+m: G.Maker, +y: Yes(L.one_of(G.makers_of(rec()), m)), +n: No(L.same_maker(m, Z.igniter()))) -> Yes(Bool.not(Nat.is_eq(G.name_of(m), 9n))):
  %Equal.sym(G.Maker, m, Z.blaster(), V.maker_sound(m, Z.blaster(), the_other(L.same_maker(m, Z.blaster()), L.same_maker(m, Z.igniter()), y, n))) : Yes(Bool.not(Nat.is_eq(G.name_of(_), 9n)))
  {==}

def block_ten(b: G.Block, +y: Yes(L.known(b, rec())), +n: No(Z.is_of(b, Z.blaster()))) -> Yes(not_named(b, 10n)):
  match b:
    case G.Factory{+m}:
      no_ten(m, y, n)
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

def tiles_ten(ts: +List<G.Tile>, +y: Yes(L.all_known(ts, rec())), +n: No(Z.has_a(ts, Z.blaster()))) -> Yes(lacks(ts, 10n)):
  match ts:
    case Nil{}:
      {==}
    case Con{G.Tile{+b, x, yy, rot, +set, to, links}, +r}:
      +a = {L.known(b, rec()) : Bool}
      +c = {L.set_ok(set, rec()) : Bool}
      R.and_i(not_named(b, 10n), lacks(r, 10n), block_ten(b, R.and_l(a, c, R.and_l(Bool.and(a, c), L.all_known(r, rec()), y)), or_no_l(Z.is_of(b, Z.blaster()), Z.has_a(r, Z.blaster()), n)),
        tiles_ten(r, R.and_r(Bool.and(a, c), L.all_known(r, rec()), y), or_no_r(Z.is_of(b, Z.blaster()), Z.has_a(r, Z.blaster()), n)))

def block_nine(b: G.Block, +y: Yes(L.known(b, rec())), +n: No(Z.is_of(b, Z.igniter()))) -> Yes(not_named(b, 9n)):
  match b:
    case G.Factory{+m}:
      no_nine(m, y, n)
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

def tiles_nine(ts: +List<G.Tile>, +y: Yes(L.all_known(ts, rec())), +n: No(Z.has_a(ts, Z.igniter()))) -> Yes(lacks(ts, 9n)):
  match ts:
    case Nil{}:
      {==}
    case Con{G.Tile{+b, x, yy, rot, +set, to, links}, +r}:
      +a = {L.known(b, rec()) : Bool}
      +c = {L.set_ok(set, rec()) : Bool}
      R.and_i(not_named(b, 9n), lacks(r, 9n), block_nine(b, R.and_l(a, c, R.and_l(Bool.and(a, c), L.all_known(r, rec()), y)), or_no_l(Z.is_of(b, Z.igniter()), Z.has_a(r, Z.igniter()), n)),
        tiles_nine(r, R.and_r(Bool.and(a, c), L.all_known(r, rec()), y), or_no_r(Z.is_of(b, Z.igniter()), Z.has_a(r, Z.igniter()), n)))

# 80 ticks of work an item ask for some work.
def some_ask(w: Rate.Rate, +p: U.positive(w)) -> Yes(Nat.is_lt(0n, Rate.num(Rate.per_tick(L.times(Rate.Rate{80n, 0n}, w))))):
  match w:
    case Rate.Rate{n, q}:
      match n:
        case 0n:
          Empty.absurd(Yes(Nat.is_lt(0n, 0n)), M.clash(p))
        case 1n+m:
          {==}

def ask(+w: Rate.Rate, +bs: +List<Rate.Rate>) -> L.Request:
  L.Request{rec(), w, bs}

def Toils(+w: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, +x: G.Live, k: Nat) -> Type:
  L.sure_from(~(z => L.work(z)), Rate.per_tick(L.times(Rate.Rate{80n, 0n}, w)), n, gs, G.aim(k, x))

def second(-A: Type, -B: Type, h: A & B) -> B:
  (a, b) = h
  b

def yes_or(b: Bool, e: No(b) -> Empty) -> Yes(b):
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(Yes(False{}), e({==}))

# The print starts as x under the game's floats, and the work it owes.
def begun(+d: G.Design) -> G.Live:
  L.start(G.Job{rec(), d, M.Float{}, B.Luck{Nil{}, Nil{}}})

def owed(+w: Rate.Rate, +bs: +List<Rate.Rate>, +d: G.Design, +n: Nat, h: L.keeps_any(ask(w, bs), d, n)) -> L.Floats(G.toils_of(rec()), w, n, L.asked(d), begun(d)):
  second(L.sure_from(~G.report, Rate.per_tick(w), n, L.asked(d), L.start(G.Job{rec(), d, M.Nominal{}, B.Luck{Nil{}, Nil{}}})), L.Floats(G.toils_of(rec()), w, n, L.asked(d), begun(d)),
    N.kept(ask(w, bs), d, n, B.Luck{Nil{}, Nil{}}, h))

def split_ask(+w: Rate.Rate, +bs: +List<Rate.Rate>, +e: Nat) -> {L.recipe_of(L.split(ask(w, bs), e)) == rec() : G.Recipe}:
  {==}

def slow_ins(+w: Rate.Rate, +bs: +List<Rate.Rate>, +d: G.Design, +n: Nat, +le: Yes(L.legal(d, L.split(ask(w, bs), Nat.sub(n, 1n))))) -> Yes(N.all_slow(L.asked(d))):
  N.asked_slow(d, N.legal_calm(d, L.split(ask(w, bs), Nat.sub(n, 1n)), le))

def known_all(+w: Rate.Rate, +bs: +List<Rate.Rate>, +d: G.Design, +n: Nat, +le: Yes(L.legal(d, L.split(ask(w, bs), Nat.sub(n, 1n))))) -> Yes(L.all_known(G.tiles_of(d), rec())):
  FL.known_of(L.split(ask(w, bs), Nat.sub(n, 1n)), d, le)

def has_blast(+w: Rate.Rate, +bs: +List<Rate.Rate>, +d: G.Design, +n: Nat, +want: U.positive(w), +le: Yes(L.legal(d, L.split(ask(w, bs), Nat.sub(n, 1n)))), h: Toils(w, n, L.asked(d), begun(d), 10n)) -> Yes(Z.has_a(G.tiles_of(d), Z.blaster())):
  yes_or(Z.has_a(G.tiles_of(d), Z.blaster()), no =>
    idle(begun(d), Rate.per_tick(L.times(Rate.Rate{80n, 0n}, w)), n, L.asked(d), 10n, slow_ins(w, bs, d, n, le), some_ask(w, want),
      start_lacks(rec(), d, M.Float{}, B.Luck{Nil{}, Nil{}}, 10n, tiles_ten(G.tiles_of(d), known_all(w, bs, d, n, le), no)), h))

def has_pyra(+w: Rate.Rate, +bs: +List<Rate.Rate>, +d: G.Design, +n: Nat, +want: U.positive(w), +le: Yes(L.legal(d, L.split(ask(w, bs), Nat.sub(n, 1n)))), h: Toils(w, n, L.asked(d), begun(d), 9n)) -> Yes(Z.has_a(G.tiles_of(d), Z.igniter())):
  yes_or(Z.has_a(G.tiles_of(d), Z.igniter()), no =>
    idle(begun(d), Rate.per_tick(L.times(Rate.Rate{80n, 0n}, w)), n, L.asked(d), 9n, slow_ins(w, bs, d, n, le), some_ask(w, want),
      start_lacks(rec(), d, M.Float{}, B.Luck{Nil{}, Nil{}}, 9n, tiles_nine(G.tiles_of(d), known_all(w, bs, d, n, le), no)), h))

def has_two(+w: Rate.Rate, +bs: +List<Rate.Rate>, +d: G.Design, +n: Nat, +want: U.positive(w), +le: Yes(L.legal(d, L.split(ask(w, bs), Nat.sub(n, 1n)))), h: L.Floats(G.toils_of(rec()), w, n, L.asked(d), begun(d))) -> Yes(Z.both_kinds(d)):
  (ten, rest) = h
  (nine, u) = rest
  M.joined(Z.has_a(G.tiles_of(d), Z.blaster()), Z.has_a(G.tiles_of(d), Z.igniter()), has_blast(w, bs, d, n, want, le, ten), has_pyra(w, bs, d, n, want, le, nine))

# A PRINT THAT DOES THE WORK HOLDS BOTH MIXERS. w: any rate that is asked for, not zero; bs: what
# there is of each item a second; d in n copies keeps the request (GenLaw.works).
law both:
  for +w: Rate.Rate
  for +bs: +List<Rate.Rate>
  for +d: G.Design
  for +n: Nat
  for +want: U.positive(w)
  for h: L.works(ask(w, bs), d, n)
  Yes(Z.both_kinds(d))

def both(w, bs, d, n, want, h):
  (+le, kp) = h
  has_two(w, bs, d, n, want, le, owed(w, bs, d, n, kp))

# What one mixer of each kind makes: 0.75 a second.
def one() -> Rate.Rate:
  Rate.Rate{3n, 3n}
