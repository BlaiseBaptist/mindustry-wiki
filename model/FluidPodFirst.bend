import Base
import ./AnySupply.bend as Any
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FluidPodAny.bend as An
import ./FluidPodClock.bend as C
import ./FluidPodTick.bend as P
import ./FourRuns.bend as Fo
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenCopies.bend as Co
import ./GenLaw.bend as GL
import ./GenLiquids.bend as W
import ./GenUp.bend as Up
import ./GenWet.bend as Wet
import ./GenWetRecipes.bend as Rs
import ./Machine.bend as M
import ./Ports.bend as Po
import ./Rate.bend as R
import ./Timing.bend as T

# The 4x2 prints for coal from oil (one centrifuge) and for spores from water (one
# cultivator on ground without spores) keep up at every rate that the maker makes.
# Written by explore/fluids/proof/pre.py from podfirst.src.

type Goal is Data:
  Coal{}
  Spores{}

def recipe(g: Goal) -> G.Recipe:
  match g:
    case Coal{}:
      Rs.coal_from_oil()
    case Spores{}:
      Rs.spores()

def drinks(g: Goal) -> +List<W.Drink>:
  match g:
    case Coal{}:
      Rs.coal_from_oil_drinks()
    case Spores{}:
      Rs.spores_drinks()

def machine(g: Goal) -> G.Maker:
  match g:
    case Coal{}:
      Rs.coal_centrifuge()
    case Spores{}:
      Rs.cultivator()

# The most one maker makes a second: 2 coal, 3/5 of a spore pod.
def top(g: Goal) -> R.Rate:
  match g:
    case Coal{}:
      R.Rate{2n, 0n}
    case Spores{}:
      R.Rate{3n, 4n}

def tile(b: G.Block, x: Nat, y: Nat, rot: Game.Rot, links: +List<Game.Link>) -> G.Tile:
  G.Tile{b, x, y, rot, None{}, None{}, links}

# The liquid comes in from below into the conduit beside the maker, the items leave
# at the top by the conveyor above it.
def dry(+g: Goal) -> Up.Print:
  Up.Print{8n, 0n, G.Design{G.Layout{4n, 2n, [tile(G.Factory{machine(g)}, 0n, 0n, Game.East{}, []), tile(G.Conveyor{}, 2n, 1n, Game.North{}, []), tile(G.Node{}, 3n, 0n, Game.East{}, [Game.Link{0n, 0n}])]},
    [], [Po.Outlet{2n, 1n, Game.North{}}], [Game.Link{3n, 0n}]}}

def print(+g: Goal) -> Wet.Print:
  Wet.Print{dry(g), [W.Laid{W.Conduit{}, 2n, 0n, Game.West{}, None{}}], [W.Source{2n, 0n, Game.South{}, R.Rate{18n, 0n}}]}

def laid(g: Goal) -> Wet.Laid(recipe(g), drinks(g), print(g)):
  match g:
    case Coal{}:
      r => {==}
    case Spores{}:
      r => {==}

def core(g: Goal) -> Co.Core(recipe(g), dry(g), top(g)):
  match g:
    case Coal{}:
      ({==}, ({==}, ({==}, {==})))
    case Spores{}:
      ({==}, ({==}, ({==}, {==})))

def placed(g: Goal) -> Co.Placed(recipe(g), dry(g)):
  match g:
    case Coal{}:
      r => {==}
    case Spores{}:
      r => {==}

# ---- The compiled plants, for every order of neighbours ----

def pod(g: Goal, t: M.Timing) -> C.Pod:
  match g t:
    case Coal{} M.Nominal{}:
      C.CoalN{}
    case Coal{} M.Float{}:
      C.CoalF{}
    case Spores{} M.Nominal{}:
      C.SporeN{}
    case Spores{} M.Float{}:
      C.SporeF{}

def way(to: Nat, d: Game.Rot) -> B.Way:
  B.Way{to, d}

def near1() -> +List<B.Way>:
  [way(0n, Game.West{}), way(3n, Game.North{})]

def places(+g: Goal) -> +List<G.Tile>:
  [tile(G.Factory{machine(g)}, 4n, 4n, Game.East{}, []), tile(G.Conveyor{}, 6n, 5n, Game.North{}, []), tile(G.Node{}, 7n, 4n, Game.East{}, [Game.Link{4n, 4n}]), tile(G.Void{}, 6n, 6n, Game.North{}, [])]

def live(+z: C.Pod, ws: +List<B.Way>, f1: Maybe<&2, Nat>, a1: Bool) -> G.Live:
  G.Live{G.Plant{[G.Oven{True{}, True{}, C.gain(z), C.full(z), ws}, G.Track{18790482, False{}, Game.North{}, f1, a1}, G.Fixed{}, G.Sink{0n}], [], 0n}, An.dawn(z)}

