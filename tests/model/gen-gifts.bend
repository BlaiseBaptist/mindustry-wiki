import Base
import ../../model/Final.bend as F
import ../../model/Game.bend as Game
import ../../model/GenBest.bend as Best
import ../../model/GenBlocks.bend as G
import ../../model/GenGiftRecipes.bend as Rs
import ../../model/GenGifts.bend as Gf
import ../../model/GenLaw.bend as L
import ../../model/GenLiquids.bend as W
import ../../model/GenSprings.bend as Sp
import ../../model/GenUp.bend as Up
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R

# GenGifts.bend: a maker that gives a liquid to another one of the print.

def tile(b: G.Block, x: Nat, y: Nat, rot: Game.Rot, links: +List<Game.Link>) -> G.Tile:
  G.Tile{b, x, y, rot, None{}, None{}, links}

def fine(c: Gf.Deal, p: Sp.Print) -> Bool:
  +o = c
  Gf.plumbed(o, Gf.design_of(o, p, 1n), 1n)

# ---- Spore press and coal centrifuge ----

def press(x: Nat, y: Nat) -> G.Tile:
  tile(G.Factory{Rs.spore_press_in_coal_from_spores()}, x, y, Game.East{}, [])

def centrifuge(x: Nat, y: Nat) -> G.Tile:
  tile(G.Factory{Rs.coal_centrifuge_in_coal_from_spores()}, x, y, Game.East{}, [])

# w coal a second from at most s spores.
def coal(w: R.Rate, s: R.Rate) -> Gf.Deal:
  Gf.Deal{W.Order{L.Request{Rs.coal_from_spores(), w, [R.Rate{0n, 0n}, s, R.Rate{0n, 0n}]}, Rs.coal_from_spores_drinks(), [R.Rate{0n, 0n}]}, Rs.coal_from_spores_full(), [], Rs.coal_from_spores_gifts()}

# A press beside a centrifuge that stands at x: 5x3.
def pair(x: Nat, ps: +List<W.Pipes>) -> Sp.Print:
  +u = x
  Sp.Print{Up.Print{15n, 165n, G.Design{G.Layout{5n, 3n, [press(0n, 0n), centrifuge(u, 0n), tile(G.Conveyor{}, 0n, 2n, Game.South{}, []), tile(G.Conveyor{}, 2n+u, 0n, Game.East{}, []),
      tile(G.Node{}, 2n+u, 1n, Game.East{}, [Game.Link{0n, 0n}, Game.Link{u, 0n}])]},
    [G.Inlet{0n, 2n, Game.North{}, 1n, R.Rate{1n, 0n}}], [P.Outlet{2n+u, 0n, Game.East{}}], [Game.Link{2n+u, 1n}]}}, ps, [], [], None{}}

def pair_fine() -> {fine(coal(R.Rate{2n, 0n}, R.Rate{1n, 0n}), pair(2n, [])) == True{} : Bool}:
  {==}

# More than one centrifuge can drink.
def pair_short() -> {fine(coal(R.Rate{21n, 9n}, R.Rate{2n, 0n}), pair(2n, [])) == False{} : Bool}:
  {==}

# A tile between them: nothing gets over. With a conduit it does, but not if that points up, at
# nothing: there the oil runs out.
def apart() -> {fine(coal(R.Rate{2n, 0n}, R.Rate{1n, 0n}), pair(3n, [])) == False{} : Bool}:
  {==}

def bridged() -> {fine(coal(R.Rate{2n, 0n}, R.Rate{1n, 0n}), pair(3n, [W.Laid{W.Conduit{}, 2n, 0n, Game.East{}, None{}}])) == True{} : Bool}:
  {==}

def spills() -> {fine(coal(R.Rate{2n, 0n}, R.Rate{1n, 0n}), pair(3n, [W.Laid{W.Conduit{}, 2n, 0n, Game.North{}, None{}}])) == False{} : Bool}:
  {==}

# A press between three centrifuges: just enough, 18 oil a second for 6 coal.
def star() -> Sp.Print:
  Sp.Print{Up.Print{30n, 348n, G.Design{G.Layout{6n, 5n, [press(2n, 2n), centrifuge(0n, 2n), centrifuge(4n, 2n), centrifuge(2n, 0n), tile(G.Conveyor{}, 2n, 4n, Game.South{}, []),
      tile(G.Conveyor{}, 0n, 1n, Game.South{}, []), tile(G.Conveyor{}, 4n, 1n, Game.South{}, []), tile(G.Conveyor{}, 4n, 0n, Game.South{}, []), tile(G.Conveyor{}, 0n, 0n, Game.South{}, []),
      tile(G.Node{}, 3n, 4n, Game.East{}, [Game.Link{2n, 2n}, Game.Link{0n, 2n}, Game.Link{4n, 2n}, Game.Link{2n, 0n}])]},
    [G.Inlet{2n, 4n, Game.North{}, 1n, R.Rate{3n, 0n}}], [P.Outlet{0n, 0n, Game.South{}}, P.Outlet{4n, 0n, Game.South{}}], [Game.Link{3n, 4n}]}}, [], [], [], None{}}

