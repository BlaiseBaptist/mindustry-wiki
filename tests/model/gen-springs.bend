import Base
import ../../model/Final.bend as F
import ../../model/Game.bend as Game
import ../../model/GenBest.bend as Best
import ../../model/GenBlocks.bend as G
import ../../model/GenCopies.bend as C
import ../../model/GenLaw.bend as L
import ../../model/GenLiquids.bend as W
import ../../model/GenPour.bend as Po
import ../../model/GenSprings.bend as Sp
import ../../model/GenUp.bend as Up
import ../../model/GenWetRecipes.bend as Rs
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R

# GenSprings.bend: prints with water of their own.

def tile(b: G.Block, x: Nat, y: Nat, rot: Game.Rot, links: +List<Game.Link>) -> G.Tile:
  G.Tile{b, x, y, rot, None{}, None{}, links}

def spring(k: Sp.Pump, x: Nat, y: Nat) -> Sp.Spring:
  Sp.Spring{k, x, y, 0n}

# ---- A cultivator, a belt and a node, with these springs ----

def spores(x: Nat, y: Nat, a: Nat, b: Nat, out: Game.Rot, links: +List<Game.Link>, ss: +List<Sp.Spring>) -> Sp.Print:
  +u = x
  +v = y
  +p = a
  +q = b
  +dir = out
  Sp.Print{Up.Print{0n, 0n, G.Design{G.Layout{0n, 0n, [tile(G.Factory{Rs.cultivator()}, u, v, Game.East{}, []),
      tile(G.Conveyor{}, p, q, dir, []), tile(G.Node{}, 1n+p, q, Game.East{}, links)]},
    [], [P.Outlet{p, q, dir}], [Game.Link{1n+p, q}]}}, [], [], ss, None{}}

# w spores a second, and no water from outside. A cultivator uses 18 a second.
# ground: whether pumps have water to stand on.
def ask(w: R.Rate, ground: +List<Nat>) -> Sp.Call:
  Sp.Call{W.Order{L.Request{Rs.spores(), w, [R.Rate{0n, 0n}]}, Rs.spores_drinks(), [R.Rate{0n, 0n}]}, [R.Rate{18n, 0n}], ground, False{}}

def fine(c: Sp.Call, p: Sp.Print) -> Bool:
  +o = c
  Sp.plumbed(o, Sp.design_of(o, p, 1n), 1n)

# One extractor, 6.6 a second, in 2x5 on its side: enough for 0.22 spores.
def one() -> Sp.Print:
  Sp.Print{Up.Print{10n, 69n, G.Design{G.Layout{5n, 2n, [tile(G.Factory{Rs.cultivator()}, 2n, 0n, Game.East{}, []),
      tile(G.Conveyor{}, 4n, 0n, Game.East{}, []), tile(G.Node{}, 4n, 1n, Game.East{}, [Game.Link{2n, 0n}, Game.Link{0n, 0n}])]},
    [], [P.Outlet{4n, 0n, Game.East{}}], [Game.Link{4n, 1n}]}}, [], [], [spring(Sp.Extractor{}, 0n, 0n)], None{}}

def one_fine() -> {fine(ask(R.Rate{11n, 49n}, []), one()) == True{} : Bool}:
  {==}

def one_short() -> {fine(ask(R.Rate{23n, 99n}, []), one()) == False{} : Bool}:
  {==}

def one_size() -> {(Sp.print_area(one()), Sp.cost(Sp.bare(one()))) == (10n, 189n) : Nat & Nat}:
  {==}

# Three extractors around it, 19.8 a second: enough for 0.6, all it can make.
def three_with(ss: +List<Sp.Spring>) -> Sp.Print:
  spores(2n, 1n, 2n, 0n, Game.South{}, [Game.Link{2n, 1n}, Game.Link{0n, 0n}, Game.Link{0n, 2n}, Game.Link{4n, 1n}], ss)