def front(+os: +List<B.Row>) -> Maybe<&2, Nat>:
  B.pick4(B.four(B.permute(B.row_at(os, 1n), near1())), Game.North{})

def begins(g: Goal, t: M.Timing, +os: +List<B.Row>, +us: +List<B.Row>) ->
    {live(pod(g, t), B.permute(B.row_at(os, 0n), P.near()), front(os), G.belt_facing(G.tile_at(places(g), front(os)), Game.North{})) == Up.begin(recipe(g), dry(g), [], t, B.Luck{os, us}) : G.Live}:
  match g t:
    case Coal{} M.Nominal{}:
      {==}
    case Coal{} M.Float{}:
      {==}
    case Spores{} M.Nominal{}:
      {==}
    case Spores{} M.Float{}:
      {==}

def front_two(o: Fo.Two) -> {B.pick4(B.four(Fo.two(o, way(0n, Game.West{}), way(3n, Game.North{}))), Game.North{}) == Some{3n} : Maybe<&2, Nat>}:
  match o:
    case Fo.T12{}:
      {==}
    case Fo.T21{}:
      {==}

def ready(+z: C.Pod, +gauge: Nat) -> G.Live:
  G.Live{P.plant(z, gauge), An.dawn(z)}

def begun(+g: Goal, +t: M.Timing, l: B.Luck) -> {ready(pod(g, t), 0n) == Up.begin(recipe(g), dry(g), [], t, l) : G.Live}:
  match l:
    case B.Luck{+os, +us}:
      +z = {pod(g, t) : C.Pod}
      %begins(g, t, os, us) : {ready(pod(g, t), 0n) == _ : G.Live}
      %Equal.sym(Maybe<&2, Nat>, front(os), Some{3n}, Fo.front_two(B.row_at(os, 1n), way(0n, Game.West{}), way(3n, Game.North{}), Game.North{}, Some{3n}, o => front_two(o))) :
        {ready(z, 0n) == live(z, B.permute(B.row_at(os, 0n), P.near()), _, G.belt_facing(G.tile_at(places(g), _), Game.North{})) : G.Live}
      %Equal.sym(+List<B.Way>, B.permute(B.row_at(os, 0n), P.near()), P.near(), Fo.permute_one(B.row_at(os, 0n), way(1n, Game.East{}))) : {ready(z, 0n) == live(z, _, Some{3n}, False{}) : G.Live}
      {==}

# ---- Rates ----

def enough(+s: Nat, +rn: Nat, +m: Nat, +tk: Nat, +got: Nat, +extra: Nat, +fast: T.Le(Nat.mul(rn, s), Nat.mul(60n, m)), +h: T.Le(tk, Nat.add(Nat.mul(s, got), extra))) -> T.Le(Nat.mul(rn, tk), Nat.add(Nat.mul(Nat.mul(60n, m), Nat.mul(1n, got)), Nat.mul(rn, extra))):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.V{3n}, T.Plus{T.V{4n}, T.V{2n}}}, T.Claim{T.V{4n}, T.V{5n}}, T.Claim{T.V{5n}, T.V{6n}}, T.Claim{T.V{6n}, T.V{1n}}], [Nat.mul(rn, tk), Nat.mul(Nat.mul(60n, m), Nat.mul(1n, got)), Nat.mul(rn, extra), Nat.mul(rn, Nat.add(Nat.mul(s, got), extra)), Nat.mul(rn, Nat.mul(s, got)), Nat.mul(Nat.mul(rn, s), got), Nat.mul(Nat.mul(60n, m), got)], (A.mul_le_mul_l(rn, tk, Nat.add(Nat.mul(s, got), extra), h), (A.le_of_eq(Nat.mul(rn, Nat.add(Nat.mul(s, got), extra)), Nat.add(Nat.mul(rn, Nat.mul(s, got)), Nat.mul(rn, extra)), A.mul_add(rn, Nat.mul(s, got), extra)), (A.le_of_eq(Nat.mul(rn, Nat.mul(s, got)), Nat.mul(Nat.mul(rn, s), got), Equal.sym(Nat, Nat.mul(Nat.mul(rn, s), got), Nat.mul(rn, Nat.mul(s, got)), A.mul_assoc(rn, s, got))), (A.mul_le_mul_r(Nat.mul(rn, s), Nat.mul(60n, m), got, fast), (A.le_of_eq(Nat.mul(Nat.mul(60n, m), got), Nat.mul(Nat.mul(60n, m), Nat.mul(1n, got)), (%Equal.sym(Nat, Nat.mul(1n, got), got, A.one_mul(got)) : {Nat.mul(Nat.mul(60n, m), got) == Nat.mul(Nat.mul(60n, m), _) : Nat}; {==})), Unit{}))))), {==})

