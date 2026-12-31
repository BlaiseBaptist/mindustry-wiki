import Base
import ./AnySupply.bend as Any
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FluidPodFirst.bend as F
import ./FluidTwinAny.bend as An
import ./FluidTwinClock.bend as C
import ./FluidTwinTick.bend as P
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

# The 6x2 prints for coal from oil (two centrifuges) and for spores from water (two
# cultivators on ground without spores) keep up at every rate that the two make.
# Written by explore/fluids/proof/pre.py from twinfirst.src. As FluidPodFirst.

# The most two makers make a second: 4 coal, 6/5 of a spore pod.
def top(g: F.Goal) -> R.Rate:
  match g:
    case F.Coal{}:
      R.Rate{4n, 0n}
    case F.Spores{}:
      R.Rate{6n, 4n}

def tile(b: G.Block, x: Nat, y: Nat, rot: Game.Rot, links: +List<Game.Link>) -> G.Tile:
  G.Tile{b, x, y, rot, None{}, None{}, links}

# Between the makers the liquid comes in from below into a liquid router, and the items
# leave at the top by the conveyor above it.
def dry(+g: F.Goal) -> Up.Print:
  Up.Print{12n, 0n, G.Design{G.Layout{6n, 2n, [tile(G.Factory{F.machine(g)}, 0n, 0n, Game.East{}, []), tile(G.Factory{F.machine(g)}, 3n, 0n, Game.East{}, []), tile(G.Conveyor{}, 2n, 1n, Game.North{}, []), tile(G.Node{}, 5n, 0n, Game.East{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}])]},
    [], [Po.Outlet{2n, 1n, Game.North{}}], [Game.Link{5n, 0n}]}}

def print(+g: F.Goal) -> Wet.Print:
  Wet.Print{dry(g), [W.Laid{W.Hub{}, 2n, 0n, Game.East{}, None{}}], [W.Source{2n, 0n, Game.South{}, R.Rate{36n, 0n}}]}

def laid(g: F.Goal) -> Wet.Laid(F.recipe(g), F.drinks(g), print(g)):
  match g:
    case F.Coal{}:
      r => {==}
    case F.Spores{}:
      r => {==}

def core(g: F.Goal) -> Co.Core(F.recipe(g), dry(g), top(g)):
  match g:
    case F.Coal{}:
      ({==}, ({==}, ({==}, {==})))
    case F.Spores{}:
      ({==}, ({==}, ({==}, {==})))

def placed(g: F.Goal) -> Co.Placed(F.recipe(g), dry(g)):
  match g:
    case F.Coal{}:
      r => {==}
    case F.Spores{}:
      r => {==}

# ---- The compiled plants, for every order of neighbours ----

def pod(g: F.Goal, t: M.Timing) -> C.Pod:
  match g t:
    case F.Coal{} M.Nominal{}:
      C.CoalN{}
    case F.Coal{} M.Float{}:
      C.CoalF{}
    case F.Spores{} M.Nominal{}:
      C.SporeN{}
    case F.Spores{} M.Float{}:
      C.SporeF{}

def way(to: Nat, d: Game.Rot) -> B.Way:
  B.Way{to, d}

def places(+g: F.Goal) -> +List<G.Tile>:
  [tile(G.Factory{F.machine(g)}, 4n, 4n, Game.East{}, []), tile(G.Factory{F.machine(g)}, 7n, 4n, Game.East{}, []), tile(G.Conveyor{}, 6n, 5n, Game.North{}, []), tile(G.Node{}, 9n, 4n, Game.East{}, [Game.Link{4n, 4n}, Game.Link{7n, 4n}]), tile(G.Void{}, 6n, 6n, Game.North{}, [])]

def live(+z: C.Pod, ws: +List<B.Way>, vs: +List<B.Way>, f1: Maybe<&2, Nat>, a1: Bool) -> G.Live:
  G.Live{G.Plant{[G.Oven{True{}, True{}, C.gain(z), C.full(z), ws}, G.Oven{True{}, True{}, C.gain(z), C.full(z), vs}, G.Track{18790482, False{}, Game.North{}, f1, a1}, G.Fixed{}, G.Sink{0n}], [], 0n}, An.dawn(z, True{})}