def star_fine() -> {fine(coal(R.Rate{6n, 0n}, R.Rate{3n, 0n}), star()) == True{} : Bool}:
  {==}

# ---- Several that give ----

# Only the machines and pipes: plumbed doesn't look at belts. Presses at 0 and y, centrifuges beside them.
def two(y: Nat, ps: +List<W.Pipes>) -> Sp.Print:
  +v = y
  Sp.Print{Up.Print{0n, 0n, G.Design{G.Layout{0n, 0n, [press(0n, 0n), centrifuge(2n, 0n), press(0n, v), centrifuge(2n, v), tile(G.Node{}, 4n, 0n, Game.East{}, [])]}, [], [], []}}, ps, [], [], None{}}

# Two pairs that don't touch, for 4 coal, which is all they can: refused, since one press may have the
# spores for 3 coal, and only one centrifuge to drink the oil.
def two_apart() -> {fine(coal(R.Rate{4n, 0n}, R.Rate{2n, 0n}), two(3n, [])) == False{} : Bool}:
  {==}

# For 2 coal one centrifuge is enough, whoever works.
def two_slow() -> {fine(coal(R.Rate{2n, 0n}, R.Rate{2n, 0n}), two(3n, [])) == True{} : Bool}:
  {==}

# A liquid router between the pairs joins all four.
def two_joined() -> {fine(coal(R.Rate{4n, 0n}, R.Rate{2n, 0n}), two(3n, [W.Laid{W.Hub{}, 1n, 2n, Game.East{}, None{}}, W.Laid{W.Hub{}, 2n, 2n, Game.East{}, None{}}])) == True{} : Bool}:
  {==}

# ---- Melter and separators ----
# A separator isn't in GenBlocks: it draws what it makes at random. Its law is
# another one, but for the pipes only its place and name count. A craft uses 7/3 slag.

def separator() -> G.Maker:
  G.Maker{12n, 2n, 55n, True{}, 35n, 30678338, 1073741824, 10n, 3n, [0n, 0n], 1n, 0n}

def melter() -> G.Maker:
  G.Maker{11n, 1n, 110n, True{}, 10n, 53687092, 536870912, 10n, 3n, [1n, 0n], 1n, 0n}

# w crafts a second of all separators. A craft of the melter gives 2 slag, so 7/6 of them.
def draws(w: R.Rate) -> Gf.Deal:
  Gf.Deal{W.Order{L.Request{G.Recipe{[8n, 16n], 1n, 1n, G.Grain{30n, 10n, 3n}, [separator(), melter()], [R.Rate{7n, 5n}, R.Rate{0n, 0n}], []}, w, [R.Rate{6n, 0n}]},
    [W.Drink{1n, R.Rate{7n, 2n}, [12n]}], [R.Rate{0n, 0n}]}, [R.Rate{4n, 0n}], [], [Gf.Gift{1n, 11n, R.Rate{12n, 0n}, R.Rate{2n, 0n}, R.Rate{7n, 5n}}]}

# A melter that touches three separators, or only two if the third is at x = 4.
def melting(x: Nat) -> Sp.Print:
  Sp.Print{Up.Print{0n, 0n, G.Design{G.Layout{0n, 0n, [tile(G.Factory{melter()}, 2n, 2n, Game.East{}, []), tile(G.Factory{separator()}, 0n, 2n, Game.East{}, []),
    tile(G.Factory{separator()}, x, 2n, Game.East{}, []), tile(G.Factory{separator()}, 2n, 0n, Game.East{}, [])]}, [], [], []}}, [], [], [], None{}}

# 36/7 crafts a second: three separators at full speed, and the melter too.
def melting_fine() -> {fine(draws(R.Rate{36n, 6n}), melting(3n)) == True{} : Bool}:
  {==}

def melting_far() -> {fine(draws(R.Rate{36n, 6n}), melting(4n)) == False{} : Bool}:
  {==}

# A gift that promises less than is drunk: 1 craft of the melter instead of 7/6.
def too_few() -> {Gf.covered([Gf.Gift{1n, 11n, R.Rate{12n, 0n}, R.Rate{2n, 0n}, R.Rate{1n, 0n}}], 1n, R.Rate{7n, 2n}) == False{} : Bool}:
  {==}

# ---- Oil and water in one print ----