def coal_fast(+rn: Nat, +rp: Nat, +le: T.Le(Nat.mul(rn, 1n), Nat.mul(2n, 1n+rp))) -> T.Le(Nat.mul(rn, 30n), Nat.mul(60n, 1n+rp)):
  (%Equal.sym(Nat, Nat.mul(rn, 30n), Nat.mul(30n, rn), A.mul_comm(rn, 30n)) : T.Le(_, Nat.mul(60n, 1n+rp))
    A.le_trans(Nat.mul(30n, rn), Nat.mul(30n, Nat.mul(2n, 1n+rp)), Nat.mul(60n, 1n+rp),
      A.mul_le_mul_l(30n, rn, Nat.mul(2n, 1n+rp), (%A.mul_one(rn) : T.Le(_, Nat.mul(2n, 1n+rp)); le)),
      A.le_of_eq(Nat.mul(30n, Nat.mul(2n, 1n+rp)), Nat.mul(60n, 1n+rp), Equal.sym(Nat, Nat.mul(60n, 1n+rp), Nat.mul(30n, Nat.mul(2n, 1n+rp)), A.mul_assoc(30n, 2n, 1n+rp)))))

def spin(+n: Nat) -> {Nat.mul(n, 100n) == Nat.mul(20n, Nat.mul(n, 5n)) : Nat}:
  %A.mul_comm(5n, n) : {Nat.mul(n, 100n) == Nat.mul(20n, _) : Nat}
  %A.mul_assoc(20n, 5n, n) : {Nat.mul(n, 100n) == _ : Nat}
  A.mul_comm(n, 100n)

def plus_one(+t: Nat, +n: Nat, +h: T.Le(t, 1n+n)) -> T.Le(t, Nat.add(Nat.mul(1n, n), 1n)):
  %Equal.sym(Nat, Nat.mul(1n, n), n, A.one_mul(n)) : T.Le(t, Nat.add(_, 1n))
  %A.add_comm(1n, n) : T.Le(t, _)
  h

def spore_fast(+rn: Nat, +rp: Nat, +le: T.Le(Nat.mul(rn, 5n), Nat.mul(3n, 1n+rp))) -> T.Le(Nat.mul(rn, 100n), Nat.mul(60n, 1n+rp)):
  A.le_trans(Nat.mul(rn, 100n), Nat.mul(20n, Nat.mul(3n, 1n+rp)), Nat.mul(60n, 1n+rp),
    A.le_trans(Nat.mul(rn, 100n), Nat.mul(20n, Nat.mul(rn, 5n)), Nat.mul(20n, Nat.mul(3n, 1n+rp)),
      A.le_of_eq(Nat.mul(rn, 100n), Nat.mul(20n, Nat.mul(rn, 5n)), spin(rn)), A.mul_le_mul_l(20n, Nat.mul(rn, 5n), Nat.mul(3n, 1n+rp), le)),
    A.le_of_eq(Nat.mul(20n, Nat.mul(3n, 1n+rp)), Nat.mul(60n, 1n+rp), Equal.sym(Nat, Nat.mul(60n, 1n+rp), Nat.mul(20n, Nat.mul(3n, 1n+rp)), A.mul_assoc(20n, 3n, 1n+rp))))

# ---- The laws ----

def item_flow(+z: C.Pod, +m: {C.by_tick(z) == False{} : Bool}, +rn: Nat, +rp: Nat, +fast: T.Le(Nat.mul(rn, C.span(z)), Nat.mul(60n, 1n+rp))) -> GL.sure_from(~(x => G.report(x)), R.per_tick(R.Rate{rn, rp}), 1n, [], ready(z, 0n)):
  (Nat.mul(rn, 1n+Nat.add(C.span(z), C.span(z))), +w => fair =>
    A.covers_of_le(Nat.mul(rn, Any.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+rp), Nat.mul(1n, An.sold(w, P.plant(z, 0n), An.dawn(z)))), Nat.mul(rn, 1n+Nat.add(C.span(z), C.span(z)))),
      enough(C.span(z), rn, 1n+rp, Any.ticks(w), An.sold(w, P.plant(z, 0n), An.dawn(z)), 1n+Nat.add(C.span(z), C.span(z)), fast, An.sells_all(w, z, 0n, m))))

