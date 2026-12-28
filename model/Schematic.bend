import Base
import ./Arith.bend as A
import ./Bytes.bend as Y
import ./Game.bend as Game

# The uncompressed body of a .msch file, after "msch", the version byte and
# zlib. `read_print` follows Schematics.read, TypeIO.readObject and Point2 of
# Mindustry v160.8 and v160.9 and keeps the file's signed coordinates. `settle`
# makes a Game.Layout of them, and `body` does both. `write` is one legal
# encoding of a layout.
#
# Game.Layout has no negative coordinates, so `settle` moves everything by the
# least shift that leaves none. That is the same print: Schematics.toPlans puts
# a tile at t.x + cursor - width / 2, a footprint starts at a fixed offset from
# its tile, and PowerNode adds a link's offset to the node's own tile. A shift,
# and the header too, only change which tile is under the cursor.
#
# Rejected although the game loads it: a node whose config is an absolute world
# position (types 1 and 12). What it links to depends on where it is placed.
#
# Accepted although the game rejects them: names and strings that are not
# modified UTF-8, a broken contentMap tag, and content or LAccess ids that do
# not exist. This admits no new layout: by `body_canonical` every decoded
# layout also comes from a file `write_print` makes.

# Sequencing
# ----------

def then(-T: Data, -R: Data, r: Y.Read(T), f: @+v:T -> @+rest:+List<U32> -> Y.Read(R)) -> Y.Read(R):
  match r:
    case None{}:
      None{}
    case Some{(+v, +rest)}:
      f(v, rest)

# A property of whatever was read.
def Holds(-T: Data, p: T -> Type, r: Y.Read(T)) -> Type:
  match r:
    case None{}:
      Unit
    case Some{(v, rest)}:
      p(v)

def then_holds(-T: Data, -R: Data, -p: T -> Type, -q: R -> Type, r: Y.Read(T),
  -f: @+v:T -> @+rest:+List<U32> -> Y.Read(R), x: Holds(T, p, r),
  k: @+v:T -> @+rest:+List<U32> -> p(v) -> Holds(R, q, f(v, rest))) ->
    Holds(R, q, then(T, R, r, f)):
  match r:
    case None{}:
      Unit{}
    case Some{(+v, +rest)}:
      k(v, rest, x)

def exact_holds(-T: Data, -ok: T -> Type, -w: T -> +List<U32>, -input: +List<U32>,
  r: Y.Read(T), x: Y.exact(T, ok, w, input, r)) -> Holds(T, ok, r):
  match r:
    case None{}:
      Unit{}
    case Some{(+v, rest)}:
      (good, e) = x
      good

def any(-T: Data) -> T -> Type:
  v => Unit

def any_holds(-T: Data, r: Y.Read(T)) -> Holds(T, any(T), r):
  match r:
    case None{}:
      Unit{}
    case Some{(v, rest)}:
      Unit{}

def keep(-T: Data, ok: Bool, v: T, rest: +List<U32>) -> Y.Read(T):
  match ok:
    case False{}:
      None{}
    case True{}:
      Some{(v, rest)}

def pack(-T: Data, m: Maybe<&2, T>, rest: +List<U32>) -> Y.Read(T):
  match m:
    case None{}:
      None{}
    case Some{v}:
      Some{(v, rest)}

# Drops n raw bytes.
def skipped(+xs: +List<U32>, +rest: +List<U32>) -> Y.Read(Unit):
  Some{(Unit{}, rest)}

def skip(n: Nat, input: +List<U32>) -> Y.Read(Unit):
  then(+List<U32>, Unit, Y.read_block(n, input), skipped)

# Block names
# -----------

type Entry is Data:
  Ours{block: Game.Block}
  Ignored{}
  Other{}

def spells(name: String, bytes: +List<U32>) -> Bool:
  match name bytes:
    case SNil{} Nil{}:
      True{}
    case SNil{} h <> t:
      False{}
    case SCon{c, s} Nil{}:
      False{}
    case SCon{Chr{c}, s} h <> t:
      Bool.and(Y.same(c, h), spells(s, t))

def spells_any(names: +List<String>, +bytes: +List<U32>) -> Bool:
  match names:
    case Nil{}:
      False{}
    case n <> t:
      Bool.or(spells(n, bytes), spells_any(t, bytes))

# Trusted game data: every vanilla block of v160.8 and v160.9 except our four
# and those the reader turns into air, plus the old names of these blocks in
# SaveFileReader.fallback and modContentNameMap. No old name means one of ours.
# The game drops tiles of any other name, as it does for "air" and the legacy
# blocks, so a name missing here would hide a real block.
def others() -> +List<String>:
  ["additive-reconstructor", "advanced-launch-pad", "afflict", "air-factory", "alloy-smelter",
   "arc", "arkycite-floor", "arkyic-boulder", "arkyic-stone", "arkyic-vent", "arkyic-wall",
   "armored-conveyor", "armored-duct", "atmospheric-concentrator", "basalt", "basalt-boulder",
   "basalt-vent", "basic-assembler-module", "battery", "battery-large", "beam-link", "beam-node",
   "beam-tower", "beryllic-boulder", "beryllic-stone", "beryllic-stone-wall", "beryllium-wall",
   "beryllium-wall-large", "blast-door", "blast-drill", "blast-mixer", "block-forge",
   "block-loader", "block-unloader", "bluemat", "boulder", "breach", "bridge-conduit",
   "bridge-conveyor", "build-tower", "build1", "build10", "build11", "build12", "build13",
   "build14", "build15", "build16", "build2", "build3", "build4", "build5", "build6", "build7",
   "build8", "build9", "canvas", "carbide-crucible", "carbide-wall", "carbide-wall-large",
   "carbon-boulder", "carbon-stone", "carbon-vent", "carbon-wall", "char", "character-overlay",
   "character-overlay-white", "chemical-combustion-chamber", "cliff", "cliff-crusher", "cliffs",
   "coal-centrifuge", "colored-floor", "colored-wall", "combustion-generator", "conduit",
   "constructor", "container", "copper-wall", "copper-wall-large", "core-acropolis",
   "core-bastion", "core-citadel", "core-foundation", "core-nucleus", "core-shard", "core-zone",
   "crater-stone", "craters", "cryofluid-mixer", "cryofluidmixer", "crystal-blocks",
   "crystal-cluster", "crystal-floor", "crystal-orbs", "crystalline-boulder", "crystalline-stone",
   "crystalline-stone-wall", "crystalline-vent", "cultivator", "cyanogen-synthesizer", "cyclone",
   "dacite", "dacite-boulder", "dacite-wall", "dark-metal", "dark-panel-1", "dark-panel-2",
   "dark-panel-3", "dark-panel-4", "dark-panel-5", "dark-panel-6", "darksand",
   "darksand-tainted-water", "darksand-water", "deconstructor", "deep-tainted-water",
   "deep-water", "deepwater", "dense-red-stone", "differential-generator", "diffuse", "diode",
   "dirt", "dirt-wall", "dirtwall", "disassembler", "disperse", "distributor", "door",
   "door-large", "duct", "duct-bridge", "duct-router", "duct-unloader", "dune-wall", "dunerocks",
   "duo", "electric-heater", "electrolyzer", "empty", "eruption-drill",
   "exponential-reconstructor", "fabricator", "ferric-boulder", "ferric-craters", "ferric-stone",
   "ferric-stone-wall", "flux-reactor", "force-projector", "foreshadow", "fuse", "graphite-press",
   "graphitic-wall", "grass", "ground-factory", "hail", "heat-reactor", "heat-redirector",
   "heat-router", "heat-source", "holostone", "holostone-wall", "hotrock", "hyper-processor",
   "ice", "ice-snow", "ice-wall", "icerocks", "ignarock", "illuminator", "impact-drill",
   "impact-reactor", "impulse-pump", "incinerator", "interplanetary-accelerator",
   "inverted-sorter", "item-source", "item-void", "junction", "kiln", "lancer", "landing-pad",
   "large-canvas", "large-cliff-crusher", "large-constructor", "large-logic-display",
   "large-payload-mass-driver", "large-plasma-bore", "large-shield-projector", "laser-drill",
   "launch-pad", "liquid-container", "liquid-junction", "liquid-router", "liquid-source",
   "liquid-tank", "liquid-void", "logic-display", "logic-processor", "lustre", "magmarock",
   "malign", "mass-conveyor", "mass-driver", "mech-assembler", "mech-fabricator",
   "mech-refabricator", "mechanical-drill", "mechanical-pump", "meltdown", "melter",
   "memory-bank", "memory-cell", "mend-projector", "mender", "message", "metal-floor",
   "metal-floor-2", "metal-floor-3", "metal-floor-4", "metal-floor-5", "metal-floor-damaged",
   "metal-tiles-1", "metal-tiles-10", "metal-tiles-11", "metal-tiles-12", "metal-tiles-13",
   "metal-tiles-2", "metal-tiles-3", "metal-tiles-4", "metal-tiles-5", "metal-tiles-6",
   "metal-tiles-7", "metal-tiles-8", "metal-tiles-9", "metal-wall-1", "metal-wall-2",
   "metal-wall-3", "micro-processor", "molten-slag", "moss", "mud", "multi-press",
   "multiplicative-reconstructor", "naval-factory", "neoplasia-reactor", "oil-extractor",
   "ore-beryllium", "ore-coal", "ore-copper", "ore-crystal-thorium", "ore-lead", "ore-scrap",
   "ore-thorium", "ore-titanium", "ore-tungsten", "ore-wall-beryllium", "ore-wall-graphite",
   "ore-wall-thorium", "ore-wall-tungsten", "overdrive-dome", "overdrive-projector",
   "overflow-duct", "overflow-gate", "oxidation-chamber", "parallax", "payload-conveyor",
   "payload-loader", "payload-mass-driver", "payload-router", "payload-source",
   "payload-unloader", "payload-void", "pebbles", "phase-conduit", "phase-conveyor",
   "phase-heater", "phase-synthesizer", "phase-wall", "phase-wall-large", "phase-weaver", "pine",
   "plasma-bore", "plastanium-compressor", "plastanium-conveyor", "plastanium-wall",
   "plastanium-wall-large", "plated-conduit", "pneumatic-drill", "pooled-cryofluid",
   "power-node-large", "power-source", "power-void", "prime-refabricator", "pulse-conduit",
   "pulverizer", "pur-bush", "pyratite-mixer", "pyrolysis-generator", "radar", "red-diamond-wall",
   "red-ice", "red-ice-boulder", "red-ice-wall", "red-stone", "red-stone-boulder",
   "red-stone-vent", "red-stone-wall", "redmat", "redweed", "regen-projector", "regolith",
   "regolith-wall", "reinforced-bridge-conduit", "reinforced-conduit", "reinforced-container",
   "reinforced-liquid-container", "reinforced-liquid-junction", "reinforced-liquid-router",
   "reinforced-liquid-tank", "reinforced-message", "reinforced-payload-conveyor",
   "reinforced-payload-router", "reinforced-pump", "reinforced-surge-wall",
   "reinforced-surge-wall-large", "reinforced-vault", "remove-ore", "remove-wall", "repair-point",
   "repair-turret", "rhyolite", "rhyolite-boulder", "rhyolite-crater", "rhyolite-vent",
   "rhyolite-wall", "ripple", "rock", "rocks", "rotary-pump", "rough-rhyolite", "router",
   "rtg-generator", "rune-overlay", "rune-overlay-crux", "salt", "salt-wall", "saltrocks",
   "salvo", "sand", "sand-boulder", "sand-floor", "sand-wall", "sand-water", "sandrocks",
   "scathe", "scatter", "scorch", "scrap-wall", "scrap-wall-gigantic", "scrap-wall-huge",
   "scrap-wall-large", "segment", "separator", "shale", "shale-boulder", "shale-wall",
   "shalerocks", "shallow-water", "shield-projector", "shielded-wall", "ship-assembler",
   "ship-fabricator", "ship-refabricator", "shock-mine", "shockwave-tower", "shrubs",
   "silicon-arc-furnace", "silicon-crucible", "slag", "slag-centrifuge", "slag-heater",
   "slag-incinerator", "small-deconstructor", "small-heat-redirector", "smite", "snow",
   "snow-boulder", "snow-pine", "snow-wall", "snowrock", "snowrocks", "solar-panel",
   "solar-panel-large", "sorter", "space", "spawn", "spectre", "spore-cluster", "spore-moss",
   "spore-pine", "spore-press", "spore-wall", "sporerocks", "steam-generator", "steam-vent",
   "stone", "stone-vent", "stone-wall", "sublimate", "surge-conveyor", "surge-crucible",
   "surge-router", "surge-smelter", "surge-tower", "surge-wall", "surge-wall-large", "swarmer",
   "switch", "tainted-water", "tank-assembler", "tank-fabricator", "tank-refabricator", "tar",
   "target-dummy", "tendrils", "tetrative-reconstructor", "thermal-generator", "thermal-pump",
   "thorium-reactor", "thorium-wall", "thorium-wall-large", "thruster", "tile-logic-display",
   "titan", "titanium-wall", "titanium-wall-large", "tsunami", "tungsten-wall",
   "tungsten-wall-large", "turbine-condenser", "turbine-generator", "underflow-duct",
   "underflow-gate", "unit-cargo-loader", "unit-cargo-unload-point", "unit-repair-tower",
   "unloader", "vault", "vent-condenser", "vibrant-crystal-cluster", "water", "water-extractor",
   "wave", "white-tree", "white-tree-dead", "world-cell", "world-message", "world-processor",
   "world-switch", "yellow-stone", "yellow-stone-boulder", "yellow-stone-plates",
   "yellow-stone-vent", "yellow-stone-wall", "yellowcoral"]

def not_ours(real: Bool) -> Entry:
  match real:
    case False{}:
      Ignored{}
    case True{}:
      Other{}

def pick(yes: Bool, b: Game.Block, k: Entry) -> Entry:
  match yes:
    case False{}:
      k
    case True{}:
      Ours{b}

def kind(+name: +List<U32>) -> Entry:
  pick(spells("silicon-smelter", name), Game.Smelter{},
    pick(spells("conveyor", name), Game.Conveyor{},
      pick(spells("titanium-conveyor", name), Game.Titanium{},
        pick(spells("power-node", name), Game.Node{},
          not_ours(spells_any(others(), name))))))

def put_kind(k: Entry, r: Y.Read(+List<Entry>)) -> Y.Read(+List<Entry>):
  match r:
    case None{}:
      None{}
    case Some{(ks, rest)}:
      Some{(k <> ks, rest)}

def read_names(+n: Nat, +input: +List<U32>) -> Y.Read(+List<Entry>):
  match n:
    case 0n:
      Some{(Nil{}, input)}
    case 1n+p:
      then(+List<U32>, +List<Entry>, Y.read_utf(input),
        +name => +rest => put_kind(kind(name), read_names(p, rest)))

def read_table(input: +List<U32>) -> Y.Read(+List<Entry>):
  then(Nat, +List<Entry>, Y.read_nat(1n, input), read_names)

def kind_at(table: +List<Entry>, i: Nat) -> Maybe<&2, Entry>:
  match table:
    case Nil{}:
      None{}
    case k <> t:
      match i:
        case 0n:
          Some{k}
        case 1n+p:
          kind_at(t, p)

# The index is a signed byte: 128 and up are negative, so they name nothing.
def signed_index(ok: Bool, k: Maybe<&2, Entry>) -> Maybe<&2, Entry>:
  match ok:
    case False{}:
      None{}
    case True{}:
      k

def lookup(table: +List<Entry>, +i: Nat) -> Maybe<&2, Entry>:
  signed_index(Y.fit(7n, i), kind_at(table, i))

# Config objects
# --------------

# Points{} is a Point2[]. World{} is an Integer or a Building, which a node
# takes as an absolute world position. A node ignores every other type, and
# the other three blocks ignore all of them.
type Config is Data:
  Plain{}
  World{}
  Points{at: +List<Y.Two<Y.Signed>>}

# Payloads by type byte. Counts are shorts or ints of at most max elements.
type Shape is Data:
  Fixed{n: Nat}
  Place{}
  Content{}
  Words{}
  Ints{}
  Shorts{max: Nat, unit: Nat}
  Longs{max: Nat, unit: Nat}
  Pairs{}
  Objects{}
  Bad{}

def shape(t: Nat) -> Shape:
  match t:
    case 0n:
      Fixed{0n}
    case 1n:
      Place{}
    case 2n:
      Fixed{8n}
    case 3n:
      Fixed{4n}
    case 4n:
      Words{}
    case 5n:
      Content{}
    case 6n:
      Shorts{200n, 4n}
    case 7n:
      Fixed{8n}
    case 8n:
      Pairs{}
    case 9n:
      Content{}
    case 10n:
      Fixed{1n}
    case 11n:
      Fixed{8n}
    case 12n:
      Place{}
    case 13n:
      Fixed{2n}
    case 14n:
      Longs{40000n, 1n}
    case 15n:
      Fixed{1n}
    case 16n:
      Longs{200n, 1n}
    case 17n:
      Fixed{4n}
    case 18n:
      Shorts{200n, 8n}
    case 19n:
      Fixed{8n}
    case 20n:
      Fixed{1n}
    case 21n:
      Ints{}
    case 22n:
      Objects{}
    case 23n:
      Fixed{2n}
    case o:
      Bad{}

# An int that must be small: its high half is 0. Negative ints fail here.
def small_int(+t: Y.Two<Nat>, +rest: +List<U32>) -> Y.Read(Nat):
  match t:
    case Y.Two{hi, lo}:
      match hi:
        case 0n:
          Some{(lo, rest)}
        case 1n+p:
          None{}

def read_int(input: +List<U32>) -> Y.Read(Nat):
  then(Y.Two<Nat>, Nat, Y.read_halves(input), small_int)

# Negative shorts are at least 32768 here, above every max.
def elements(+max: Nat, +unit: Nat, +n: Nat, +rest: +List<U32>) -> Y.Read(Unit):
  then(Nat, Unit, keep(Nat, Nat.is_le(n, max), n, rest), +k => +r => skip(Nat.mul(k, unit), r))

def content(+t: Nat, +rest: +List<U32>) -> Y.Read(Unit):
  then(Nat, Unit, keep(Nat, Nat.is_lt(t, 18n), t, rest), +k => +r => skip(2n, r))

def text(+t: Nat, +rest: +List<U32>) -> Y.Read(Unit):
  match t:
    case 0n:
      Some{(Unit{}, rest)}
    case 1n+p:
      then(+List<U32>, Unit, Y.read_utf(rest), skipped)

# Everything allowed inside an Object[]: int[] is, the other arrays are not.
def simple(s: Shape, input: +List<U32>) -> Y.Read(Unit):
  match s:
    case Fixed{n}:
      skip(n, input)
    case Place{}:
      skip(4n, input)
    case Content{}:
      then(Nat, Unit, Y.read_nat(1n, input), content)
    case Words{}:
      then(Nat, Unit, Y.read_nat(1n, input), text)
    case Ints{}:
      then(Nat, Unit, Y.read_nat(2n, input), elements(32767n, 4n))
    case o:
      None{}

def objects(+n: Nat, +input: +List<U32>) -> Y.Read(Unit):
  match n:
    case 0n:
      Some{(Unit{}, input)}
    case 1n+p:
      then(Unit, Unit,
        then(Nat, Unit, Y.read_nat(1n, input), +t => +rest => simple(shape(t), rest)),
        +u => +rest => objects(p, rest))

def put_point(p: Y.Two<Y.Signed>, r: Y.Read(+List<Y.Two<Y.Signed>>)) ->
    Y.Read(+List<Y.Two<Y.Signed>>):
  match r:
    case None{}:
      None{}
    case Some{(ps, rest)}:
      Some{(p <> ps, rest)}

def read_points(n: Nat, input: +List<U32>) -> Y.Read(+List<Y.Two<Y.Signed>>):
  match n:
    case 0n:
      Some{(Nil{}, input)}
    case 1n+p:
      then(Y.Two<Y.Signed>, +List<Y.Two<Y.Signed>>, Y.read_point(input),
        +at => +rest => put_point(at, read_points(p, rest)))