def near2() -> +List<B.Way>:
  [way(0n, Game.West{}), way(1n, Game.East{}), way(4n, Game.North{})]

def front(+os: +List<B.Row>) -> Maybe<&2, Nat>:
  B.pick4(B.four(B.permute(B.row_at(os, 2n), near2())), Game.North{})

def begins(g: F.Goal, t: M.Timing, +os: +List<B.Row>, +us: +List<B.Row>) ->
    {live(pod(g, t), B.permute(B.row_at(os, 0n), P.near_a()), B.permute(B.row_at(os, 1n), P.near_b(True{})), front(os), G.belt_facing(G.tile_at(places(g), front(os)), Game.North{})) == Up.begin(F.recipe(g), dry(g), [], t, B.Luck{os, us}) : G.Live}:
  match g t:
    case F.Coal{} M.Nominal{}:
      {==}
    case F.Coal{} M.Float{}:
      {==}
    case F.Spores{} M.Nominal{}:
      {==}
    case F.Spores{} M.Float{}:
      {==}

def front_all(k: Fo.Three) -> {B.pick4(B.four(Fo.three(k, way(0n, Game.West{}), way(1n, Game.East{}), way(4n, Game.North{}))), Game.North{}) == Some{4n} : Maybe<&2, Nat>}:
  match k:
    case Fo.H1{Fo.T12{}}:
      {==}
    case Fo.H1{Fo.T21{}}:
      {==}
    case Fo.H2{Fo.T12{}}:
      {==}
    case Fo.H2{Fo.T21{}}:
      {==}
    case Fo.H3{Fo.T12{}}:
      {==}
    case Fo.H3{Fo.T21{}}:
      {==}

def ready(+z: C.Pod, +o: Bool, +gauge: Nat) -> G.Live:
  G.Live{P.plant(z, o, gauge), An.dawn(z, o)}

# The second maker's neighbours come in one of two orders.
def Seats(+vs: +List<B.Way>) -> Type:
  &o:Bool -> {vs == P.near_b(o) : +List<B.Way>}

def seats_of(+os: +List<B.Row>, h: &k:Fo.Two -> {B.permute(B.row_at(os, 1n), P.near_b(True{})) == Fo.two(k, way(2n, Game.West{}), way(3n, Game.East{})) : +List<B.Way>}) -> Seats(B.permute(B.row_at(os, 1n), P.near_b(True{}))):
  match h:
    case (Fo.T12{}, e):
      (True{}, e)
    case (Fo.T21{}, e):
      (False{}, e)

def Begun(+g: F.Goal, +t: M.Timing, +l: B.Luck) -> Type:
  &o:Bool -> {ready(pod(g, t), o, 0n) == Up.begin(F.recipe(g), dry(g), [], t, l) : G.Live}

def begun_at(+g: F.Goal, +t: M.Timing, +os: +List<B.Row>, +us: +List<B.Row>, h: &o:Bool -> {B.permute(B.row_at(os, 1n), P.near_b(True{})) == P.near_b(o) : +List<B.Way>}) -> Begun(g, t, B.Luck{os, us}):
  match h:
    case (+o, e):
      +z = {pod(g, t) : C.Pod}
      (o, (%begins(g, t, os, us) : {ready(pod(g, t), o, 0n) == _ : G.Live}
        (%Equal.sym(Maybe<&2, Nat>, front(os), Some{4n}, Fo.front_three(B.row_at(os, 2n), way(0n, Game.West{}), way(1n, Game.East{}), way(4n, Game.North{}), Game.North{}, Some{4n}, k => front_all(k))) :
            {ready(z, o, 0n) == live(z, B.permute(B.row_at(os, 0n), P.near_a()), B.permute(B.row_at(os, 1n), P.near_b(True{})), _, G.belt_facing(G.tile_at(places(g), _), Game.North{})) : G.Live}
          (%Equal.sym(+List<B.Way>, B.permute(B.row_at(os, 0n), P.near_a()), P.near_a(), Fo.permute_one(B.row_at(os, 0n), way(2n, Game.East{}))) : {ready(z, o, 0n) == live(z, _, B.permute(B.row_at(os, 1n), P.near_b(True{})), Some{4n}, False{}) : G.Live}
            (%Equal.sym(+List<B.Way>, B.permute(B.row_at(os, 1n), P.near_b(True{})), P.near_b(o), e) : {ready(z, o, 0n) == live(z, P.near_a(), _, Some{4n}, False{}) : G.Live}
              {==})))))