def work_flow(+rn: Nat, +rp: Nat, +fast: T.Le(Nat.mul(rn, 100n), Nat.mul(60n, 1n+rp))) -> GL.sure_from(~(x => GL.work(x)), R.per_tick(GL.times(R.Rate{100n, 0n}, R.Rate{rn, rp})), 1n, [], ready(C.SporeF{}, 18n)):
  (Nat.mul(Nat.mul(100n, rn), 1n), +w => fair =>
    A.covers_of_le(Nat.mul(Nat.mul(100n, rn), Any.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+rp), Nat.mul(1n, An.toiled(w, P.plant(C.SporeF{}, 18n), An.dawn(C.SporeF{})))), Nat.mul(Nat.mul(100n, rn), 1n)),
      enough(1n, Nat.mul(100n, rn), 1n+rp, Any.ticks(w), An.toiled(w, P.plant(C.SporeF{}, 18n), An.dawn(C.SporeF{})), 1n,
        (%Equal.sym(Nat, Nat.mul(Nat.mul(100n, rn), 1n), Nat.mul(100n, rn), A.mul_one(Nat.mul(100n, rn))) : T.Le(_, Nat.mul(60n, 1n+rp))
          (%A.mul_comm(rn, 100n) : T.Le(_, Nat.mul(60n, 1n+rp))
            fast)),
        plus_one(Any.ticks(w), An.toiled(w, P.plant(C.SporeF{}, 18n), An.dawn(C.SporeF{})), An.toils_all(w)))))

def flows(g: Goal, r: R.Rate, +l: B.Luck, +le: R.Le(r, top(g))) -> GL.Steady(recipe(g), r, 1n, [], Up.begin(recipe(g), dry(g), [], M.Nominal{}, l), Up.begin(recipe(g), dry(g), [], M.Float{}, l)):
  match g r:
    case Coal{} R.Rate{+rn, +rp}:
      ((%begun(Coal{}, M.Nominal{}, l) : GL.sure_from(~(x => G.report(x)), R.per_tick(R.Rate{rn, rp}), 1n, [], _)
        item_flow(C.CoalN{}, {==}, rn, rp, coal_fast(rn, rp, le))),
       (%begun(Coal{}, M.Float{}, l) : GL.sure_from(~(x => G.report(x)), R.per_tick(R.Rate{rn, rp}), 1n, [], _)
        item_flow(C.CoalF{}, {==}, rn, rp, coal_fast(rn, rp, le))))
    case Spores{} R.Rate{+rn, +rp}:
      ((%begun(Spores{}, M.Nominal{}, l) : GL.sure_from(~(x => G.report(x)), R.per_tick(R.Rate{rn, rp}), 1n, [], _)
        item_flow(C.SporeN{}, {==}, rn, rp, spore_fast(rn, rp, le))),
       ((%begun(Spores{}, M.Float{}, l) : GL.sure_from(~(x => GL.work(x)), R.per_tick(GL.times(R.Rate{100n, 0n}, R.Rate{rn, rp})), 1n, [], G.aim(18n, _))
        work_flow(rn, rp, spore_fast(rn, rp, le))), Unit{}))

# There is no inlet, so there is no rate to offer.
def none(+g: Goal, +r: R.Rate, rs: +List<R.Rate>, +t: +List<G.Tile>, h: Up.Enough([], rs, recipe(g), r, t)) -> {[] == rs : +List<R.Rate>}:
  match rs:
    case Nil{}:
      {==}
    case Con{c, more}:
      Empty.absurd({[] == c <> more : +List<R.Rate>}, A.true_false(h))

def both(+g: Goal, +r: R.Rate, +rs: +List<R.Rate>, +gs: +List<R.Rate>, +l: B.Luck, +le: R.Le(r, top(g)), +a: {[] == rs : +List<R.Rate>}, +b: {[] == gs : +List<R.Rate>}) ->
    GL.Steady(recipe(g), r, 1n, GL.asked(GL.supplied(Up.base_of(dry(g)), gs)), Up.begin(recipe(g), dry(g), rs, M.Nominal{}, l), Up.begin(recipe(g), dry(g), rs, M.Float{}, l)):
  %a : GL.Steady(recipe(g), r, 1n, GL.asked(GL.supplied(Up.base_of(dry(g)), gs)), Up.begin(recipe(g), dry(g), _, M.Nominal{}, l), Up.begin(recipe(g), dry(g), _, M.Float{}, l))
  %b : GL.Steady(recipe(g), r, 1n, GL.asked(GL.supplied(Up.base_of(dry(g)), _)), Up.begin(recipe(g), dry(g), [], M.Nominal{}, l), Up.begin(recipe(g), dry(g), [], M.Float{}, l))
  flows(g, r, l, le)

# Both prints keep up at every rate up to what the maker makes, for every order of
# the neighbours. The coal is delivered under both timings, the spores under Nominal
# timing; in floats the cultivator works in every tick. Nothing is left open.
law one_pod:
  for +g: Goal
  Up.AnyUp(recipe(g), dry(g), top(g))

def one_pod(g):
  +r => +some => +le => +rs => +h => +gs => +q => +fit => +l => both(g, r, rs, gs, l, le, none(g, r, rs, G.tiles_of(Up.base_of(dry(g))), h), none(g, r, gs, G.tiles_of(Up.base_of(dry(g))), q))