def points(+ps: +List<Y.Two<Y.Signed>>, +rest: +List<U32>) -> Y.Read(Config):
  Some{(Points{ps}, rest)}

def pairs(+n: Nat, +rest: +List<U32>) -> Y.Read(Config):
  then(+List<Y.Two<Y.Signed>>, Config, read_points(n, rest), points)

def constant(+c: Config, +u: Unit, +rest: +List<U32>) -> Y.Read(Config):
  Some{(c, rest)}

def object(s: Shape, input: +List<U32>) -> Y.Read(Config):
  match s:
    case Pairs{}:
      then(Nat, Config, Y.read_nat(1n, input), pairs)
    case Place{}:
      then(Unit, Config, skip(4n, input), constant(World{}))
    case Shorts{+max, +unit}:
      then(Unit, Config, then(Nat, Unit, Y.read_nat(2n, input), elements(max, unit)),
        constant(Plain{}))
    case Longs{+max, +unit}:
      then(Unit, Config, then(Nat, Unit, read_int(input), elements(max, unit)), constant(Plain{}))
    case Objects{}:
      then(Unit, Config,
        then(Nat, Unit, then(Nat, Nat, read_int(input), +n => +r => keep(Nat, Nat.is_le(n, 200n), n, r)),
          objects),
        constant(Plain{}))
    case o:
      then(Unit, Config, simple(o, input), constant(Plain{}))

def typed(+t: Nat, +rest: +List<U32>) -> Y.Read(Config):
  object(shape(t), rest)

# Version 0 files hold a plain int, which all four blocks ignore.
def read_config(old: Bool, input: +List<U32>) -> Y.Read(Config):
  match old:
    case False{}:
      then(Nat, Config, Y.read_nat(1n, input), typed)
    case True{}:
      then(Unit, Config, skip(4n, input), constant(Plain{}))

# Signed arithmetic
# -----------------

# A signed s is pos(s) - neg(s), with one of them 0.
def pos(s: Y.Signed) -> Nat:
  match s:
    case Y.Plus{n}:
      n
    case Y.Minus{n}:
      0n

def neg(s: Y.Signed) -> Nat:
  match s:
    case Y.Plus{n}:
      0n
    case Y.Minus{n}:
      1n+n

# to - from
def rel(from: Nat, to: Nat) -> Y.Signed:
  match from:
    case 0n:
      Y.Plus{to}
    case 1n+p:
      match to:
        case 0n:
          Y.Minus{p}
        case 1n+q:
          rel(p, q)

# a + b
def plus(+a: Y.Signed, +b: Y.Signed) -> Y.Signed:
  rel(Nat.add(neg(a), neg(b)), Nat.add(pos(a), pos(b)))

# to - from
def gap(+from: Y.Signed, +to: Y.Signed) -> Y.Signed:
  rel(Nat.add(pos(from), neg(to)), Nat.add(pos(to), neg(from)))

# d + s, for d at least neg(s)
def slide(d: Nat, s: Y.Signed) -> Nat:
  match s:
    case Y.Plus{n}:
      Nat.add(d, n)
    case Y.Minus{n}:
      Nat.sub(d, 1n+n)

# The print as the file has it
# ----------------------------

# A tile with its links as offsets. Only nodes have links.
type Mark is Data:
  Mark{block: Game.Block, at: Y.Two<Y.Signed>, rot: Game.Rot, links: +List<Y.Two<Y.Signed>>}

type Print is Data:
  Print{width: Nat, height: Nat, marks: +List<Mark>}

type Axis is Data:
  X{}
  Y{}

def along(a: Axis, p: Y.Two<Y.Signed>) -> Y.Signed:
  match a p:
    case X{} Y.Two{x, y}:
      x
    case Y{} Y.Two{x, y}:
      y

# Settling
# --------

# The deepest negative coordinate among links' targets, tiles and both.
def links_depth(+a: Axis, +at: Y.Two<Y.Signed>, ls: +List<Y.Two<Y.Signed>>) -> Nat:
  match ls:
    case Nil{}:
      0n
    case l <> t:
      Nat.max(neg(plus(along(a, at), along(a, l))), links_depth(a, at, t))

def mark_depth(+a: Axis, m: Mark) -> Nat:
  match m:
    case Mark{b, +at, r, ls}:
      Nat.max(neg(along(a, at)), links_depth(a, at, ls))

def depth(+a: Axis, ms: +List<Mark>) -> Nat:
  match ms:
    case Nil{}:
      0n
    case m <> t:
      Nat.max(mark_depth(a, m), depth(a, t))

def settle_link(+dx: Nat, +dy: Nat, +at: Y.Two<Y.Signed>, +l: Y.Two<Y.Signed>) -> Game.Link:
  Game.Link{slide(dx, plus(along(X{}, at), along(X{}, l))), slide(dy, plus(along(Y{}, at), along(Y{}, l)))}

def settle_links(+dx: Nat, +dy: Nat, +at: Y.Two<Y.Signed>, ls: +List<Y.Two<Y.Signed>>) -> +List<Game.Link>:
  match ls:
    case Nil{}:
      Nil{}
    case l <> t:
      settle_link(dx, dy, at, l) <> settle_links(dx, dy, at, t)

def settle_mark(+dx: Nat, +dy: Nat, m: Mark) -> Game.Tile:
  match m:
    case Mark{b, +at, r, ls}:
      Game.Tile{b, slide(dx, along(X{}, at)), slide(dy, along(Y{}, at)), r, settle_links(dx, dy, at, ls)}

def settle_marks(+dx: Nat, +dy: Nat, ms: +List<Mark>) -> +List<Game.Tile>:
  match ms:
    case Nil{}:
      Nil{}
    case m <> t:
      settle_mark(dx, dy, m) <> settle_marks(dx, dy, t)

def settle(p: Print) -> Game.Layout:
  match p:
    case Print{w, h, +ms}:
      Game.Layout{w, h, settle_marks(depth(X{}, ms), depth(Y{}, ms), ms)}

# The other way: a layout is a print without negative coordinates.
def offset(x: Nat, y: Nat, l: Game.Link) -> Y.Two<Y.Signed>:
  match l:
    case Game.Link{lx, ly}:
      Y.Two{rel(x, lx), rel(y, ly)}

def offsets(+x: Nat, +y: Nat, ls: +List<Game.Link>) -> +List<Y.Two<Y.Signed>>:
  match ls:
    case Nil{}:
      Nil{}
    case l <> t:
      offset(x, y, l) <> offsets(x, y, t)

def lift_tile(t: Game.Tile) -> Mark:
  match t:
    case Game.Tile{b, +x, +y, r, ls}:
      Mark{b, Y.Two{Y.Plus{x}, Y.Plus{y}}, r, offsets(x, y, ls)}

def lift_tiles(ts: +List<Game.Tile>) -> +List<Mark>:
  match ts:
    case Nil{}:
      Nil{}
    case t <> more:
      lift_tile(t) <> lift_tiles(more)

def lift(l: Game.Layout) -> Print:
  match l:
    case Game.Layout{w, h, ts}:
      Print{w, h, lift_tiles(ts)}

# Tiles
# -----

# The game keeps the byte and applies Mathf.mod(rotation, 4) on placement: the
# low two bits. It ignores the rotation of smelters and nodes altogether.
def rot_bits(low: Bool, high: Bool) -> Game.Rot:
  match low high:
    case False{} False{}:
      Game.East{}
    case True{} False{}:
      Game.North{}
    case False{} True{}:
      Game.West{}
    case True{} True{}:
      Game.South{}

def rot_of(+n: Nat) -> Game.Rot:
  rot_bits(Y.odd(n), Y.odd(Y.half(n)))

def links_of(b: Game.Block, c: Config) -> Maybe<&2, +List<Y.Two<Y.Signed>>>:
  match b:
    case Game.Node{}:
      match c:
        case Plain{}:
          Some{Nil{}}
        case World{}:
          None{}
        case Points{ps}:
          Some{ps}
    case o:
      Some{Nil{}}

# None{} rejects the file, Some{None{}} is a tile the game drops.
def mark_of(b: Game.Block, at: Y.Two<Y.Signed>, rot: Game.Rot, ls: Maybe<&2, +List<Y.Two<Y.Signed>>>) ->
    Maybe<&2, Maybe<&2, Mark>>:
  match ls:
    case None{}:
      None{}
    case Some{l}:
      Some{Some{Mark{b, at, rot, l}}}

def seen(k: Maybe<&2, Entry>, at: Y.Two<Y.Signed>, c: Config, rot: Game.Rot) -> Maybe<&2, Maybe<&2, Mark>>:
  match k:
    case Some{Ours{+b}}:
      mark_of(b, at, rot, links_of(b, c))
    case Some{Ignored{}}:
      Some{None{}}
    case o:
      None{}

def tile_end(+k: Maybe<&2, Entry>, +at: Y.Two<Y.Signed>, +c: Config, +r: Nat, +rest: +List<U32>) ->
    Y.Read(Maybe<&2, Mark>):
  pack(Maybe<&2, Mark>, seen(k, at, c, rot_of(r)), rest)

def tile_rot(+k: Maybe<&2, Entry>, +at: Y.Two<Y.Signed>, +c: Config, +rest: +List<U32>) ->
    Y.Read(Maybe<&2, Mark>):
  then(Nat, Maybe<&2, Mark>, Y.read_nat(1n, rest), tile_end(k, at, c))

def tile_config(+k: Maybe<&2, Entry>, +old: Bool, +at: Y.Two<Y.Signed>, +rest: +List<U32>) ->
    Y.Read(Maybe<&2, Mark>):
  then(Config, Maybe<&2, Mark>, read_config(old, rest), tile_rot(k, at))

def tile_at(+table: +List<Entry>, +old: Bool, +i: Nat, +rest: +List<U32>) -> Y.Read(Maybe<&2, Mark>):
  then(Y.Two<Y.Signed>, Maybe<&2, Mark>, Y.read_point(rest), tile_config(lookup(table, i), old))

def read_tile(+table: +List<Entry>, +old: Bool, input: +List<U32>) -> Y.Read(Maybe<&2, Mark>):
  then(Nat, Maybe<&2, Mark>, Y.read_nat(1n, input), tile_at(table, old))

def add_mark(m: Maybe<&2, Mark>, ms: +List<Mark>) -> +List<Mark>:
  match m:
    case None{}:
      ms
    case Some{a}:
      a <> ms

def put_mark(m: Maybe<&2, Mark>, r: Y.Read(+List<Mark>)) -> Y.Read(+List<Mark>):
  match r:
    case None{}:
      None{}
    case Some{(ms, rest)}:
      Some{(add_mark(m, ms), rest)}

def read_tiles(n: Nat, +table: +List<Entry>, +old: Bool, input: +List<U32>) -> Y.Read(+List<Mark>):
  match n:
    case 0n:
      Some{(Nil{}, input)}
    case 1n+p:
      then(Maybe<&2, Mark>, +List<Mark>, read_tile(table, old, input),
        +m => +rest => put_mark(m, read_tiles(p, table, old, rest)))

# The whole body
# --------------