def begun(+g: F.Goal, +t: M.Timing, l: B.Luck) -> Begun(g, t, l):
  match l:
    case B.Luck{+os, +us}:
      begun_at(g, t, os, us, seats_of(os, Fo.permute_two(B.row_at(os, 1n), way(2n, Game.West{}), way(3n, Game.East{}))))

# ---- Rates ----

def enough(+s: Nat, +rn: Nat, +m: Nat, +tk: Nat, +got: Nat, +extra: Nat, +fast: T.Le(Nat.mul(rn, s), Nat.mul(60n, m)), +h: T.Le(tk, Nat.add(Nat.mul(s, got), extra))) -> T.Le(Nat.mul(rn, tk), Nat.add(Nat.mul(Nat.mul(60n, m), Nat.mul(1n, got)), Nat.mul(rn, extra))):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.V{3n}, T.Plus{T.V{4n}, T.V{2n}}}, T.Claim{T.V{4n}, T.V{5n}}, T.Claim{T.V{5n}, T.V{6n}}, T.Claim{T.V{6n}, T.V{1n}}], [Nat.mul(rn, tk), Nat.mul(Nat.mul(60n, m), Nat.mul(1n, got)), Nat.mul(rn, extra), Nat.mul(rn, Nat.add(Nat.mul(s, got), extra)), Nat.mul(rn, Nat.mul(s, got)), Nat.mul(Nat.mul(rn, s), got), Nat.mul(Nat.mul(60n, m), got)], (A.mul_le_mul_l(rn, tk, Nat.add(Nat.mul(s, got), extra), h), (A.le_of_eq(Nat.mul(rn, Nat.add(Nat.mul(s, got), extra)), Nat.add(Nat.mul(rn, Nat.mul(s, got)), Nat.mul(rn, extra)), A.mul_add(rn, Nat.mul(s, got), extra)), (A.le_of_eq(Nat.mul(rn, Nat.mul(s, got)), Nat.mul(Nat.mul(rn, s), got), Equal.sym(Nat, Nat.mul(Nat.mul(rn, s), got), Nat.mul(rn, Nat.mul(s, got)), A.mul_assoc(rn, s, got))), (A.mul_le_mul_r(Nat.mul(rn, s), Nat.mul(60n, m), got, fast), (A.le_of_eq(Nat.mul(Nat.mul(60n, m), got), Nat.mul(Nat.mul(60n, m), Nat.mul(1n, got)), (%Equal.sym(Nat, Nat.mul(1n, got), got, A.one_mul(got)) : {Nat.mul(Nat.mul(60n, m), got) == Nat.mul(Nat.mul(60n, m), _) : Nat}; {==})), Unit{}))))), {==})

def coal_fast(+rn: Nat, +rp: Nat, +le: T.Le(Nat.mul(rn, 1n), Nat.mul(4n, 1n+rp))) -> T.Le(Nat.mul(rn, 15n), Nat.mul(60n, 1n+rp)):
  (%Equal.sym(Nat, Nat.mul(rn, 15n), Nat.mul(15n, rn), A.mul_comm(rn, 15n)) : T.Le(_, Nat.mul(60n, 1n+rp))
    A.le_trans(Nat.mul(15n, rn), Nat.mul(15n, Nat.mul(4n, 1n+rp)), Nat.mul(60n, 1n+rp),
      A.mul_le_mul_l(15n, rn, Nat.mul(4n, 1n+rp), (%A.mul_one(rn) : T.Le(_, Nat.mul(4n, 1n+rp)); le)),
      A.le_of_eq(Nat.mul(15n, Nat.mul(4n, 1n+rp)), Nat.mul(60n, 1n+rp), Equal.sym(Nat, Nat.mul(60n, 1n+rp), Nat.mul(15n, Nat.mul(4n, 1n+rp)), A.mul_assoc(15n, 4n, 1n+rp)))))