def three() -> Sp.Print:
  three_with([spring(Sp.Extractor{}, 0n, 0n), spring(Sp.Extractor{}, 0n, 2n), spring(Sp.Extractor{}, 4n, 1n)])

def three_fine() -> {fine(ask(R.Rate{3n, 4n}, []), three()) == True{} : Bool}:
  {==}

# The third one moved away by a tile: its water gets nowhere.
def apart() -> {fine(ask(R.Rate{3n, 4n}, []), three_with([spring(Sp.Extractor{}, 0n, 0n), spring(Sp.Extractor{}, 0n, 2n), spring(Sp.Extractor{}, 5n, 1n)])) == False{} : Bool}:
  {==}

# On the belt.
def crowded() -> {fine(ask(R.Rate{3n, 4n}, []), three_with([spring(Sp.Extractor{}, 0n, 0n), spring(Sp.Extractor{}, 0n, 2n), spring(Sp.Extractor{}, 4n, 1n), spring(Sp.Mechanical{}, 2n, 0n)])) == False{} : Bool}:
  {==}

# The extractor above the cultivator isn't linked: no power.
def dark() -> {fine(ask(R.Rate{3n, 4n}, []), three_with([spring(Sp.Extractor{}, 0n, 0n), spring(Sp.Extractor{}, 0n, 2n), spring(Sp.Extractor{}, 2n, 3n)])) == False{} : Bool}:
  {==}

# Three mechanical pumps, 21 a second, if there is water to stand on.
def pumped() -> Sp.Print:
  three_with([spring(Sp.Mechanical{}, 1n, 1n), spring(Sp.Mechanical{}, 1n, 2n), spring(Sp.Mechanical{}, 4n, 1n)])

def pumped_fine() -> {fine(ask(R.Rate{3n, 4n}, [0n]), pumped()) == True{} : Bool}:
  {==}

def pumped_dry() -> {fine(ask(R.Rate{3n, 4n}, []), pumped()) == False{} : Bool}:
  {==}

# A rotary pump two tiles away, 48 a second, through a conduit.
def far(rot: Game.Rot) -> Sp.Print:
  Sp.Print{Up.Print{0n, 0n, G.Design{G.Layout{7n, 3n, [tile(G.Factory{Rs.cultivator()}, 2n, 1n, Game.East{}, []),
      tile(G.Conveyor{}, 2n, 0n, Game.South{}, []), tile(G.Node{}, 3n, 0n, Game.East{}, [Game.Link{2n, 1n}, Game.Link{5n, 1n}])]},
    [], [P.Outlet{2n, 0n, Game.South{}}], [Game.Link{3n, 0n}]}}, [W.Laid{W.Conduit{}, 4n, 1n, rot, None{}}], [], [spring(Sp.Rotary{}, 5n, 1n)], None{}}

def far_fine() -> {fine(ask(R.Rate{3n, 4n}, [0n]), far(Game.West{})) == True{} : Bool}:
  {==}

# The conduit points down, at the empty tile: the water pours on the ground.
def far_spills() -> {fine(ask(R.Rate{3n, 4n}, [0n]), far(Game.South{})) == False{} : Bool}:
  {==}

# ---- Cryofluid: a mixer between two extractors ----

# drain: where the conduit above the mixer stands, at 2, 3 or 3, 3.
def cryo(drain: Nat) -> Sp.Print:
  +x = drain
  Sp.Print{Up.Print{16n, 175n, G.Design{G.Layout{4n, 4n, [tile(G.Factory{Rs.cryofluid_mixer()}, 2n, 1n, Game.East{}, []),
      tile(G.Conveyor{}, 2n, 0n, Game.North{}, []), tile(G.Node{}, 3n, 0n, Game.East{}, [Game.Link{2n, 1n}, Game.Link{0n, 0n}, Game.Link{0n, 2n}])]},
    [G.Inlet{2n, 0n, Game.South{}, 0n, R.Rate{1n, 1n}}], [], [Game.Link{3n, 0n}]}},
    [W.Laid{W.Conduit{}, x, 3n, Game.North{}, None{}}], [], [spring(Sp.Extractor{}, 0n, 0n), spring(Sp.Extractor{}, 0n, 2n)], Some{P.Outlet{x, 3n, Game.North{}}}}