# Extractor, cultivator, press and centrifuge in a row. The extractor's water reaches the
# cultivator only, the oil only the centrifuge. 6.6 water: 0.22 spores, 0.44 coal.
def chain(x: Nat, ps: +List<W.Pipes>) -> Sp.Print:
  +u = x
  Sp.Print{Up.Print{0n, 0n, G.Design{G.Layout{0n, 0n, [tile(G.Factory{Rs.cultivator_in_coal_from_water()}, 2n, 0n, Game.East{}, []), tile(G.Factory{Rs.spore_press_in_coal_from_water()}, 4n, 0n, Game.East{}, []),
      tile(G.Factory{Rs.coal_centrifuge_in_coal_from_water()}, u, 0n, Game.East{}, []), tile(G.Node{}, 4n, 2n, Game.East{}, [Game.Link{0n, 0n}, Game.Link{2n, 0n}, Game.Link{4n, 0n}, Game.Link{u, 0n}])]},
    [], [], [Game.Link{4n, 2n}]}}, ps, [], [Sp.Spring{Sp.Extractor{}, 0n, 0n, 0n}], None{}}

def wet_coal(w: R.Rate) -> Gf.Deal:
  Gf.Deal{W.Order{L.Request{Rs.coal_from_water(), w, []}, Rs.coal_from_water_drinks(), [R.Rate{0n, 0n}, R.Rate{0n, 0n}]}, Rs.coal_from_water_full(), [], Rs.coal_from_water_gifts()}

def chain_fine() -> {fine(wet_coal(R.Rate{44n, 99n}), chain(6n, [])) == True{} : Bool}:
  {==}

def chain_short() -> {fine(wet_coal(R.Rate{45n, 99n}), chain(6n, [])) == False{} : Bool}:
  {==}

# A row of routers above all of them would carry water and oil.
def chain_mixes() -> {fine(wet_coal(R.Rate{44n, 99n}), chain(6n, [W.Laid{W.Hub{}, 1n, 2n, Game.East{}, None{}}, W.Laid{W.Hub{}, 2n, 2n, Game.East{}, None{}}, W.Laid{W.Hub{}, 3n, 2n, Game.East{}, None{}},
    W.Laid{W.Hub{}, 3n, 3n, Game.East{}, None{}}, W.Laid{W.Hub{}, 4n, 3n, Game.East{}, None{}}, W.Laid{W.Hub{}, 5n, 3n, Game.East{}, None{}}, W.Laid{W.Hub{}, 5n, 2n, Game.East{}, None{}}])) == False{} : Bool}:
  {==}

# ---- The laws, used ----

# 2 coal a second from a press and a centrifuge. Open: that the items keep up, that the press does its
# crafts, and a floor.
def pair_best(claim: Up.AnyUp(Rs.coal_from_spores(), Sp.dry_print(pair(2n, [])), R.Rate{2n, 0n}), gives: Gf.AnyGive(Rs.coal_from_spores_gifts(), Rs.coal_from_spores(), Sp.dry_print(pair(2n, [])), R.Rate{2n, 0n}),
  floor: Gf.Floor(coal(R.Rate{2n, 0n}, R.Rate{1n, 0n}), F.Plan{15n, 1n})) ->
    Gf.Best(coal(R.Rate{2n, 0n}, R.Rate{1n, 0n}), Gf.design_of(coal(R.Rate{2n, 0n}, R.Rate{1n, 0n}), pair(2n, []), 1n), 1n):
  Gf.best_print(pair(2n, []), R.Rate{2n, 0n}, coal(R.Rate{2n, 0n}, R.Rate{1n, 0n}), 1n, {==}, {==},
    Gf.copies_work(pair(2n, []), R.Rate{2n, 0n}, coal(R.Rate{2n, 0n}, R.Rate{1n, 0n}), ({==}, ({==}, ({==}, {==}))), r => {==}, r => {==}, claim, gives, 1n, {==}, {==}, {==}, {==}),
    F.Plan{15n, 1n}, {==}, floor)

# Gf.floor is a template: the kernel checks it only where it is used, as here.
def room(k: Nat) -> Nat:
  Nat.add(4n, Nat.mul(k, 4n))

def room_least(m: Nat) -> Sp.Yes(Nat.is_le(room(1n), room(1n+m))):
  match m:
    case 0n:
      {==}
    case 1n+k:
      {==}

def limit_used(+one: R.Rate, +some: Up.positive(one), o: W.Order, +fs: +List<R.Rate>, +gs: +List<Nat>, +hs: +List<Gf.Gift>, want: Up.positive(L.wanted_of(W.request_of(o))),
  size: Gf.Size(L.recipe_of(W.request_of(o)), W.drinks_of(o), fs, gs, hs, one, room)) -> Gf.Floor(Gf.Deal{o, fs, gs, hs}, F.lowest(~room, Best.makers_for(L.wanted_of(W.request_of(o)), one))):
  Gf.floor(~room, ~room_least, one, some, o, fs, gs, hs, want, size)