def spin(+n: Nat) -> {Nat.mul(n, 50n) == Nat.mul(10n, Nat.mul(n, 5n)) : Nat}:
  %A.mul_comm(5n, n) : {Nat.mul(n, 50n) == Nat.mul(10n, _) : Nat}
  %A.mul_assoc(10n, 5n, n) : {Nat.mul(n, 50n) == _ : Nat}
  A.mul_comm(n, 50n)

def spore_fast(+rn: Nat, +rp: Nat, +le: T.Le(Nat.mul(rn, 5n), Nat.mul(6n, 1n+rp))) -> T.Le(Nat.mul(rn, 50n), Nat.mul(60n, 1n+rp)):
  A.le_trans(Nat.mul(rn, 50n), Nat.mul(10n, Nat.mul(6n, 1n+rp)), Nat.mul(60n, 1n+rp),
    A.le_trans(Nat.mul(rn, 50n), Nat.mul(10n, Nat.mul(rn, 5n)), Nat.mul(10n, Nat.mul(6n, 1n+rp)),
      A.le_of_eq(Nat.mul(rn, 50n), Nat.mul(10n, Nat.mul(rn, 5n)), spin(rn)), A.mul_le_mul_l(10n, Nat.mul(rn, 5n), Nat.mul(6n, 1n+rp), le)),
    A.le_of_eq(Nat.mul(10n, Nat.mul(6n, 1n+rp)), Nat.mul(60n, 1n+rp), Equal.sym(Nat, Nat.mul(60n, 1n+rp), Nat.mul(10n, Nat.mul(6n, 1n+rp)), A.mul_assoc(10n, 6n, 1n+rp))))

# Two ticks of work a tick.
def twice_is(n: Nat) -> {An.twice(n) == Nat.mul(n, 2n) : Nat}:
  match n:
    case 0n:
      {==}
    case 1n+k:
      Equal.cong(Nat, Nat, x => 2n+x, An.twice(k), Nat.mul(k, 2n), twice_is(k))

def spread(+rn: Nat, +t: Nat) -> {Nat.mul(Nat.mul(50n, rn), An.twice(t)) == Nat.mul(Nat.mul(100n, rn), t) : Nat}:
  %Equal.sym(Nat, An.twice(t), Nat.mul(t, 2n), twice_is(t)) : {Nat.mul(Nat.mul(50n, rn), _) == Nat.mul(Nat.mul(100n, rn), t) : Nat}
  %A.mul_comm(2n, t) : {Nat.mul(Nat.mul(50n, rn), _) == Nat.mul(Nat.mul(100n, rn), t) : Nat}
  %A.mul_assoc(Nat.mul(50n, rn), 2n, t) : {_ == Nat.mul(Nat.mul(100n, rn), t) : Nat}
  %A.mul_comm(2n, Nat.mul(50n, rn)) : {Nat.mul(_, t) == Nat.mul(Nat.mul(100n, rn), t) : Nat}
  %A.mul_assoc(2n, 50n, rn) : {Nat.mul(_, t) == Nat.mul(Nat.mul(100n, rn), t) : Nat}
  {==}

def plus_two(+t: Nat, +n: Nat, +h: T.Le(t, 2n+n)) -> T.Le(t, Nat.add(Nat.mul(1n, n), 2n)):
  %Equal.sym(Nat, Nat.mul(1n, n), n, A.one_mul(n)) : T.Le(t, Nat.add(_, 2n))
  %A.add_comm(2n, n) : T.Le(t, _)
  h

# ---- The laws ----