def cryo_order() -> W.Order:
  W.Order{L.Request{Rs.cryofluid(), R.Rate{12n, 0n}, [R.Rate{1n, 1n}, R.Rate{0n, 0n}]}, Rs.cryofluid_drinks(), [R.Rate{0n, 0n}]}

def cryo_ask() -> Sp.Call:
  Sp.Call{cryo_order(), [R.Rate{12n, 0n}], [], True{}}

def cryo_fine() -> {fine(cryo_ask(), cryo(3n)) == True{} : Bool}:
  {==}

# At 2, 3 the conduit touches an extractor, so it would carry water too.
def cryo_mixes() -> {fine(cryo_ask(), cryo(2n)) == False{} : Bool}:
  {==}

# ---- The laws, used ----

def spores_order() -> W.Order:
  W.Order{L.Request{Rs.spores(), R.Rate{1n, 4n}, [R.Rate{0n, 0n}]}, Rs.spores_drinks(), [R.Rate{0n, 0n}]}

# 0.2 spores a second from the print with one extractor. Open: that its item part
# keeps up, and a limit for prints with springs.
def spores_best(claim: Up.AnyUp(Rs.spores(), Sp.dry_print(one()), R.Rate{11n, 49n}), floor: Sp.Floor(ask(R.Rate{1n, 4n}, []), F.Plan{10n, 1n})) ->
    Sp.Best(ask(R.Rate{1n, 4n}, []), Sp.design_of(ask(R.Rate{1n, 4n}, []), one(), 1n), 1n):
  Sp.best_print(one(), R.Rate{11n, 49n}, ask(R.Rate{1n, 4n}, []), 1n, {==}, {==},
    Sp.copies_work(one(), R.Rate{11n, 49n}, spores_order(), [R.Rate{18n, 0n}], [], ({==}, ({==}, ({==}, {==}))), r => {==}, r => {==}, claim, 1n, {==}, {==}, {==}, {==}),
    F.Plan{10n, 1n}, {==}, floor)

def cryo_best(claim: Po.AnyPour(Rs.cryofluid(), Sp.dry_print(cryo(3n)), R.Rate{12n, 0n}), floor: Sp.Floor(cryo_ask(), F.Plan{16n, 1n})) ->
    Sp.Best(cryo_ask(), Sp.design_of(cryo_ask(), cryo(3n), 1n), 1n):
  Sp.best_print(cryo(3n), R.Rate{12n, 0n}, cryo_ask(), 1n, {==}, {==},
    Sp.pour_copies_work(cryo(3n), R.Rate{12n, 0n}, cryo_order(), [R.Rate{12n, 0n}], [], ({==}, ({==}, ({==}, {==}))), r => {==}, r => {==}, claim, 1n, {==}, {==}, {==}, {==}, {==}),
    F.Plan{16n, 1n}, {==}, floor)

# Sp.floor is a template: the kernel checks it only where it is used, as here.
def room(k: Nat) -> Nat:
  Nat.add(4n, Nat.mul(k, 4n))

def room_least(m: Nat) -> Sp.Yes(Nat.is_le(room(1n), room(1n+m))):
  match m:
    case 0n:
      {==}
    case 1n+k:
      {==}

def limit_used(+one: R.Rate, +some: Up.positive(one), o: W.Order, +fs: +List<R.Rate>, +gs: +List<Nat>, +j: Bool, want: Up.positive(L.wanted_of(W.request_of(o))),
  size: Sp.Size(L.recipe_of(W.request_of(o)), W.drinks_of(o), fs, gs, j, one, room)) -> Sp.Floor(Sp.Call{o, fs, gs, j}, F.lowest(~room, Best.makers_for(L.wanted_of(W.request_of(o)), one))):
  Sp.floor(~room, ~room_least, one, some, o, fs, gs, j, want, size)