# n <= 2^k
def upto(k: Nat, n: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n+p:
      Y.fit(k, p)

# At most 128 * 128 tiles.
def few(n: Nat) -> Bool:
  upto(14n, n)

# The header rule: a side is what the short says, and a negative side is 0.
# The game takes any side up to 128, however wrong, and only centres the print
# on the cursor with it, so no side may disqualify a file but one above 128.
def side_of(plain: Bool, n: Nat) -> Nat:
  match plain:
    case False{}:
      0n
    case True{}:
      n

# Compared, not halved like Y.fit: halving recurses n / 2 deep.
def side(+n: Nat) -> Nat:
  side_of(Nat.is_le(n, 32767n), n)

def side_end(+s: Nat, +rest: +List<U32>) -> Y.Read(Nat):
  keep(Nat, Nat.is_le(s, Game.max_side()), s, rest)

def side_keep(+n: Nat, +rest: +List<U32>) -> Y.Read(Nat):
  side_end(side(n), rest)

def read_side(input: +List<U32>) -> Y.Read(Nat):
  then(Nat, Nat, Y.read_nat(2n, input), side_keep)

def tag_value(+k: +List<U32>, +rest: +List<U32>) -> Y.Read(Unit):
  then(+List<U32>, Unit, Y.read_utf(rest), skipped)

def read_tag(input: +List<U32>) -> Y.Read(Unit):
  then(+List<U32>, Unit, Y.read_utf(input), tag_value)

def read_tags(+n: Nat, +input: +List<U32>) -> Y.Read(Unit):
  match n:
    case 0n:
      Some{(Unit{}, input)}
    case 1n+p:
      then(Unit, Unit, read_tag(input), +u => +rest => read_tags(p, rest))

def few_keep(+n: Nat, +rest: +List<U32>) -> Y.Read(Nat):
  keep(Nat, few(n), n, rest)

def read_total(input: +List<U32>) -> Y.Read(Nat):
  then(Nat, Nat, read_int(input), few_keep)

def print(+w: Nat, +h: Nat, +ms: +List<Mark>, +rest: +List<U32>) -> Y.Read(Print):
  Some{(Print{w, h, ms}, rest)}

def after_total(+w: Nat, +h: Nat, +old: Bool, +table: +List<Entry>, +n: Nat, +rest: +List<U32>) ->
    Y.Read(Print):
  then(+List<Mark>, Print, read_tiles(n, table, old, rest), print(w, h))

def after_table(+w: Nat, +h: Nat, +old: Bool, +table: +List<Entry>, +rest: +List<U32>) -> Y.Read(Print):
  then(Nat, Print, read_total(rest), after_total(w, h, old, table))

def after_tags(+w: Nat, +h: Nat, +old: Bool, +u: Unit, +rest: +List<U32>) -> Y.Read(Print):
  then(+List<Entry>, Print, read_table(rest), after_table(w, h, old))

def after_height(+old: Bool, +w: Nat, +h: Nat, +rest: +List<U32>) -> Y.Read(Print):
  then(Unit, Print, then(Nat, Unit, Y.read_nat(1n, rest), read_tags), after_tags(w, h, old))

def after_width(+old: Bool, +w: Nat, +rest: +List<U32>) -> Y.Read(Print):
  then(Nat, Print, read_side(rest), after_height(old, w))

def read_all(+old: Bool, input: +List<U32>) -> Y.Read(Print):
  then(Nat, Print, read_side(input), after_width(old))

def gate(ok: Bool, p: Print) -> Maybe<&2, Print>:
  match ok:
    case False{}:
      None{}
    case True{}:
      Some{p}

# The game never looks at leftover bytes. They only have to be bytes.
def finish(r: Y.Read(Print)) -> Maybe<&2, Print>:
  match r:
    case None{}:
      None{}
    case Some{(p, rest)}:
      gate(Y.all_bytes(rest), p)

# Version 1, which the game writes, and version 0, which it still reads.
def read_print(input: +List<U32>) -> Maybe<&2, Print>:
  finish(read_all(False{}, input))

def read_print_v0(input: +List<U32>) -> Maybe<&2, Print>:
  finish(read_all(True{}, input))

def settled(p: Maybe<&2, Print>) -> Maybe<&2, Game.Layout>:
  match p:
    case None{}:
      None{}
    case Some{a}:
      Some{settle(a)}

def body(input: +List<U32>) -> Maybe<&2, Game.Layout>:
  settled(read_print(input))

def body_v0(input: +List<U32>) -> Maybe<&2, Game.Layout>:
  settled(read_print_v0(input))

# Writing: each writer puts its bytes in front of rest
# ----------------------------------------------------

def spell(name: String) -> +List<U32>:
  match name:
    case SNil{}:
      Nil{}
    case SCon{Chr{c}, s}:
      c <> spell(s)

def write_table(+rest: +List<U32>) -> +List<U32>:
  4 <> Y.cat(Y.write_utf(spell("silicon-smelter")),
    Y.cat(Y.write_utf(spell("conveyor")),
      Y.cat(Y.write_utf(spell("titanium-conveyor")),
        Y.cat(Y.write_utf(spell("power-node")), rest))))

def table() -> +List<Entry>:
  [Ours{Game.Smelter{}}, Ours{Game.Conveyor{}}, Ours{Game.Titanium{}}, Ours{Game.Node{}}]

def index(b: Game.Block) -> U32:
  match b:
    case Game.Smelter{}:
      0
    case Game.Conveyor{}:
      1
    case Game.Titanium{}:
      2
    case Game.Node{}:
      3

def turns(r: Game.Rot) -> U32:
  match r:
    case Game.East{}:
      0
    case Game.North{}:
      1
    case Game.West{}:
      2
    case Game.South{}:
      3

def write_points(ps: +List<Y.Two<Y.Signed>>, +rest: +List<U32>) -> +List<U32>:
  match ps:
    case Nil{}:
      rest
    case p <> t:
      Y.cat(Y.write_point(p), write_points(t, rest))

def many(-T: Data, xs: +List<T>) -> Nat:
  List.length(&2, T, xs)

# No links is written as null, not as an empty Point2[]: see `links_ok`.
def write_config(ps: +List<Y.Two<Y.Signed>>, +rest: +List<U32>) -> +List<U32>:
  match ps:
    case Nil{}:
      0 <> rest
    case +p <> +t:
      8 <> Y.cat(Y.write_nat(1n, many(Y.Two<Y.Signed>, p <> t)), write_points(p <> t, rest))

def write_mark(m: Mark, +rest: +List<U32>) -> +List<U32>:
  match m:
    case Mark{b, at, rot, ls}:
      index(b) <> Y.cat(Y.write_point(at), write_config(ls, turns(rot) <> rest))

def write_marks(ms: +List<Mark>, +rest: +List<U32>) -> +List<U32>:
  match ms:
    case Nil{}:
      rest
    case m <> more:
      write_mark(m, write_marks(more, rest))

def print_then(p: Print, +rest: +List<U32>) -> +List<U32>:
  match p:
    case Print{w, h, +ms}:
      Y.cat(Y.write_nat(2n, w), Y.cat(Y.write_nat(2n, h), 0 <> write_table(
        Y.cat(Y.write_halves(Y.Two{0n, many(Mark, ms)}), write_marks(ms, rest)))))

# No tags, all four names, then the tiles in list order.
def write_print(p: Print) -> +List<U32>:
  print_then(p, Nil{})

def write(l: Game.Layout) -> +List<U32>:
  write_print(lift(l))

# Range
# -----

def short_fits(s: Y.Signed) -> Bool:
  match s:
    case Y.Plus{n}:
      Y.fit(15n, n)
    case Y.Minus{n}:
      Y.fit(15n, n)

def point_fits(p: Y.Two<Y.Signed>) -> Bool:
  match p:
    case Y.Two{a, b}:
      Bool.and(short_fits(a), short_fits(b))

def points_fit(ps: +List<Y.Two<Y.Signed>>) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case p <> t:
      Bool.and(point_fits(p), points_fit(t))

def no_links(ls: +List<Y.Two<Y.Signed>>) -> Bool:
  match ls:
    case Nil{}:
      True{}
    case l <> t:
      False{}

# A node has at most 255 links, each within a short of it. Other blocks have
# none. A node without links can come from null or from an empty Point2[].
def aims_ok(b: Game.Block, +ls: +List<Y.Two<Y.Signed>>) -> Bool:
  match b:
    case Game.Node{}:
      Bool.and(Y.fit(8n, many(Y.Two<Y.Signed>, ls)), points_fit(ls))
    case o:
      no_links(ls)

def mark_ok(m: Mark) -> Bool:
  match m:
    case Mark{b, at, r, +ls}:
      Bool.and(point_fits(at), aims_ok(b, ls))

def marks_ok(ms: +List<Mark>) -> Bool:
  match ms:
    case Nil{}:
      True{}
    case m <> more:
      Bool.and(mark_ok(m), marks_ok(more))

# Exactly the prints `read_print` can return.
def print_ok(p: Print) -> Bool:
  match p:
    case Print{w, h, +ms}:
      Bool.and(Nat.is_le(w, Game.max_side()), Bool.and(Nat.is_le(h, Game.max_side()),
        Bool.and(few(many(Mark, ms)), marks_ok(ms))))

# The same of a layout whose positions are below 2^k.
def tile_within(k: Nat, t: Game.Tile) -> Bool:
  match t:
    case Game.Tile{b, +x, +y, r, ls}:
      +j = k
      Bool.and(Y.fit(j, x), Bool.and(Y.fit(j, y), aims_ok(b, offsets(x, y, ls))))

def tiles_within(+k: Nat, ts: +List<Game.Tile>) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case t <> more:
      Bool.and(tile_within(k, t), tiles_within(k, more))

def within(+k: Nat, l: Game.Layout) -> Bool:
  match l:
    case Game.Layout{w, h, +ts}:
      Bool.and(Nat.is_le(w, Game.max_side()), Bool.and(Nat.is_le(h, Game.max_side()),
        Bool.and(few(many(Game.Tile, ts)), tiles_within(k, ts))))

# The layouts `write` can encode. `body` returns each of them, and beyond them
# only shifted layouts with a position above 32767.
def in_range(l: Game.Layout) -> Bool:
  within(15n, l)

# Projections of a computed pair
# ------------------------------

def first(-P: Type, -Q: Type, x: P & Q) -> P:
  (p, q) = x
  p

def second(-P: Type, -Q: Type, x: P & Q) -> Q:
  (p, q) = x
  q

# Distances and shifts
# --------------------

def rel_shift(c: Nat, -a: Nat, -b: Nat) -> {rel(a, b) == rel(Nat.add(c, a), Nat.add(c, b)) : Y.Signed}:
  match c:
    case 0n:
      {==}
    case 1n+p:
      rel_shift(p, a, b)

# b - a = d - c, told by a sum
def rel_cross(+a: Nat, +b: Nat, +c: Nat, +d: Nat, e: {Nat.add(b, c) == Nat.add(d, a) : Nat}) ->
    {rel(a, b) == rel(c, d) : Y.Signed}:
  Equal.trans(Y.Signed, rel(a, b), rel(Nat.add(a, c), Nat.add(a, d)), rel(c, d),
    Equal.trans(Y.Signed, rel(a, b), rel(Nat.add(c, a), Nat.add(c, b)), rel(Nat.add(a, c), Nat.add(a, d)),
      rel_shift(c, a, b),
      %A.add_comm(c, a) :
        {rel(Nat.add(c, a), Nat.add(c, b)) == rel(_, Nat.add(a, d)) : Y.Signed}
      %Equal.trans(Nat, Nat.add(c, b), Nat.add(d, a), Nat.add(a, d),
        Equal.trans(Nat, Nat.add(c, b), Nat.add(b, c), Nat.add(d, a), A.add_comm(c, b), e),
        A.add_comm(d, a)) :
        {rel(Nat.add(c, a), Nat.add(c, b)) == rel(Nat.add(c, a), _) : Y.Signed}
      {==}),
    Equal.sym(Y.Signed, rel(c, d), rel(Nat.add(a, c), Nat.add(a, d)), rel_shift(a, c, d)))

# rel(n, p) is p - n.
def rel_value(n: Nat, +p: Nat) -> {Nat.add(pos(rel(n, p)), n) == Nat.add(p, neg(rel(n, p))) : Nat}:
  match n:
    case 0n:
      {==}
    case 1n++m:
      match p:
        case 0n:
          {==}
        case 1n++q:
          Equal.trans(Nat, Nat.add(pos(rel(m, q)), 1n+m), 1n+Nat.add(pos(rel(m, q)), m),
            1n+Nat.add(q, neg(rel(m, q))), A.add_succ(pos(rel(m, q)), m),
            A.succ_cong(Nat.add(pos(rel(m, q)), m), Nat.add(q, neg(rel(m, q))), rel_value(m, q)))

def rel_parts(s: Y.Signed) -> {rel(neg(s), pos(s)) == s : Y.Signed}:
  match s:
    case Y.Plus{n}:
      {==}
    case Y.Minus{n}:
      {==}

# A slide by at least neg(s) is d + s.
def slide_value(+d: Nat, s: Y.Signed, le: {Nat.is_le(neg(s), d) == True{} : Bool}) ->
    {Nat.add(slide(d, s), neg(s)) == Nat.add(d, pos(s)) : Nat}:
  match s:
    case Y.Plus{+n}:
      A.add_zero(Nat.add(d, n))
    case Y.Minus{+n}:
      %Equal.sym(Nat, Nat.add(d, 0n), d, A.add_zero(d)) : {Nat.add(Nat.sub(d, 1n+n), 1n+n) == _ : Nat}
      Equal.trans(Nat, Nat.add(Nat.sub(d, 1n+n), 1n+n), Nat.add(1n+n, Nat.sub(d, 1n+n)), d,
        A.add_comm(Nat.sub(d, 1n+n), 1n+n), A.add_sub_of_le(1n+n, d, le))

def gap_sum(+d: Nat, +pa: Nat, +na: Nat, +sa: Nat, +pb: Nat, +nb: Nat, +sb: Nat,
  ea: {Nat.add(sa, na) == Nat.add(d, pa) : Nat}, eb: {Nat.add(sb, nb) == Nat.add(d, pb) : Nat}) ->
    {Nat.add(sb, Nat.add(pa, nb)) == Nat.add(Nat.add(pb, na), sa) : Nat}:
  -mid = Nat.add(d, Nat.add(pa, pb))
  Equal.trans(Nat, Nat.add(sb, Nat.add(pa, nb)), mid, Nat.add(Nat.add(pb, na), sa),
    Equal.trans(Nat, Nat.add(sb, Nat.add(pa, nb)), Nat.add(pa, Nat.add(sb, nb)), mid,
      A.add_left_comm(sb, pa, nb),
      %Equal.sym(Nat, Nat.add(sb, nb), Nat.add(d, pb), eb) : {Nat.add(pa, _) == mid : Nat}
      A.add_left_comm(pa, d, pb)),
    Equal.sym(Nat, Nat.add(Nat.add(pb, na), sa), mid,
      Equal.trans(Nat, Nat.add(Nat.add(pb, na), sa), Nat.add(pb, Nat.add(na, sa)), mid,
        A.add_assoc(pb, na, sa),
        %A.add_comm(sa, na) : {Nat.add(pb, _) == mid : Nat}
        %Equal.sym(Nat, Nat.add(sa, na), Nat.add(d, pa), ea) : {Nat.add(pb, _) == mid : Nat}
        %A.add_comm(pb, pa) : {Nat.add(pb, Nat.add(d, pa)) == Nat.add(d, _) : Nat}
        A.add_left_comm(pb, d, pa))))

# A common slide keeps every distance.
law slide_gap:
  for +d: Nat
  for +a: Y.Signed
  for +b: Y.Signed
  for la: {Nat.is_le(neg(a), d) == True{} : Bool}
  for lb: {Nat.is_le(neg(b), d) == True{} : Bool}
  {rel(slide(d, a), slide(d, b)) == gap(a, b) : Y.Signed}

def slide_gap(d, a, b, la, lb):
  rel_cross(slide(d, a), slide(d, b), Nat.add(pos(a), neg(b)), Nat.add(pos(b), neg(a)),
    gap_sum(d, pos(a), neg(a), slide(d, a), pos(b), neg(b), slide(d, b),
      slide_value(d, a, la), slide_value(d, b, lb)))

# (a + b) - a = b
law gap_plus:
  for +a: Y.Signed
  for +b: Y.Signed
  {gap(a, plus(a, b)) == b : Y.Signed}

def gap_plus(a, b):
  +s = plus(a, b)
  +n = Nat.add(neg(a), neg(b))
  +p = Nat.add(pos(a), pos(b))
  Equal.trans(Y.Signed, gap(a, s), rel(neg(b), pos(b)), b,
    rel_cross(Nat.add(pos(a), neg(s)), Nat.add(pos(s), neg(a)), neg(b), pos(b),
      Equal.trans(Nat, Nat.add(Nat.add(pos(s), neg(a)), neg(b)), Nat.add(p, neg(s)),
        Nat.add(pos(b), Nat.add(pos(a), neg(s))),
        Equal.trans(Nat, Nat.add(Nat.add(pos(s), neg(a)), neg(b)), Nat.add(pos(s), n), Nat.add(p, neg(s)),
          A.add_assoc(pos(s), neg(a), neg(b)), rel_value(n, p)),
        %A.add_comm(pos(b), pos(a)) : {Nat.add(_, neg(s)) == Nat.add(pos(b), Nat.add(pos(a), neg(s))) : Nat}
        A.add_assoc(pos(b), pos(a), neg(s)))),
    rel_parts(b))

def offset_kept(+d: Nat, +x: Y.Signed, +o: Y.Signed, a: {Nat.is_le(neg(x), d) == True{} : Bool},
  b: {Nat.is_le(neg(plus(x, o)), d) == True{} : Bool}) ->
    {rel(slide(d, x), slide(d, plus(x, o))) == o : Y.Signed}:
  Equal.trans(Y.Signed, rel(slide(d, x), slide(d, plus(x, o))), gap(x, plus(x, o)), o,
    slide_gap(d, x, plus(x, o), a, b), gap_plus(x, o))

def plus_rel(+x: Nat, +y: Nat) -> {plus(Y.Plus{x}, rel(x, y)) == Y.Plus{y} : Y.Signed}:
  +r = rel(x, y)
  rel_cross(neg(r), Nat.add(x, pos(r)), 0n, y,
    Equal.trans(Nat, Nat.add(Nat.add(x, pos(r)), 0n), Nat.add(pos(r), x), Nat.add(y, neg(r)),
      Equal.trans(Nat, Nat.add(Nat.add(x, pos(r)), 0n), Nat.add(x, pos(r)), Nat.add(pos(r), x),
        A.add_zero(Nat.add(x, pos(r))), A.add_comm(x, pos(r))),
      rel_value(x, y)))

# The least shift
# ---------------

def le_max_l(a: Nat, +b: Nat) -> {Nat.is_le(a, Nat.max(a, b)) == True{} : Bool}:
  match a:
    case 0n:
      A.zero_le(b)
    case 1n++p:
      match b:
        case 0n:
          A.le_refl(p)
        case 1n++q:
          le_max_l(p, q)

def le_max_r(a: Nat, +b: Nat) -> {Nat.is_le(b, Nat.max(a, b)) == True{} : Bool}:
  match a:
    case 0n:
      A.le_refl(b)
    case 1n++p:
      match b:
        case 0n:
          {==}
        case 1n++q:
          le_max_r(p, q)

def max_le(a: Nat, b: Nat, +c: Nat, x: {Nat.is_le(a, c) == True{} : Bool},
  y: {Nat.is_le(b, c) == True{} : Bool}) -> {Nat.is_le(Nat.max(a, b), c) == True{} : Bool}:
  match a b c:
    case 0n _ _:
      y
    case 1n+p 0n _:
      x
    case 1n+p 1n+q 0n:
      x
    case 1n+p 1n+q 1n++r:
      max_le(p, q, r, x, y)

# A shift by d leaves no negative tile or link target.
def links_clear(+a: Axis, +d: Nat, +at: Y.Two<Y.Signed>, ls: +List<Y.Two<Y.Signed>>) -> Bool:
  match ls:
    case Nil{}:
      True{}
    case l <> t:
      Bool.and(Nat.is_le(neg(plus(along(a, at), along(a, l))), d), links_clear(a, d, at, t))

def mark_clear(+a: Axis, +d: Nat, m: Mark) -> Bool:
  match m:
    case Mark{b, +at, r, ls}:
      Bool.and(Nat.is_le(neg(along(a, at)), d), links_clear(a, d, at, ls))

def clear(+a: Axis, +d: Nat, ms: +List<Mark>) -> Bool:
  match ms:
    case Nil{}:
      True{}
    case m <> t:
      Bool.and(mark_clear(a, d, m), clear(a, d, t))

def links_clear_le(+a: Axis, +d: Nat, +e: Nat, +at: Y.Two<Y.Signed>, ls: +List<Y.Two<Y.Signed>>,
  +le: {Nat.is_le(d, e) == True{} : Bool}, +ok: {links_clear(a, d, at, ls) == True{} : Bool}) ->
    {links_clear(a, e, at, ls) == True{} : Bool}:
  match ls:
    case Nil{}:
      {==}
    case +l <> +t:
      +n = neg(plus(along(a, at), along(a, l)))
      Y.both(Nat.is_le(n, e), links_clear(a, e, at, t),
        A.le_trans(n, d, e, Y.and_left(Nat.is_le(n, d), links_clear(a, d, at, t), ok), le),
        links_clear_le(a, d, e, at, t, le, Y.and_right(Nat.is_le(n, d), links_clear(a, d, at, t), ok)))

def mark_clear_le(+a: Axis, +d: Nat, +e: Nat, m: Mark, +le: {Nat.is_le(d, e) == True{} : Bool},
  +ok: {mark_clear(a, d, m) == True{} : Bool}) -> {mark_clear(a, e, m) == True{} : Bool}:
  match m:
    case Mark{b, +at, r, +ls}:
      +n = neg(along(a, at))
      Y.both(Nat.is_le(n, e), links_clear(a, e, at, ls),
        A.le_trans(n, d, e, Y.and_left(Nat.is_le(n, d), links_clear(a, d, at, ls), ok), le),
        links_clear_le(a, d, e, at, ls, le, Y.and_right(Nat.is_le(n, d), links_clear(a, d, at, ls), ok)))

def clear_le(+a: Axis, +d: Nat, +e: Nat, ms: +List<Mark>, +le: {Nat.is_le(d, e) == True{} : Bool},
  +ok: {clear(a, d, ms) == True{} : Bool}) -> {clear(a, e, ms) == True{} : Bool}:
  match ms:
    case Nil{}:
      {==}
    case +m <> +t:
      Y.both(mark_clear(a, e, m), clear(a, e, t),
        mark_clear_le(a, d, e, m, le, Y.and_left(mark_clear(a, d, m), clear(a, d, t), ok)),
        clear_le(a, d, e, t, le, Y.and_right(mark_clear(a, d, m), clear(a, d, t), ok)))

def links_depth_clear(+a: Axis, +at: Y.Two<Y.Signed>, ls: +List<Y.Two<Y.Signed>>) ->
    {links_clear(a, links_depth(a, at, ls), at, ls) == True{} : Bool}:
  match ls:
    case Nil{}:
      {==}
    case +l <> +t:
      +n = neg(plus(along(a, at), along(a, l)))
      +r = links_depth(a, at, t)
      Y.both(Nat.is_le(n, Nat.max(n, r)), links_clear(a, Nat.max(n, r), at, t), le_max_l(n, r),
        links_clear_le(a, r, Nat.max(n, r), at, t, le_max_r(n, r), links_depth_clear(a, at, t)))

def mark_depth_clear(+a: Axis, m: Mark) -> {mark_clear(a, mark_depth(a, m), m) == True{} : Bool}:
  match m:
    case Mark{b, +at, r, +ls}:
      +n = neg(along(a, at))
      +k = links_depth(a, at, ls)
      Y.both(Nat.is_le(n, Nat.max(n, k)), links_clear(a, Nat.max(n, k), at, ls), le_max_l(n, k),
        links_clear_le(a, k, Nat.max(n, k), at, ls, le_max_r(n, k), links_depth_clear(a, at, ls)))

# The shift settle uses leaves nothing negative...
law depth_clear:
  for +a: Axis
  for ms: +List<Mark>
  {clear(a, depth(a, ms), ms) == True{} : Bool}

def depth_clear(a, ms):
  match ms:
    case Nil{}:
      {==}
    case +m <> +t:
      +n = mark_depth(a, m)
      +k = depth(a, t)
      Y.both(mark_clear(a, Nat.max(n, k), m), clear(a, Nat.max(n, k), t),
        mark_clear_le(a, n, Nat.max(n, k), m, le_max_l(n, k), mark_depth_clear(a, m)),
        clear_le(a, k, Nat.max(n, k), t, le_max_r(n, k), depth_clear(a, t)))

def links_depth_least(+a: Axis, +d: Nat, +at: Y.Two<Y.Signed>, ls: +List<Y.Two<Y.Signed>>,
  +ok: {links_clear(a, d, at, ls) == True{} : Bool}) ->
    {Nat.is_le(links_depth(a, at, ls), d) == True{} : Bool}:
  match ls:
    case Nil{}:
      A.zero_le(d)
    case +l <> +t:
      +n = neg(plus(along(a, at), along(a, l)))
      max_le(n, links_depth(a, at, t), d, Y.and_left(Nat.is_le(n, d), links_clear(a, d, at, t), ok),
        links_depth_least(a, d, at, t, Y.and_right(Nat.is_le(n, d), links_clear(a, d, at, t), ok)))

def mark_depth_least(+a: Axis, +d: Nat, m: Mark, +ok: {mark_clear(a, d, m) == True{} : Bool}) ->
    {Nat.is_le(mark_depth(a, m), d) == True{} : Bool}:
  match m:
    case Mark{b, +at, r, +ls}:
      +n = neg(along(a, at))
      max_le(n, links_depth(a, at, ls), d, Y.and_left(Nat.is_le(n, d), links_clear(a, d, at, ls), ok),
        links_depth_least(a, d, at, ls, Y.and_right(Nat.is_le(n, d), links_clear(a, d, at, ls), ok)))

# ...and is the least that does. Without negatives it is 0.
law depth_least:
  for +a: Axis
  for +d: Nat
  for ms: +List<Mark>
  for +ok: {clear(a, d, ms) == True{} : Bool}
  {Nat.is_le(depth(a, ms), d) == True{} : Bool}

def depth_least(a, d, ms, ok):
  match ms:
    case Nil{}:
      A.zero_le(d)
    case +m <> +t:
      max_le(mark_depth(a, m), depth(a, t), d,
        mark_depth_least(a, d, m, Y.and_left(mark_clear(a, d, m), clear(a, d, t), ok)),
        depth_least(a, d, t, Y.and_right(mark_clear(a, d, m), clear(a, d, t), ok)))

# Settling keeps the print
# ------------------------

def marks(p: Print) -> +List<Mark>:
  match p:
    case Print{w, h, ms}:
      ms

def tiles(l: Game.Layout) -> +List<Game.Tile>:
  match l:
    case Game.Layout{w, h, ts}:
      ts

def nth(-T: Data, xs: +List<T>, i: Nat) -> Maybe<&2, T>:
  match xs:
    case Nil{}:
      None{}
    case x <> t:
      match i:
        case 0n:
          Some{x}
        case 1n+p:
          nth(T, t, p)

def tile_along(a: Axis, t: Game.Tile) -> Nat:
  match a t:
    case X{} Game.Tile{b, x, y, r, ls}:
      x
    case Y{} Game.Tile{b, x, y, r, ls}:
      y

def mark_along(a: Axis, m: Mark) -> Y.Signed:
  match m:
    case Mark{b, at, r, ls}:
      along(a, at)

# From the first tile to the second, if both are there.
def tile_gap(+a: Axis, s: Maybe<&2, Game.Tile>, t: Maybe<&2, Game.Tile>) -> Maybe<&2, Y.Signed>:
  match s t:
    case Some{m} Some{n}:
      Some{rel(tile_along(a, m), tile_along(a, n))}
    case _ _:
      None{}

def mark_gap(+a: Axis, s: Maybe<&2, Mark>, t: Maybe<&2, Mark>) -> Maybe<&2, Y.Signed>:
  match s t:
    case Some{m} Some{n}:
      Some{gap(mark_along(a, m), mark_along(a, n))}
    case _ _:
      None{}

def settle_some(+dx: Nat, +dy: Nat, m: Maybe<&2, Mark>) -> Maybe<&2, Game.Tile>:
  match m:
    case None{}:
      None{}
    case Some{k}:
      Some{settle_mark(dx, dy, k)}

def nth_settle(+dx: Nat, +dy: Nat, ms: +List<Mark>, i: Nat) ->
    {nth(Game.Tile, settle_marks(dx, dy, ms), i) == settle_some(dx, dy, nth(Mark, ms, i)) : Maybe<&2, Game.Tile>}:
  match ms:
    case Nil{}:
      {==}
    case m <> +t:
      match i:
        case 0n:
          {==}
        case 1n+p:
          nth_settle(dx, dy, t, p)

def Clear(+a: Axis, +d: Nat, m: Maybe<&2, Mark>) -> Type:
  match m:
    case None{}:
      Unit
    case Some{k}:
      {mark_clear(a, d, k) == True{} : Bool}

def nth_clear(+a: Axis, +d: Nat, ms: +List<Mark>, i: Nat, +ok: {clear(a, d, ms) == True{} : Bool}) ->
    Clear(a, d, nth(Mark, ms, i)):
  match ms:
    case Nil{}:
      Unit{}
    case +m <> +t:
      match i:
        case 0n:
          Y.and_left(mark_clear(a, d, m), clear(a, d, t), ok)
        case 1n+p:
          nth_clear(a, d, t, p, Y.and_right(mark_clear(a, d, m), clear(a, d, t), ok))

def shift_on(a: Axis, dx: Nat, dy: Nat) -> Nat:
  match a:
    case X{}:
      dx
    case Y{}:
      dy

def mark_slide(a: Axis, +dx: Nat, +dy: Nat, m: Mark) ->
    {tile_along(a, settle_mark(dx, dy, m)) == slide(shift_on(a, dx, dy), mark_along(a, m)) : Nat}:
  match a m:
    case X{} Mark{b, +at, r, ls}:
      {==}
    case Y{} Mark{b, +at, r, ls}:
      {==}

def mark_low(+a: Axis, +d: Nat, m: Mark, ok: {mark_clear(a, d, m) == True{} : Bool}) ->
    {Nat.is_le(neg(mark_along(a, m)), d) == True{} : Bool}:
  match m:
    case Mark{b, +at, r, +ls}:
      Y.and_left(Nat.is_le(neg(along(a, at)), d), links_clear(a, d, at, ls), ok)

def gap_some(+a: Axis, +dx: Nat, +dy: Nat, s: Maybe<&2, Mark>, t: Maybe<&2, Mark>,
  x: Clear(a, shift_on(a, dx, dy), s), y: Clear(a, shift_on(a, dx, dy), t)) ->
    {tile_gap(a, settle_some(dx, dy, s), settle_some(dx, dy, t)) == mark_gap(a, s, t) : Maybe<&2, Y.Signed>}:
  match s t:
    case None{} None{}:
      {==}
    case None{} Some{n}:
      {==}
    case Some{m} None{}:
      {==}
    case Some{+m} Some{+n}:
      +d = shift_on(a, dx, dy)
      %Equal.sym(Nat, tile_along(a, settle_mark(dx, dy, m)), slide(d, mark_along(a, m)),
        mark_slide(a, dx, dy, m)) :
        {Some{rel(_, tile_along(a, settle_mark(dx, dy, n)))} ==
          Some{gap(mark_along(a, m), mark_along(a, n))} : Maybe<&2, Y.Signed>}
      %Equal.sym(Nat, tile_along(a, settle_mark(dx, dy, n)), slide(d, mark_along(a, n)),
        mark_slide(a, dx, dy, n)) :
        {Some{rel(slide(d, mark_along(a, m)), _)} ==
          Some{gap(mark_along(a, m), mark_along(a, n))} : Maybe<&2, Y.Signed>}
      Equal.cong(Y.Signed, Maybe<&2, Y.Signed>, v => Some{v},
        rel(slide(d, mark_along(a, m)), slide(d, mark_along(a, n))), gap(mark_along(a, m), mark_along(a, n)),
        slide_gap(d, mark_along(a, m), mark_along(a, n), mark_low(a, d, m, x), mark_low(a, d, n, y)))

def shift_clear(a: Axis, +ms: +List<Mark>) ->
    {clear(a, shift_on(a, depth(X{}, ms), depth(Y{}, ms)), ms) == True{} : Bool}:
  match a:
    case X{}:
      depth_clear(X{}, ms)
    case Y{}:
      depth_clear(Y{}, ms)

# Any two tiles are as far apart in the layout as in the file.
law settle_gaps:
  for p: Print
  for +a: Axis
  for +i: Nat
  for +j: Nat
  {tile_gap(a, nth(Game.Tile, tiles(settle(p)), i), nth(Game.Tile, tiles(settle(p)), j)) ==
    mark_gap(a, nth(Mark, marks(p), i), nth(Mark, marks(p), j)) : Maybe<&2, Y.Signed>}

def settle_gaps(p, a, i, j):
  match p:
    case Print{w, h, +ms}:
      +dx = depth(X{}, ms)
      +dy = depth(Y{}, ms)
      +d = shift_on(a, dx, dy)
      -goal = {mark_gap(a, nth(Mark, ms, i), nth(Mark, ms, j)) : Maybe<&2, Y.Signed>}
      %Equal.sym(Maybe<&2, Game.Tile>, nth(Game.Tile, settle_marks(dx, dy, ms), i),
        settle_some(dx, dy, nth(Mark, ms, i)), nth_settle(dx, dy, ms, i)) :
        {tile_gap(a, _, nth(Game.Tile, settle_marks(dx, dy, ms), j)) == goal : Maybe<&2, Y.Signed>}
      %Equal.sym(Maybe<&2, Game.Tile>, nth(Game.Tile, settle_marks(dx, dy, ms), j),
        settle_some(dx, dy, nth(Mark, ms, j)), nth_settle(dx, dy, ms, j)) :
        {tile_gap(a, settle_some(dx, dy, nth(Mark, ms, i)), _) == goal : Maybe<&2, Y.Signed>}
      gap_some(a, dx, dy, nth(Mark, ms, i), nth(Mark, ms, j),
        nth_clear(a, d, ms, i, shift_clear(a, ms)), nth_clear(a, d, ms, j, shift_clear(a, ms)))

def links_kept(+dx: Nat, +dy: Nat, +at: Y.Two<Y.Signed>, ls: +List<Y.Two<Y.Signed>>,
  +lx: {Nat.is_le(neg(along(X{}, at)), dx) == True{} : Bool},
  +ly: {Nat.is_le(neg(along(Y{}, at)), dy) == True{} : Bool},
  +cx: {links_clear(X{}, dx, at, ls) == True{} : Bool},
  +cy: {links_clear(Y{}, dy, at, ls) == True{} : Bool}) ->
    {offsets(slide(dx, along(X{}, at)), slide(dy, along(Y{}, at)), settle_links(dx, dy, at, ls)) ==
      ls : +List<Y.Two<Y.Signed>>}:
  match ls:
    case Nil{}:
      {==}
    case Y.Two{+u, +v} <> +t:
      +x = along(X{}, at)
      +y = along(Y{}, at)
      +tail = offsets(slide(dx, x), slide(dy, y), settle_links(dx, dy, at, t))
      %Equal.sym(Y.Signed, rel(slide(dx, x), slide(dx, plus(x, u))), u, offset_kept(dx, x, u, lx,
        Y.and_left(Nat.is_le(neg(plus(x, u)), dx), links_clear(X{}, dx, at, t), cx))) :
        {Y.Two{_, rel(slide(dy, y), slide(dy, plus(y, v)))} <> tail == Y.Two{u, v} <> t :
          +List<Y.Two<Y.Signed>>}
      %Equal.sym(Y.Signed, rel(slide(dy, y), slide(dy, plus(y, v))), v, offset_kept(dy, y, v, ly,
        Y.and_left(Nat.is_le(neg(plus(y, v)), dy), links_clear(Y{}, dy, at, t), cy))) :
        {Y.Two{u, _} <> tail == Y.Two{u, v} <> t : +List<Y.Two<Y.Signed>>}
      Equal.cong(+List<Y.Two<Y.Signed>>, +List<Y.Two<Y.Signed>>, r => Y.Two{u, v} <> r, tail, t,
        links_kept(dx, dy, at, t, lx, ly,
          Y.and_right(Nat.is_le(neg(plus(x, u)), dx), links_clear(X{}, dx, at, t), cx),
          Y.and_right(Nat.is_le(neg(plus(y, v)), dy), links_clear(Y{}, dy, at, t), cy)))

# All of a tile but where it is: its links count from the tile itself.
type Face is Data:
  Face{block: Game.Block, rot: Game.Rot, links: +List<Y.Two<Y.Signed>>}

def tile_face(t: Game.Tile) -> Face:
  match t:
    case Game.Tile{b, +x, +y, r, ls}:
      Face{b, r, offsets(x, y, ls)}

def mark_face(m: Mark) -> Face:
  match m:
    case Mark{b, at, r, ls}:
      Face{b, r, ls}

def tile_faces(ts: +List<Game.Tile>) -> +List<Face>:
  match ts:
    case Nil{}:
      Nil{}
    case t <> more:
      tile_face(t) <> tile_faces(more)

def mark_faces(ms: +List<Mark>) -> +List<Face>:
  match ms:
    case Nil{}:
      Nil{}
    case m <> more:
      mark_face(m) <> mark_faces(more)

def face_kept(+dx: Nat, +dy: Nat, m: Mark, +cx: {mark_clear(X{}, dx, m) == True{} : Bool},
  +cy: {mark_clear(Y{}, dy, m) == True{} : Bool}) -> {tile_face(settle_mark(dx, dy, m)) == mark_face(m) : Face}:
  match m:
    case Mark{+b, +at, +r, +ls}:
      Equal.cong(+List<Y.Two<Y.Signed>>, Face, k => Face{b, r, k},
        offsets(slide(dx, along(X{}, at)), slide(dy, along(Y{}, at)), settle_links(dx, dy, at, ls)), ls,
        links_kept(dx, dy, at, ls,
          Y.and_left(Nat.is_le(neg(along(X{}, at)), dx), links_clear(X{}, dx, at, ls), cx),
          Y.and_left(Nat.is_le(neg(along(Y{}, at)), dy), links_clear(Y{}, dy, at, ls), cy),
          Y.and_right(Nat.is_le(neg(along(X{}, at)), dx), links_clear(X{}, dx, at, ls), cx),
          Y.and_right(Nat.is_le(neg(along(Y{}, at)), dy), links_clear(Y{}, dy, at, ls), cy)))

def faces_kept(+dx: Nat, +dy: Nat, ms: +List<Mark>, +cx: {clear(X{}, dx, ms) == True{} : Bool},
  +cy: {clear(Y{}, dy, ms) == True{} : Bool}) -> {tile_faces(settle_marks(dx, dy, ms)) == mark_faces(ms) : +List<Face>}:
  match ms:
    case Nil{}:
      {==}
    case +m <> +t:
      %Equal.sym(Face, tile_face(settle_mark(dx, dy, m)), mark_face(m), face_kept(dx, dy, m,
        Y.and_left(mark_clear(X{}, dx, m), clear(X{}, dx, t), cx),
        Y.and_left(mark_clear(Y{}, dy, m), clear(Y{}, dy, t), cy))) :
        {_ <> tile_faces(settle_marks(dx, dy, t)) == mark_face(m) <> mark_faces(t) : +List<Face>}
      Equal.cong(+List<Face>, +List<Face>, k => mark_face(m) <> k, tile_faces(settle_marks(dx, dy, t)), mark_faces(t),
        faces_kept(dx, dy, t, Y.and_right(mark_clear(X{}, dx, m), clear(X{}, dx, t), cx),
          Y.and_right(mark_clear(Y{}, dy, m), clear(Y{}, dy, t), cy)))

# The same tiles in the same order, and every link target is as far from its
# node as in the file.
law settle_faces:
  for p: Print
  {tile_faces(tiles(settle(p))) == mark_faces(marks(p)) : +List<Face>}

def settle_faces(p):
  match p:
    case Print{w, h, +ms}:
      faces_kept(depth(X{}, ms), depth(Y{}, ms), ms, depth_clear(X{}, ms), depth_clear(Y{}, ms))

# Without negatives nothing moves
# -------------------------------

def lift_links_clear(ls: +List<Game.Link>, a: Axis, +x: Nat, +y: Nat) ->
    {links_clear(a, 0n, Y.Two{Y.Plus{x}, Y.Plus{y}}, offsets(x, y, ls)) == True{} : Bool}:
  match ls:
    case Nil{}:
      {==}
    case Game.Link{+u, +v} <> +t:
      match a:
        case X{}:
          %Equal.sym(Y.Signed, plus(Y.Plus{x}, rel(x, u)), Y.Plus{u}, plus_rel(x, u)) :
            {Bool.and(Nat.is_le(neg(_), 0n), links_clear(X{}, 0n, Y.Two{Y.Plus{x}, Y.Plus{y}}, offsets(x, y, t))) ==
              True{} : Bool}
          lift_links_clear(t, X{}, x, y)
        case Y{}:
          %Equal.sym(Y.Signed, plus(Y.Plus{y}, rel(y, v)), Y.Plus{v}, plus_rel(y, v)) :
            {Bool.and(Nat.is_le(neg(_), 0n), links_clear(Y{}, 0n, Y.Two{Y.Plus{x}, Y.Plus{y}}, offsets(x, y, t))) ==
              True{} : Bool}
          lift_links_clear(t, Y{}, x, y)

def lift_tile_clear(a: Axis, t: Game.Tile) -> {mark_clear(a, 0n, lift_tile(t)) == True{} : Bool}:
  match a t:
    case X{} Game.Tile{b, +x, +y, r, ls}:
      lift_links_clear(ls, X{}, x, y)
    case Y{} Game.Tile{b, +x, +y, r, ls}:
      lift_links_clear(ls, Y{}, x, y)

def lift_clear(+a: Axis, ts: +List<Game.Tile>) -> {clear(a, 0n, lift_tiles(ts)) == True{} : Bool}:
  match ts:
    case Nil{}:
      {==}
    case +t <> +more:
      Y.both(mark_clear(a, 0n, lift_tile(t)), clear(a, 0n, lift_tiles(more)), lift_tile_clear(a, t),
        lift_clear(a, more))

def lift_depth(+a: Axis, +ts: +List<Game.Tile>) -> {depth(a, lift_tiles(ts)) == 0n : Nat}:
  A.le_zero(depth(a, lift_tiles(ts)), depth_least(a, 0n, lift_tiles(ts), lift_clear(a, ts)))

def lift_links_back(+x: Nat, +y: Nat, ls: +List<Game.Link>) ->
    {settle_links(0n, 0n, Y.Two{Y.Plus{x}, Y.Plus{y}}, offsets(x, y, ls)) == ls : +List<Game.Link>}:
  match ls:
    case Nil{}:
      {==}
    case Game.Link{+u, +v} <> +t:
      +tail = settle_links(0n, 0n, Y.Two{Y.Plus{x}, Y.Plus{y}}, offsets(x, y, t))
      %Equal.sym(Y.Signed, plus(Y.Plus{x}, rel(x, u)), Y.Plus{u}, plus_rel(x, u)) :
        {Game.Link{slide(0n, _), slide(0n, plus(Y.Plus{y}, rel(y, v)))} <> tail == Game.Link{u, v} <> t :
          +List<Game.Link>}
      %Equal.sym(Y.Signed, plus(Y.Plus{y}, rel(y, v)), Y.Plus{v}, plus_rel(y, v)) :
        {Game.Link{u, slide(0n, _)} <> tail == Game.Link{u, v} <> t : +List<Game.Link>}
      Equal.cong(+List<Game.Link>, +List<Game.Link>, r => Game.Link{u, v} <> r, tail, t, lift_links_back(x, y, t))

def lift_tile_back(t: Game.Tile) -> {settle_mark(0n, 0n, lift_tile(t)) == t : Game.Tile}:
  match t:
    case Game.Tile{+b, +x, +y, +r, +ls}:
      Equal.cong(+List<Game.Link>, Game.Tile, k => Game.Tile{b, x, y, r, k},
        settle_links(0n, 0n, Y.Two{Y.Plus{x}, Y.Plus{y}}, offsets(x, y, ls)), ls, lift_links_back(x, y, ls))

def lift_tiles_back(ts: +List<Game.Tile>) -> {settle_marks(0n, 0n, lift_tiles(ts)) == ts : +List<Game.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case +t <> +more:
      %Equal.sym(Game.Tile, settle_mark(0n, 0n, lift_tile(t)), t, lift_tile_back(t)) :
        {_ <> settle_marks(0n, 0n, lift_tiles(more)) == t <> more : +List<Game.Tile>}
      Equal.cong(+List<Game.Tile>, +List<Game.Tile>, k => t <> k, settle_marks(0n, 0n, lift_tiles(more)), more,
        lift_tiles_back(more))

law settle_lift:
  for l: Game.Layout
  {settle(lift(l)) == l : Game.Layout}

def settle_lift(l):
  match l:
    case Game.Layout{+w, +h, +ts}:
      +ms = lift_tiles(ts)
      %Equal.sym(Nat, depth(X{}, ms), 0n, lift_depth(X{}, ts)) :
        {Game.Layout{w, h, settle_marks(_, depth(Y{}, ms), ms)} == Game.Layout{w, h, ts} : Game.Layout}
      %Equal.sym(Nat, depth(Y{}, ms), 0n, lift_depth(Y{}, ts)) :
        {Game.Layout{w, h, settle_marks(0n, _, ms)} == Game.Layout{w, h, ts} : Game.Layout}
      Equal.cong(+List<Game.Tile>, Game.Layout, k => Game.Layout{w, h, k}, settle_marks(0n, 0n, ms), ts,
        lift_tiles_back(ts))

# Reflection
# ----------

def short_ok_of(s: Y.Signed, e: {short_fits(s) == True{} : Bool}) -> Y.short_ok(s):
  match s:
    case Y.Plus{n}:
      e
    case Y.Minus{n}:
      e

def short_fits_of(s: Y.Signed, e: Y.short_ok(s)) -> {short_fits(s) == True{} : Bool}:
  match s:
    case Y.Plus{n}:
      e
    case Y.Minus{n}:
      e

def point_ok_of(p: Y.Two<Y.Signed>, +e: {point_fits(p) == True{} : Bool}) -> Y.point_ok(p):
  match p:
    case Y.Two{+a, +b}:
      (short_ok_of(a, Y.and_left(short_fits(a), short_fits(b), e)),
        short_ok_of(b, Y.and_right(short_fits(a), short_fits(b), e)))

def point_fits_of(p: Y.Two<Y.Signed>, e: Y.point_ok(p)) -> {point_fits(p) == True{} : Bool}:
  match p:
    case Y.Two{+a, +b}:
      (x, y) = e
      Y.both(short_fits(a), short_fits(b), short_fits_of(a, x), short_fits_of(b, y))

# Range facts
# -----------

def four(-a: Bool, -b: Bool, -c: Bool, -d: Bool, e: {a == True{} : Bool}, f: {b == True{} : Bool},
  g: {c == True{} : Bool}, h: {d == True{} : Bool}) ->
    {Bool.and(a, Bool.and(b, Bool.and(c, d))) == True{} : Bool}:
  Y.both(a, Bool.and(b, Bool.and(c, d)), e, Y.both(b, Bool.and(c, d), f, Y.both(c, d, g, h)))

def four_parts(a: Bool, b: Bool, c: Bool, -d: Bool,
  +e: {Bool.and(a, Bool.and(b, Bool.and(c, d))) == True{} : Bool}) ->
    {a == True{} : Bool} & ({b == True{} : Bool} & ({c == True{} : Bool} & {d == True{} : Bool})):
  match a b c:
    case True{} True{} True{}:
      ({==}, ({==}, ({==}, e)))
    case True{} True{} False{}:
      Empty.absurd({True{} == True{} : Bool} & ({True{} == True{} : Bool} &
        ({False{} == True{} : Bool} & {d == True{} : Bool})), A.false_true(e))
    case True{} False{} o:
      Empty.absurd({True{} == True{} : Bool} & ({False{} == True{} : Bool} &
        ({o == True{} : Bool} & {d == True{} : Bool})), A.false_true(e))
    case False{} n o:
      Empty.absurd({False{} == True{} : Bool} & ({n == True{} : Bool} &
        ({o == True{} : Bool} & {d == True{} : Bool})), A.false_true(e))

# Every fact within and in_range pack, for callers that take a layout apart.
law range_parts:
  for +k: Nat
  for +w: Nat
  for +h: Nat
  for +ts: +List<Game.Tile>
  for +e: {within(k, Game.Layout{w, h, ts}) == True{} : Bool}
  {Nat.is_le(w, 128n) == True{} : Bool} & ({Nat.is_le(h, 128n) == True{} : Bool} &
    ({few(many(Game.Tile, ts)) == True{} : Bool} & {tiles_within(k, ts) == True{} : Bool}))

def range_parts(k, w, h, ts, e):
  four_parts(Nat.is_le(w, 128n), Nat.is_le(h, 128n), few(many(Game.Tile, ts)), tiles_within(k, ts), e)

law range_of:
  for +k: Nat
  for +w: Nat
  for +h: Nat
  for +ts: +List<Game.Tile>
  for a: {Nat.is_le(w, 128n) == True{} : Bool}
  for b: {Nat.is_le(h, 128n) == True{} : Bool}
  for c: {few(many(Game.Tile, ts)) == True{} : Bool}
  for d: {tiles_within(k, ts) == True{} : Bool}
  {within(k, Game.Layout{w, h, ts}) == True{} : Bool}

def range_of(k, w, h, ts, a, b, c, d):
  four(Nat.is_le(w, 128n), Nat.is_le(h, 128n), few(many(Game.Tile, ts)), tiles_within(k, ts), a, b, c, d)

# few(n) is n <= 2^14.
def half_pred(p: Nat) -> {Nat.is_le(Y.half(1n+p), p) == True{} : Bool}:
  match p:
    case 0n:
      {==}
    case 1n+q:
      match q:
        case 0n:
          {==}
        case 1n++r:
          A.le_trans(1n+Y.half(1n+r), 1n+r, 2n+r, half_pred(r), A.le_succ(1n+r))

def fit_succ(k: Nat, +p: Nat, ok: Y.fits(k, p)) -> Y.fits(1n+k, 1n+p):
  Y.fits_le(k, Y.half(1n+p), p, half_pred(p), ok)

def fit_wider(k: Nat, +n: Nat, ok: Y.fits(k, n)) -> Y.fits(1n+k, n):
  match k:
    case 0n:
      %Equal.sym(Nat, n, 0n, Y.zero_only(n, ok)) : Y.fits(1n, _)
      {==}
    case 1n+p:
      fit_wider(p, Y.half(n), ok)

def few_fits(n: Nat, ok: {few(n) == True{} : Bool}) -> Y.fits(16n, n):
  match n:
    case 0n:
      {==}
    case 1n++p:
      fit_wider(15n, 1n+p, fit_succ(14n, p, ok))

def upto_le(k: Nat, m: Nat, n: Nat, le: {Nat.is_le(m, n) == True{} : Bool}, ok: {upto(k, n) == True{} : Bool}) ->
    {upto(k, m) == True{} : Bool}:
  match m:
    case 0n:
      {==}
    case 1n++p:
      match n:
        case 0n:
          Empty.absurd({Y.fit(k, p) == True{} : Bool}, A.false_true(le))
        case 1n++q:
          Y.fits_le(k, p, q, le, ok)

def upto_wider(k: Nat, n: Nat, ok: {upto(k, n) == True{} : Bool}) -> {upto(1n+k, n) == True{} : Bool}:
  match n:
    case 0n:
      {==}
    case 1n++p:
      fit_wider(k, p, ok)

def zero_fits(k: Nat) -> Y.fits(k, 0n):
  match k:
    case 0n:
      {==}
    case 1n+p:
      zero_fits(p)

def upto_fits(k: Nat, n: Nat, ok: {upto(k, n) == True{} : Bool}) -> Y.fits(1n+k, n):
  match n:
    case 0n:
      zero_fits(1n+k)
    case 1n++p:
      fit_succ(k, p, ok)

def double_add(n: Nat) -> {Nat.add(n, n) == Nat.double(n) : Nat}:
  match n:
    case 0n:
      {==}
    case 1n++p:
      A.succ_cong(Nat.add(p, 1n+p), 1n+Nat.double(p),
        Equal.trans(Nat, Nat.add(p, 1n+p), 1n+Nat.add(p, p), 1n+Nat.double(p), A.add_succ(p, p),
          A.succ_cong(Nat.add(p, p), Nat.double(p), double_add(p))))

def fits_lt(+k: Nat, +n: Nat, ok: Y.fits(k, n)) -> {Nat.is_lt(n, Y.pow2(k)) == True{} : Bool}:
  %Y.fit_lt(k, n) : {_ == True{} : Bool}
  ok

# a, b < 2^k gives a + b + 1 < 2^(k+1).
def fits_add(+k: Nat, +a: Nat, +b: Nat, x: Y.fits(k, a), y: Y.fits(k, b)) -> Y.fits(1n+k, 1n+Nat.add(a, b)):
  +m = Y.pow2(k)
  %Equal.sym(Bool, Y.fit(1n+k, 1n+Nat.add(a, b)), Nat.is_lt(1n+Nat.add(a, b), Nat.double(m)),
    Y.fit_lt(1n+k, 1n+Nat.add(a, b))) : {_ == True{} : Bool}
  %double_add(m) : {Nat.is_lt(1n+Nat.add(a, b), _) == True{} : Bool}
  A.lt_of_succ_le(1n+Nat.add(a, b), Nat.add(m, m),
    %A.add_succ(a, b) : {Nat.is_le(1n+_, Nat.add(m, m)) == True{} : Bool}
    A.add_le_add(1n+a, m, 1n+b, m, A.succ_le_of_lt(a, m, fits_lt(k, a, x)), A.succ_le_of_lt(b, m, fits_lt(k, b, y))))

def upto_add(+k: Nat, a: Nat, +b: Nat, +x: {upto(k, a) == True{} : Bool}, +y: {upto(k, b) == True{} : Bool}) ->
    {upto(1n+k, Nat.add(a, b)) == True{} : Bool}:
  match a:
    case 0n:
      upto_wider(k, b, y)
    case 1n++p:
      match b:
        case 0n:
          %Equal.sym(Nat, Nat.add(p, 0n), p, A.add_zero(p)) : Y.fits(1n+k, _)
          fit_wider(k, p, x)
        case 1n++q:
          %Equal.sym(Nat, Nat.add(p, 1n+q), 1n+Nat.add(p, q), A.add_succ(p, q)) : Y.fits(1n+k, _)
          fits_add(k, p, q, x, y)

def neg_rel_le(n: Nat, p: Nat) -> {Nat.is_le(neg(rel(n, p)), n) == True{} : Bool}:
  match n:
    case 0n:
      {==}
    case 1n++m:
      match p:
        case 0n:
          A.le_refl(m)
        case 1n++q:
          A.le_trans(neg(rel(m, q)), m, 1n+m, neg_rel_le(m, q), A.le_succ(m))

def neg_upto(s: Y.Signed, ok: {short_fits(s) == True{} : Bool}) -> {upto(15n, neg(s)) == True{} : Bool}:
  match s:
    case Y.Plus{n}:
      {==}
    case Y.Minus{n}:
      ok

def plus_upto(+a: Y.Signed, +b: Y.Signed, x: {short_fits(a) == True{} : Bool},
  y: {short_fits(b) == True{} : Bool}) -> {upto(16n, neg(plus(a, b))) == True{} : Bool}:
  +n = Nat.add(neg(a), neg(b))
  upto_le(16n, neg(plus(a, b)), n, neg_rel_le(n, Nat.add(pos(a), pos(b))),
    upto_add(15n, neg(a), neg(b), neg_upto(a, x), neg_upto(b, y)))

def max_le_r(a: Nat, b: Nat, le: {Nat.is_le(a, b) == True{} : Bool}) -> {Nat.max(a, b) == b : Nat}:
  match a:
    case 0n:
      {==}
    case 1n++p:
      match b:
        case 0n:
          Empty.absurd({1n+p == 0n : Nat}, A.false_true(le))
        case 1n++q:
          A.succ_cong(Nat.max(p, q), q, max_le_r(p, q, le))

def max_le_l(a: Nat, b: Nat, lt: {Nat.is_lt(b, a) == True{} : Bool}) -> {Nat.max(a, b) == a : Nat}:
  match a:
    case 0n:
      match b:
        case 0n:
          {==}
        case 1n+q:
          Empty.absurd({1n+q == 0n : Nat}, A.false_true(lt))
    case 1n++p:
      match b:
        case 0n:
          {==}
        case 1n++q:
          A.succ_cong(Nat.max(p, q), p, max_le_l(p, q, lt))

def max_pick(-k: Nat, +a: Nat, +b: Nat,
  o: {Nat.is_le(a, b) == True{} : Bool} | {Nat.is_lt(b, a) == True{} : Bool},
  x: {upto(k, a) == True{} : Bool}, y: {upto(k, b) == True{} : Bool}) ->
    {upto(k, Nat.max(a, b)) == True{} : Bool}:
  match o:
    case Inl{le}:
      %Equal.sym(Nat, Nat.max(a, b), b, max_le_r(a, b, le)) : {upto(k, _) == True{} : Bool}
      y
    case Inr{lt}:
      %Equal.sym(Nat, Nat.max(a, b), a, max_le_l(a, b, lt)) : {upto(k, _) == True{} : Bool}
      x

def max_upto(+k: Nat, a: Nat, b: Nat, x: {upto(k, a) == True{} : Bool}, y: {upto(k, b) == True{} : Bool}) ->
    {upto(k, Nat.max(a, b)) == True{} : Bool}:
  +m = a
  +n = b
  max_pick(k, m, n, A.le_or_gt(m, n), x, y)

def along_fits(a: Axis, p: Y.Two<Y.Signed>, +ok: {point_fits(p) == True{} : Bool}) ->
    {short_fits(along(a, p)) == True{} : Bool}:
  match a p:
    case X{} Y.Two{+x, +y}:
      Y.and_left(short_fits(x), short_fits(y), ok)
    case Y{} Y.Two{+x, +y}:
      Y.and_right(short_fits(x), short_fits(y), ok)

def links_depth_upto(+a: Axis, +at: Y.Two<Y.Signed>, ls: +List<Y.Two<Y.Signed>>,
  +oa: {point_fits(at) == True{} : Bool}, +ok: {points_fit(ls) == True{} : Bool}) ->
    {upto(16n, links_depth(a, at, ls)) == True{} : Bool}:
  match ls:
    case Nil{}:
      {==}
    case +l <> +t:
      max_upto(16n, neg(plus(along(a, at), along(a, l))), links_depth(a, at, t),
        plus_upto(along(a, at), along(a, l), along_fits(a, at, oa),
          along_fits(a, l, Y.and_left(point_fits(l), points_fit(t), ok))),
        links_depth_upto(a, at, t, oa, Y.and_right(point_fits(l), points_fit(t), ok)))

def no_links_parts(ls: +List<Y.Two<Y.Signed>>, e: {no_links(ls) == True{} : Bool}) ->
    Y.fits(8n, many(Y.Two<Y.Signed>, ls)) & {points_fit(ls) == True{} : Bool}:
  match ls:
    case Nil{}:
      ({==}, {==})
    case +l <> +t:
      Empty.absurd(Y.fits(8n, many(Y.Two<Y.Signed>, l <> t)) & {points_fit(l <> t) == True{} : Bool},
        A.false_true(e))

def aims_parts(b: Game.Block, ls: +List<Y.Two<Y.Signed>>, +e: {aims_ok(b, ls) == True{} : Bool}) ->
    Y.fits(8n, many(Y.Two<Y.Signed>, ls)) & {points_fit(ls) == True{} : Bool}:
  match b ls:
    case Game.Node{} +ms:
      (Y.and_left(Y.fit(8n, many(Y.Two<Y.Signed>, ms)), points_fit(ms), e),
        Y.and_right(Y.fit(8n, many(Y.Two<Y.Signed>, ms)), points_fit(ms), e))
    case Game.Smelter{} +ms:
      no_links_parts(ms, e)
    case Game.Conveyor{} +ms:
      no_links_parts(ms, e)
    case Game.Titanium{} +ms:
      no_links_parts(ms, e)

def aims_fit(b: Game.Block, +ls: +List<Y.Two<Y.Signed>>, e: {aims_ok(b, ls) == True{} : Bool}) ->
    {points_fit(ls) == True{} : Bool}:
  second(Y.fits(8n, many(Y.Two<Y.Signed>, ls)), {points_fit(ls) == True{} : Bool}, aims_parts(b, ls, e))

def mark_depth_upto(+a: Axis, m: Mark, +ok: {mark_ok(m) == True{} : Bool}) ->
    {upto(16n, mark_depth(a, m)) == True{} : Bool}:
  match m:
    case Mark{+b, +at, r, +ls}:
      +oa = Y.and_left(point_fits(at), aims_ok(b, ls), ok)
      max_upto(16n, neg(along(a, at)), links_depth(a, at, ls),
        upto_wider(15n, neg(along(a, at)), neg_upto(along(a, at), along_fits(a, at, oa))),
        links_depth_upto(a, at, ls, oa, aims_fit(b, ls, Y.and_right(point_fits(at), aims_ok(b, ls), ok))))

# A shift is at most 2^16: a short plus a short.
def depth_upto(+a: Axis, ms: +List<Mark>, +ok: {marks_ok(ms) == True{} : Bool}) ->
    {upto(16n, depth(a, ms)) == True{} : Bool}:
  match ms:
    case Nil{}:
      {==}
    case +m <> +t:
      max_upto(16n, mark_depth(a, m), depth(a, t),
        mark_depth_upto(a, m, Y.and_left(mark_ok(m), marks_ok(t), ok)),
        depth_upto(a, t, Y.and_right(mark_ok(m), marks_ok(t), ok)))

def slide_plus(d: Nat, +n: Nat, od: {upto(16n, d) == True{} : Bool}, on: Y.fits(15n, n)) ->
    Y.fits(17n, Nat.add(d, n)):
  match d:
    case 0n:
      fit_wider(16n, n, fit_wider(15n, n, on))
    case 1n++e:
      fits_add(16n, e, n, od, fit_wider(15n, n, on))

def sub_le(d: Nat, m: Nat) -> {Nat.is_le(Nat.sub(d, m), d) == True{} : Bool}:
  match d m:
    case 0n _:
      {==}
    case 1n++e 0n:
      A.le_refl(e)
    case 1n++e 1n++k:
      A.le_trans(Nat.sub(e, k), e, 1n+e, sub_le(e, k), A.le_succ(e))

def slide_fits(+d: Nat, s: Y.Signed, od: {upto(16n, d) == True{} : Bool}, os: {short_fits(s) == True{} : Bool}) ->
    Y.fits(17n, slide(d, s)):
  match s:
    case Y.Plus{+n}:
      slide_plus(d, n, od, os)
    case Y.Minus{+n}:
      Y.fits_le(17n, Nat.sub(d, 1n+n), d, sub_le(d, 1n+n), upto_fits(16n, d, od))

def mark_within(+dx: Nat, +dy: Nat, m: Mark, +ox: {upto(16n, dx) == True{} : Bool},
  +oy: {upto(16n, dy) == True{} : Bool}, +cx: {mark_clear(X{}, dx, m) == True{} : Bool},
  +cy: {mark_clear(Y{}, dy, m) == True{} : Bool}, +ok: {mark_ok(m) == True{} : Bool}) ->
    {tile_within(17n, settle_mark(dx, dy, m)) == True{} : Bool}:
  match m:
    case Mark{+b, +at, r, +ls}:
      +x = slide(dx, along(X{}, at))
      +y = slide(dy, along(Y{}, at))
      +out = offsets(x, y, settle_links(dx, dy, at, ls))
      +oa = Y.and_left(point_fits(at), aims_ok(b, ls), ok)
      Y.both(Y.fit(17n, x), Bool.and(Y.fit(17n, y), aims_ok(b, out)),
        slide_fits(dx, along(X{}, at), ox, along_fits(X{}, at, oa)),
        Y.both(Y.fit(17n, y), aims_ok(b, out), slide_fits(dy, along(Y{}, at), oy, along_fits(Y{}, at, oa)),
          %Equal.sym(+List<Y.Two<Y.Signed>>, out, ls, links_kept(dx, dy, at, ls,
            Y.and_left(Nat.is_le(neg(along(X{}, at)), dx), links_clear(X{}, dx, at, ls), cx),
            Y.and_left(Nat.is_le(neg(along(Y{}, at)), dy), links_clear(Y{}, dy, at, ls), cy),
            Y.and_right(Nat.is_le(neg(along(X{}, at)), dx), links_clear(X{}, dx, at, ls), cx),
            Y.and_right(Nat.is_le(neg(along(Y{}, at)), dy), links_clear(Y{}, dy, at, ls), cy))) :
            {aims_ok(b, _) == True{} : Bool}
          Y.and_right(point_fits(at), aims_ok(b, ls), ok)))

def marks_within(+dx: Nat, +dy: Nat, ms: +List<Mark>, +ox: {upto(16n, dx) == True{} : Bool},
  +oy: {upto(16n, dy) == True{} : Bool}, +cx: {clear(X{}, dx, ms) == True{} : Bool},
  +cy: {clear(Y{}, dy, ms) == True{} : Bool}, +ok: {marks_ok(ms) == True{} : Bool}) ->
    {tiles_within(17n, settle_marks(dx, dy, ms)) == True{} : Bool}:
  match ms:
    case Nil{}:
      {==}
    case +m <> +t:
      Y.both(tile_within(17n, settle_mark(dx, dy, m)), tiles_within(17n, settle_marks(dx, dy, t)),
        mark_within(dx, dy, m, ox, oy, Y.and_left(mark_clear(X{}, dx, m), clear(X{}, dx, t), cx),
          Y.and_left(mark_clear(Y{}, dy, m), clear(Y{}, dy, t), cy), Y.and_left(mark_ok(m), marks_ok(t), ok)),
        marks_within(dx, dy, t, ox, oy, Y.and_right(mark_clear(X{}, dx, m), clear(X{}, dx, t), cx),
          Y.and_right(mark_clear(Y{}, dy, m), clear(Y{}, dy, t), cy), Y.and_right(mark_ok(m), marks_ok(t), ok)))

def many_settle(+dx: Nat, +dy: Nat, ms: +List<Mark>) ->
    {many(Game.Tile, settle_marks(dx, dy, ms)) == many(Mark, ms) : Nat}:
  match ms:
    case Nil{}:
      {==}
    case m <> +t:
      A.succ_cong(many(Game.Tile, settle_marks(dx, dy, t)), many(Mark, t), many_settle(dx, dy, t))

def settle_parts(+w: Nat, +h: Nat, +ms: +List<Mark>,
  parts: {Nat.is_le(w, 128n) == True{} : Bool} & ({Nat.is_le(h, 128n) == True{} : Bool} &
    ({few(many(Mark, ms)) == True{} : Bool} & {marks_ok(ms) == True{} : Bool}))) ->
    {within(17n, settle(Print{w, h, ms})) == True{} : Bool}:
  (a, more) = parts
  (b, last) = more
  (c, rest) = last
  +d = {rest : {marks_ok(ms) == True{} : Bool}}
  +dx = depth(X{}, ms)
  +dy = depth(Y{}, ms)
  range_of(17n, w, h, settle_marks(dx, dy, ms), a, b,
    %Equal.sym(Nat, many(Game.Tile, settle_marks(dx, dy, ms)), many(Mark, ms), many_settle(dx, dy, ms)) :
      {few(_) == True{} : Bool}
    c,
    marks_within(dx, dy, ms, depth_upto(X{}, ms, d), depth_upto(Y{}, ms, d), depth_clear(X{}, ms),
      depth_clear(Y{}, ms), d))

# Positions are shorts plus a shift of at most 2^16.
law settle_range:
  for p: Print
  for ok: {print_ok(p) == True{} : Bool}
  {within(17n, settle(p)) == True{} : Bool}

def settle_range(p, ok):
  match p:
    case Print{+w, +h, +ms}:
      settle_parts(w, h, ms,
        four_parts(Nat.is_le(w, 128n), Nat.is_le(h, 128n), few(many(Mark, ms)), marks_ok(ms), ok))

def lift_mark_ok(t: Game.Tile, +ok: {tile_within(15n, t) == True{} : Bool}) ->
    {mark_ok(lift_tile(t)) == True{} : Bool}:
  match t:
    case Game.Tile{+b, +x, +y, r, +ls}:
      +out = offsets(x, y, ls)
      +more = Y.and_right(Y.fit(15n, x), Bool.and(Y.fit(15n, y), aims_ok(b, out)), ok)
      Y.both(Bool.and(Y.fit(15n, x), Y.fit(15n, y)), aims_ok(b, out),
        Y.both(Y.fit(15n, x), Y.fit(15n, y),
          Y.and_left(Y.fit(15n, x), Bool.and(Y.fit(15n, y), aims_ok(b, out)), ok),
          Y.and_left(Y.fit(15n, y), aims_ok(b, out), more)),
        Y.and_right(Y.fit(15n, y), aims_ok(b, out), more))

def lift_marks_ok(ts: +List<Game.Tile>, +ok: {tiles_within(15n, ts) == True{} : Bool}) ->
    {marks_ok(lift_tiles(ts)) == True{} : Bool}:
  match ts:
    case Nil{}:
      {==}
    case +t <> +more:
      Y.both(mark_ok(lift_tile(t)), marks_ok(lift_tiles(more)),
        lift_mark_ok(t, Y.and_left(tile_within(15n, t), tiles_within(15n, more), ok)),
        lift_marks_ok(more, Y.and_right(tile_within(15n, t), tiles_within(15n, more), ok)))

def many_lift(ts: +List<Game.Tile>) -> {many(Mark, lift_tiles(ts)) == many(Game.Tile, ts) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case t <> +more:
      A.succ_cong(many(Mark, lift_tiles(more)), many(Game.Tile, more), many_lift(more))

def lift_parts(+w: Nat, +h: Nat, +ts: +List<Game.Tile>,
  parts: {Nat.is_le(w, 128n) == True{} : Bool} & ({Nat.is_le(h, 128n) == True{} : Bool} &
    ({few(many(Game.Tile, ts)) == True{} : Bool} & {tiles_within(15n, ts) == True{} : Bool}))) ->
    {print_ok(Print{w, h, lift_tiles(ts)}) == True{} : Bool}:
  (a, more) = parts
  (b, last) = more
  (c, d) = last
  +ms = lift_tiles(ts)
  four(Nat.is_le(w, 128n), Nat.is_le(h, 128n), few(many(Mark, ms)), marks_ok(ms), a, b,
    %Equal.sym(Nat, many(Mark, ms), many(Game.Tile, ts), many_lift(ts)) : {few(_) == True{} : Bool}
    c, lift_marks_ok(ts, d))

law lift_range:
  for l: Game.Layout
  for ok: {in_range(l) == True{} : Bool}
  {print_ok(lift(l)) == True{} : Bool}

def lift_range(l, ok):
  match l:
    case Game.Layout{+w, +h, +ts}:
      lift_parts(w, h, ts, range_parts(15n, w, h, ts, ok))

# Reading what was written
# ------------------------

def short_side(+n: Nat, le: {Nat.is_le(n, 128n) == True{} : Bool}) -> {side(n) == n : Nat}:
  %Equal.sym(Bool, Nat.is_le(n, 32767n), True{}, A.le_trans(n, 128n, 32767n, le, {==})) : {side_of(_, n) == n : Nat}
  {==}

def side_sound(+n: Nat, +rest: +List<U32>, +le: {Nat.is_le(n, 128n) == True{} : Bool}) ->
    {read_side(Y.cat(Y.write_nat(2n, n), rest)) == Some{(n, rest)} : Y.Read(Nat)}:
  %Equal.sym(Y.Read(Nat), Y.read_nat(2n, Y.cat(Y.write_nat(2n, n), rest)), Some{(n, rest)},
    Y.nat_sound(2n, n, rest, Y.fits_le(16n, n, 128n, le, {==}))) :
    {then(Nat, Nat, _, side_keep) == Some{(n, rest)} : Y.Read(Nat)}
  %Equal.sym(Nat, side(n), n, short_side(n, le)) : {side_end(_, rest) == Some{(n, rest)} : Y.Read(Nat)}
  %Equal.sym(Bool, Nat.is_le(n, 128n), True{}, le) :
    {keep(Nat, _, n, rest) == Some{(n, rest)} : Y.Read(Nat)}
  {==}

def total_sound(+n: Nat, +rest: +List<U32>, +ok: {few(n) == True{} : Bool}) ->
    {read_total(Y.cat(Y.write_halves(Y.Two{0n, n}), rest)) == Some{(n, rest)} : Y.Read(Nat)}:
  %Equal.sym(Y.Read(Y.Two<Nat>), Y.read_halves(Y.cat(Y.write_halves(Y.Two{0n, n}), rest)),
    Some{(Y.Two{0n, n}, rest)}, Y.halves_sound(Y.Two{0n, n}, rest, ({==}, few_fits(n, ok)))) :
    {then(Nat, Nat, then(Y.Two<Nat>, Nat, _, small_int), few_keep) == Some{(n, rest)} : Y.Read(Nat)}
  %Equal.sym(Bool, few(n), True{}, ok) :
    {keep(Nat, _, n, rest) == Some{(n, rest)} : Y.Read(Nat)}
  {==}

def table_sound(+rest: +List<U32>) ->
    {read_table(write_table(rest)) == Some{(table(), rest)} : Y.Read(+List<Entry>)}:
  {==}

def points_sound(ps: +List<Y.Two<Y.Signed>>, +rest: +List<U32>, +ok: {points_fit(ps) == True{} : Bool}) ->
    {read_points(many(Y.Two<Y.Signed>, ps), write_points(ps, rest)) ==
      Some{(ps, rest)} : Y.Read(+List<Y.Two<Y.Signed>>)}:
  match ps:
    case Nil{}:
      {==}
    case +p <> +t:
      %Equal.sym(Y.Read(Y.Two<Y.Signed>), Y.read_point(Y.cat(Y.write_point(p), write_points(t, rest))),
        Some{(p, write_points(t, rest))}, Y.point_sound(p, write_points(t, rest),
          point_ok_of(p, Y.and_left(point_fits(p), points_fit(t), ok)))) :
        {then(Y.Two<Y.Signed>, +List<Y.Two<Y.Signed>>, _,
          +at => +r => put_point(at, read_points(many(Y.Two<Y.Signed>, t), r))) ==
            Some{(p <> t, rest)} : Y.Read(+List<Y.Two<Y.Signed>>)}
      %Equal.sym(Y.Read(+List<Y.Two<Y.Signed>>),
        read_points(many(Y.Two<Y.Signed>, t), write_points(t, rest)), Some{(t, rest)},
        points_sound(t, rest, Y.and_right(point_fits(p), points_fit(t), ok))) :
        {put_point(p, _) == Some{(p <> t, rest)} : Y.Read(+List<Y.Two<Y.Signed>>)}
      {==}

def config_of(ps: +List<Y.Two<Y.Signed>>) -> Config:
  match ps:
    case Nil{}:
      Plain{}
    case p <> t:
      Points{p <> t}

def config_sound(ps: +List<Y.Two<Y.Signed>>, +rest: +List<U32>,
  len: Y.fits(8n, many(Y.Two<Y.Signed>, ps)), ok: {points_fit(ps) == True{} : Bool}) ->
    {read_config(False{}, write_config(ps, rest)) == Some{(config_of(ps), rest)} : Y.Read(Config)}:
  match ps:
    case Nil{}:
      {==}
    case +p <> +t:
      +n = many(Y.Two<Y.Signed>, p <> t)
      +bytes = write_points(p <> t, rest)
      %Equal.sym(Y.Read(Nat), Y.read_nat(1n, Y.cat(Y.write_nat(1n, n), bytes)), Some{(n, bytes)},
        Y.nat_sound(1n, n, bytes, len)) :
        {then(Nat, Config, _, pairs) == Some{(Points{p <> t}, rest)} : Y.Read(Config)}
      %Equal.sym(Y.Read(+List<Y.Two<Y.Signed>>), read_points(n, bytes), Some{(p <> t, rest)},
        points_sound(p <> t, rest, ok)) :
        {then(+List<Y.Two<Y.Signed>>, Config, _, points) == Some{(Points{p <> t}, rest)} : Y.Read(Config)}
      {==}

def links_sound(b: Game.Block, ls: +List<Y.Two<Y.Signed>>, e: {aims_ok(b, ls) == True{} : Bool}) ->
    {links_of(b, config_of(ls)) == Some{ls} : Maybe<&2, +List<Y.Two<Y.Signed>>>}:
  match b ls:
    case Game.Node{} Nil{}:
      {==}
    case Game.Node{} l <> t:
      {==}
    case Game.Smelter{} Nil{}:
      {==}
    case Game.Conveyor{} Nil{}:
      {==}
    case Game.Titanium{} Nil{}:
      {==}
    case Game.Smelter{} l <> t:
      Empty.absurd({Some{Nil{}} == Some{l <> t} : Maybe<&2, +List<Y.Two<Y.Signed>>>}, A.false_true(e))
    case Game.Conveyor{} l <> t:
      Empty.absurd({Some{Nil{}} == Some{l <> t} : Maybe<&2, +List<Y.Two<Y.Signed>>>}, A.false_true(e))
    case Game.Titanium{} l <> t:
      Empty.absurd({Some{Nil{}} == Some{l <> t} : Maybe<&2, +List<Y.Two<Y.Signed>>>}, A.false_true(e))

def index_sound(b: Game.Block, +rest: +List<U32>) ->
    {read_tile(table(), False{}, index(b) <> rest) ==
      then(Y.Two<Y.Signed>, Maybe<&2, Mark>, Y.read_point(rest),
        tile_config(Some{Ours{b}}, False{})) : Y.Read(Maybe<&2, Mark>)}:
  match b:
    case Game.Smelter{}:
      {==}
    case Game.Conveyor{}:
      {==}
    case Game.Titanium{}:
      {==}
    case Game.Node{}:
      {==}

def rot_sound(+k: Maybe<&2, Entry>, +at: Y.Two<Y.Signed>, +c: Config, rot: Game.Rot, +rest: +List<U32>) ->
    {tile_rot(k, at, c, turns(rot) <> rest) ==
      pack(Maybe<&2, Mark>, seen(k, at, c, rot), rest) : Y.Read(Maybe<&2, Mark>)}:
  match rot:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def mark_sound(m: Mark, +rest: +List<U32>, +ok: {mark_ok(m) == True{} : Bool}) ->
    {read_tile(table(), False{}, write_mark(m, rest)) == Some{(Some{m}, rest)} : Y.Read(Maybe<&2, Mark>)}:
  match m:
    case Mark{+b, +at, +rot, +ls}:
      +tail = {turns(rot) <> rest : +List<U32>}
      +more = write_config(ls, tail)
      +good = Y.and_right(point_fits(at), aims_ok(b, ls), ok)
      -goal = {Some{(Some{Mark{b, at, rot, ls}}, rest)} : Y.Read(Maybe<&2, Mark>)}
      %Equal.sym(Y.Read(Maybe<&2, Mark>), read_tile(table(), False{}, index(b) <> Y.cat(Y.write_point(at), more)),
        then(Y.Two<Y.Signed>, Maybe<&2, Mark>, Y.read_point(Y.cat(Y.write_point(at), more)),
          tile_config(Some{Ours{b}}, False{})),
        index_sound(b, Y.cat(Y.write_point(at), more))) : {_ == goal : Y.Read(Maybe<&2, Mark>)}
      %Equal.sym(Y.Read(Y.Two<Y.Signed>), Y.read_point(Y.cat(Y.write_point(at), more)), Some{(at, more)},
        Y.point_sound(at, more, point_ok_of(at, Y.and_left(point_fits(at), aims_ok(b, ls), ok)))) :
        {then(Y.Two<Y.Signed>, Maybe<&2, Mark>, _, tile_config(Some{Ours{b}}, False{})) ==
          goal : Y.Read(Maybe<&2, Mark>)}
      %Equal.sym(Y.Read(Config), read_config(False{}, more), Some{(config_of(ls), tail)},
        config_sound(ls, tail,
          first(Y.fits(8n, many(Y.Two<Y.Signed>, ls)), {points_fit(ls) == True{} : Bool}, aims_parts(b, ls, good)),
          second(Y.fits(8n, many(Y.Two<Y.Signed>, ls)), {points_fit(ls) == True{} : Bool},
            aims_parts(b, ls, good)))) :
        {then(Config, Maybe<&2, Mark>, _, tile_rot(Some{Ours{b}}, at)) == goal : Y.Read(Maybe<&2, Mark>)}
      %Equal.sym(Y.Read(Maybe<&2, Mark>), tile_rot(Some{Ours{b}}, at, config_of(ls), tail),
        pack(Maybe<&2, Mark>, seen(Some{Ours{b}}, at, config_of(ls), rot), rest),
        rot_sound(Some{Ours{b}}, at, config_of(ls), rot, rest)) : {_ == goal : Y.Read(Maybe<&2, Mark>)}
      %Equal.sym(Maybe<&2, +List<Y.Two<Y.Signed>>>, links_of(b, config_of(ls)), Some{ls},
        links_sound(b, ls, good)) :
        {pack(Maybe<&2, Mark>, mark_of(b, at, rot, _), rest) == goal : Y.Read(Maybe<&2, Mark>)}
      {==}

def marks_sound(ms: +List<Mark>, +rest: +List<U32>, +ok: {marks_ok(ms) == True{} : Bool}) ->
    {read_tiles(many(Mark, ms), table(), False{}, write_marks(ms, rest)) ==
      Some{(ms, rest)} : Y.Read(+List<Mark>)}:
  match ms:
    case Nil{}:
      {==}
    case +m <> +more:
      %Equal.sym(Y.Read(Maybe<&2, Mark>), read_tile(table(), False{}, write_mark(m, write_marks(more, rest))),
        Some{(Some{m}, write_marks(more, rest))},
        mark_sound(m, write_marks(more, rest), Y.and_left(mark_ok(m), marks_ok(more), ok))) :
        {then(Maybe<&2, Mark>, +List<Mark>, _,
          +a => +r => put_mark(a, read_tiles(many(Mark, more), table(), False{}, r))) ==
            Some{(m <> more, rest)} : Y.Read(+List<Mark>)}
      %Equal.sym(Y.Read(+List<Mark>), read_tiles(many(Mark, more), table(), False{}, write_marks(more, rest)),
        Some{(more, rest)}, marks_sound(more, rest, Y.and_right(mark_ok(m), marks_ok(more), ok))) :
        {put_mark(Some{m}, _) == Some{(m <> more, rest)} : Y.Read(+List<Mark>)}
      {==}

def all_sound(+w: Nat, +h: Nat, +ms: +List<Mark>, +rest: +List<U32>,
  parts: {Nat.is_le(w, 128n) == True{} : Bool} & ({Nat.is_le(h, 128n) == True{} : Bool} &
    ({few(many(Mark, ms)) == True{} : Bool} & {marks_ok(ms) == True{} : Bool}))) ->
    {read_all(False{}, print_then(Print{w, h, ms}, rest)) ==
      Some{(Print{w, h, ms}, rest)} : Y.Read(Print)}:
  (okw, more) = parts
  (okh, last) = more
  (+okn, okt) = last
  +n = many(Mark, ms)
  +d = write_marks(ms, rest)
  +c = Y.cat(Y.write_halves(Y.Two{0n, n}), d)
  +b = {0 <> write_table(c) : +List<U32>}
  +a = Y.cat(Y.write_nat(2n, h), b)
  -goal = {Some{(Print{w, h, ms}, rest)} : Y.Read(Print)}
  %Equal.sym(Y.Read(Nat), read_side(Y.cat(Y.write_nat(2n, w), a)), Some{(w, a)}, side_sound(w, a, okw)) :
    {then(Nat, Print, _, after_width(False{})) == goal : Y.Read(Print)}
  %Equal.sym(Y.Read(Nat), read_side(a), Some{(h, b)}, side_sound(h, b, okh)) :
    {then(Nat, Print, _, after_height(False{}, w)) == goal : Y.Read(Print)}
  %Equal.sym(Y.Read(+List<Entry>), read_table(write_table(c)), Some{(table(), c)}, table_sound(c)) :
    {then(+List<Entry>, Print, _, after_table(w, h, False{})) == goal : Y.Read(Print)}
  %Equal.sym(Y.Read(Nat), read_total(c), Some{(n, d)}, total_sound(n, d, okn)) :
    {then(Nat, Print, _, after_total(w, h, False{}, table())) == goal : Y.Read(Print)}
  %Equal.sym(Y.Read(+List<Mark>), read_tiles(n, table(), False{}, d), Some{(ms, rest)},
    marks_sound(ms, rest, okt)) :
    {then(+List<Mark>, Print, _, print(w, h)) == goal : Y.Read(Print)}
  {==}

def then_sound(p: Print, +rest: +List<U32>, ok: {print_ok(p) == True{} : Bool}, legal: Y.raw(rest)) ->
    {read_print(print_then(p, rest)) == Some{p} : Maybe<&2, Print>}:
  match p:
    case Print{+w, +h, +ms}:
      %Equal.sym(Y.Read(Print), read_all(False{}, print_then(Print{w, h, ms}, rest)),
        Some{(Print{w, h, ms}, rest)}, all_sound(w, h, ms, rest,
          four_parts(Nat.is_le(w, 128n), Nat.is_le(h, 128n), few(many(Mark, ms)), marks_ok(ms), ok))) :
        {finish(_) == Some{Print{w, h, ms}} : Maybe<&2, Print>}
      %Equal.sym(Bool, Y.all_bytes(rest), True{}, legal) :
        {gate(_, Print{w, h, ms}) == Some{Print{w, h, ms}} : Maybe<&2, Print>}
      {==}

# The file's own coordinates are the ones read_print gives.
law print_write:
  for p: Print
  for ok: {print_ok(p) == True{} : Bool}
  {read_print(write_print(p)) == Some{p} : Maybe<&2, Print>}

def print_write(p, ok):
  then_sound(p, Nil{}, ok, {==})

def lift_sound(+l: Game.Layout, +rest: +List<U32>, ok: {in_range(l) == True{} : Bool}, legal: Y.raw(rest)) ->
    {body(print_then(lift(l), rest)) == Some{l} : Maybe<&2, Game.Layout>}:
  %Equal.sym(Maybe<&2, Print>, read_print(print_then(lift(l), rest)), Some{lift(l)},
    then_sound(lift(l), rest, lift_range(l, ok), legal)) : {settled(_) == Some{l} : Maybe<&2, Game.Layout>}
  Equal.cong(Game.Layout, Maybe<&2, Game.Layout>, k => Some{k}, settle(lift(l)), l, settle_lift(l))

law body_write:
  for +l: Game.Layout
  for ok: {in_range(l) == True{} : Bool}
  {body(write(l)) == Some{l} : Maybe<&2, Game.Layout>}

def body_write(l, ok):
  lift_sound(l, Nil{}, ok, {==})

# The writers emit bytes only, for every print
# --------------------------------------------

def points_raw(ps: +List<Y.Two<Y.Signed>>, +rest: +List<U32>, ok: Y.raw(rest)) ->
    Y.raw(write_points(ps, rest)):
  match ps:
    case Nil{}:
      ok
    case +p <> +t:
      Y.raw_cat(Y.write_point(p), write_points(t, rest), Y.point_raw(p), points_raw(t, rest, ok))

def config_raw(ps: +List<Y.Two<Y.Signed>>, +rest: +List<U32>, ok: Y.raw(rest)) ->
    Y.raw(write_config(ps, rest)):
  match ps:
    case Nil{}:
      ok
    case +p <> +t:
      Y.raw_cat(Y.write_nat(1n, many(Y.Two<Y.Signed>, p <> t)), write_points(p <> t, rest),
        Y.nat_raw(1n, many(Y.Two<Y.Signed>, p <> t)), points_raw(p <> t, rest, ok))

def turns_raw(rot: Game.Rot, -rest: +List<U32>, ok: Y.raw(rest)) -> Y.raw(turns(rot) <> rest):
  match rot:
    case Game.East{}:
      ok
    case Game.North{}:
      ok
    case Game.West{}:
      ok
    case Game.South{}:
      ok

def index_raw(b: Game.Block, -rest: +List<U32>, ok: Y.raw(rest)) -> Y.raw(index(b) <> rest):
  match b:
    case Game.Smelter{}:
      ok
    case Game.Conveyor{}:
      ok
    case Game.Titanium{}:
      ok
    case Game.Node{}:
      ok

def mark_raw(m: Mark, +rest: +List<U32>, ok: Y.raw(rest)) -> Y.raw(write_mark(m, rest)):
  match m:
    case Mark{b, +at, +rot, +ls}:
      +more = write_config(ls, turns(rot) <> rest)
      index_raw(b, Y.cat(Y.write_point(at), more),
        Y.raw_cat(Y.write_point(at), more, Y.point_raw(at),
          config_raw(ls, turns(rot) <> rest, turns_raw(rot, rest, ok))))

def marks_raw(ms: +List<Mark>, +rest: +List<U32>, ok: Y.raw(rest)) -> Y.raw(write_marks(ms, rest)):
  match ms:
    case Nil{}:
      ok
    case m <> +more:
      mark_raw(m, write_marks(more, rest), marks_raw(more, rest, ok))

law print_raw:
  for p: Print
  Y.raw(write_print(p))

def print_raw(p):
  match p:
    case Print{+w, +h, +ms}:
      +n = {Y.Two{0n, many(Mark, ms)} : Y.Two<Nat>}
      +d = write_marks(ms, Nil{})
      +b = {0 <> write_table(Y.cat(Y.write_halves(n), d)) : +List<U32>}
      Y.raw_cat(Y.write_nat(2n, w), Y.cat(Y.write_nat(2n, h), b), Y.nat_raw(2n, w),
        Y.raw_cat(Y.write_nat(2n, h), b, Y.nat_raw(2n, h),
          Y.raw_cat(Y.write_halves(n), d, Y.halves_raw(n), marks_raw(ms, Nil{}, {==}))))

law write_raw:
  for l: Game.Layout
  Y.raw(write(l))

def write_raw(l):
  print_raw(lift(l))

# Leftover bytes
# --------------

def cat_front(-a: +List<U32>, -b: +List<U32>, -c: +List<U32>, h: +List<U32>,
  e: {Y.cat(a, b) == c : +List<U32>}) ->
    {Y.cat(Y.cat(h, a), b) == Y.cat(h, c) : +List<U32>}:
  +g = h
  %Y.cat_assoc(g, a, b) : {_ == Y.cat(g, c) : +List<U32>}
  %e : {Y.cat(g, Y.cat(a, b)) == Y.cat(g, _) : +List<U32>}
  {==}

def points_after(ps: +List<Y.Two<Y.Signed>>, +a: +List<U32>, +b: +List<U32>) ->
    {Y.cat(write_points(ps, a), b) == write_points(ps, Y.cat(a, b)) : +List<U32>}:
  match ps:
    case Nil{}:
      {==}
    case +p <> +t:
      cat_front(write_points(t, a), b, write_points(t, Y.cat(a, b)), Y.write_point(p),
        points_after(t, a, b))

def cons_cong(-h: U32, -a: +List<U32>, -b: +List<U32>, e: {a == b : +List<U32>}) ->
    {h <> a == h <> b : +List<U32>}:
  Equal.cong(+List<U32>, +List<U32>, l => h <> l, a, b, e)

def config_after(ps: +List<Y.Two<Y.Signed>>, +a: +List<U32>, +b: +List<U32>) ->
    {Y.cat(write_config(ps, a), b) == write_config(ps, Y.cat(a, b)) : +List<U32>}:
  match ps:
    case Nil{}:
      {==}
    case +p <> +t:
      cons_cong(8, Y.cat(Y.cat(Y.write_nat(1n, many(Y.Two<Y.Signed>, p <> t)), write_points(p <> t, a)), b),
        Y.cat(Y.write_nat(1n, many(Y.Two<Y.Signed>, p <> t)), write_points(p <> t, Y.cat(a, b))),
        cat_front(write_points(p <> t, a), b, write_points(p <> t, Y.cat(a, b)),
          Y.write_nat(1n, many(Y.Two<Y.Signed>, p <> t)), points_after(p <> t, a, b)))

def mark_after(m: Mark, +a: +List<U32>, +b: +List<U32>) ->
    {Y.cat(write_mark(m, a), b) == write_mark(m, Y.cat(a, b)) : +List<U32>}:
  match m:
    case Mark{+k, +at, +rot, +ls}:
      cons_cong(index(k), Y.cat(Y.cat(Y.write_point(at), write_config(ls, turns(rot) <> a)), b),
        Y.cat(Y.write_point(at), write_config(ls, turns(rot) <> Y.cat(a, b))),
        cat_front(write_config(ls, turns(rot) <> a), b, write_config(ls, turns(rot) <> Y.cat(a, b)),
          Y.write_point(at), config_after(ls, turns(rot) <> a, b)))

def marks_after(ms: +List<Mark>, +a: +List<U32>, +b: +List<U32>) ->
    {Y.cat(write_marks(ms, a), b) == write_marks(ms, Y.cat(a, b)) : +List<U32>}:
  match ms:
    case Nil{}:
      {==}
    case +m <> +more:
      %marks_after(more, a, b) :
        {Y.cat(write_mark(m, write_marks(more, a)), b) == write_mark(m, _) : +List<U32>}
      mark_after(m, write_marks(more, a), b)

def print_after(p: Print, +b: +List<U32>) ->
    {Y.cat(write_print(p), b) == print_then(p, b) : +List<U32>}:
  match p:
    case Print{+w, +h, +ms}:
      +n = {Y.Two{0n, many(Mark, ms)} : Y.Two<Nat>}
      +c = Y.cat(Y.write_halves(n), write_marks(ms, Nil{}))
      +d = Y.cat(Y.write_halves(n), write_marks(ms, b))
      cat_front(Y.cat(Y.write_nat(2n, h), 0 <> write_table(c)), b,
        Y.cat(Y.write_nat(2n, h), 0 <> write_table(d)), Y.write_nat(2n, w),
        cat_front(0 <> write_table(c), b, 0 <> write_table(d), Y.write_nat(2n, h),
          Equal.cong(+List<U32>, +List<U32>, m => 0 <> write_table(m), Y.cat(c, b), d,
            cat_front(write_marks(ms, Nil{}), b, write_marks(ms, b), Y.write_halves(n),
              marks_after(ms, Nil{}, b)))))

# The game ignores whatever follows the last tile, and so does body.
law body_leftover:
  for +l: Game.Layout
  for +junk: +List<U32>
  for ok: {in_range(l) == True{} : Bool}
  for legal: Y.raw(junk)
  {body(Y.cat(write(l), junk)) == Some{l} : Maybe<&2, Game.Layout>}

def body_leftover(l, junk, ok, legal):
  %Equal.sym(+List<U32>, Y.cat(write(l), junk), print_then(lift(l), junk), print_after(lift(l), junk)) :
    {body(_) == Some{l} : Maybe<&2, Game.Layout>}
  lift_sound(l, junk, ok, legal)

# Whatever is read is in range
# ----------------------------

def ConfigOk(c: Config) -> Type:
  match c:
    case Plain{}:
      Unit
    case World{}:
      Unit
    case Points{+ps}:
      Y.fits(8n, many(Y.Two<Y.Signed>, ps)) & {points_fit(ps) == True{} : Bool}

def PointsOk(n: Nat, ps: +List<Y.Two<Y.Signed>>) -> Type:
  {points_fit(ps) == True{} : Bool} & {many(Y.Two<Y.Signed>, ps) == n : Nat}

def put_point_holds(-n: Nat, +p: Y.Two<Y.Signed>, r: Y.Read(+List<Y.Two<Y.Signed>>), a: Y.point_ok(p),
  b: Holds(+List<Y.Two<Y.Signed>>, PointsOk(n), r)) ->
    Holds(+List<Y.Two<Y.Signed>>, PointsOk(1n+n), put_point(p, r)):
  match r:
    case None{}:
      Unit{}
    case Some{(+ps, rest)}:
      (x, y) = b
      (Y.both(point_fits(p), points_fit(ps), point_fits_of(p, a), x),
        A.succ_cong(many(Y.Two<Y.Signed>, ps), n, y))

def points_holds(n: Nat, +input: +List<U32>) ->
    Holds(+List<Y.Two<Y.Signed>>, PointsOk(n), read_points(n, input)):
  match n:
    case 0n:
      ({==}, {==})
    case 1n++p:
      then_holds(Y.Two<Y.Signed>, +List<Y.Two<Y.Signed>>, Y.point_ok, PointsOk(1n+p), Y.read_point(input),
        +at => +rest => put_point(at, read_points(p, rest)),
        exact_holds(Y.Two<Y.Signed>, Y.point_ok, Y.write_point, input, Y.read_point(input), Y.point_exact(input)),
        +at => +rest => ok => put_point_holds(p, at, read_points(p, rest), ok, points_holds(p, rest)))

def pairs_end(-n: Nat, +ps: +List<Y.Two<Y.Signed>>, len: Y.fits(8n, n), ok: PointsOk(n, ps)) ->
    ConfigOk(Points{ps}):
  (all, count) = ok
  (%Equal.sym(Nat, many(Y.Two<Y.Signed>, ps), n, count) : Y.fits(8n, _)
    len, all)

def pairs_holds(+n: Nat, +rest: +List<U32>, +len: Y.fits(8n, n)) ->
    Holds(Config, ConfigOk, pairs(n, rest)):
  then_holds(+List<Y.Two<Y.Signed>>, Config, PointsOk(n), ConfigOk, read_points(n, rest), points,
    points_holds(n, rest), +ps => +r => ok => pairs_end(n, ps, len, ok))

def nat_holds(+m: Nat, +input: +List<U32>) -> Holds(Nat, Y.nat_ok(m), Y.read_nat(m, input)):
  exact_holds(Nat, Y.nat_ok(m), n => Y.write_nat(m, n), input, Y.read_nat(m, input), Y.nat_exact(m, input))

def constant_holds(+c: Config, ok: ConfigOk(c), r: Y.Read(Unit)) ->
    Holds(Config, ConfigOk, then(Unit, Config, r, constant(c))):
  match r:
    case None{}:
      Unit{}
    case Some{(+u, +rest)}:
      ok

def object_holds(s: Shape, +input: +List<U32>) -> Holds(Config, ConfigOk, object(s, input)):
  match s:
    case Fixed{+n}:
      constant_holds(Plain{}, Unit{}, simple(Fixed{n}, input))
    case Place{}:
      constant_holds(World{}, Unit{}, skip(4n, input))
    case Content{}:
      constant_holds(Plain{}, Unit{}, simple(Content{}, input))
    case Words{}:
      constant_holds(Plain{}, Unit{}, simple(Words{}, input))
    case Ints{}:
      constant_holds(Plain{}, Unit{}, simple(Ints{}, input))
    case Shorts{+max, +unit}:
      constant_holds(Plain{}, Unit{}, then(Nat, Unit, Y.read_nat(2n, input), elements(max, unit)))
    case Longs{+max, +unit}:
      constant_holds(Plain{}, Unit{}, then(Nat, Unit, read_int(input), elements(max, unit)))
    case Pairs{}:
      then_holds(Nat, Config, Y.nat_ok(1n), ConfigOk, Y.read_nat(1n, input), pairs, nat_holds(1n, input),
        +n => +rest => len => pairs_holds(n, rest, len))
    case Objects{}:
      constant_holds(Plain{}, Unit{}, then(Nat, Unit,
        then(Nat, Nat, read_int(input), +n => +r => keep(Nat, Nat.is_le(n, 200n), n, r)), objects))
    case Bad{}:
      constant_holds(Plain{}, Unit{}, simple(Bad{}, input))

def config_holds(old: Bool, +input: +List<U32>) -> Holds(Config, ConfigOk, read_config(old, input)):
  match old:
    case False{}:
      then_holds(Nat, Config, any(Nat), ConfigOk, Y.read_nat(1n, input), typed,
        any_holds(Nat, Y.read_nat(1n, input)), +t => +rest => u => object_holds(shape(t), rest))
    case True{}:
      constant_holds(Plain{}, Unit{}, skip(4n, input))

def LinksOk(b: Game.Block, m: Maybe<&2, +List<Y.Two<Y.Signed>>>) -> Type:
  match m:
    case None{}:
      Unit
    case Some{ls}:
      {aims_ok(b, ls) == True{} : Bool}

def links_holds(b: Game.Block, c: Config, ok: ConfigOk(c)) -> LinksOk(b, links_of(b, c)):
  match b:
    case Game.Smelter{}:
      {==}
    case Game.Conveyor{}:
      {==}
    case Game.Titanium{}:
      {==}
    case Game.Node{}:
      match c:
        case Plain{}:
          {==}
        case World{}:
          Unit{}
        case Points{+ps}:
          (len, all) = ok
          Y.both(Y.fit(8n, many(Y.Two<Y.Signed>, ps)), points_fit(ps), len, all)

def SeenOk(m: Maybe<&2, Mark>) -> Type:
  match m:
    case None{}:
      Unit
    case Some{a}:
      {mark_ok(a) == True{} : Bool}

def mark_of_holds(+b: Game.Block, +at: Y.Two<Y.Signed>, -rot: Game.Rot, m: Maybe<&2, +List<Y.Two<Y.Signed>>>,
  -rest: +List<U32>, op: Y.point_ok(at), ol: LinksOk(b, m)) ->
    Holds(Maybe<&2, Mark>, SeenOk, pack(Maybe<&2, Mark>, mark_of(b, at, rot, m), rest)):
  match m:
    case None{}:
      Unit{}
    case Some{+ls}:
      Y.both(point_fits(at), aims_ok(b, ls), point_fits_of(at, op), ol)

def seen_holds(k: Maybe<&2, Entry>, +at: Y.Two<Y.Signed>, +c: Config, -rot: Game.Rot, -rest: +List<U32>,
  op: Y.point_ok(at), oc: ConfigOk(c)) ->
    Holds(Maybe<&2, Mark>, SeenOk, pack(Maybe<&2, Mark>, seen(k, at, c, rot), rest)):
  match k:
    case None{}:
      Unit{}
    case Some{Ours{+b}}:
      mark_of_holds(b, at, rot, links_of(b, c), rest, op, links_holds(b, c, oc))
    case Some{Ignored{}}:
      Unit{}
    case Some{Other{}}:
      Unit{}

# Takes a fact about something else past a read.
def carry(-T: Data, -P: Type, r: Y.Read(T), x: P) -> Holds(T, w => P, r):
  match r:
    case None{}:
      Unit{}
    case Some{(v, rest)}:
      x

def tile_config_holds(+k: Maybe<&2, Entry>, +old: Bool, +at: Y.Two<Y.Signed>, +input: +List<U32>,
  op: Y.point_ok(at)) -> Holds(Maybe<&2, Mark>, SeenOk, tile_config(k, old, at, input)):
  then_holds(Config, Maybe<&2, Mark>, ConfigOk, SeenOk, read_config(old, input), tile_rot(k, at),
    config_holds(old, input),
    +c => +rest => oc => then_holds(Nat, Maybe<&2, Mark>, w => ConfigOk(c), SeenOk,
      Y.read_nat(1n, rest), tile_end(k, at, c), carry(Nat, ConfigOk(c), Y.read_nat(1n, rest), oc),
      +r => +last => od => seen_holds(k, at, c, rot_of(r), last, op, od)))

def tile_holds(+tab: +List<Entry>, +old: Bool, +input: +List<U32>) ->
    Holds(Maybe<&2, Mark>, SeenOk, read_tile(tab, old, input)):
  then_holds(Nat, Maybe<&2, Mark>, any(Nat), SeenOk, Y.read_nat(1n, input), tile_at(tab, old),
    any_holds(Nat, Y.read_nat(1n, input)),
    +i => +rest => u => then_holds(Y.Two<Y.Signed>, Maybe<&2, Mark>, Y.point_ok, SeenOk,
      Y.read_point(rest), tile_config(lookup(tab, i), old),
      exact_holds(Y.Two<Y.Signed>, Y.point_ok, Y.write_point, rest, Y.read_point(rest), Y.point_exact(rest)),
      +at => +more => op => tile_config_holds(lookup(tab, i), old, at, more, op)))

# Dropped tiles only make the list shorter.
def MarksOk(n: Nat, ms: +List<Mark>) -> Type:
  {marks_ok(ms) == True{} : Bool} & {Nat.is_le(many(Mark, ms), n) == True{} : Bool}

def put_mark_holds(+n: Nat, t: Maybe<&2, Mark>, r: Y.Read(+List<Mark>), a: SeenOk(t),
  b: Holds(+List<Mark>, MarksOk(n), r)) -> Holds(+List<Mark>, MarksOk(1n+n), put_mark(t, r)):
  match t r:
    case None{} None{}:
      Unit{}
    case Some{h} None{}:
      Unit{}
    case None{} Some{(+ms, rest)}:
      (x, y) = b
      (x, A.le_trans(many(Mark, ms), n, 1n+n, y, A.le_succ(n)))
    case Some{+h} Some{(+ms, rest)}:
      (x, y) = b
      (Y.both(mark_ok(h), marks_ok(ms), a, x), y)

def tiles_holds(n: Nat, +tab: +List<Entry>, +old: Bool, +input: +List<U32>) ->
    Holds(+List<Mark>, MarksOk(n), read_tiles(n, tab, old, input)):
  match n:
    case 0n:
      ({==}, {==})
    case 1n++p:
      then_holds(Maybe<&2, Mark>, +List<Mark>, SeenOk, MarksOk(1n+p), read_tile(tab, old, input),
        +t => +rest => put_mark(t, read_tiles(p, tab, old, rest)), tile_holds(tab, old, input),
        +t => +rest => ok => put_mark_holds(p, t, read_tiles(p, tab, old, rest), ok,
          tiles_holds(p, tab, old, rest)))

def SideOk(n: Nat) -> Data:
  {Nat.is_le(n, 128n) == True{} : Bool}

def side_kept(ok: Bool, -n: Nat, -rest: +List<U32>, e: {Nat.is_le(n, 128n) == ok : Bool}) ->
    Holds(Nat, SideOk, keep(Nat, ok, n, rest)):
  match ok:
    case False{}:
      Unit{}
    case True{}:
      e

def side_holds(+input: +List<U32>) -> Holds(Nat, SideOk, read_side(input)):
  then_holds(Nat, Nat, any(Nat), SideOk, Y.read_nat(2n, input), side_keep,
    any_holds(Nat, Y.read_nat(2n, input)),
    +n => +rest => u => side_kept(Nat.is_le(side(n), 128n), side(n), rest, {==}))

def FewOk(n: Nat) -> Data:
  {few(n) == True{} : Bool}

def few_kept(ok: Bool, -n: Nat, -rest: +List<U32>, e: {few(n) == ok : Bool}) ->
    Holds(Nat, FewOk, keep(Nat, ok, n, rest)):
  match ok:
    case False{}:
      Unit{}
    case True{}:
      e

def total_holds(+input: +List<U32>) -> Holds(Nat, FewOk, read_total(input)):
  then_holds(Nat, Nat, any(Nat), FewOk, read_int(input), few_keep, any_holds(Nat, read_int(input)),
    +n => +rest => u => few_kept(few(n), n, rest, {==}))

def RangeOk(p: Print) -> Type:
  {print_ok(p) == True{} : Bool}

def print_range_of(+w: Nat, +h: Nat, +n: Nat, +ms: +List<Mark>, ow: SideOk(w), oh: SideOk(h),
  on: FewOk(n), ok: MarksOk(n, ms)) -> RangeOk(Print{w, h, ms}):
  (all, le) = ok
  four(Nat.is_le(w, 128n), Nat.is_le(h, 128n), few(many(Mark, ms)), marks_ok(ms), ow, oh,
    upto_le(14n, many(Mark, ms), n, le, on), all)

def marks_range(+w: Nat, +h: Nat, +old: Bool, +tab: +List<Entry>, +n: Nat, +input: +List<U32>,
  +ow: SideOk(w), +oh: SideOk(h), +on: FewOk(n)) ->
    Holds(Print, RangeOk, after_total(w, h, old, tab, n, input)):
  then_holds(+List<Mark>, Print, MarksOk(n), RangeOk, read_tiles(n, tab, old, input),
    print(w, h), tiles_holds(n, tab, old, input),
    +ms => +rest => ok => print_range_of(w, h, n, ms, ow, oh, on, ok))

def total_range(+w: Nat, +h: Nat, +old: Bool, +tab: +List<Entry>, +input: +List<U32>,
  +ow: SideOk(w), +oh: SideOk(h)) -> Holds(Print, RangeOk, after_table(w, h, old, tab, input)):
  then_holds(Nat, Print, FewOk, RangeOk, read_total(input), after_total(w, h, old, tab),
    total_holds(input),
    +n => +rest => on => marks_range(w, h, old, tab, n, rest, ow, oh, on))

def tags_range(+old: Bool, +w: Nat, +h: Nat, +input: +List<U32>, +ow: SideOk(w), +oh: SideOk(h)) ->
    Holds(Print, RangeOk, after_height(old, w, h, input)):
  +r = then(Nat, Unit, Y.read_nat(1n, input), read_tags)
  then_holds(Unit, Print, any(Unit), RangeOk, r, after_tags(w, h, old), any_holds(Unit, r),
    +u => +rest => i => then_holds(+List<Entry>, Print, any(+List<Entry>), RangeOk, read_table(rest),
      after_table(w, h, old), any_holds(+List<Entry>, read_table(rest)),
      +tab => +more => j => total_range(w, h, old, tab, more, ow, oh)))

def height_range(+old: Bool, +w: Nat, +input: +List<U32>, +ow: SideOk(w)) ->
    Holds(Print, RangeOk, after_width(old, w, input)):
  then_holds(Nat, Print, SideOk, RangeOk, read_side(input), after_height(old, w), side_holds(input),
    +h => +rest => oh => tags_range(old, w, h, rest, ow, oh))

def all_holds(+old: Bool, +input: +List<U32>) -> Holds(Print, RangeOk, read_all(old, input)):
  then_holds(Nat, Print, SideOk, RangeOk, read_side(input), after_width(old), side_holds(input),
    +w => +r1 => ow => height_range(old, w, r1, ow))

def Ranged(m: Maybe<&2, Print>) -> Type:
  match m:
    case None{}:
      Unit
    case Some{p}:
      {print_ok(p) == True{} : Bool}

def gate_ranged(ok: Bool, p: Print, e: RangeOk(p)) -> Ranged(gate(ok, p)):
  match ok:
    case False{}:
      Unit{}
    case True{}:
      e

def finish_ranged(r: Y.Read(Print), x: Holds(Print, RangeOk, r)) -> Ranged(finish(r)):
  match r:
    case None{}:
      Unit{}
    case Some{(+p, +rest)}:
      gate_ranged(Y.all_bytes(rest), p, x)

law print_range:
  for +input: +List<U32>
  for +p: Print
  for e: {read_print(input) == Some{p} : Maybe<&2, Print>}
  {print_ok(p) == True{} : Bool}

def print_range(input, p, e):
  %e : Ranged(_)
  finish_ranged(read_all(False{}, input), all_holds(False{}, input))

law print_v0_range:
  for +input: +List<U32>
  for +p: Print
  for e: {read_print_v0(input) == Some{p} : Maybe<&2, Print>}
  {print_ok(p) == True{} : Bool}

def print_v0_range(input, p, e):
  %e : Ranged(_)
  finish_ranged(read_all(True{}, input), all_holds(True{}, input))

def Settled(m: Maybe<&2, Game.Layout>) -> Type:
  match m:
    case None{}:
      Unit
    case Some{l}:
      {within(17n, l) == True{} : Bool}

def settled_range(m: Maybe<&2, Print>, x: Ranged(m)) -> Settled(settled(m)):
  match m:
    case None{}:
      Unit{}
    case Some{p}:
      settle_range(p, x)

# in_range fails only for a shifted layout with a position above 32767. All
# other bounds are the same.
law body_range:
  for +input: +List<U32>
  for +l: Game.Layout
  for e: {body(input) == Some{l} : Maybe<&2, Game.Layout>}
  {within(17n, l) == True{} : Bool}

def body_range(input, l, e):
  %e : Settled(_)
  settled_range(read_print(input), finish_ranged(read_all(False{}, input), all_holds(False{}, input)))

law body_v0_range:
  for +input: +List<U32>
  for +l: Game.Layout
  for e: {body_v0(input) == Some{l} : Maybe<&2, Game.Layout>}
  {within(17n, l) == True{} : Bool}

def body_v0_range(input, l, e):
  %e : Settled(_)
  settled_range(read_print_v0(input), finish_ranged(read_all(True{}, input), all_holds(True{}, input)))

# Every accepted file, however odd, has the same layout as one write_print
# makes...
law body_canonical:
  for +input: +List<U32>
  for +p: Print
  for +e: {read_print(input) == Some{p} : Maybe<&2, Print>}
  {body(write_print(p)) == body(input) : Maybe<&2, Game.Layout>}

def body_canonical(input, p, e):
  Equal.cong(Maybe<&2, Print>, Maybe<&2, Game.Layout>, m => settled(m), read_print(write_print(p)), read_print(input),
    Equal.trans(Maybe<&2, Print>, read_print(write_print(p)), Some{p}, read_print(input),
      print_write(p, print_range(input, p, e)), Equal.sym(Maybe<&2, Print>, read_print(input), Some{p}, e)))

# ...and as one write makes, if its positions still fit a short.
law body_canonical_write:
  for +input: +List<U32>
  for +l: Game.Layout
  for e: {body(input) == Some{l} : Maybe<&2, Game.Layout>}
  for ok: {in_range(l) == True{} : Bool}
  {body(write(l)) == body(input) : Maybe<&2, Game.Layout>}

def body_canonical_write(input, l, e, ok):
  Equal.trans(Maybe<&2, Game.Layout>, body(write(l)), Some{l}, body(input), body_write(l, ok),
    Equal.sym(Maybe<&2, Game.Layout>, body(input), Some{l}, e))

# Tags
# ----

# A key and its value.
def Tag() -> Data:
  Y.Two<+List<U32>>

def write_tags(ts: +List<Tag()>, +rest: +List<U32>) -> +List<U32>:
  match ts:
    case Nil{}:
      rest
    case Y.Two{k, v} <> t:
      Y.cat(Y.write_utf(k), Y.cat(Y.write_utf(v), write_tags(t, rest)))

def TagsOk(ts: +List<Tag()>) -> Type:
  match ts:
    case Nil{}:
      Unit
    case Y.Two{k, v} <> t:
      (Y.utf_ok(k) & Y.utf_ok(v)) & TagsOk(t)

def tags_sound(ts: +List<Tag()>, +rest: +List<U32>, ok: TagsOk(ts)) ->
    {read_tags(many(Tag(), ts), write_tags(ts, rest)) == Some{(Unit{}, rest)} : Y.Read(Unit)}:
  match ts:
    case Nil{}:
      {==}
    case Y.Two{+k, +v} <> +t:
      (kv, more) = ok
      (okk, okv) = kv
      +b = write_tags(t, rest)
      +a = Y.cat(Y.write_utf(v), b)
      %Equal.sym(Y.Read(+List<U32>), Y.read_utf(Y.cat(Y.write_utf(k), a)), Some{(k, a)},
        Y.utf_sound(k, a, okk)) :
        {then(Unit, Unit, then(+List<U32>, Unit, _, tag_value),
          +u => +r => read_tags(many(Tag(), t), r)) == Some{(Unit{}, rest)} : Y.Read(Unit)}
      %Equal.sym(Y.Read(+List<U32>), Y.read_utf(a), Some{(v, b)}, Y.utf_sound(v, b, okv)) :
        {then(Unit, Unit, then(+List<U32>, Unit, _, skipped),
          +u => +r => read_tags(many(Tag(), t), r)) == Some{(Unit{}, rest)} : Y.Read(Unit)}
      tags_sound(t, rest, more)

# A body with these header fields and tags; rest starts at the name table.
def tagged(+w: Nat, +h: Nat, +ts: +List<Tag()>, +rest: +List<U32>) -> +List<U32>:
  Y.cat(Y.write_nat(2n, w), Y.cat(Y.write_nat(2n, h),
    Y.cat(Y.write_nat(1n, many(Tag(), ts)), write_tags(ts, rest))))

def keep_same(-R: Data, ok: Bool, -n: Nat, -a: +List<U32>, -b: +List<U32>,
  -f: @+v:Nat -> @+rest:+List<U32> -> Y.Read(R), e: {f(n, a) == f(n, b) : Y.Read(R)}) ->
    {then(Nat, R, keep(Nat, ok, n, a), f) == then(Nat, R, keep(Nat, ok, n, b), f) : Y.Read(R)}:
  match ok:
    case False{}:
      {==}
    case True{}:
      e

def side_same(-R: Data, +n: Nat, +a: +List<U32>, +b: +List<U32>,
  -f: @+v:Nat -> @+rest:+List<U32> -> Y.Read(R), +fit_n: Y.fits(16n, n),
  e: {f(side(n), a) == f(side(n), b) : Y.Read(R)}) ->
    {then(Nat, R, read_side(Y.cat(Y.write_nat(2n, n), a)), f) ==
      then(Nat, R, read_side(Y.cat(Y.write_nat(2n, n), b)), f) : Y.Read(R)}:
  %Equal.sym(Y.Read(Nat), Y.read_nat(2n, Y.cat(Y.write_nat(2n, n), a)), Some{(n, a)},
    Y.nat_sound(2n, n, a, fit_n)) :
    {then(Nat, R, then(Nat, Nat, _, side_keep), f) ==
      then(Nat, R, read_side(Y.cat(Y.write_nat(2n, n), b)), f) : Y.Read(R)}
  %Equal.sym(Y.Read(Nat), Y.read_nat(2n, Y.cat(Y.write_nat(2n, n), b)), Some{(n, b)},
    Y.nat_sound(2n, n, b, fit_n)) :
    {then(Nat, R, side_keep(n, a), f) == then(Nat, R, then(Nat, Nat, _, side_keep), f) : Y.Read(R)}
  keep_same(R, Nat.is_le(side(n), 128n), side(n), a, b, f, e)

def tags_same(+old: Bool, +w: Nat, +h: Nat, +ts: +List<Tag()>, +rest: +List<U32>,
  len: Y.fits(8n, many(Tag(), ts)), ok: TagsOk(ts)) ->
    {after_height(old, w, h, Y.cat(Y.write_nat(1n, many(Tag(), ts)), write_tags(ts, rest))) ==
      after_height(old, w, h, 0 <> rest) : Y.Read(Print)}:
  +n = many(Tag(), ts)
  +a = write_tags(ts, rest)
  %Equal.sym(Y.Read(Nat), Y.read_nat(1n, Y.cat(Y.write_nat(1n, n), a)), Some{(n, a)},
    Y.nat_sound(1n, n, a, len)) :
    {then(Unit, Print, then(Nat, Unit, _, read_tags), after_tags(w, h, old)) ==
      after_height(old, w, h, 0 <> rest) : Y.Read(Print)}
  %Equal.sym(Y.Read(Unit), read_tags(n, a), Some{(Unit{}, rest)}, tags_sound(ts, rest, ok)) :
    {then(Unit, Print, _, after_tags(w, h, old)) ==
      after_height(old, w, h, 0 <> rest) : Y.Read(Print)}
  {==}

def all_tags(+old: Bool, +w: Nat, +h: Nat, +ts: +List<Tag()>, +rest: +List<U32>,
  fw: Y.fits(16n, w), fh: Y.fits(16n, h), len: Y.fits(8n, many(Tag(), ts)), ok: TagsOk(ts)) ->
    {read_all(old, tagged(w, h, ts, rest)) == read_all(old, tagged(w, h, Nil{}, rest)) :
      Y.Read(Print)}:
  +a = Y.cat(Y.write_nat(1n, many(Tag(), ts)), write_tags(ts, rest))
  +b = {0 <> rest : +List<U32>}
  side_same(Print, w, Y.cat(Y.write_nat(2n, h), a), Y.cat(Y.write_nat(2n, h), b), after_width(old), fw,
    side_same(Print, h, a, b, after_height(old, side(w)), fh, tags_same(old, side(w), side(h), ts, rest, len, ok)))

# Any tags read like none, whatever follows them, malformed or not.
law body_tags:
  for +w: Nat
  for +h: Nat
  for +ts: +List<Tag()>
  for +rest: +List<U32>
  for fw: Y.fits(16n, w)
  for fh: Y.fits(16n, h)
  for len: Y.fits(8n, many(Tag(), ts))
  for ok: TagsOk(ts)
  {body(tagged(w, h, ts, rest)) == body(tagged(w, h, Nil{}, rest)) : Maybe<&2, Game.Layout>}

def body_tags(w, h, ts, rest, fw, fh, len, ok):
  Equal.cong(Y.Read(Print), Maybe<&2, Game.Layout>, r => settled(finish(r)),
    read_all(False{}, tagged(w, h, ts, rest)), read_all(False{}, tagged(w, h, Nil{}, rest)),
    all_tags(False{}, w, h, ts, rest, fw, fh, len, ok))

law body_v0_tags:
  for +w: Nat
  for +h: Nat
  for +ts: +List<Tag()>
  for +rest: +List<U32>
  for fw: Y.fits(16n, w)
  for fh: Y.fits(16n, h)
  for len: Y.fits(8n, many(Tag(), ts))
  for ok: TagsOk(ts)
  {body_v0(tagged(w, h, ts, rest)) == body_v0(tagged(w, h, Nil{}, rest)) : Maybe<&2, Game.Layout>}

def body_v0_tags(w, h, ts, rest, fw, fh, len, ok):
  Equal.cong(Y.Read(Print), Maybe<&2, Game.Layout>, r => settled(finish(r)),
    read_all(True{}, tagged(w, h, ts, rest)), read_all(True{}, tagged(w, h, Nil{}, rest)),
    all_tags(True{}, w, h, ts, rest, fw, fh, len, ok))

# The header rule
# ---------------

def side_cases(b: Bool, +n: Nat, e: {Nat.is_le(n, 32767n) == b : Bool}) -> {side(side_of(b, n)) == side_of(b, n) : Nat}:
  match b:
    case False{}:
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_le(n, 32767n), True{}, e) : {side_of(_, n) == n : Nat}
      {==}

def side_of_fits(b: Bool, +n: Nat, ok: Y.fits(16n, n)) -> Y.fits(16n, side_of(b, n)):
  match b:
    case False{}:
      {==}
    case True{}:
      ok

def side_twin(+n: Nat, +rest: +List<U32>, +ok: Y.fits(16n, n)) ->
    {read_side(Y.cat(Y.write_nat(2n, n), rest)) == read_side(Y.cat(Y.write_nat(2n, side(n)), rest)) : Y.Read(Nat)}:
  %Equal.sym(Y.Read(Nat), Y.read_nat(2n, Y.cat(Y.write_nat(2n, n), rest)), Some{(n, rest)},
    Y.nat_sound(2n, n, rest, ok)) :
    {then(Nat, Nat, _, side_keep) == read_side(Y.cat(Y.write_nat(2n, side(n)), rest)) : Y.Read(Nat)}
  %Equal.sym(Y.Read(Nat), Y.read_nat(2n, Y.cat(Y.write_nat(2n, side(n)), rest)), Some{(side(n), rest)},
    Y.nat_sound(2n, side(n), rest, side_of_fits(Nat.is_le(n, 32767n), n, ok))) :
    {side_end(side(n), rest) == then(Nat, Nat, _, side_keep) : Y.Read(Nat)}
  %Equal.sym(Nat, side(side(n)), side(n), side_cases(Nat.is_le(n, 32767n), n, {==})) :
    {side_end(side(n), rest) == side_end(_, rest) : Y.Read(Nat)}
  {==}

def width_twin(+w: Nat, +a: +List<U32>, ok: Y.fits(16n, w)) ->
    {read_all(False{}, Y.cat(Y.write_nat(2n, w), a)) == read_all(False{}, Y.cat(Y.write_nat(2n, side(w)), a)) :
      Y.Read(Print)}:
  Equal.cong(Y.Read(Nat), Y.Read(Print), r => then(Nat, Print, r, after_width(False{})),
    read_side(Y.cat(Y.write_nat(2n, w), a)), read_side(Y.cat(Y.write_nat(2n, side(w)), a)), side_twin(w, a, ok))

def height_twin(+w: Nat, +h: Nat, +a: +List<U32>, fw: Y.fits(16n, w), fh: Y.fits(16n, h)) ->
    {read_all(False{}, Y.cat(Y.write_nat(2n, w), Y.cat(Y.write_nat(2n, h), a))) ==
      read_all(False{}, Y.cat(Y.write_nat(2n, w), Y.cat(Y.write_nat(2n, side(h)), a))) : Y.Read(Print)}:
  side_same(Print, w, Y.cat(Y.write_nat(2n, h), a), Y.cat(Y.write_nat(2n, side(h)), a), after_width(False{}), fw,
    Equal.cong(Y.Read(Nat), Y.Read(Print), r => then(Nat, Print, r, after_height(False{}, side(w))),
      read_side(Y.cat(Y.write_nat(2n, h), a)), read_side(Y.cat(Y.write_nat(2n, side(h)), a)), side_twin(h, a, fh)))

# A file with negative sides, 2^15 and up as a u16, reads as with sides 0.
law body_sides:
  for +w: Nat
  for +h: Nat
  for +rest: +List<U32>
  for +fw: Y.fits(16n, w)
  for fh: Y.fits(16n, h)
  {body(Y.cat(Y.write_nat(2n, w), Y.cat(Y.write_nat(2n, h), rest))) ==
    body(Y.cat(Y.write_nat(2n, side(w)), Y.cat(Y.write_nat(2n, side(h)), rest))) : Maybe<&2, Game.Layout>}

def body_sides(w, h, rest, fw, fh):
  +b = Y.cat(Y.write_nat(2n, side(h)), rest)
  Equal.cong(Y.Read(Print), Maybe<&2, Game.Layout>, r => settled(finish(r)),
    read_all(False{}, Y.cat(Y.write_nat(2n, w), Y.cat(Y.write_nat(2n, h), rest))),
    read_all(False{}, Y.cat(Y.write_nat(2n, side(w)), b)),
    Equal.trans(Y.Read(Print), read_all(False{}, Y.cat(Y.write_nat(2n, w), Y.cat(Y.write_nat(2n, h), rest))),
      read_all(False{}, Y.cat(Y.write_nat(2n, w), b)), read_all(False{}, Y.cat(Y.write_nat(2n, side(w)), b)),
      height_twin(w, h, rest, fw, fh), width_twin(w, b, fw)))