def item_flow(+z: C.Pod, +o: Bool, +m: {C.by_tick(z) == False{} : Bool}, +rn: Nat, +rp: Nat, +fast: T.Le(Nat.mul(rn, An.half(z)), Nat.mul(60n, 1n+rp))) -> GL.sure_from(~G.report, R.per_tick(R.Rate{rn, rp}), 1n, [], ready(z, o, 0n)):
  (Nat.mul(rn, 1n+Nat.add(C.span(z), C.span(z))), +w => fair =>
    A.covers_of_le(Nat.mul(rn, Any.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+rp), Nat.mul(1n, An.sold(w, P.plant(z, o, 0n), An.dawn(z, o)))), Nat.mul(rn, 1n+Nat.add(C.span(z), C.span(z)))),
      enough(An.half(z), rn, 1n+rp, Any.ticks(w), An.sold(w, P.plant(z, o, 0n), An.dawn(z, o)), 1n+Nat.add(C.span(z), C.span(z)), fast, An.sells_all(w, z, o, 0n, m))))

def work_flow(+o: Bool, +rn: Nat, +rp: Nat, +fast: T.Le(Nat.mul(rn, 50n), Nat.mul(60n, 1n+rp))) -> GL.sure_from(~(x => GL.work(x)), R.per_tick(GL.times(R.Rate{100n, 0n}, R.Rate{rn, rp})), 1n, [], ready(C.SporeF{}, o, 18n)):
  (Nat.mul(Nat.mul(50n, rn), 2n), +w => fair =>
    A.covers_of_le(Nat.mul(Nat.mul(100n, rn), Any.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+rp), Nat.mul(1n, An.toiled(w, P.plant(C.SporeF{}, o, 18n), An.dawn(C.SporeF{}, o)))), Nat.mul(Nat.mul(50n, rn), 2n)),
      (%spread(rn, Any.ticks(w)) : T.Le(_, Nat.add(Nat.mul(Nat.mul(60n, 1n+rp), Nat.mul(1n, An.toiled(w, P.plant(C.SporeF{}, o, 18n), An.dawn(C.SporeF{}, o)))), Nat.mul(Nat.mul(50n, rn), 2n)))
        enough(1n, Nat.mul(50n, rn), 1n+rp, An.twice(Any.ticks(w)), An.toiled(w, P.plant(C.SporeF{}, o, 18n), An.dawn(C.SporeF{}, o)), 2n,
          (%Equal.sym(Nat, Nat.mul(Nat.mul(50n, rn), 1n), Nat.mul(50n, rn), A.mul_one(Nat.mul(50n, rn))) : T.Le(_, Nat.mul(60n, 1n+rp))
            (%A.mul_comm(rn, 50n) : T.Le(_, Nat.mul(60n, 1n+rp))
              fast)),
          plus_two(An.twice(Any.ticks(w)), An.toiled(w, P.plant(C.SporeF{}, o, 18n), An.dawn(C.SporeF{}, o)), An.toils_all(w, o))))))

def item_from(+g: F.Goal, +t: M.Timing, +l: B.Luck, +m: {C.by_tick(pod(g, t)) == False{} : Bool}, +rn: Nat, +rp: Nat, +fast: T.Le(Nat.mul(rn, An.half(pod(g, t))), Nat.mul(60n, 1n+rp)), h: &o:Bool -> {ready(pod(g, t), o, 0n) == Up.begin(F.recipe(g), dry(g), [], t, l) : G.Live}) -> GL.sure_from(~G.report, R.per_tick(R.Rate{rn, rp}), 1n, [], Up.begin(F.recipe(g), dry(g), [], t, l)):
  match h:
    case (+o, e):
      %e : GL.sure_from(~G.report, R.per_tick(R.Rate{rn, rp}), 1n, [], _)
      item_flow(pod(g, t), o, m, rn, rp, fast)

def work_from(+l: B.Luck, +rn: Nat, +rp: Nat, +fast: T.Le(Nat.mul(rn, 50n), Nat.mul(60n, 1n+rp)), h: &o:Bool -> {ready(pod(F.Spores{}, M.Float{}), o, 0n) == Up.begin(F.recipe(F.Spores{}), dry(F.Spores{}), [], M.Float{}, l) : G.Live}) ->
    GL.sure_from(~(x => GL.work(x)), R.per_tick(GL.times(R.Rate{100n, 0n}, R.Rate{rn, rp})), 1n, [], G.aim(18n, Up.begin(F.recipe(F.Spores{}), dry(F.Spores{}), [], M.Float{}, l))):
  match h:
    case (+o, e):
      %e : GL.sure_from(~(x => GL.work(x)), R.per_tick(GL.times(R.Rate{100n, 0n}, R.Rate{rn, rp})), 1n, [], G.aim(18n, _))
      work_flow(o, rn, rp, fast)

def flows(g: F.Goal, r: R.Rate, +l: B.Luck, +le: R.Le(r, top(g))) -> GL.Steady(F.recipe(g), r, 1n, [], Up.begin(F.recipe(g), dry(g), [], M.Nominal{}, l), Up.begin(F.recipe(g), dry(g), [], M.Float{}, l)):
  match g r:
    case F.Coal{} R.Rate{+rn, +rp}:
      (item_from(F.Coal{}, M.Nominal{}, l, {==}, rn, rp, coal_fast(rn, rp, le), begun(F.Coal{}, M.Nominal{}, l)),
       item_from(F.Coal{}, M.Float{}, l, {==}, rn, rp, coal_fast(rn, rp, le), begun(F.Coal{}, M.Float{}, l)))
    case F.Spores{} R.Rate{+rn, +rp}:
      (item_from(F.Spores{}, M.Nominal{}, l, {==}, rn, rp, spore_fast(rn, rp, le), begun(F.Spores{}, M.Nominal{}, l)),
       (work_from(l, rn, rp, spore_fast(rn, rp, le), begun(F.Spores{}, M.Float{}, l)), Unit{}))

# There is no inlet, so there is no rate to offer.
def none(+g: F.Goal, +r: R.Rate, rs: +List<R.Rate>, +t: +List<G.Tile>, h: Up.Enough([], rs, F.recipe(g), r, t)) -> {[] == rs : +List<R.Rate>}:
  match rs:
    case Nil{}:
      {==}
    case Con{c, more}:
      Empty.absurd({[] == c <> more : +List<R.Rate>}, A.true_false(h))

def both(+g: F.Goal, +r: R.Rate, +rs: +List<R.Rate>, +gs: +List<R.Rate>, +l: B.Luck, +le: R.Le(r, top(g)), +a: {[] == rs : +List<R.Rate>}, +b: {[] == gs : +List<R.Rate>}) ->
    GL.Steady(F.recipe(g), r, 1n, GL.asked(GL.supplied(Up.base_of(dry(g)), gs)), Up.begin(F.recipe(g), dry(g), rs, M.Nominal{}, l), Up.begin(F.recipe(g), dry(g), rs, M.Float{}, l)):
  %a : GL.Steady(F.recipe(g), r, 1n, GL.asked(GL.supplied(Up.base_of(dry(g)), gs)), Up.begin(F.recipe(g), dry(g), _, M.Nominal{}, l), Up.begin(F.recipe(g), dry(g), _, M.Float{}, l))
  %b : GL.Steady(F.recipe(g), r, 1n, GL.asked(GL.supplied(Up.base_of(dry(g)), _)), Up.begin(F.recipe(g), dry(g), [], M.Nominal{}, l), Up.begin(F.recipe(g), dry(g), [], M.Float{}, l))
  flows(g, r, l, le)

# Both prints keep up at every rate up to what the two make, for every order of
# the neighbours. The coal is delivered under both timings, the spores under Nominal
# timing; in floats both cultivators work in every tick. Nothing is left open.
law two_pods:
  for +g: F.Goal
  Up.AnyUp(F.recipe(g), dry(g), top(g))

def two_pods(g):
  +r => +some => +le => +rs => +h => +gs => +q => +fit => +l => both(g, r, rs, gs, l, le, none(g, r, rs, G.tiles_of(Up.base_of(dry(g))), h), none(g, r, gs, G.tiles_of(Up.base_of(dry(g))), q))
