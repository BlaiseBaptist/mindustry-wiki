import Base
import ./Arith.bend as A
import ./Bytes.bend as Y
import ./Game.bend as Game
import ./Msch.bend as Msch
import ./Schematic.bend as S
import ./Zlib.bend as Z

# .msch files with every block a Serpulo recipe needs: BlockFile.bend with the
# blocks, their names and sizes and the items as data (Piece, title, size, role,
# items). After Schematics.read, TypeIO.readObject and the blocks' config
# handlers of Mindustry v160.9. The text is BlockFile's where the two agree;
# tests/gen-blockfile.mjs compares it with the game's own reader block by block.
#
# A file holds a Layout and no more: which edge blocks are inlets, what their
# rates are and where the grid connects is not in it. GenFiles.bend makes a
# print of GenBlocks from a Layout, for a given recipe.
#
# What a block takes from its config:
#   sorter, inverted sorter, unloader: the item of a content config (type 5)
#   bridges and phase conveyor and conduit, mass driver: the Point2 (type 7), its
#     target minus its own tile. The game keeps the low 16 bits of each int.
#   power nodes: the Point2[] (type 8), each a target minus the node's own tile
# Null, a missing item and any type a block has no handler for leave it unset.
#
# As in Schematic, `settle` moves everything by the least shift that leaves no
# negative coordinate, targets included. `to` and `links` are absolute.
#
# Files the game loads that `decode` refuses:
#   - a bridge, driver or node set to an absolute world position (type 1), or
#     one of our configurable blocks set to a building of the world (type 12):
#     the result depends on where it is placed;
#   - an item setting under a contentMap tag not written the usual way;
#   - a 3x3 block whose corner, or a driver whose target from that corner, is
#     outside 16 bits, and a version 0 link longer than 16 bits;
#   - a file with a block that is real but not in Piece.
# Refused by the game but accepted here: see the head of Schematic.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# Blocks
# ------

# Every block of Serpulo that takes part in making something: the crafters in
# the order of explore/facts/facts.json (so a Maker's name is its place here),
# the blocks of GenBlocks, those that carry liquids, and those that give water.
type Piece is Data:
  GraphitePress{}
  MultiPress{}
  SiliconSmelter{}
  SiliconCrucible{}
  Kiln{}
  PlastaniumCompressor{}
  PhaseWeaver{}
  SurgeSmelter{}
  CryofluidMixer{}
  PyratiteMixer{}
  BlastMixer{}
  Melter{}
  Separator{}
  Disassembler{}
  SporePress{}
  Pulverizer{}
  CoalCentrifuge{}
  Incinerator{}
  Cultivator{}
  PowerNode{}
  PowerNodeLarge{}
  Conveyor{}
  TitaniumConveyor{}
  ArmoredConveyor{}
  PlastaniumConveyor{}
  Junction{}
  BridgeConveyor{}
  PhaseConveyor{}
  Sorter{}
  InvertedSorter{}
  Router{}
  Distributor{}
  OverflowGate{}
  UnderflowGate{}
  Unloader{}
  MassDriver{}
  Conduit{}
  PulseConduit{}
  PlatedConduit{}
  LiquidRouter{}
  LiquidContainer{}
  LiquidTank{}
  LiquidJunction{}
  BridgeConduit{}
  PhaseConduit{}
  MechanicalPump{}
  RotaryPump{}
  ImpulsePump{}
  WaterExtractor{}

# x, y is the lower left tile. item is an item's id in the game; to is the
# absolute target of a bridge or driver, links are those of a node.
type Tile is Data:
  Tile{piece: Piece, x: Nat, y: Nat, rot: Game.Rot, item: Maybe<&2, Nat>, to: Maybe<&2, Game.Link>,
    links: +List<Game.Link>}

type Layout is Data:
  Layout{width: Nat, height: Nat, tiles: +List<Tile>}

# What a block does with its config.
type Role is Data:
  Idle{}
  Sifts{}
  Jumps{}
  Throws{}
  Lasers{}
  # As Idle, but a file names the block by its middle tile (3x3).
  Centred{}

def role(b: Piece) -> Role:
  match b:
    case MultiPress{}:
      Centred{}
    case SiliconCrucible{}:
      Centred{}
    case SurgeSmelter{}:
      Centred{}
    case Disassembler{}:
      Centred{}
    case PowerNode{}:
      Lasers{}
    case PowerNodeLarge{}:
      Lasers{}
    case BridgeConveyor{}:
      Jumps{}
    case PhaseConveyor{}:
      Jumps{}
    case Sorter{}:
      Sifts{}
    case InvertedSorter{}:
      Sifts{}
    case Unloader{}:
      Sifts{}
    case MassDriver{}:
      Throws{}
    case LiquidTank{}:
      Centred{}
    case BridgeConduit{}:
      Jumps{}
    case PhaseConduit{}:
      Jumps{}
    case ImpulsePump{}:
      Centred{}
    case o:
      Idle{}

# Tiles a side (content/Blocks.java).
def size(b: Piece) -> Nat:
  match b:
    case GraphitePress{}:
      2n
    case MultiPress{}:
      3n
    case SiliconSmelter{}:
      2n
    case SiliconCrucible{}:
      3n
    case Kiln{}:
      2n
    case PlastaniumCompressor{}:
      2n
    case PhaseWeaver{}:
      2n
    case SurgeSmelter{}:
      3n
    case CryofluidMixer{}:
      2n
    case PyratiteMixer{}:
      2n
    case BlastMixer{}:
      2n
    case Separator{}:
      2n
    case Disassembler{}:
      3n
    case SporePress{}:
      2n
    case CoalCentrifuge{}:
      2n
    case Cultivator{}:
      2n
    case PowerNodeLarge{}:
      2n
    case Distributor{}:
      2n
    case MassDriver{}:
      3n
    case LiquidContainer{}:
      2n
    case LiquidTank{}:
      3n
    case RotaryPump{}:
      2n
    case ImpulsePump{}:
      3n
    case WaterExtractor{}:
      2n
    case o:
      1n

def title(b: Piece) -> String:
  match b:
    case GraphitePress{}:
      "graphite-press"
    case MultiPress{}:
      "multi-press"
    case SiliconSmelter{}:
      "silicon-smelter"
    case SiliconCrucible{}:
      "silicon-crucible"
    case Kiln{}:
      "kiln"
    case PlastaniumCompressor{}:
      "plastanium-compressor"
    case PhaseWeaver{}:
      "phase-weaver"
    case SurgeSmelter{}:
      "surge-smelter"
    case CryofluidMixer{}:
      "cryofluid-mixer"
    case PyratiteMixer{}:
      "pyratite-mixer"
    case BlastMixer{}:
      "blast-mixer"
    case Melter{}:
      "melter"
    case Separator{}:
      "separator"
    case Disassembler{}:
      "disassembler"
    case SporePress{}:
      "spore-press"
    case Pulverizer{}:
      "pulverizer"
    case CoalCentrifuge{}:
      "coal-centrifuge"
    case Incinerator{}:
      "incinerator"
    case Cultivator{}:
      "cultivator"
    case PowerNode{}:
      "power-node"
    case PowerNodeLarge{}:
      "power-node-large"
    case Conveyor{}:
      "conveyor"
    case TitaniumConveyor{}:
      "titanium-conveyor"
    case ArmoredConveyor{}:
      "armored-conveyor"
    case PlastaniumConveyor{}:
      "plastanium-conveyor"
    case Junction{}:
      "junction"
    case BridgeConveyor{}:
      "bridge-conveyor"
    case PhaseConveyor{}:
      "phase-conveyor"
    case Sorter{}:
      "sorter"
    case InvertedSorter{}:
      "inverted-sorter"
    case Router{}:
      "router"
    case Distributor{}:
      "distributor"
    case OverflowGate{}:
      "overflow-gate"
    case UnderflowGate{}:
      "underflow-gate"
    case Unloader{}:
      "unloader"
    case MassDriver{}:
      "mass-driver"
    case Conduit{}:
      "conduit"
    case PulseConduit{}:
      "pulse-conduit"
    case PlatedConduit{}:
      "plated-conduit"
    case LiquidRouter{}:
      "liquid-router"
    case LiquidContainer{}:
      "liquid-container"
    case LiquidTank{}:
      "liquid-tank"
    case LiquidJunction{}:
      "liquid-junction"
    case BridgeConduit{}:
      "bridge-conduit"
    case PhaseConduit{}:
      "phase-conduit"
    case MechanicalPump{}:
      "mechanical-pump"
    case RotaryPump{}:
      "rotary-pump"
    case ImpulsePump{}:
      "impulse-pump"
    case WaterExtractor{}:
      "water-extractor"

# The order of the name table `encode` writes.
def blocks() -> +List<Piece>:
  [GraphitePress{}, MultiPress{}, SiliconSmelter{}, SiliconCrucible{}, Kiln{}, PlastaniumCompressor{},
   PhaseWeaver{}, SurgeSmelter{}, CryofluidMixer{}, PyratiteMixer{}, BlastMixer{}, Melter{},
   Separator{}, Disassembler{}, SporePress{}, Pulverizer{}, CoalCentrifuge{}, Incinerator{},
   Cultivator{}, PowerNode{}, PowerNodeLarge{}, Conveyor{}, TitaniumConveyor{}, ArmoredConveyor{},
   PlastaniumConveyor{}, Junction{}, BridgeConveyor{}, PhaseConveyor{}, Sorter{}, InvertedSorter{},
   Router{}, Distributor{}, OverflowGate{}, UnderflowGate{}, Unloader{}, MassDriver{},
   Conduit{}, PulseConduit{}, PlatedConduit{}, LiquidRouter{}, LiquidContainer{}, LiquidTank{},
   LiquidJunction{}, BridgeConduit{}, PhaseConduit{}, MechanicalPump{}, RotaryPump{}, ImpulsePump{},
   WaterExtractor{}]

def index(b: Piece) -> U32:
  match b:
    case GraphitePress{}:
      0
    case MultiPress{}:
      1
    case SiliconSmelter{}:
      2
    case SiliconCrucible{}:
      3
    case Kiln{}:
      4
    case PlastaniumCompressor{}:
      5
    case PhaseWeaver{}:
      6
    case SurgeSmelter{}:
      7
    case CryofluidMixer{}:
      8
    case PyratiteMixer{}:
      9
    case BlastMixer{}:
      10
    case Melter{}:
      11
    case Separator{}:
      12
    case Disassembler{}:
      13
    case SporePress{}:
      14
    case Pulverizer{}:
      15
    case CoalCentrifuge{}:
      16
    case Incinerator{}:
      17
    case Cultivator{}:
      18
    case PowerNode{}:
      19
    case PowerNodeLarge{}:
      20
    case Conveyor{}:
      21
    case TitaniumConveyor{}:
      22
    case ArmoredConveyor{}:
      23
    case PlastaniumConveyor{}:
      24
    case Junction{}:
      25
    case BridgeConveyor{}:
      26
    case PhaseConveyor{}:
      27
    case Sorter{}:
      28
    case InvertedSorter{}:
      29
    case Router{}:
      30
    case Distributor{}:
      31
    case OverflowGate{}:
      32
    case UnderflowGate{}:
      33
    case Unloader{}:
      34
    case MassDriver{}:
      35
    case Conduit{}:
      36
    case PulseConduit{}:
      37
    case PlatedConduit{}:
      38
    case LiquidRouter{}:
      39
    case LiquidContainer{}:
      40
    case LiquidTank{}:
      41
    case LiquidJunction{}:
      42
    case BridgeConduit{}:
      43
    case PhaseConduit{}:
      44
    case MechanicalPump{}:
      45
    case RotaryPump{}:
      46
    case ImpulsePump{}:
      47
    case WaterExtractor{}:
      48

type Entry is Data:
  Ours{block: Piece}
  # Air to the game, which drops such tiles.
  Ignored{}
  # A real block outside Piece.
  Other{}

def not_ours(real: Bool) -> Entry:
  match real:
    case False{}:
      Ignored{}
    case True{}:
      Other{}

def pick(yes: Bool, b: Piece, k: Entry) -> Entry:
  match yes:
    case False{}:
      k
    case True{}:
      Ours{b}

# Schematic.others also lists our blocks, so they are looked up first.
def kind_in(bs: +List<Piece>, +name: +List<U32>) -> Entry:
  match bs:
    case Nil{}:
      not_ours(S.spells_any(S.others(), name))
    case +b <> t:
      pick(S.spells(title(b), name), b, kind_in(t, name))

def kind(+name: +List<U32>) -> Entry:
  kind_in(blocks(), name)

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
      S.then(+List<U32>, +List<Entry>, Y.read_utf(input),
        +name => +rest => put_kind(kind(name), read_names(p, rest)))

def read_table(input: +List<U32>) -> Y.Read(+List<Entry>):
  S.then(Nat, +List<Entry>, Y.read_nat(1n, input), read_names)

# The index is a signed byte: 128 and up are negative, so they name nothing.
def signed_index(ok: Bool, k: Maybe<&2, Entry>) -> Maybe<&2, Entry>:
  match ok:
    case False{}:
      None{}
    case True{}:
      k

def lookup(table: +List<Entry>, +i: Nat) -> Maybe<&2, Entry>:
  signed_index(Y.fit(7n, i), List.get(&2, Entry, table, i))

# Item ids
# --------

# What an id stands for. Null{} is no item, Unsure{} one we can't tell.
type Meant is Data:
  Null{}
  Means{item: Nat}
  Unsure{}

# Items.java, in id order.
def items() -> +List<String>:
  ["copper", "lead", "metaglass", "graphite", "sand", "coal", "titanium", "thorium", "scrap", "silicon",
   "plastanium", "phase-fabric", "surge-alloy", "spore-pod", "blast-compound", "pyratite", "beryllium",
   "tungsten", "oxide", "carbide", "fissile-matter", "dormant-cyst"]

def means(yes: Bool, i: Nat) -> Meant:
  match yes:
    case False{}:
      Null{}
    case True{}:
      Means{i}

def place_or(yes: Bool, i: Nat, m: Meant) -> Meant:
  match yes:
    case False{}:
      m
    case True{}:
      Means{i}

# The place of a name in the list.
def place(ns: +List<String>, +i: Nat, +name: +List<U32>) -> Meant:
  match ns:
    case Nil{}:
      Null{}
    case n <> t:
      place_or(S.spells(n, name), i, place(t, 1n+i, name))

def by_name(+name: +List<U32>) -> Meant:
  place(items(), 0n, name)

# The game's own ids. Negative ones are 32768 and up here.
def by_id(+id: Nat) -> Meant:
  means(Nat.is_lt(id, 22n), id)

# The contentMap tag
# ------------------
# A file may name its ids: {0:{coal:5,sand:4}}, by content type (0: items).
# Then they mean what the tag says and nothing else. JsonIO writes it without
# quotes and spaces; both are accepted. Anything else is Garbled{}, which
# only matters to a block set to an item.

type Named is Data:
  Named{name: +List<U32>, id: Nat}

type Ids is Data:
  Vanilla{}
  Listed{items: +List<Named>}
  Garbled{}

type Sign is Data:
  Open{}
  Shut{}
  Colon{}
  Comma{}
  Blank{}
  Quote{}
  Letter{}
  Strange{}

def sign_or(yes: Bool, k: Sign, other: Sign) -> Sign:
  match yes:
    case False{}:
      other
    case True{}:
      k

def between(+c: U32, lo: U32, hi: U32) -> Bool:
  Bool.and(U32.is_le(lo, c), U32.is_le(c, hi))

# Names and numbers: a-z, 0-9, - and _.
def in_word(+c: U32) -> Bool:
  Bool.or(between(c, 97, 122), Bool.or(between(c, 48, 57), Bool.or(Y.same(c, 45), Y.same(c, 95))))

def sign(+c: U32) -> Sign:
  sign_or(in_word(c), Letter{},
    sign_or(Y.same(c, 123), Open{},
      sign_or(Y.same(c, 125), Shut{},
        sign_or(Y.same(c, 58), Colon{},
          sign_or(Y.same(c, 44), Comma{},
            sign_or(Y.same(c, 34), Quote{},
              sign_or(Bool.or(Y.same(c, 32), between(c, 9, 13)), Blank{}, Strange{})))))))

type Token is Data:
  Punct{sign: Sign}
  Said{text: +List<U32>}

# What the lexer is in: nothing, a bare word or a quoted one. Words are kept backwards.
type Lex is Data:
  Out{}
  Bare{text: +List<U32>}
  Within{text: +List<U32>}

def word_of(text: +List<U32>) -> Token:
  Said{List.reverse(&2, U32, text)}

# The lexer's state: out has the tokens so far, last first.
type Scan is Data:
  Scan{lex: Lex, out: +List<Token>}

def punct(k: Sign, ts: +List<Token>) -> Scan:
  Scan{Out{}, Punct{k} <> ts}

def scan(l: Lex, k: Sign, c: U32, ts: +List<Token>) -> Scan:
  match l k:
    case Out{} Blank{}:
      Scan{Out{}, ts}
    case Out{} Letter{}:
      Scan{Bare{[c]}, ts}
    case Out{} Quote{}:
      Scan{Within{Nil{}}, ts}
    case Out{} o:
      punct(o, ts)
    case Bare{text} Letter{}:
      Scan{Bare{c <> text}, ts}
    case Bare{text} Blank{}:
      Scan{Out{}, word_of(text) <> ts}
    case Bare{text} Quote{}:
      punct(Strange{}, ts)
    case Bare{text} o:
      punct(o, word_of(text) <> ts)
    case Within{text} Letter{}:
      Scan{Within{c <> text}, ts}
    case Within{text} Quote{}:
      Scan{Out{}, word_of(text) <> ts}
    case Within{text} o:
      punct(Strange{}, ts)

def scan_end(s: Scan) -> +List<Token>:
  match s:
    case Scan{Out{}, ts}:
      List.reverse(&2, Token, ts)
    case Scan{Bare{text}, ts}:
      List.reverse(&2, Token, word_of(text) <> ts)
    case Scan{Within{text}, ts}:
      [Punct{Strange{}}]

def scan_step(s: Scan, +c: U32) -> Scan:
  match s:
    case Scan{l, ts}:
      scan(l, sign(c), c, ts)

def tokens(bytes: +List<U32>, s: Scan) -> +List<Token>:
  match bytes:
    case Nil{}:
      scan_end(s)
    case c <> t:
      tokens(t, scan_step(s, c))

def digit(yes: Bool, c: U32, m: Maybe<&2, Nat>) -> Maybe<&2, Nat>:
  match yes m:
    case True{} Some{n}:
      Some{Nat.add(Nat.mul(10n, n), U32.to_nat((c - 48 : U32)))}
    case _ _:
      None{}

def digits(text: +List<U32>, m: Maybe<&2, Nat>) -> Maybe<&2, Nat>:
  match text:
    case Nil{}:
      m
    case +c <> t:
      digits(t, digit(between(c, 48, 57), c, m))

# One to five digits: ids are shorts.
def number_of(some: Bool, short: Bool, text: +List<U32>) -> Maybe<&2, Nat>:
  match some short:
    case True{} True{}:
      digits(text, Some{0n})
    case _ _:
      None{}

def number(+text: +List<U32>) -> Maybe<&2, Nat>:
  +n = List.length(&2, U32, text)
  number_of(Nat.is_lt(0n, n), Nat.is_le(n, 5n), text)

# Where the parser is. mine: inside the items. first: nothing read there yet.
type Spot is Data:
  Start{}
  Keys{first: Bool}
  KeyColon{mine: Bool}
  Value{mine: Bool}
  Names{mine: Bool, first: Bool}
  NameColon{mine: Bool, name: +List<U32>}
  Number{mine: Bool, name: +List<U32>}
  Next{mine: Bool}
  NextKey{}
  Ended{}
  Losts{}

# zero: items were listed already.
type Parse is Data:
  Parse{at: Spot, zero: Bool, items: +List<Named>}

def same_bytes(a: +List<U32>, b: +List<U32>) -> Bool:
  match a b:
    case Nil{} Nil{}:
      True{}
    case x <> s y <> t:
      Bool.and(Y.same(x, y), same_bytes(s, t))
    case _ _:
      False{}

def taken(ns: +List<Named>, +name: +List<U32>, +id: Nat) -> Bool:
  match ns:
    case Nil{}:
      False{}
    case Named{m, i} <> t:
      Bool.or(Bool.or(same_bytes(m, name), Nat.is_eq(i, id)), taken(t, name, id))

def lost() -> Parse:
  Parse{Losts{}, False{}, Nil{}}

# Which of two entries for one name or id wins is up to a hash map.
def add_named(clash: Bool, name: +List<U32>, id: Nat, zero: Bool, ns: +List<Named>) -> Parse:
  match clash:
    case True{}:
      lost()
    case False{}:
      Parse{Next{True{}}, zero, Named{name, id} <> ns}

def numbered(mine: Bool, +name: +List<U32>, n: Maybe<&2, Nat>, zero: Bool, +ns: +List<Named>) -> Parse:
  match mine n:
    case _ None{}:
      lost()
    case False{} Some{id}:
      Parse{Next{False{}}, zero, ns}
    case True{} Some{+id}:
      add_named(taken(ns, name, id), name, id, zero, ns)

# The second list of items would replace the first.
def keyed(n: Maybe<&2, Nat>, zero: Bool, ns: +List<Named>) -> Parse:
  match n:
    case None{}:
      lost()
    case Some{0n}:
      match zero:
        case True{}:
          lost()
        case False{}:
          Parse{KeyColon{True{}}, True{}, ns}
    case Some{1n+p}:
      Parse{KeyColon{False{}}, zero, ns}

def parse_sign(at: Spot, k: Sign, zero: Bool, ns: +List<Named>) -> Parse:
  match at k:
    case Start{} Open{}:
      Parse{Keys{True{}}, zero, ns}
    case Keys{True{}} Shut{}:
      Parse{Ended{}, zero, ns}
    case KeyColon{mine} Colon{}:
      Parse{Value{mine}, zero, ns}
    case Value{mine} Open{}:
      Parse{Names{mine, True{}}, zero, ns}
    case Names{mine, True{}} Shut{}:
      Parse{NextKey{}, zero, ns}
    case NameColon{mine, name} Colon{}:
      Parse{Number{mine, name}, zero, ns}
    case Next{mine} Comma{}:
      Parse{Names{mine, False{}}, zero, ns}
    case Next{mine} Shut{}:
      Parse{NextKey{}, zero, ns}
    case NextKey{} Comma{}:
      Parse{Keys{False{}}, zero, ns}
    case NextKey{} Shut{}:
      Parse{Ended{}, zero, ns}
    case _ _:
      lost()

def parse_text(at: Spot, text: +List<U32>, zero: Bool, ns: +List<Named>) -> Parse:
  match at:
    case Keys{first}:
      keyed(number(text), zero, ns)
    case Names{mine, first}:
      Parse{NameColon{mine, text}, zero, ns}
    case Number{mine, name}:
      numbered(mine, name, number(text), zero, ns)
    case o:
      lost()

def parse_step(p: Parse, t: Token) -> Parse:
  match p t:
    case Parse{at, zero, ns} Punct{k}:
      parse_sign(at, k, zero, ns)
    case Parse{at, zero, ns} Said{text}:
      parse_text(at, text, zero, ns)

def parsed(p: Parse) -> Ids:
  match p:
    case Parse{Ended{}, zero, ns}:
      Listed{ns}
    case o:
      Garbled{}

def parse(ts: +List<Token>, p: Parse) -> Ids:
  match ts:
    case Nil{}:
      parsed(p)
    case t <> more:
      parse(more, parse_step(p, t))

def ids_of(bytes: +List<U32>) -> Ids:
  parse(tokens(bytes, Scan{Out{}, Nil{}}), Parse{Start{}, False{}, Nil{}})

def chosen(yes: Bool, name: +List<U32>, m: Meant) -> Meant:
  match yes:
    case False{}:
      m
    case True{}:
      by_name(name)

def listed(ns: +List<Named>, +id: Nat) -> Meant:
  match ns:
    case Nil{}:
      Null{}
    case Named{name, i} <> t:
      chosen(Nat.is_eq(i, id), name, listed(t, id))

def meaning(ids: Ids, id: Nat) -> Meant:
  match ids:
    case Vanilla{}:
      by_id(id)
    case Listed{ns}:
      listed(ns, id)
    case Garbled{}:
      Unsure{}

# Header tags. The last contentMap counts, as in StringMap.put.
def named_tag(yes: Bool, value: +List<U32>, ids: Ids) -> Ids:
  match yes:
    case False{}:
      ids
    case True{}:
      ids_of(value)

def tag_value(+ids: Ids, +key: +List<U32>, +rest: +List<U32>) -> Y.Read(Ids):
  S.then(+List<U32>, Ids, Y.read_utf(rest),
    +value => +more => Some{(named_tag(S.spells("contentMap", key), value, ids), more)})

def read_tag(+ids: Ids, input: +List<U32>) -> Y.Read(Ids):
  S.then(+List<U32>, Ids, Y.read_utf(input), tag_value(ids))

def read_tags(+n: Nat, +ids: Ids, +input: +List<U32>) -> Y.Read(Ids):
  match n:
    case 0n:
      Some{(ids, input)}
    case 1n+p:
      S.then(Ids, Ids, read_tag(ids, input), +more => +rest => read_tags(p, more, rest))

# Config objects
# --------------

type Config is Data:
  # Null, or of a type no block of ours looks at.
  Nothing{}
  # An Integer: an absolute position to a bridge, driver or node.
  World{}
  # A Building of the world, whose own config is copied.
  Copied{}
  # An item by its id.
  Thing{id: Nat}
  # A Point2.
  Jump{by: Y.Two<Y.Signed>}
  # The absolute target of a version 0 file.
  Goes{to: Y.Two<Y.Signed>}
  Points{at: +List<Y.Two<Y.Signed>>}

# An int whose low half is all that counts.
def read_wide(input: +List<U32>) -> Y.Read(Y.Signed):
  S.then(Unit, Y.Signed, S.skip(2n, input), +u => +rest => Y.read_short(rest))

def jump_end(+x: Y.Signed, +y: Y.Signed, +rest: +List<U32>) -> Y.Read(Config):
  Some{(Jump{Y.Two{x, y}}, rest)}

def jump_y(+x: Y.Signed, +rest: +List<U32>) -> Y.Read(Config):
  S.then(Y.Signed, Config, read_wide(rest), jump_end(x))

def read_jump(input: +List<U32>) -> Y.Read(Config):
  S.then(Y.Signed, Config, read_wide(input), jump_y)

# Content of another type is no item.
def content_end(+t: Nat, +id: Nat, +rest: +List<U32>) -> Y.Read(Config):
  match t:
    case 0n:
      Some{(Thing{id}, rest)}
    case 1n+p:
      Some{(Nothing{}, rest)}

def content_id(+t: Nat, +rest: +List<U32>) -> Y.Read(Config):
  S.then(Nat, Config, Y.read_nat(2n, rest), content_end(t))

# ContentType has 18 values.
def content_type(+t: Nat, +rest: +List<U32>) -> Y.Read(Config):
  S.then(Nat, Config, S.keep(Nat, Nat.is_lt(t, 18n), t, rest), content_id)

def turned(+c: S.Config, +rest: +List<U32>) -> Y.Read(Config):
  match c:
    case S.Plain{}:
      Some{(Nothing{}, rest)}
    case S.World{}:
      Some{(World{}, rest)}
    case S.Points{ps}:
      Some{(Points{ps}, rest)}

type Sort is Data:
  Contents{}
  Point{}
  Building{}
  Usual{}

def sort_of(t: Nat) -> Sort:
  match t:
    case 5n:
      Contents{}
    case 7n:
      Point{}
    case 12n:
      Building{}
    case o:
      Usual{}

def object(s: Sort, +t: Nat, input: +List<U32>) -> Y.Read(Config):
  match s:
    case Contents{}:
      S.then(Nat, Config, Y.read_nat(1n, input), content_type)
    case Point{}:
      read_jump(input)
    case Building{}:
      S.then(Unit, Config, S.skip(4n, input), +u => +rest => Some{(Copied{}, rest)})
    case Usual{}:
      S.then(S.Config, Config, S.typed(t, input), turned)

def typed(+t: Nat, +rest: +List<U32>) -> Y.Read(Config):
  object(sort_of(t), t, rest)

# Version 0: an int that Schematics.mapConfig reads by the block. An item id
# that isn't small is no item.
def old_item(+t: Y.Two<Nat>, +rest: +List<U32>) -> Y.Read(Config):
  match t:
    case Y.Two{0n, lo}:
      Some{(Thing{lo}, rest)}
    case Y.Two{1n+p, lo}:
      Some{(Nothing{}, rest)}

def old_goal(+p: Y.Two<Y.Signed>, +rest: +List<U32>) -> Y.Read(Config):
  Some{(Goes{p}, rest)}

def old_config(w: Role, input: +List<U32>) -> Y.Read(Config):
  match w:
    case Sifts{}:
      S.then(Y.Two<Nat>, Config, Y.read_halves(input), old_item)
    case Jumps{}:
      S.then(Y.Two<Y.Signed>, Config, Y.read_point(input), old_goal)
    case Throws{}:
      S.then(Y.Two<Y.Signed>, Config, Y.read_point(input), old_goal)
    case o:
      S.then(Unit, Config, S.skip(4n, input), +u => +rest => Some{(Nothing{}, rest)})

def entry_role(k: Maybe<&2, Entry>) -> Role:
  match k:
    case Some{Ours{b}}:
      role(b)
    case o:
      Idle{}

def read_config(old: Bool, +k: Maybe<&2, Entry>, input: +List<U32>) -> Y.Read(Config):
  match old:
    case False{}:
      S.then(Nat, Config, Y.read_nat(1n, input), typed)
    case True{}:
      old_config(entry_role(k), input)

# The print as the file has it
# ----------------------------

# A block at its lower left tile, with targets as offsets from that tile:
# at most one for a bridge or driver, any number for a node.
type Row is Data:
  Row{block: Piece, item: Maybe<&2, Nat>, at: Y.Two<Y.Signed>, rot: Game.Rot,
    links: +List<Y.Two<Y.Signed>>}

type Sheet is Data:
  Sheet{width: Nat, height: Nat, rows: +List<Row>}

# To Schematic every row is a node, the block it lets have links.
def mark(r: Row) -> S.Mark:
  match r:
    case Row{b, i, at, rot, ls}:
      S.Mark{Game.Node{}, at, rot, ls}

def marks(rs: +List<Row>) -> +List<S.Mark>:
  match rs:
    case Nil{}:
      Nil{}
    case r <> t:
      mark(r) <> marks(t)

def flat(p: Sheet) -> S.Print:
  match p:
    case Sheet{w, h, rs}:
      S.Print{w, h, marks(rs)}

# A file places a block by its offset origin: (size - 1) / 2 tiles right of and
# above the lower left tile. That is one for a 3x3 block, none for the others.

def up(s: Y.Signed) -> Y.Signed:
  match s:
    case Y.Plus{n}:
      Y.Plus{1n+n}
    case Y.Minus{0n}:
      Y.Plus{0n}
    case Y.Minus{1n+n}:
      Y.Minus{n}

def down(s: Y.Signed) -> Y.Signed:
  match s:
    case Y.Plus{0n}:
      Y.Minus{0n}
    case Y.Plus{1n+n}:
      Y.Plus{n}
    case Y.Minus{n}:
      Y.Minus{1n+n}

def up2(p: Y.Two<Y.Signed>) -> Y.Two<Y.Signed>:
  match p:
    case Y.Two{x, y}:
      Y.Two{up(x), up(y)}

def down2(p: Y.Two<Y.Signed>) -> Y.Two<Y.Signed>:
  match p:
    case Y.Two{x, y}:
      Y.Two{down(x), down(y)}

def downs(ps: +List<Y.Two<Y.Signed>>) -> +List<Y.Two<Y.Signed>>:
  match ps:
    case Nil{}:
      Nil{}
    case p <> t:
      down2(p) <> downs(t)

def gap2(from: Y.Two<Y.Signed>, to: Y.Two<Y.Signed>) -> Y.Two<Y.Signed>:
  match from to:
    case Y.Two{a, b} Y.Two{c, d}:
      Y.Two{S.gap(a, c), S.gap(b, d)}

# Range of a row
# --------------

# An id the game has.
def real_item(i: Maybe<&2, Nat>) -> Bool:
  match i:
    case None{}:
      True{}
    case Some{x}:
      Nat.is_lt(x, 22n)

def no_item(i: Maybe<&2, Nat>) -> Bool:
  match i:
    case None{}:
      True{}
    case Some{x}:
      False{}

def one(ls: +List<Y.Two<Y.Signed>>) -> Bool:
  match ls:
    case Nil{}:
      True{}
    case p <> t:
      S.no_links(t)

# Only what the block can be set to is set, and the own tile of a 3x3 block and
# a driver's target from there fit 16 bits too.
def set_ok(w: Role, i: Maybe<&2, Nat>, at: Y.Two<Y.Signed>, +ls: +List<Y.Two<Y.Signed>>) -> Bool:
  match w:
    case Idle{}:
      Bool.and(no_item(i), S.no_links(ls))
    case Sifts{}:
      Bool.and(real_item(i), S.no_links(ls))
    case Jumps{}:
      Bool.and(no_item(i), one(ls))
    case Throws{}:
      Bool.and(Bool.and(no_item(i), one(ls)), Bool.and(S.point_fits(up2(at)), S.points_fit(downs(ls))))
    case Lasers{}:
      no_item(i)
    case Centred{}:
      Bool.and(Bool.and(no_item(i), S.no_links(ls)), S.point_fits(up2(at)))

def row_set(r: Row) -> Bool:
  match r:
    case Row{b, i, at, rot, ls}:
      set_ok(role(b), i, at, ls)

def row_ok(+r: Row) -> Bool:
  Bool.and(S.mark_ok(mark(r)), row_set(r))

def rows_set(rs: +List<Row>) -> Bool:
  match rs:
    case Nil{}:
      True{}
    case r <> t:
      Bool.and(row_set(r), rows_set(t))

def rows(p: Sheet) -> +List<Row>:
  match p:
    case Sheet{w, h, rs}:
      rs

# Sides up to 128, at most 16384 rows, positions and offsets of 16 bits, at
# most 255 links and no setting on a block that has none.
def sheet_ok(+p: Sheet) -> Bool:
  Bool.and(S.print_ok(flat(p)), rows_set(rows(p)))

# Reading tiles
# -------------

# None{} rejects the file, Some{None{}} is a tile the game drops.
def Seen() -> Data:
  Maybe<&2, Maybe<&2, Row>>

def kept(r: Row) -> Seen():
  Some{Some{r}}

def gated(ok: Bool, r: Row) -> Seen():
  match ok:
    case False{}:
      None{}
    case True{}:
      kept(r)

# row_ok as a loop: Bytes.half recurses n / 2 deep when it runs, which a
# position near 2^15 would overflow. See quick_same.

def halve(n: Nat, a: Nat) -> Nat:
  match n:
    case 0n:
      a
    case 1n+p:
      match p:
        case 0n:
          a
        case 1n+q:
          halve(q, 1n+a)

def halve_same(n: Nat, +a: Nat) -> {halve(n, a) == Nat.add(Y.half(n), a) : Nat}:
  match n:
    case 0n:
      {==}
    case 1n+p:
      match p:
        case 0n:
          {==}
        case 1n++q:
          Equal.trans(Nat, halve(q, 1n+a), Nat.add(Y.half(q), 1n+a), 1n+Nat.add(Y.half(q), a),
            halve_same(q, 1n+a), A.add_succ(Y.half(q), a))

# n < 2^k, as Bytes.fit
def below(k: Nat, n: Nat) -> Bool:
  match k:
    case 0n:
      Y.is_zero(n)
    case 1n+p:
      below(p, halve(n, 0n))

def halve_half(+n: Nat) -> {halve(n, 0n) == Y.half(n) : Nat}:
  Equal.trans(Nat, halve(n, 0n), Nat.add(Y.half(n), 0n), Y.half(n), halve_same(n, 0n), A.add_zero(Y.half(n)))

def below_same(k: Nat, +n: Nat) -> {below(k, n) == Y.fit(k, n) : Bool}:
  match k:
    case 0n:
      {==}
    case 1n++p:
      %Equal.sym(Nat, halve(n, 0n), Y.half(n), halve_half(n)) : {below(p, _) == Y.fit(p, Y.half(n)) : Bool}
      below_same(p, Y.half(n))

def near(s: Y.Signed) -> Bool:
  match s:
    case Y.Plus{n}:
      below(15n, n)
    case Y.Minus{n}:
      below(15n, n)

def near2(p: Y.Two<Y.Signed>) -> Bool:
  match p:
    case Y.Two{x, y}:
      Bool.and(near(x), near(y))

def nears(ps: +List<Y.Two<Y.Signed>>) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case p <> t:
      Bool.and(near2(p), nears(t))

def quick_set(w: Role, i: Maybe<&2, Nat>, +at: Y.Two<Y.Signed>, +ls: +List<Y.Two<Y.Signed>>) -> Bool:
  match w:
    case Throws{}:
      Bool.and(Bool.and(no_item(i), one(ls)), Bool.and(near2(up2(at)), nears(downs(ls))))
    case Centred{}:
      Bool.and(Bool.and(no_item(i), S.no_links(ls)), near2(up2(at)))
    case o:
      set_ok(o, i, at, ls)

def quick(r: Row) -> Bool:
  match r:
    case Row{b, i, +at, rot, +ls}:
      Bool.and(Bool.and(near2(at), Bool.and(Y.fit(8n, S.many(Y.Two<Y.Signed>, ls)), nears(ls))),
        quick_set(role(b), i, at, ls))

def gate(+r: Row) -> Seen():
  gated(quick(r), r)

def near_same(s: Y.Signed) -> {near(s) == S.short_fits(s) : Bool}:
  match s:
    case Y.Plus{+n}:
      below_same(15n, n)
    case Y.Minus{+n}:
      below_same(15n, n)

def and_same(-a: Bool, -b: Bool, -c: Bool, -d: Bool, x: {a == c : Bool}, y: {b == d : Bool}) ->
    {Bool.and(a, b) == Bool.and(c, d) : Bool}:
  %Equal.sym(Bool, a, c, x) : {Bool.and(_, b) == Bool.and(c, d) : Bool}
  %Equal.sym(Bool, b, d, y) : {Bool.and(c, _) == Bool.and(c, d) : Bool}
  {==}

def near2_same(p: Y.Two<Y.Signed>) -> {near2(p) == S.point_fits(p) : Bool}:
  match p:
    case Y.Two{+x, +y}:
      and_same(near(x), near(y), S.short_fits(x), S.short_fits(y), near_same(x), near_same(y))

def nears_same(ps: +List<Y.Two<Y.Signed>>) -> {nears(ps) == S.points_fit(ps) : Bool}:
  match ps:
    case Nil{}:
      {==}
    case +p <> +t:
      and_same(near2(p), nears(t), S.point_fits(p), S.points_fit(t), near2_same(p), nears_same(t))

def quick_set_same(w: Role, +i: Maybe<&2, Nat>, +at: Y.Two<Y.Signed>, +ls: +List<Y.Two<Y.Signed>>) ->
    {quick_set(w, i, at, ls) == set_ok(w, i, at, ls) : Bool}:
  match w:
    case Throws{}:
      +e = Bool.and(no_item(i), one(ls))
      and_same(e, Bool.and(near2(up2(at)), nears(downs(ls))), e,
        Bool.and(S.point_fits(up2(at)), S.points_fit(downs(ls))), {==},
        and_same(near2(up2(at)), nears(downs(ls)), S.point_fits(up2(at)), S.points_fit(downs(ls)),
          near2_same(up2(at)), nears_same(downs(ls))))
    case Idle{}:
      {==}
    case Sifts{}:
      {==}
    case Jumps{}:
      {==}
    case Lasers{}:
      {==}
    case Centred{}:
      and_same(Bool.and(no_item(i), S.no_links(ls)), near2(up2(at)), Bool.and(no_item(i), S.no_links(ls)), S.point_fits(up2(at)), {==}, near2_same(up2(at)))

def quick_same(r: Row) -> {quick(r) == row_ok(r) : Bool}:
  match r:
    case Row{+b, +i, +at, rot, +ls}:
      +n = Y.fit(8n, S.many(Y.Two<Y.Signed>, ls))
      and_same(Bool.and(near2(at), Bool.and(n, nears(ls))), quick_set(role(b), i, at, ls),
        Bool.and(S.point_fits(at), Bool.and(n, S.points_fit(ls))), set_ok(role(b), i, at, ls),
        and_same(near2(at), Bool.and(n, nears(ls)), S.point_fits(at), Bool.and(n, S.points_fit(ls)), near2_same(at),
          and_same(n, nears(ls), n, S.points_fit(ls), {==}, nears_same(ls))),
        quick_set_same(role(b), i, at, ls))

def meant(ids: Ids, c: Config) -> Meant:
  match c:
    case Thing{id}:
      meaning(ids, id)
    case Copied{}:
      Unsure{}
    case o:
      Null{}

def sifted(b: Piece, at: Y.Two<Y.Signed>, rot: Game.Rot, m: Meant) -> Seen():
  match m:
    case Means{i}:
      gate(Row{b, Some{i}, at, rot, Nil{}})
    case Unsure{}:
      None{}
    case o:
      kept(Row{b, None{}, at, rot, Nil{}})

def jumped(b: Piece, +at: Y.Two<Y.Signed>, rot: Game.Rot, c: Config) -> Seen():
  match c:
    case Jump{p}:
      kept(Row{b, None{}, at, rot, [p]})
    case Goes{to}:
      gate(Row{b, None{}, at, rot, [gap2(at, to)]})
    case World{}:
      None{}
    case Copied{}:
      None{}
    case o:
      kept(Row{b, None{}, at, rot, Nil{}})

# From the driver's own tile to its lower left one.
def thrown(b: Piece, +at: Y.Two<Y.Signed>, rot: Game.Rot, c: Config) -> Seen():
  match c:
    case Jump{p}:
      gate(Row{b, None{}, down2(at), rot, [up2(p)]})
    case Goes{to}:
      gate(Row{b, None{}, down2(at), rot, [up2(gap2(at, to))]})
    case World{}:
      None{}
    case Copied{}:
      None{}
    case o:
      gate(Row{b, None{}, down2(at), rot, Nil{}})

def wired(b: Piece, at: Y.Two<Y.Signed>, rot: Game.Rot, c: Config) -> Seen():
  match c:
    case Points{ps}:
      kept(Row{b, None{}, at, rot, ps})
    case World{}:
      None{}
    case Copied{}:
      None{}
    case o:
      kept(Row{b, None{}, at, rot, Nil{}})

def placed(w: Role, b: Piece, +ids: Ids, +at: Y.Two<Y.Signed>, +c: Config, rot: Game.Rot) -> Seen():
  match w:
    case Idle{}:
      kept(Row{b, None{}, at, rot, Nil{}})
    case Sifts{}:
      sifted(b, at, rot, meant(ids, c))
    case Jumps{}:
      jumped(b, at, rot, c)
    case Throws{}:
      thrown(b, at, rot, c)
    case Lasers{}:
      wired(b, at, rot, c)
    case Centred{}:
      gate(Row{b, None{}, down2(at), rot, Nil{}})

def seen(k: Maybe<&2, Entry>, +ids: Ids, +at: Y.Two<Y.Signed>, +c: Config, rot: Game.Rot) -> Seen():
  match k:
    case Some{Ours{+b}}:
      placed(role(b), b, ids, at, c, rot)
    case Some{Ignored{}}:
      Some{None{}}
    case o:
      None{}

def tile_end(+k: Maybe<&2, Entry>, +ids: Ids, +at: Y.Two<Y.Signed>, +c: Config, +r: Nat, +rest: +List<U32>) ->
    Y.Read(Maybe<&2, Row>):
  S.pack(Maybe<&2, Row>, seen(k, ids, at, c, S.rot_of(r)), rest)

def tile_rot(+k: Maybe<&2, Entry>, +ids: Ids, +at: Y.Two<Y.Signed>, +c: Config, +rest: +List<U32>) ->
    Y.Read(Maybe<&2, Row>):
  S.then(Nat, Maybe<&2, Row>, Y.read_nat(1n, rest), tile_end(k, ids, at, c))

def tile_config(+k: Maybe<&2, Entry>, +ids: Ids, +old: Bool, +at: Y.Two<Y.Signed>, +rest: +List<U32>) ->
    Y.Read(Maybe<&2, Row>):
  S.then(Config, Maybe<&2, Row>, read_config(old, k, rest), tile_rot(k, ids, at))

def tile_at(+table: +List<Entry>, +ids: Ids, +old: Bool, +i: Nat, +rest: +List<U32>) -> Y.Read(Maybe<&2, Row>):
  S.then(Y.Two<Y.Signed>, Maybe<&2, Row>, Y.read_point(rest), tile_config(lookup(table, i), ids, old))

def read_tile(+table: +List<Entry>, +ids: Ids, +old: Bool, input: +List<U32>) -> Y.Read(Maybe<&2, Row>):
  S.then(Nat, Maybe<&2, Row>, Y.read_nat(1n, input), tile_at(table, ids, old))

def add_row(m: Maybe<&2, Row>, rs: +List<Row>) -> +List<Row>:
  match m:
    case None{}:
      rs
    case Some{a}:
      a <> rs

def put_row(m: Maybe<&2, Row>, r: Y.Read(+List<Row>)) -> Y.Read(+List<Row>):
  match r:
    case None{}:
      None{}
    case Some{(rs, rest)}:
      Some{(add_row(m, rs), rest)}

def read_tiles(n: Nat, +table: +List<Entry>, +ids: Ids, +old: Bool, input: +List<U32>) -> Y.Read(+List<Row>):
  match n:
    case 0n:
      Some{(Nil{}, input)}
    case 1n+p:
      S.then(Maybe<&2, Row>, +List<Row>, read_tile(table, ids, old, input),
        +m => +rest => put_row(m, read_tiles(p, table, ids, old, rest)))

# The whole body
# --------------

def sheet(+w: Nat, +h: Nat, +rs: +List<Row>, +rest: +List<U32>) -> Y.Read(Sheet):
  Some{(Sheet{w, h, rs}, rest)}

def after_total(+w: Nat, +h: Nat, +old: Bool, +ids: Ids, +table: +List<Entry>, +n: Nat, +rest: +List<U32>) ->
    Y.Read(Sheet):
  S.then(+List<Row>, Sheet, read_tiles(n, table, ids, old, rest), sheet(w, h))

def after_table(+w: Nat, +h: Nat, +old: Bool, +ids: Ids, +table: +List<Entry>, +rest: +List<U32>) -> Y.Read(Sheet):
  S.then(Nat, Sheet, S.read_total(rest), after_total(w, h, old, ids, table))

# mapConfig doesn't use the contentMap.
def ids_for(old: Bool, ids: Ids) -> Ids:
  match old:
    case False{}:
      ids
    case True{}:
      Vanilla{}

def after_tags(+w: Nat, +h: Nat, +old: Bool, +ids: Ids, +rest: +List<U32>) -> Y.Read(Sheet):
  S.then(+List<Entry>, Sheet, read_table(rest), after_table(w, h, old, ids_for(old, ids)))

def read_header(input: +List<U32>) -> Y.Read(Ids):
  S.then(Nat, Ids, Y.read_nat(1n, input), +n => +rest => read_tags(n, Vanilla{}, rest))

def after_height(+old: Bool, +w: Nat, +h: Nat, +rest: +List<U32>) -> Y.Read(Sheet):
  S.then(Ids, Sheet, read_header(rest), after_tags(w, h, old))

def after_width(+old: Bool, +w: Nat, +rest: +List<U32>) -> Y.Read(Sheet):
  S.then(Nat, Sheet, S.read_side(rest), after_height(old, w))

def read_all(+old: Bool, input: +List<U32>) -> Y.Read(Sheet):
  S.then(Nat, Sheet, S.read_side(input), after_width(old))

def close(ok: Bool, p: Sheet) -> Maybe<&2, Sheet>:
  match ok:
    case False{}:
      None{}
    case True{}:
      Some{p}

# The game never looks at leftover bytes. They only have to be bytes.
def finish(r: Y.Read(Sheet)) -> Maybe<&2, Sheet>:
  match r:
    case None{}:
      None{}
    case Some{(p, rest)}:
      close(Y.all_bytes(rest), p)

# The uncompressed body, of version 1 or, if old, 0.
def read_sheet(+old: Bool, input: +List<U32>) -> Maybe<&2, Sheet>:
  finish(read_all(old, input))

# Settling
# --------

def head(ls: +List<Game.Link>) -> Maybe<&2, Game.Link>:
  match ls:
    case Nil{}:
      None{}
    case l <> t:
      Some{l}

# Puts a block back on what Schematic has settled as a node.
def dressed(w: Role, b: Piece, i: Maybe<&2, Nat>, x: Nat, y: Nat, rot: Game.Rot, ls: +List<Game.Link>) ->
    Tile:
  match w:
    case Jumps{}:
      Tile{b, x, y, rot, i, head(ls), Nil{}}
    case Throws{}:
      Tile{b, x, y, rot, i, head(ls), Nil{}}
    case o:
      Tile{b, x, y, rot, i, None{}, ls}

def dress(+b: Piece, i: Maybe<&2, Nat>, t: Game.Tile) -> Tile:
  match t:
    case Game.Tile{k, x, y, rot, ls}:
      dressed(role(b), b, i, x, y, rot, ls)

def settle_row(+dx: Nat, +dy: Nat, r: Row) -> Tile:
  match r:
    case Row{b, i, at, rot, ls}:
      dress(b, i, S.settle_mark(dx, dy, S.Mark{Game.Node{}, at, rot, ls}))

def settle_rows(+dx: Nat, +dy: Nat, rs: +List<Row>) -> +List<Tile>:
  match rs:
    case Nil{}:
      Nil{}
    case r <> t:
      settle_row(dx, dy, r) <> settle_rows(dx, dy, t)

def settle(p: Sheet) -> Layout:
  match p:
    case Sheet{w, h, +rs}:
      Layout{w, h, settle_rows(S.depth(S.X{}, marks(rs)), S.depth(S.Y{}, marks(rs)), rs)}

def settled(p: Maybe<&2, Sheet>) -> Maybe<&2, Layout>:
  match p:
    case None{}:
      None{}
    case Some{a}:
      Some{settle(a)}

# The other way: a layout is a sheet without negative coordinates.

def aims(w: Role, to: Maybe<&2, Game.Link>, ls: +List<Game.Link>) -> +List<Game.Link>:
  match w to:
    case Jumps{} Some{l}:
      [l]
    case Jumps{} None{}:
      Nil{}
    case Throws{} Some{l}:
      [l]
    case Throws{} None{}:
      Nil{}
    case o _:
      ls

# A tile without its block, setting apart: to Schematic, a node.
def bare(t: Tile) -> Game.Tile:
  match t:
    case Tile{b, x, y, rot, i, to, ls}:
      Game.Tile{Game.Node{}, x, y, rot, aims(role(b), to, ls)}

def bares(ts: +List<Tile>) -> +List<Game.Tile>:
  match ts:
    case Nil{}:
      Nil{}
    case t <> more:
      bare(t) <> bares(more)

def outline(l: Layout) -> Game.Layout:
  match l:
    case Layout{w, h, ts}:
      Game.Layout{w, h, bares(ts)}

def row_of(b: Piece, i: Maybe<&2, Nat>, m: S.Mark) -> Row:
  match m:
    case S.Mark{k, at, rot, ls}:
      Row{b, i, at, rot, ls}

def lift_tile(+t: Tile) -> Row:
  match t:
    case Tile{b, x, y, rot, i, to, ls}:
      row_of(b, i, S.lift_tile(bare(t)))

def lift_tiles(ts: +List<Tile>) -> +List<Row>:
  match ts:
    case Nil{}:
      Nil{}
    case t <> more:
      lift_tile(t) <> lift_tiles(more)

def lift(l: Layout) -> Sheet:
  match l:
    case Layout{w, h, ts}:
      Sheet{w, h, lift_tiles(ts)}

# Which layouts can be written
# ----------------------------

def no_goal(to: Maybe<&2, Game.Link>) -> Bool:
  match to:
    case None{}:
      True{}
    case Some{l}:
      False{}

def no_wires(ls: +List<Game.Link>) -> Bool:
  match ls:
    case Nil{}:
      True{}
    case l <> t:
      False{}

def fields_ok(w: Role, i: Maybe<&2, Nat>, to: Maybe<&2, Game.Link>, ls: +List<Game.Link>) -> Bool:
  match w:
    case Idle{}:
      Bool.and(no_item(i), Bool.and(no_goal(to), no_wires(ls)))
    case Sifts{}:
      Bool.and(no_goal(to), no_wires(ls))
    case Jumps{}:
      Bool.and(no_item(i), no_wires(ls))
    case Throws{}:
      Bool.and(no_item(i), no_wires(ls))
    case Lasers{}:
      Bool.and(no_item(i), no_goal(to))
    case Centred{}:
      Bool.and(no_item(i), Bool.and(no_goal(to), no_wires(ls)))

# Only sorters and unloaders have an item, only bridges and drivers a target,
# only nodes links.
def tidy_tile(t: Tile) -> Bool:
  match t:
    case Tile{b, x, y, rot, i, to, ls}:
      fields_ok(role(b), i, to, ls)

def tidy_tiles(ts: +List<Tile>) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case t <> more:
      Bool.and(tidy_tile(t), tidy_tiles(more))

def tiles(l: Layout) -> +List<Tile>:
  match l:
    case Layout{w, h, ts}:
      ts

def tidy(l: Layout) -> Bool:
  tidy_tiles(tiles(l))

# The layouts `encode` can say: tidy ones with sides up to 128, at most 16384
# tiles, positions below 2^15, every target within 16 signed bits of its tile
# and at most 255 links a node. rows_set adds the same for a mass driver
# counted from its middle tile.
def in_range(+l: Layout) -> Bool:
  Bool.and(S.in_range(outline(l)), Bool.and(tidy(l), rows_set(rows(lift(l)))))

# Writing: each writer puts its bytes in front of rest
# ----------------------------------------------------

def write_names(bs: +List<Piece>, +rest: +List<U32>) -> +List<U32>:
  match bs:
    case Nil{}:
      rest
    case b <> t:
      Y.cat(Y.write_utf(S.spell(title(b))), write_names(t, rest))

def write_table(+rest: +List<U32>) -> +List<U32>:
  49 <> write_names(blocks(), rest)

def entries(bs: +List<Piece>) -> +List<Entry>:
  match bs:
    case Nil{}:
      Nil{}
    case b <> t:
      Ours{b} <> entries(t)

def table() -> +List<Entry>:
  entries(blocks())

# The high half of an int that fits a short.
def write_wide(+s: Y.Signed, +rest: +List<U32>) -> +List<U32>:
  match s:
    case Y.Plus{n}:
      0 <> 0 <> Y.cat(Y.write_short(s), rest)
    case Y.Minus{n}:
      255 <> 255 <> Y.cat(Y.write_short(s), rest)

def write_jump(ps: +List<Y.Two<Y.Signed>>, +rest: +List<U32>) -> +List<U32>:
  match ps:
    case Nil{}:
      0 <> rest
    case Y.Two{+x, +y} <> t:
      7 <> write_wide(x, write_wide(y, rest))

def write_item(i: Maybe<&2, Nat>, +rest: +List<U32>) -> +List<U32>:
  match i:
    case None{}:
      0 <> rest
    case Some{x}:
      5 <> 0 <> Y.cat(Y.write_nat(2n, x), rest)

def write_setting(w: Role, i: Maybe<&2, Nat>, ls: +List<Y.Two<Y.Signed>>, +rest: +List<U32>) -> +List<U32>:
  match w:
    case Sifts{}:
      write_item(i, rest)
    case Jumps{}:
      write_jump(ls, rest)
    case Throws{}:
      write_jump(downs(ls), rest)
    case Lasers{}:
      S.write_config(ls, rest)
    case o:
      0 <> rest

# The tile a file places the block by.
def origin(w: Role, at: Y.Two<Y.Signed>) -> Y.Two<Y.Signed>:
  match w:
    case Throws{}:
      up2(at)
    case Centred{}:
      up2(at)
    case o:
      at

def write_row(r: Row, +rest: +List<U32>) -> +List<U32>:
  match r:
    case Row{+b, i, at, rot, ls}:
      index(b) <> Y.cat(Y.write_point(origin(role(b), at)), write_setting(role(b), i, ls, S.turns(rot) <> rest))

def write_rows(rs: +List<Row>, +rest: +List<U32>) -> +List<U32>:
  match rs:
    case Nil{}:
      rest
    case r <> more:
      write_row(r, write_rows(more, rest))

def sheet_then(p: Sheet, +rest: +List<U32>) -> +List<U32>:
  match p:
    case Sheet{w, h, +rs}:
      Y.cat(Y.write_nat(2n, w), Y.cat(Y.write_nat(2n, h), 0 <> write_table(
        Y.cat(Y.write_halves(Y.Two{0n, S.many(Row, rs)}), write_rows(rs, rest)))))

# No tags, all the names, then the tiles in list order.
def write_sheet(p: Sheet) -> +List<U32>:
  sheet_then(p, Nil{})

# The file
# --------

# What a file decodes to: a layout, without ports, rates and grid.
def Print() -> Data:
  Maybe<&2, Layout>

def unpacked(+old: Bool, m: Maybe<&2, +List<U32>>) -> Print():
  match m:
    case None{}:
      None{}
    case Some{xs}:
      settled(read_sheet(old, xs))

# Schematics.read refuses any version above 1.
def versioned(zero: Bool, one: Bool, +rest: +List<U32>) -> Print():
  match zero one:
    case True{} _:
      unpacked(True{}, Z.inflate(rest))
    case False{} True{}:
      unpacked(False{}, Z.inflate(rest))
    case False{} False{}:
      None{}

def opened(r: Y.Read(Unit)) -> Print():
  match r:
    case None{}:
      None{}
    case Some{(u, rest)}:
      match rest:
        case Nil{}:
          None{}
        case +v <> t:
          versioned(Y.same(v, 0), Y.same(v, 1), t)

# Total: a def that checks ends on every input.
def decode(input: +List<U32>) -> Print():
  opened(Y.read_literal(Msch.magic(), input))

def encode_sheet(p: Sheet) -> +List<U32>:
  Y.cat(Msch.magic(), 1 <> Z.stored(write_sheet(p)))

def encode(l: Layout) -> +List<U32>:
  encode_sheet(lift(l))

# settle undoes lift
# ------------------

def none_item(i: Maybe<&2, Nat>, e: Yes(no_item(i))) -> {i == None{} : Maybe<&2, Nat>}:
  match i:
    case None{}:
      {==}
    case Some{x}:
      Empty.absurd({Some{x} == None{} : Maybe<&2, Nat>}, A.false_true(e))

def no_link(ls: +List<Y.Two<Y.Signed>>, e: Yes(S.no_links(ls))) -> {ls == Nil{} : +List<Y.Two<Y.Signed>>}:
  match ls:
    case Nil{}:
      {==}
    case x <> t:
      Empty.absurd({x <> t == Nil{} : +List<Y.Two<Y.Signed>>}, A.false_true(e))

def none_goal(to: Maybe<&2, Game.Link>, e: Yes(no_goal(to))) -> {to == None{} : Maybe<&2, Game.Link>}:
  match to:
    case None{}:
      {==}
    case Some{x}:
      Empty.absurd({Some{x} == None{} : Maybe<&2, Game.Link>}, A.false_true(e))

def none_wires(ls: +List<Game.Link>, e: Yes(no_wires(ls))) -> {ls == Nil{} : +List<Game.Link>}:
  match ls:
    case Nil{}:
      {==}
    case x <> t:
      Empty.absurd({x <> t == Nil{} : +List<Game.Link>}, A.false_true(e))

def back_idle(-w: Role, +b: Piece, +i: Maybe<&2, Nat>, +x: Nat, +y: Nat, +rot: Game.Rot,
  +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, e: Yes(no_goal(to))) ->
    {Tile{b, x, y, rot, i, None{}, ls} == Tile{b, x, y, rot, i, to, ls} : Tile}:
  %Equal.sym(Maybe<&2, Game.Link>, to, None{}, none_goal(to, e)) :
    {Tile{b, x, y, rot, i, None{}, ls} == Tile{b, x, y, rot, i, _, ls} : Tile}
  {==}

def back_goal(w: Role, +b: Piece, +i: Maybe<&2, Nat>, +x: Nat, +y: Nat, +rot: Game.Rot,
  to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, e: Yes(no_wires(ls))) ->
    {Tile{b, x, y, rot, i, to, Nil{}} == Tile{b, x, y, rot, i, to, ls} : Tile}:
  +g = to
  %Equal.sym(+List<Game.Link>, ls, Nil{}, none_wires(ls, e)) :
    {Tile{b, x, y, rot, i, g, Nil{}} == Tile{b, x, y, rot, i, g, _} : Tile}
  {==}

def dressed_back(w: Role, +b: Piece, +i: Maybe<&2, Nat>, +x: Nat, +y: Nat, +rot: Game.Rot,
  +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +e: Yes(fields_ok(w, i, to, ls))) ->
    {dressed(w, b, i, x, y, rot, aims(w, to, ls)) == Tile{b, x, y, rot, i, to, ls} : Tile}:
  match w:
    case Idle{}:
      back_idle(Idle{}, b, i, x, y, rot, to, ls,
        Y.and_left(no_goal(to), no_wires(ls), Y.and_right(no_item(i), Bool.and(no_goal(to), no_wires(ls)), e)))
    case Sifts{}:
      back_idle(Sifts{}, b, i, x, y, rot, to, ls, Y.and_left(no_goal(to), no_wires(ls), e))
    case Jumps{}:
      match to:
        case None{}:
          back_goal(Jumps{}, b, i, x, y, rot, None{}, ls, Y.and_right(no_item(i), no_wires(ls), e))
        case Some{l}:
          back_goal(Jumps{}, b, i, x, y, rot, Some{l}, ls, Y.and_right(no_item(i), no_wires(ls), e))
    case Throws{}:
      match to:
        case None{}:
          back_goal(Throws{}, b, i, x, y, rot, None{}, ls, Y.and_right(no_item(i), no_wires(ls), e))
        case Some{l}:
          back_goal(Throws{}, b, i, x, y, rot, Some{l}, ls, Y.and_right(no_item(i), no_wires(ls), e))
    case Lasers{}:
      back_idle(Lasers{}, b, i, x, y, rot, to, ls, Y.and_right(no_item(i), no_goal(to), e))
    case Centred{}:
      back_idle(Centred{}, b, i, x, y, rot, to, ls,
        Y.and_left(no_goal(to), no_wires(ls), Y.and_right(no_item(i), Bool.and(no_goal(to), no_wires(ls)), e)))

def tile_back(t: Tile, +e: Yes(tidy_tile(t))) -> {settle_row(0n, 0n, lift_tile(t)) == t : Tile}:
  match t:
    case Tile{+b, +x, +y, +rot, +i, +to, +ls}:
      +g = {Game.Tile{Game.Node{}, x, y, rot, aims(role(b), to, ls)} : Game.Tile}
      %Equal.sym(Game.Tile, S.settle_mark(0n, 0n, S.lift_tile(g)), g, S.lift_tile_back(g)) :
        {dress(b, i, _) == Tile{b, x, y, rot, i, to, ls} : Tile}
      dressed_back(role(b), b, i, x, y, rot, to, ls, e)

def tiles_back(ts: +List<Tile>, +e: Yes(tidy_tiles(ts))) ->
    {settle_rows(0n, 0n, lift_tiles(ts)) == ts : +List<Tile>}:
  match ts:
    case Nil{}:
      {==}
    case +t <> +more:
      %Equal.sym(Tile, settle_row(0n, 0n, lift_tile(t)), t,
        tile_back(t, Y.and_left(tidy_tile(t), tidy_tiles(more), e))) :
        {_ <> settle_rows(0n, 0n, lift_tiles(more)) == t <> more : +List<Tile>}
      %Equal.sym(+List<Tile>, settle_rows(0n, 0n, lift_tiles(more)), more,
        tiles_back(more, Y.and_right(tidy_tile(t), tidy_tiles(more), e))) :
        {t <> _ == t <> more : +List<Tile>}
      {==}

def lift_mark(t: Tile) -> {mark(lift_tile(t)) == S.lift_tile(bare(t)) : S.Mark}:
  match t:
    case Tile{b, x, y, rot, i, to, ls}:
      {==}

def lift_marks(ts: +List<Tile>) -> {marks(lift_tiles(ts)) == S.lift_tiles(bares(ts)) : +List<S.Mark>}:
  match ts:
    case Nil{}:
      {==}
    case +t <> +more:
      %Equal.sym(S.Mark, mark(lift_tile(t)), S.lift_tile(bare(t)), lift_mark(t)) :
        {_ <> marks(lift_tiles(more)) == S.lift_tile(bare(t)) <> S.lift_tiles(bares(more)) : +List<S.Mark>}
      %Equal.sym(+List<S.Mark>, marks(lift_tiles(more)), S.lift_tiles(bares(more)), lift_marks(more)) :
        {S.lift_tile(bare(t)) <> _ == S.lift_tile(bare(t)) <> S.lift_tiles(bares(more)) : +List<S.Mark>}
      {==}

def lift_depth(+a: S.Axis, +ts: +List<Tile>) -> {S.depth(a, marks(lift_tiles(ts))) == 0n : Nat}:
  %Equal.sym(+List<S.Mark>, marks(lift_tiles(ts)), S.lift_tiles(bares(ts)), lift_marks(ts)) :
    {S.depth(a, _) == 0n : Nat}
  S.lift_depth(a, bares(ts))

law settle_lift:
  for l: Layout
  for ok: Yes(tidy(l))
  {settle(lift(l)) == l : Layout}

def settle_lift(l, ok):
  match l:
    case Layout{+w, +h, +ts}:
      +rs = lift_tiles(ts)
      %Equal.sym(Nat, S.depth(S.X{}, marks(rs)), 0n, lift_depth(S.X{}, ts)) :
        {Layout{w, h, settle_rows(_, S.depth(S.Y{}, marks(rs)), rs)} == Layout{w, h, ts} : Layout}
      %Equal.sym(Nat, S.depth(S.Y{}, marks(rs)), 0n, lift_depth(S.Y{}, ts)) :
        {Layout{w, h, settle_rows(0n, _, rs)} == Layout{w, h, ts} : Layout}
      %Equal.sym(+List<Tile>, settle_rows(0n, 0n, rs), ts, tiles_back(ts, ok)) :
        {Layout{w, h, _} == Layout{w, h, ts} : Layout}
      {==}

def lift_flat(l: Layout) -> {flat(lift(l)) == S.lift(outline(l)) : S.Print}:
  match l:
    case Layout{+w, +h, +ts}:
      Equal.cong(+List<S.Mark>, S.Print, ms => S.Print{w, h, ms}, marks(lift_tiles(ts)), S.lift_tiles(bares(ts)),
        lift_marks(ts))

def lift_ok(+l: Layout, +ok: Yes(in_range(l))) -> Yes(sheet_ok(lift(l))):
  Y.both(S.print_ok(flat(lift(l))), rows_set(rows(lift(l))),
    %Equal.sym(S.Print, flat(lift(l)), S.lift(outline(l)), lift_flat(l)) : Yes(S.print_ok(_))
      S.lift_range(outline(l), Y.and_left(S.in_range(outline(l)),
        Bool.and(tidy(l), rows_set(rows(lift(l)))), ok)),
    Y.and_right(tidy(l), rows_set(rows(lift(l))), Y.and_right(S.in_range(outline(l)),
      Bool.and(tidy(l), rows_set(rows(lift(l)))), ok)))

# Reading what was written
# ------------------------

def wide_sound(+s: Y.Signed, +rest: +List<U32>, ok: Yes(S.short_fits(s))) ->
    {read_wide(write_wide(s, rest)) == Some{(s, rest)} : Y.Read(Y.Signed)}:
  match s:
    case Y.Plus{+n}:
      Y.short_sound(Y.Plus{n}, rest, S.short_ok_of(Y.Plus{n}, ok))
    case Y.Minus{+n}:
      Y.short_sound(Y.Minus{n}, rest, S.short_ok_of(Y.Minus{n}, ok))

def item_config(i: Maybe<&2, Nat>) -> Config:
  match i:
    case None{}:
      Nothing{}
    case Some{x}:
      Thing{x}

def jump_config(ps: +List<Y.Two<Y.Signed>>) -> Config:
  match ps:
    case Nil{}:
      Nothing{}
    case p <> t:
      Jump{p}

def wire_config(ps: +List<Y.Two<Y.Signed>>) -> Config:
  match ps:
    case Nil{}:
      Nothing{}
    case p <> t:
      Points{p <> t}

# The config write_setting makes.
def config_of(w: Role, i: Maybe<&2, Nat>, ls: +List<Y.Two<Y.Signed>>) -> Config:
  match w:
    case Sifts{}:
      item_config(i)
    case Jumps{}:
      jump_config(ls)
    case Throws{}:
      jump_config(downs(ls))
    case Lasers{}:
      wire_config(ls)
    case o:
      Nothing{}

def small_id(+x: Nat, +ok: Yes(Nat.is_lt(x, 22n))) -> Y.fits(16n, x):
  Y.fits_le(16n, x, 22n, A.lt_le(x, 22n, ok), {==})

def item_sound(-k: Maybe<&2, Entry>, i: Maybe<&2, Nat>, +rest: +List<U32>, +ok: Yes(real_item(i))) ->
    {read_config(False{}, k, write_item(i, rest)) == Some{(item_config(i), rest)} : Y.Read(Config)}:
  match i:
    case None{}:
      {==}
    case Some{+x}:
      %Equal.sym(Y.Read(Nat), Y.read_nat(2n, Y.cat(Y.write_nat(2n, x), rest)), Some{(x, rest)}, Y.nat_sound(2n, x, rest, small_id(x, ok))) :
        {S.then(Nat, Config, _, content_end(0n)) == Some{(Thing{x}, rest)} : Y.Read(Config)}
      {==}

def jump_sound(-k: Maybe<&2, Entry>, ps: +List<Y.Two<Y.Signed>>, +rest: +List<U32>, +ok: Yes(S.points_fit(ps))) ->
    {read_config(False{}, k, write_jump(ps, rest)) == Some{(jump_config(ps), rest)} : Y.Read(Config)}:
  match ps:
    case Nil{}:
      {==}
    case Y.Two{+x, +y} <> +t:
      +e = Y.and_left(Bool.and(S.short_fits(x), S.short_fits(y)), S.points_fit(t), ok)
      +more = write_wide(y, rest)
      -goal = {Some{(Jump{Y.Two{x, y}}, rest)} : Y.Read(Config)}
      %Equal.sym(Y.Read(Y.Signed), read_wide(write_wide(x, more)), Some{(x, more)},
        wide_sound(x, more, Y.and_left(S.short_fits(x), S.short_fits(y), e))) :
        {S.then(Y.Signed, Config, _, jump_y) == goal : Y.Read(Config)}
      %Equal.sym(Y.Read(Y.Signed), read_wide(more), Some{(y, rest)},
        wide_sound(y, rest, Y.and_right(S.short_fits(x), S.short_fits(y), e))) :
        {S.then(Y.Signed, Config, _, jump_end(x)) == goal : Y.Read(Config)}
      {==}

def wire_sound(-k: Maybe<&2, Entry>, ps: +List<Y.Two<Y.Signed>>, +rest: +List<U32>,
  len: Y.fits(8n, S.many(Y.Two<Y.Signed>, ps)), ok: Yes(S.points_fit(ps))) ->
    {read_config(False{}, k, S.write_config(ps, rest)) == Some{(wire_config(ps), rest)} : Y.Read(Config)}:
  match ps:
    case Nil{}:
      {==}
    case +p <> +t:
      %Equal.sym(Y.Read(S.Config), S.read_config(False{}, S.write_config(p <> t, rest)),
        Some{(S.config_of(p <> t), rest)}, S.config_sound(p <> t, rest, len, ok)) :
        {S.then(S.Config, Config, _, turned) == Some{(Points{p <> t}, rest)} : Y.Read(Config)}
      {==}

def setting_sound(-k: Maybe<&2, Entry>, w: Role, +i: Maybe<&2, Nat>, +at: Y.Two<Y.Signed>,
  +ls: +List<Y.Two<Y.Signed>>, +rest: +List<U32>, +aims: Yes(S.aims_ok(Game.Node{}, ls)),
  +ok: Yes(set_ok(w, i, at, ls))) ->
    {read_config(False{}, k, write_setting(w, i, ls, rest)) == Some{(config_of(w, i, ls), rest)} : Y.Read(Config)}:
  match w:
    case Idle{}:
      {==}
    case Sifts{}:
      item_sound(k, i, rest, Y.and_left(real_item(i), S.no_links(ls), ok))
    case Jumps{}:
      jump_sound(k, ls, rest, Y.and_right(Y.fit(8n, S.many(Y.Two<Y.Signed>, ls)), S.points_fit(ls), aims))
    case Throws{}:
      jump_sound(k, downs(ls), rest, Y.and_right(S.point_fits(up2(at)), S.points_fit(downs(ls)),
        Y.and_right(Bool.and(no_item(i), one(ls)), Bool.and(S.point_fits(up2(at)), S.points_fit(downs(ls))), ok)))
    case Lasers{}:
      wire_sound(k, ls, rest, Y.and_left(Y.fit(8n, S.many(Y.Two<Y.Signed>, ls)), S.points_fit(ls), aims),
        Y.and_right(Y.fit(8n, S.many(Y.Two<Y.Signed>, ls)), S.points_fit(ls), aims))
    case Centred{}:
      {==}

def origin_fits(w: Role, +i: Maybe<&2, Nat>, +at: Y.Two<Y.Signed>, +ls: +List<Y.Two<Y.Signed>>,
  fits: Yes(S.point_fits(at)), +ok: Yes(set_ok(w, i, at, ls))) -> Yes(S.point_fits(origin(w, at))):
  match w:
    case Idle{}:
      fits
    case Sifts{}:
      fits
    case Jumps{}:
      fits
    case Throws{}:
      Y.and_left(S.point_fits(up2(at)), S.points_fit(downs(ls)),
        Y.and_right(Bool.and(no_item(i), one(ls)), Bool.and(S.point_fits(up2(at)), S.points_fit(downs(ls))), ok))
    case Lasers{}:
      fits
    case Centred{}:
      Y.and_right(Bool.and(no_item(i), S.no_links(ls)), S.point_fits(up2(at)), ok)

def down_up(s: Y.Signed) -> {down(up(s)) == s : Y.Signed}:
  match s:
    case Y.Plus{n}:
      {==}
    case Y.Minus{0n}:
      {==}
    case Y.Minus{1n+n}:
      {==}

def up_down(s: Y.Signed) -> {up(down(s)) == s : Y.Signed}:
  match s:
    case Y.Plus{0n}:
      {==}
    case Y.Plus{1n+n}:
      {==}
    case Y.Minus{n}:
      {==}

def down_up2(p: Y.Two<Y.Signed>) -> {down2(up2(p)) == p : Y.Two<Y.Signed>}:
  match p:
    case Y.Two{+x, +y}:
      %Equal.sym(Y.Signed, down(up(x)), x, down_up(x)) :
        {Y.Two{_, down(up(y))} == Y.Two{x, y} : Y.Two<Y.Signed>}
      %Equal.sym(Y.Signed, down(up(y)), y, down_up(y)) : {Y.Two{x, _} == Y.Two{x, y} : Y.Two<Y.Signed>}
      {==}

def up_down2(p: Y.Two<Y.Signed>) -> {up2(down2(p)) == p : Y.Two<Y.Signed>}:
  match p:
    case Y.Two{+x, +y}:
      %Equal.sym(Y.Signed, up(down(x)), x, up_down(x)) :
        {Y.Two{_, up(down(y))} == Y.Two{x, y} : Y.Two<Y.Signed>}
      %Equal.sym(Y.Signed, up(down(y)), y, up_down(y)) : {Y.Two{x, _} == Y.Two{x, y} : Y.Two<Y.Signed>}
      {==}

def seen_of(b: Piece, i: Maybe<&2, Nat>, at: Y.Two<Y.Signed>, rot: Game.Rot,
  ls: +List<Y.Two<Y.Signed>>) -> Seen():
  kept(Row{b, i, at, rot, ls})

def gate_open(+r: Row, ok: Yes(row_ok(r))) -> {gate(r) == kept(r) : Seen()}:
  %Equal.sym(Bool, quick(r), True{}, Equal.trans(Bool, quick(r), row_ok(r), True{}, quick_same(r), ok)) :
    {gated(_, r) == kept(r) : Seen()}
  {==}

# A block with nothing but maybe an item.
def plain_sound(+b: Piece, +i: Maybe<&2, Nat>, +at: Y.Two<Y.Signed>, +rot: Game.Rot,
  +ls: +List<Y.Two<Y.Signed>>, e: Yes(S.no_links(ls))) ->
    {seen_of(b, i, at, rot, Nil{}) == seen_of(b, i, at, rot, ls) : Seen()}:
  match ls:
    case Nil{}:
      {==}
    case p <> t:
      Empty.absurd({seen_of(b, i, at, rot, Nil{}) == seen_of(b, i, at, rot, p <> t) : Seen()}, A.false_true(e))

def no_item_sound(+b: Piece, +i: Maybe<&2, Nat>, +at: Y.Two<Y.Signed>, +rot: Game.Rot,
  +ls: +List<Y.Two<Y.Signed>>, e: Yes(no_item(i))) ->
    {seen_of(b, None{}, at, rot, ls) == seen_of(b, i, at, rot, ls) : Seen()}:
  %Equal.sym(Maybe<&2, Nat>, i, None{}, none_item(i, e)) :
    {seen_of(b, None{}, at, rot, ls) == seen_of(b, _, at, rot, ls) : Seen()}
  {==}

def means_real(+x: Nat, +ok: Yes(Nat.is_lt(x, 22n))) -> {by_id(x) == Means{x} : Meant}:
  %Equal.sym(Bool, Nat.is_lt(x, 22n), True{}, ok) : {means(_, x) == Means{x} : Meant}
  {==}

def sifted_sound(+b: Piece, i: Maybe<&2, Nat>, +at: Y.Two<Y.Signed>, +rot: Game.Rot, +real: Yes(real_item(i)), ok: Yes(row_ok(Row{b, i, at, rot, Nil{}}))) ->
    {sifted(b, at, rot, meant(Vanilla{}, item_config(i))) == seen_of(b, i, at, rot, Nil{}) : Seen()}:
  match i:
    case None{}:
      {==}
    case Some{+x}:
      %Equal.sym(Meant, by_id(x), Means{x}, means_real(x, real)) : {sifted(b, at, rot, _) == seen_of(b, Some{x}, at, rot, Nil{}) : Seen()}
      gate_open(Row{b, Some{x}, at, rot, Nil{}}, ok)

# A block with nothing, named by its middle tile.
def centred_sound(+b: Piece, +i: Maybe<&2, Nat>, +at: Y.Two<Y.Signed>, +rot: Game.Rot, +ls: +List<Y.Two<Y.Signed>>, +n: Yes(no_item(i)), +e: Yes(S.no_links(ls)),
  ok: Yes(row_ok(Row{b, i, at, rot, ls}))) -> {gate(Row{b, None{}, down2(up2(at)), rot, Nil{}}) == seen_of(b, i, at, rot, ls) : Seen()}:
  %Equal.sym(Y.Two<Y.Signed>, down2(up2(at)), at, down_up2(at)) : {gate(Row{b, None{}, _, rot, Nil{}}) == seen_of(b, i, at, rot, ls) : Seen()}
  %none_item(i, n) : {gate(Row{b, _, at, rot, Nil{}}) == seen_of(b, i, at, rot, ls) : Seen()}
  %no_link(ls, e) : {gate(Row{b, i, at, rot, _}) == seen_of(b, i, at, rot, ls) : Seen()}
  gate_open(Row{b, i, at, rot, ls}, ok)

def jumped_sound(+b: Piece, +at: Y.Two<Y.Signed>, +rot: Game.Rot, ls: +List<Y.Two<Y.Signed>>, e: Yes(one(ls))) ->
    {jumped(b, at, rot, jump_config(ls)) == seen_of(b, None{}, at, rot, ls) : Seen()}:
  match ls:
    case Nil{}:
      {==}
    case p <> Nil{}:
      {==}
    case p <> q <> t:
      Empty.absurd({jumped(b, at, rot, jump_config(p <> q <> t)) ==
        seen_of(b, None{}, at, rot, p <> q <> t) : Seen()}, A.false_true(e))

def thrown_sound(+b: Piece, +at: Y.Two<Y.Signed>, +rot: Game.Rot, ls: +List<Y.Two<Y.Signed>>, e: Yes(one(ls)),
  ok: Yes(row_ok(Row{b, None{}, at, rot, ls}))) ->
    {thrown(b, up2(at), rot, jump_config(downs(ls))) == seen_of(b, None{}, at, rot, ls) : Seen()}:
  match ls:
    case Nil{}:
      %Equal.sym(Y.Two<Y.Signed>, down2(up2(at)), at, down_up2(at)) :
        {gate(Row{b, None{}, _, rot, Nil{}}) == seen_of(b, None{}, at, rot, Nil{}) : Seen()}
      gate_open(Row{b, None{}, at, rot, Nil{}}, ok)
    case +p <> Nil{}:
      %Equal.sym(Y.Two<Y.Signed>, down2(up2(at)), at, down_up2(at)) :
        {gate(Row{b, None{}, _, rot, [up2(down2(p))]}) == seen_of(b, None{}, at, rot, [p]) : Seen()}
      %Equal.sym(Y.Two<Y.Signed>, up2(down2(p)), p, up_down2(p)) :
        {gate(Row{b, None{}, at, rot, [_]}) == seen_of(b, None{}, at, rot, [p]) : Seen()}
      gate_open(Row{b, None{}, at, rot, [p]}, ok)
    case p <> q <> t:
      Empty.absurd({thrown(b, up2(at), rot, jump_config(downs(p <> q <> t))) ==
        seen_of(b, None{}, at, rot, p <> q <> t) : Seen()}, A.false_true(e))

def wired_sound(+b: Piece, +at: Y.Two<Y.Signed>, +rot: Game.Rot, ls: +List<Y.Two<Y.Signed>>) ->
    {wired(b, at, rot, wire_config(ls)) == seen_of(b, None{}, at, rot, ls) : Seen()}:
  match ls:
    case Nil{}:
      {==}
    case p <> t:
      {==}

def seen_trans(-a: Seen(), -b: Seen(), -c: Seen(), x: {a == b : Seen()}, y: {b == c : Seen()}) -> {a == c : Seen()}:
  Equal.trans(Seen(), a, b, c, x, y)

def placed_sound(w: Role, +b: Piece, +i: Maybe<&2, Nat>, +at: Y.Two<Y.Signed>, +rot: Game.Rot,
  +ls: +List<Y.Two<Y.Signed>>, +set: Yes(set_ok(w, i, at, ls)), +ok: Yes(row_ok(Row{b, i, at, rot, ls}))) ->
    {placed(w, b, Vanilla{}, origin(w, at), config_of(w, i, ls), rot) == seen_of(b, i, at, rot, ls) : Seen()}:
  match w:
    case Idle{}:
      seen_trans(seen_of(b, None{}, at, rot, Nil{}), seen_of(b, None{}, at, rot, ls), seen_of(b, i, at, rot, ls),
        plain_sound(b, None{}, at, rot, ls, Y.and_right(no_item(i), S.no_links(ls), set)),
        no_item_sound(b, i, at, rot, ls, Y.and_left(no_item(i), S.no_links(ls), set)))
    case Sifts{}:
      +e = Y.and_right(real_item(i), S.no_links(ls), set)
      seen_trans(sifted(b, at, rot, meant(Vanilla{}, item_config(i))), seen_of(b, i, at, rot, Nil{}),
        seen_of(b, i, at, rot, ls), sifted_sound(b, i, at, rot, Y.and_left(real_item(i), S.no_links(ls), set),
          %Equal.sym(+List<Y.Two<Y.Signed>>, Nil{}, ls, Equal.sym(+List<Y.Two<Y.Signed>>, ls, Nil{}, no_link(ls, e))) : Yes(row_ok(Row{b, i, at, rot, _}))
          ok), plain_sound(b, i, at, rot, ls, e))
    case Jumps{}:
      seen_trans(jumped(b, at, rot, jump_config(ls)), seen_of(b, None{}, at, rot, ls), seen_of(b, i, at, rot, ls),
        jumped_sound(b, at, rot, ls, Y.and_right(no_item(i), one(ls), set)),
        no_item_sound(b, i, at, rot, ls, Y.and_left(no_item(i), one(ls), set)))
    case Throws{}:
      +e = Y.and_left(Bool.and(no_item(i), one(ls)), Bool.and(S.point_fits(up2(at)), S.points_fit(downs(ls))), set)
      +n = Y.and_left(no_item(i), one(ls), e)
      seen_trans(thrown(b, up2(at), rot, jump_config(downs(ls))), seen_of(b, None{}, at, rot, ls),
        seen_of(b, i, at, rot, ls),
        thrown_sound(b, at, rot, ls, Y.and_right(no_item(i), one(ls), e),
          %none_item(i, n) : Yes(row_ok(Row{b, _, at, rot, ls}))
          ok),
        no_item_sound(b, i, at, rot, ls, n))
    case Lasers{}:
      seen_trans(wired(b, at, rot, wire_config(ls)), seen_of(b, None{}, at, rot, ls), seen_of(b, i, at, rot, ls),
        wired_sound(b, at, rot, ls), no_item_sound(b, i, at, rot, ls, set))
    case Centred{}:
      +p = Y.and_left(Bool.and(no_item(i), S.no_links(ls)), S.point_fits(up2(at)), set)
      centred_sound(b, i, at, rot, ls, Y.and_left(no_item(i), S.no_links(ls), p), Y.and_right(no_item(i), S.no_links(ls), p), ok)

def index_sound(b: Piece, +rest: +List<U32>) ->
    {read_tile(table(), Vanilla{}, False{}, index(b) <> rest) ==
      S.then(Y.Two<Y.Signed>, Maybe<&2, Row>, Y.read_point(rest),
        tile_config(Some{Ours{b}}, Vanilla{}, False{})) : Y.Read(Maybe<&2, Row>)}:
  match b:
    case GraphitePress{}:
      {==}
    case MultiPress{}:
      {==}
    case SiliconSmelter{}:
      {==}
    case SiliconCrucible{}:
      {==}
    case Kiln{}:
      {==}
    case PlastaniumCompressor{}:
      {==}
    case PhaseWeaver{}:
      {==}
    case SurgeSmelter{}:
      {==}
    case CryofluidMixer{}:
      {==}
    case PyratiteMixer{}:
      {==}
    case BlastMixer{}:
      {==}
    case Melter{}:
      {==}
    case Separator{}:
      {==}
    case Disassembler{}:
      {==}
    case SporePress{}:
      {==}
    case Pulverizer{}:
      {==}
    case CoalCentrifuge{}:
      {==}
    case Incinerator{}:
      {==}
    case Cultivator{}:
      {==}
    case PowerNode{}:
      {==}
    case PowerNodeLarge{}:
      {==}
    case Conveyor{}:
      {==}
    case TitaniumConveyor{}:
      {==}
    case ArmoredConveyor{}:
      {==}
    case PlastaniumConveyor{}:
      {==}
    case Junction{}:
      {==}
    case BridgeConveyor{}:
      {==}
    case PhaseConveyor{}:
      {==}
    case Sorter{}:
      {==}
    case InvertedSorter{}:
      {==}
    case Router{}:
      {==}
    case Distributor{}:
      {==}
    case OverflowGate{}:
      {==}
    case UnderflowGate{}:
      {==}
    case Unloader{}:
      {==}
    case MassDriver{}:
      {==}
    case Conduit{}:
      {==}
    case PulseConduit{}:
      {==}
    case PlatedConduit{}:
      {==}
    case LiquidRouter{}:
      {==}
    case LiquidContainer{}:
      {==}
    case LiquidTank{}:
      {==}
    case LiquidJunction{}:
      {==}
    case BridgeConduit{}:
      {==}
    case PhaseConduit{}:
      {==}
    case MechanicalPump{}:
      {==}
    case RotaryPump{}:
      {==}
    case ImpulsePump{}:
      {==}
    case WaterExtractor{}:
      {==}

def rot_sound(+k: Maybe<&2, Entry>, +ids: Ids, +at: Y.Two<Y.Signed>, +c: Config, rot: Game.Rot, +rest: +List<U32>) ->
    {tile_rot(k, ids, at, c, S.turns(rot) <> rest) ==
      S.pack(Maybe<&2, Row>, seen(k, ids, at, c, rot), rest) : Y.Read(Maybe<&2, Row>)}:
  match rot:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def row_sound(r: Row, +rest: +List<U32>, +ok: Yes(row_ok(r))) ->
    {read_tile(table(), Vanilla{}, False{}, write_row(r, rest)) == Some{(Some{r}, rest)} : Y.Read(Maybe<&2, Row>)}:
  match r:
    case Row{+b, +i, +at, +rot, +ls}:
      +w = role(b)
      +p = origin(w, at)
      +c = config_of(w, i, ls)
      +tail = {S.turns(rot) <> rest : +List<U32>}
      +more = write_setting(w, i, ls, tail)
      +good = Y.and_left(S.mark_ok(S.Mark{Game.Node{}, at, rot, ls}), set_ok(w, i, at, ls), ok)
      +set = Y.and_right(S.mark_ok(S.Mark{Game.Node{}, at, rot, ls}), set_ok(w, i, at, ls), ok)
      +k = {Some{Ours{b}} : Maybe<&2, Entry>}
      -goal = {Some{(Some{Row{b, i, at, rot, ls}}, rest)} : Y.Read(Maybe<&2, Row>)}
      %Equal.sym(Y.Read(Maybe<&2, Row>),
        read_tile(table(), Vanilla{}, False{}, index(b) <> Y.cat(Y.write_point(p), more)),
        S.then(Y.Two<Y.Signed>, Maybe<&2, Row>, Y.read_point(Y.cat(Y.write_point(p), more)),
          tile_config(k, Vanilla{}, False{})),
        index_sound(b, Y.cat(Y.write_point(p), more))) :
        {_ == goal : Y.Read(Maybe<&2, Row>)}
      %Equal.sym(Y.Read(Y.Two<Y.Signed>), Y.read_point(Y.cat(Y.write_point(p), more)), Some{(p, more)},
        Y.point_sound(p, more, S.point_ok_of(p, origin_fits(w, i, at, ls,
          Y.and_left(S.point_fits(at), S.aims_ok(Game.Node{}, ls), good), set)))) :
        {S.then(Y.Two<Y.Signed>, Maybe<&2, Row>, _, tile_config(k, Vanilla{}, False{})) ==
          goal : Y.Read(Maybe<&2, Row>)}
      %Equal.sym(Y.Read(Config), read_config(False{}, k, more), Some{(c, tail)},
        setting_sound(k, w, i, at, ls, tail, Y.and_right(S.point_fits(at), S.aims_ok(Game.Node{}, ls), good), set)) :
        {S.then(Config, Maybe<&2, Row>, _, tile_rot(k, Vanilla{}, p)) == goal : Y.Read(Maybe<&2, Row>)}
      %Equal.sym(Y.Read(Maybe<&2, Row>), tile_rot(k, Vanilla{}, p, c, tail),
        S.pack(Maybe<&2, Row>, seen(k, Vanilla{}, p, c, rot), rest),
        rot_sound(k, Vanilla{}, p, c, rot, rest)) : {_ == goal : Y.Read(Maybe<&2, Row>)}
      %Equal.sym(Seen(), placed(w, b, Vanilla{}, p, c, rot), seen_of(b, i, at, rot, ls),
        placed_sound(w, b, i, at, rot, ls, set, ok)) :
        {S.pack(Maybe<&2, Row>, _, rest) == goal : Y.Read(Maybe<&2, Row>)}
      {==}

def rows_sound(rs: +List<Row>, +rest: +List<U32>, +good: Yes(S.marks_ok(marks(rs))), +set: Yes(rows_set(rs))) ->
    {read_tiles(S.many(Row, rs), table(), Vanilla{}, False{}, write_rows(rs, rest)) ==
      Some{(rs, rest)} : Y.Read(+List<Row>)}:
  match rs:
    case Nil{}:
      {==}
    case +r <> +more:
      %Equal.sym(Y.Read(Maybe<&2, Row>), read_tile(table(), Vanilla{}, False{}, write_row(r, write_rows(more, rest))),
        Some{(Some{r}, write_rows(more, rest))},
        row_sound(r, write_rows(more, rest), Y.both(S.mark_ok(mark(r)), row_set(r),
          Y.and_left(S.mark_ok(mark(r)), S.marks_ok(marks(more)), good),
          Y.and_left(row_set(r), rows_set(more), set)))) :
        {S.then(Maybe<&2, Row>, +List<Row>, _,
          +a => +x => put_row(a, read_tiles(S.many(Row, more), table(), Vanilla{}, False{}, x))) ==
            Some{(r <> more, rest)} : Y.Read(+List<Row>)}
      %Equal.sym(Y.Read(+List<Row>), read_tiles(S.many(Row, more), table(), Vanilla{}, False{}, write_rows(more, rest)),
        Some{(more, rest)}, rows_sound(more, rest,
          Y.and_right(S.mark_ok(mark(r)), S.marks_ok(marks(more)), good),
          Y.and_right(row_set(r), rows_set(more), set))) :
        {put_row(Some{r}, _) == Some{(r <> more, rest)} : Y.Read(+List<Row>)}
      {==}

def many_marks(rs: +List<Row>) -> {S.many(S.Mark, marks(rs)) == S.many(Row, rs) : Nat}:
  match rs:
    case Nil{}:
      {==}
    case r <> +more:
      A.succ_cong(S.many(S.Mark, marks(more)), S.many(Row, more), many_marks(more))

def table_sound(+rest: +List<U32>) ->
    {read_table(write_table(rest)) == Some{(table(), rest)} : Y.Read(+List<Entry>)}:
  {==}

def all_sound(+w: Nat, +h: Nat, +rs: +List<Row>, +rest: +List<U32>,
  parts: Yes(Nat.is_le(w, 128n)) & (Yes(Nat.is_le(h, 128n)) &
    (Yes(S.few(S.many(S.Mark, marks(rs)))) & Yes(S.marks_ok(marks(rs))))), +set: Yes(rows_set(rs))) ->
    {read_all(False{}, sheet_then(Sheet{w, h, rs}, rest)) == Some{(Sheet{w, h, rs}, rest)} : Y.Read(Sheet)}:
  (okw, more) = parts
  (okh, last) = more
  (okn, okr) = last
  +n = S.many(Row, rs)
  +d = write_rows(rs, rest)
  +c = Y.cat(Y.write_halves(Y.Two{0n, n}), d)
  +b = {0 <> write_table(c) : +List<U32>}
  +a = Y.cat(Y.write_nat(2n, h), b)
  -goal = {Some{(Sheet{w, h, rs}, rest)} : Y.Read(Sheet)}
  %Equal.sym(Y.Read(Nat), S.read_side(Y.cat(Y.write_nat(2n, w), a)), Some{(w, a)}, S.side_sound(w, a, okw)) :
    {S.then(Nat, Sheet, _, after_width(False{})) == goal : Y.Read(Sheet)}
  %Equal.sym(Y.Read(Nat), S.read_side(a), Some{(h, b)}, S.side_sound(h, b, okh)) :
    {S.then(Nat, Sheet, _, after_height(False{}, w)) == goal : Y.Read(Sheet)}
  %Equal.sym(Y.Read(+List<Entry>), read_table(write_table(c)), Some{(table(), c)}, table_sound(c)) :
    {S.then(+List<Entry>, Sheet, _, after_table(w, h, False{}, Vanilla{})) == goal : Y.Read(Sheet)}
  %Equal.sym(Y.Read(Nat), S.read_total(c), Some{(n, d)}, S.total_sound(n, d,
    %many_marks(rs) : Yes(S.few(_))
    okn)) :
    {S.then(Nat, Sheet, _, after_total(w, h, False{}, Vanilla{}, table())) == goal : Y.Read(Sheet)}
  %Equal.sym(Y.Read(+List<Row>), read_tiles(n, table(), Vanilla{}, False{}, d), Some{(rs, rest)},
    rows_sound(rs, rest, okr, set)) :
    {S.then(+List<Row>, Sheet, _, sheet(w, h)) == goal : Y.Read(Sheet)}
  {==}

# The file's own coordinates are the ones read_sheet gives.
law sheet_write:
  for p: Sheet
  for +ok: Yes(sheet_ok(p))
  {read_sheet(False{}, write_sheet(p)) == Some{p} : Maybe<&2, Sheet>}

def sheet_write(p, ok):
  match p:
    case Sheet{+w, +h, +rs}:
      +f = {S.Print{w, h, marks(rs)} : S.Print}
      %Equal.sym(Y.Read(Sheet), read_all(False{}, sheet_then(Sheet{w, h, rs}, Nil{})),
        Some{(Sheet{w, h, rs}, Nil{})}, all_sound(w, h, rs, Nil{},
          S.four_parts(Nat.is_le(w, 128n), Nat.is_le(h, 128n), S.few(S.many(S.Mark, marks(rs))),
            S.marks_ok(marks(rs)), Y.and_left(S.print_ok(f), rows_set(rs), ok)),
          Y.and_right(S.print_ok(f), rows_set(rs), ok))) :
        {finish(_) == Some{Sheet{w, h, rs}} : Maybe<&2, Sheet>}
      {==}

# The writers emit bytes only, for every sheet
# --------------------------------------------

def wide_raw(+s: Y.Signed, -rest: +List<U32>, +ok: Y.raw(rest)) -> Y.raw(write_wide(s, rest)):
  match s:
    case Y.Plus{+n}:
      Y.raw_cat(Y.write_short(Y.Plus{n}), rest, Y.short_raw(Y.Plus{n}), ok)
    case Y.Minus{+n}:
      Y.raw_cat(Y.write_short(Y.Minus{n}), rest, Y.short_raw(Y.Minus{n}), ok)

def jump_raw(ps: +List<Y.Two<Y.Signed>>, +rest: +List<U32>, ok: Y.raw(rest)) -> Y.raw(write_jump(ps, rest)):
  match ps:
    case Nil{}:
      ok
    case Y.Two{+x, +y} <> t:
      wide_raw(x, write_wide(y, rest), wide_raw(y, rest, ok))

def item_raw(i: Maybe<&2, Nat>, +rest: +List<U32>, ok: Y.raw(rest)) -> Y.raw(write_item(i, rest)):
  match i:
    case None{}:
      ok
    case Some{+x}:
      Y.raw_cat(Y.write_nat(2n, x), rest, Y.nat_raw(2n, x), ok)

def setting_raw(w: Role, +i: Maybe<&2, Nat>, +ls: +List<Y.Two<Y.Signed>>, +rest: +List<U32>, ok: Y.raw(rest)) ->
    Y.raw(write_setting(w, i, ls, rest)):
  match w:
    case Idle{}:
      ok
    case Sifts{}:
      item_raw(i, rest, ok)
    case Jumps{}:
      jump_raw(ls, rest, ok)
    case Throws{}:
      jump_raw(downs(ls), rest, ok)
    case Lasers{}:
      S.config_raw(ls, rest, ok)
    case Centred{}:
      ok

def index_raw(b: Piece, -rest: +List<U32>, ok: Y.raw(rest)) -> Y.raw(index(b) <> rest):
  match b:
    case GraphitePress{}:
      ok
    case MultiPress{}:
      ok
    case SiliconSmelter{}:
      ok
    case SiliconCrucible{}:
      ok
    case Kiln{}:
      ok
    case PlastaniumCompressor{}:
      ok
    case PhaseWeaver{}:
      ok
    case SurgeSmelter{}:
      ok
    case CryofluidMixer{}:
      ok
    case PyratiteMixer{}:
      ok
    case BlastMixer{}:
      ok
    case Melter{}:
      ok
    case Separator{}:
      ok
    case Disassembler{}:
      ok
    case SporePress{}:
      ok
    case Pulverizer{}:
      ok
    case CoalCentrifuge{}:
      ok
    case Incinerator{}:
      ok
    case Cultivator{}:
      ok
    case PowerNode{}:
      ok
    case PowerNodeLarge{}:
      ok
    case Conveyor{}:
      ok
    case TitaniumConveyor{}:
      ok
    case ArmoredConveyor{}:
      ok
    case PlastaniumConveyor{}:
      ok
    case Junction{}:
      ok
    case BridgeConveyor{}:
      ok
    case PhaseConveyor{}:
      ok
    case Sorter{}:
      ok
    case InvertedSorter{}:
      ok
    case Router{}:
      ok
    case Distributor{}:
      ok
    case OverflowGate{}:
      ok
    case UnderflowGate{}:
      ok
    case Unloader{}:
      ok
    case MassDriver{}:
      ok
    case Conduit{}:
      ok
    case PulseConduit{}:
      ok
    case PlatedConduit{}:
      ok
    case LiquidRouter{}:
      ok
    case LiquidContainer{}:
      ok
    case LiquidTank{}:
      ok
    case LiquidJunction{}:
      ok
    case BridgeConduit{}:
      ok
    case PhaseConduit{}:
      ok
    case MechanicalPump{}:
      ok
    case RotaryPump{}:
      ok
    case ImpulsePump{}:
      ok
    case WaterExtractor{}:
      ok

def rows_raw(rs: +List<Row>, +rest: +List<U32>, +ok: Y.raw(rest)) -> Y.raw(write_rows(rs, rest)):
  match rs:
    case Nil{}:
      ok
    case Row{+b, +i, +at, +rot, +ls} <> +t:
      +tail = write_rows(t, rest)
      +more = write_setting(role(b), i, ls, S.turns(rot) <> tail)
      +p = origin(role(b), at)
      index_raw(b, Y.cat(Y.write_point(p), more), Y.raw_cat(Y.write_point(p), more, Y.point_raw(p),
        setting_raw(role(b), i, ls, S.turns(rot) <> tail, S.turns_raw(rot, tail, rows_raw(t, rest, ok)))))

law sheet_raw:
  for p: Sheet
  Y.raw(write_sheet(p))

def sheet_raw(p):
  match p:
    case Sheet{+w, +h, +rs}:
      +n = {Y.Two{0n, S.many(Row, rs)} : Y.Two<Nat>}
      +d = write_rows(rs, Nil{})
      +b = {0 <> write_table(Y.cat(Y.write_halves(n), d)) : +List<U32>}
      Y.raw_cat(Y.write_nat(2n, w), Y.cat(Y.write_nat(2n, h), b), Y.nat_raw(2n, w),
        Y.raw_cat(Y.write_nat(2n, h), b, Y.nat_raw(2n, h),
          Y.raw_cat(Y.write_halves(n), d, Y.halves_raw(n), rows_raw(rs, Nil{}, {==}))))

# The main laws
# -------------

# decode finds the sheet encode_sheet wrote, whatever its coordinates.
law round_sheet:
  for +p: Sheet
  for ok: Yes(sheet_ok(p))
  {decode(encode_sheet(p)) == Some{settle(p)} : Print()}

def round_sheet(p, ok):
  %Equal.sym(Maybe<&2, +List<U32>>, Z.inflate(Z.stored(write_sheet(p))), Some{write_sheet(p)},
    Z.round_trip(write_sheet(p), Msch.raw_bytes(write_sheet(p), sheet_raw(p)))) :
      {unpacked(False{}, _) == Some{settle(p)} : Print()}
  %Equal.sym(Maybe<&2, Sheet>, read_sheet(False{}, write_sheet(p)), Some{p}, sheet_write(p, ok)) :
    {settled(_) == Some{settle(p)} : Print()}
  {==}

law round:
  for +l: Layout
  for +ok: Yes(in_range(l))
  {decode(encode(l)) == Some{l} : Print()}

def round(l, ok):
  %settle_lift(l, Y.and_left(tidy(l), rows_set(rows(lift(l))),
    Y.and_right(S.in_range(outline(l)), Bool.and(tidy(l), rows_set(rows(lift(l)))), ok))) :
    {decode(encode(l)) == Some{_} : Print()}
  round_sheet(lift(l), lift_ok(l, ok))

# For every layout, even one out of range.
law encode_bytes:
  for +l: Layout
  Yes(Z.bytes(encode(l), True{}))

def encode_bytes(l):
  Z.stored_bytes(write_sheet(lift(l)), Msch.raw_bytes(write_sheet(lift(l)), sheet_raw(lift(l))))

# Whatever is read is in range
# ----------------------------

def ConfigOk(c: Config) -> Type:
  match c:
    case Jump{p}:
      Y.point_ok(p)
    case Points{+ps}:
      Y.fits(8n, S.many(Y.Two<Y.Signed>, ps)) & Yes(S.points_fit(ps))
    case o:
      Unit

def wide_holds(+input: +List<U32>) -> S.Holds(Y.Signed, Y.short_ok, read_wide(input)):
  S.then_holds(Unit, Y.Signed, S.any(Unit), Y.short_ok, S.skip(2n, input), +u => +rest => Y.read_short(rest),
    S.any_holds(Unit, S.skip(2n, input)),
    +u => +rest => i => S.exact_holds(Y.Signed, Y.short_ok, Y.write_short, rest, Y.read_short(rest),
      Y.short_exact(rest)))

def jump_holds(+input: +List<U32>) -> S.Holds(Config, ConfigOk, read_jump(input)):
  S.then_holds(Y.Signed, Config, Y.short_ok, ConfigOk, read_wide(input), jump_y, wide_holds(input),
    +x => +rest => ox => S.then_holds(Y.Signed, Config, Y.short_ok, ConfigOk, read_wide(rest), jump_end(x),
      wide_holds(rest), +y => +last => oy => (ox, oy)))

def content_end_holds(t: Nat, -id: Nat, -rest: +List<U32>) -> S.Holds(Config, ConfigOk, content_end(t, id, rest)):
  match t:
    case 0n:
      Unit{}
    case 1n+p:
      Unit{}

def content_holds(+input: +List<U32>) ->
    S.Holds(Config, ConfigOk, S.then(Nat, Config, Y.read_nat(1n, input), content_type)):
  S.then_holds(Nat, Config, S.any(Nat), ConfigOk, Y.read_nat(1n, input), content_type,
    S.any_holds(Nat, Y.read_nat(1n, input)),
    +t => +rest => u => S.then_holds(Nat, Config, S.any(Nat), ConfigOk,
      S.keep(Nat, Nat.is_lt(t, 18n), t, rest), content_id,
      S.any_holds(Nat, S.keep(Nat, Nat.is_lt(t, 18n), t, rest)),
      +k => +more => v => S.then_holds(Nat, Config, S.any(Nat), ConfigOk, Y.read_nat(2n, more), content_end(k),
        S.any_holds(Nat, Y.read_nat(2n, more)), +id => +last => x => content_end_holds(k, id, last))))

def turned_holds(c: S.Config, -rest: +List<U32>, ok: S.ConfigOk(c)) -> S.Holds(Config, ConfigOk, turned(c, rest)):
  match c:
    case S.Plain{}:
      Unit{}
    case S.World{}:
      Unit{}
    case S.Points{ps}:
      ok

def object_holds(s: Sort, +t: Nat, +input: +List<U32>) -> S.Holds(Config, ConfigOk, object(s, t, input)):
  match s:
    case Contents{}:
      content_holds(input)
    case Point{}:
      jump_holds(input)
    case Building{}:
      S.then_holds(Unit, Config, S.any(Unit), ConfigOk, S.skip(4n, input), +u => +rest => Some{(Copied{}, rest)},
        S.any_holds(Unit, S.skip(4n, input)), +u => +rest => i => Unit{})
    case Usual{}:
      S.then_holds(S.Config, Config, S.ConfigOk, ConfigOk, S.typed(t, input), turned,
        S.object_holds(S.shape(t), input), +c => +rest => ok => turned_holds(c, rest, ok))

def old_item_holds(t: Y.Two<Nat>, -rest: +List<U32>) -> S.Holds(Config, ConfigOk, old_item(t, rest)):
  match t:
    case Y.Two{0n, lo}:
      Unit{}
    case Y.Two{1n+p, lo}:
      Unit{}

def old_items_hold(+input: +List<U32>) ->
    S.Holds(Config, ConfigOk, S.then(Y.Two<Nat>, Config, Y.read_halves(input), old_item)):
  S.then_holds(Y.Two<Nat>, Config, S.any(Y.Two<Nat>), ConfigOk, Y.read_halves(input), old_item,
    S.any_holds(Y.Two<Nat>, Y.read_halves(input)), +t => +rest => i => old_item_holds(t, rest))

def old_goals_hold(+input: +List<U32>) ->
    S.Holds(Config, ConfigOk, S.then(Y.Two<Y.Signed>, Config, Y.read_point(input), old_goal)):
  S.then_holds(Y.Two<Y.Signed>, Config, S.any(Y.Two<Y.Signed>), ConfigOk, Y.read_point(input), old_goal,
    S.any_holds(Y.Two<Y.Signed>, Y.read_point(input)), +t => +rest => i => Unit{})

def old_nothing_holds(+input: +List<U32>) ->
    S.Holds(Config, ConfigOk, S.then(Unit, Config, S.skip(4n, input), +u => +rest => Some{(Nothing{}, rest)})):
  S.then_holds(Unit, Config, S.any(Unit), ConfigOk, S.skip(4n, input), +u => +rest => Some{(Nothing{}, rest)},
    S.any_holds(Unit, S.skip(4n, input)), +u => +rest => i => Unit{})

def old_holds(w: Role, +input: +List<U32>) -> S.Holds(Config, ConfigOk, old_config(w, input)):
  match w:
    case Idle{}:
      old_nothing_holds(input)
    case Sifts{}:
      old_items_hold(input)
    case Jumps{}:
      old_goals_hold(input)
    case Throws{}:
      old_goals_hold(input)
    case Lasers{}:
      old_nothing_holds(input)
    case Centred{}:
      old_nothing_holds(input)

def config_holds(old: Bool, +k: Maybe<&2, Entry>, +input: +List<U32>) ->
    S.Holds(Config, ConfigOk, read_config(old, k, input)):
  match old:
    case False{}:
      S.then_holds(Nat, Config, S.any(Nat), ConfigOk, Y.read_nat(1n, input), typed,
        S.any_holds(Nat, Y.read_nat(1n, input)), +t => +rest => u => object_holds(sort_of(t), t, rest))
    case True{}:
      old_holds(entry_role(k), input)

def HeldOk(m: Seen()) -> Type:
  match m:
    case Some{Some{+r}}:
      Yes(row_ok(r))
    case o:
      Unit

def gated_ok(ok: Bool, +r: Row, e: {row_ok(r) == ok : Bool}) -> HeldOk(gated(ok, r)):
  match ok:
    case False{}:
      Unit{}
    case True{}:
      e

def gate_ok(+r: Row) -> HeldOk(gate(r)):
  gated_ok(quick(r), r, Equal.sym(Bool, quick(r), row_ok(r), quick_same(r)))

# Everything about a row but its block's role.
def kept_ok(-w: Role, +b: Piece, +i: Maybe<&2, Nat>, +at: Y.Two<Y.Signed>, +rot: Game.Rot,
  +ls: +List<Y.Two<Y.Signed>>, e: {role(b) == w : Role}, fits: Yes(S.point_fits(at)),
  aims: Yes(S.aims_ok(Game.Node{}, ls)), set: Yes(set_ok(w, i, at, ls))) -> Yes(row_ok(Row{b, i, at, rot, ls})):
  Y.both(S.mark_ok(S.Mark{Game.Node{}, at, rot, ls}), set_ok(role(b), i, at, ls),
    Y.both(S.point_fits(at), S.aims_ok(Game.Node{}, ls), fits, aims),
    %Equal.sym(Role, role(b), w, e) : Yes(set_ok(_, i, at, ls))
    set)

def sifted_ok(+b: Piece, +at: Y.Two<Y.Signed>, +rot: Game.Rot, m: Meant, e: {role(b) == Sifts{} : Role},
  fits: Yes(S.point_fits(at))) -> HeldOk(sifted(b, at, rot, m)):
  match m:
    case Null{}:
      kept_ok(Sifts{}, b, None{}, at, rot, Nil{}, e, fits, {==}, {==})
    case Means{+i}:
      gate_ok(Row{b, Some{i}, at, rot, Nil{}})
    case Unsure{}:
      Unit{}

def jumped_ok(+b: Piece, +at: Y.Two<Y.Signed>, +rot: Game.Rot, c: Config, e: {role(b) == Jumps{} : Role},
  fits: Yes(S.point_fits(at)), ok: ConfigOk(c)) -> HeldOk(jumped(b, at, rot, c)):
  match c:
    case Nothing{}:
      kept_ok(Jumps{}, b, None{}, at, rot, Nil{}, e, fits, {==}, {==})
    case World{}:
      Unit{}
    case Copied{}:
      Unit{}
    case Thing{id}:
      kept_ok(Jumps{}, b, None{}, at, rot, Nil{}, e, fits, {==}, {==})
    case Jump{+p}:
      kept_ok(Jumps{}, b, None{}, at, rot, [p], e, fits,
        Y.both(S.point_fits(p), True{}, S.point_fits_of(p, ok), {==}), {==})
    case Goes{+to}:
      gate_ok(Row{b, None{}, at, rot, [gap2(at, to)]})
    case Points{ps}:
      kept_ok(Jumps{}, b, None{}, at, rot, Nil{}, e, fits, {==}, {==})

def thrown_ok(+b: Piece, +at: Y.Two<Y.Signed>, +rot: Game.Rot, c: Config) -> HeldOk(thrown(b, at, rot, c)):
  match c:
    case Nothing{}:
      gate_ok(Row{b, None{}, down2(at), rot, Nil{}})
    case World{}:
      Unit{}
    case Copied{}:
      Unit{}
    case Thing{id}:
      gate_ok(Row{b, None{}, down2(at), rot, Nil{}})
    case Jump{+p}:
      gate_ok(Row{b, None{}, down2(at), rot, [up2(p)]})
    case Goes{+to}:
      gate_ok(Row{b, None{}, down2(at), rot, [up2(gap2(at, to))]})
    case Points{ps}:
      gate_ok(Row{b, None{}, down2(at), rot, Nil{}})

def wired_ok(+b: Piece, +at: Y.Two<Y.Signed>, +rot: Game.Rot, c: Config, e: {role(b) == Lasers{} : Role},
  fits: Yes(S.point_fits(at)), ok: ConfigOk(c)) -> HeldOk(wired(b, at, rot, c)):
  match c:
    case Nothing{}:
      kept_ok(Lasers{}, b, None{}, at, rot, Nil{}, e, fits, {==}, {==})
    case World{}:
      Unit{}
    case Copied{}:
      Unit{}
    case Thing{id}:
      kept_ok(Lasers{}, b, None{}, at, rot, Nil{}, e, fits, {==}, {==})
    case Jump{p}:
      kept_ok(Lasers{}, b, None{}, at, rot, Nil{}, e, fits, {==}, {==})
    case Goes{to}:
      kept_ok(Lasers{}, b, None{}, at, rot, Nil{}, e, fits, {==}, {==})
    case Points{+ps}:
      (len, all) = ok
      kept_ok(Lasers{}, b, None{}, at, rot, ps, e, fits,
        Y.both(Y.fit(8n, S.many(Y.Two<Y.Signed>, ps)), S.points_fit(ps), len, all), {==})

def placed_ok(w: Role, +b: Piece, +ids: Ids, +at: Y.Two<Y.Signed>, +c: Config, +rot: Game.Rot,
  e: {role(b) == w : Role}, fits: Yes(S.point_fits(at)), ok: ConfigOk(c)) ->
    HeldOk(placed(w, b, ids, at, c, rot)):
  match w:
    case Idle{}:
      kept_ok(Idle{}, b, None{}, at, rot, Nil{}, e, fits, {==}, {==})
    case Sifts{}:
      sifted_ok(b, at, rot, meant(ids, c), e, fits)
    case Jumps{}:
      jumped_ok(b, at, rot, c, e, fits, ok)
    case Throws{}:
      thrown_ok(b, at, rot, c)
    case Lasers{}:
      wired_ok(b, at, rot, c, e, fits, ok)
    case Centred{}:
      gate_ok(Row{b, None{}, down2(at), rot, Nil{}})

def seen_ok(k: Maybe<&2, Entry>, +ids: Ids, +at: Y.Two<Y.Signed>, +c: Config, +rot: Game.Rot,
  op: Y.point_ok(at), oc: ConfigOk(c)) -> HeldOk(seen(k, ids, at, c, rot)):
  match k:
    case None{}:
      Unit{}
    case Some{Ours{+b}}:
      placed_ok(role(b), b, ids, at, c, rot, {==}, S.point_fits_of(at, op), oc)
    case Some{Ignored{}}:
      Unit{}
    case Some{Other{}}:
      Unit{}

def RowOk(m: Maybe<&2, Row>) -> Type:
  match m:
    case None{}:
      Unit
    case Some{+r}:
      Yes(row_ok(r))

def pack_holds(m: Seen(), -rest: +List<U32>, ok: HeldOk(m)) ->
    S.Holds(Maybe<&2, Row>, RowOk, S.pack(Maybe<&2, Row>, m, rest)):
  match m:
    case None{}:
      Unit{}
    case Some{None{}}:
      Unit{}
    case Some{Some{r}}:
      ok

def tile_config_holds(+k: Maybe<&2, Entry>, +ids: Ids, +old: Bool, +at: Y.Two<Y.Signed>, +input: +List<U32>,
  op: Y.point_ok(at)) -> S.Holds(Maybe<&2, Row>, RowOk, tile_config(k, ids, old, at, input)):
  S.then_holds(Config, Maybe<&2, Row>, ConfigOk, RowOk, read_config(old, k, input), tile_rot(k, ids, at),
    config_holds(old, k, input),
    +c => +rest => oc => S.then_holds(Nat, Maybe<&2, Row>, w => ConfigOk(c), RowOk,
      Y.read_nat(1n, rest), tile_end(k, ids, at, c), S.carry(Nat, ConfigOk(c), Y.read_nat(1n, rest), oc),
      +r => +last => od => pack_holds(seen(k, ids, at, c, S.rot_of(r)), last,
        seen_ok(k, ids, at, c, S.rot_of(r), op, od))))

def tile_holds(+tab: +List<Entry>, +ids: Ids, +old: Bool, +input: +List<U32>) ->
    S.Holds(Maybe<&2, Row>, RowOk, read_tile(tab, ids, old, input)):
  S.then_holds(Nat, Maybe<&2, Row>, S.any(Nat), RowOk, Y.read_nat(1n, input), tile_at(tab, ids, old),
    S.any_holds(Nat, Y.read_nat(1n, input)),
    +i => +rest => u => S.then_holds(Y.Two<Y.Signed>, Maybe<&2, Row>, Y.point_ok, RowOk,
      Y.read_point(rest), tile_config(lookup(tab, i), ids, old),
      S.exact_holds(Y.Two<Y.Signed>, Y.point_ok, Y.write_point, rest, Y.read_point(rest), Y.point_exact(rest)),
      +at => +more => op => tile_config_holds(lookup(tab, i), ids, old, at, more, op)))

# Dropped tiles only make the list shorter.
def RowsOk(n: Nat, rs: +List<Row>) -> Type:
  (Yes(S.marks_ok(marks(rs))) & Yes(rows_set(rs))) & Yes(Nat.is_le(S.many(Row, rs), n))

def put_row_holds(+n: Nat, t: Maybe<&2, Row>, r: Y.Read(+List<Row>), a: RowOk(t),
  b: S.Holds(+List<Row>, RowsOk(n), r)) -> S.Holds(+List<Row>, RowsOk(1n+n), put_row(t, r)):
  match t r:
    case None{} None{}:
      Unit{}
    case Some{h} None{}:
      Unit{}
    case None{} Some{(+rs, rest)}:
      (x, y) = b
      (x, A.le_trans(S.many(Row, rs), n, 1n+n, y, A.le_succ(n)))
    case Some{+h} Some{(+rs, rest)}:
      (x, y) = b
      (m, s) = x
      +ok = {a : Yes(row_ok(h))}
      ((Y.both(S.mark_ok(mark(h)), S.marks_ok(marks(rs)), Y.and_left(S.mark_ok(mark(h)), row_set(h), ok), m),
        Y.both(row_set(h), rows_set(rs), Y.and_right(S.mark_ok(mark(h)), row_set(h), ok), s)), y)

def tiles_holds(n: Nat, +tab: +List<Entry>, +ids: Ids, +old: Bool, +input: +List<U32>) ->
    S.Holds(+List<Row>, RowsOk(n), read_tiles(n, tab, ids, old, input)):
  match n:
    case 0n:
      (({==}, {==}), {==})
    case 1n++p:
      S.then_holds(Maybe<&2, Row>, +List<Row>, RowOk, RowsOk(1n+p), read_tile(tab, ids, old, input),
        +t => +rest => put_row(t, read_tiles(p, tab, ids, old, rest)), tile_holds(tab, ids, old, input),
        +t => +rest => ok => put_row_holds(p, t, read_tiles(p, tab, ids, old, rest), ok,
          tiles_holds(p, tab, ids, old, rest)))

def SheetOk(p: Sheet) -> Data:
  Yes(sheet_ok(p))

def sheet_range(+w: Nat, +h: Nat, +n: Nat, +rs: +List<Row>, ow: S.SideOk(w), oh: S.SideOk(h),
  on: S.FewOk(n), ok: RowsOk(n, rs)) -> SheetOk(Sheet{w, h, rs}):
  (both, le) = ok
  (m, s) = both
  Y.both(S.print_ok(S.Print{w, h, marks(rs)}), rows_set(rs),
    S.four(Nat.is_le(w, 128n), Nat.is_le(h, 128n), S.few(S.many(S.Mark, marks(rs))), S.marks_ok(marks(rs)), ow, oh,
      %Equal.sym(Nat, S.many(S.Mark, marks(rs)), S.many(Row, rs), many_marks(rs)) : Yes(S.few(_))
      S.upto_le(14n, S.many(Row, rs), n, le, on), m), s)

def rows_range(+w: Nat, +h: Nat, +old: Bool, +ids: Ids, +tab: +List<Entry>, +n: Nat, +input: +List<U32>,
  +ow: S.SideOk(w), +oh: S.SideOk(h), +on: S.FewOk(n)) ->
    S.Holds(Sheet, SheetOk, after_total(w, h, old, ids, tab, n, input)):
  S.then_holds(+List<Row>, Sheet, RowsOk(n), SheetOk, read_tiles(n, tab, ids, old, input), sheet(w, h),
    tiles_holds(n, tab, ids, old, input),
    +rs => +rest => ok => sheet_range(w, h, n, rs, ow, oh, on, ok))

def total_range(+w: Nat, +h: Nat, +old: Bool, +ids: Ids, +tab: +List<Entry>, +input: +List<U32>,
  +ow: S.SideOk(w), +oh: S.SideOk(h)) -> S.Holds(Sheet, SheetOk, after_table(w, h, old, ids, tab, input)):
  S.then_holds(Nat, Sheet, S.FewOk, SheetOk, S.read_total(input), after_total(w, h, old, ids, tab),
    S.total_holds(input), +n => +rest => on => rows_range(w, h, old, ids, tab, n, rest, ow, oh, on))

def tags_range(+old: Bool, +w: Nat, +h: Nat, +input: +List<U32>, +ow: S.SideOk(w), +oh: S.SideOk(h)) ->
    S.Holds(Sheet, SheetOk, after_height(old, w, h, input)):
  S.then_holds(Ids, Sheet, S.any(Ids), SheetOk, read_header(input), after_tags(w, h, old),
    S.any_holds(Ids, read_header(input)),
    +ids => +rest => i => S.then_holds(+List<Entry>, Sheet, S.any(+List<Entry>), SheetOk, read_table(rest),
      after_table(w, h, old, ids_for(old, ids)), S.any_holds(+List<Entry>, read_table(rest)),
      +tab => +more => j => total_range(w, h, old, ids_for(old, ids), tab, more, ow, oh)))

def height_range(+old: Bool, +w: Nat, +input: +List<U32>, +ow: S.SideOk(w)) ->
    S.Holds(Sheet, SheetOk, after_width(old, w, input)):
  S.then_holds(Nat, Sheet, S.SideOk, SheetOk, S.read_side(input), after_height(old, w), S.side_holds(input),
    +h => +rest => oh => tags_range(old, w, h, rest, ow, oh))

def all_holds(+old: Bool, +input: +List<U32>) -> S.Holds(Sheet, SheetOk, read_all(old, input)):
  S.then_holds(Nat, Sheet, S.SideOk, SheetOk, S.read_side(input), after_width(old), S.side_holds(input),
    +w => +rest => ow => height_range(old, w, rest, ow))

# A layout that comes from a sheet encode_sheet can write.
def Traced(m: Print()) -> Type:
  match m:
    case None{}:
      Unit
    case Some{l}:
      &p:Sheet -> SheetOk(p) & {settle(p) == l : Layout}

def closed_traced(ok: Bool, +p: Sheet, e: SheetOk(p)) -> Traced(settled(close(ok, p))):
  match ok:
    case False{}:
      Unit{}
    case True{}:
      (p, e, {==})

def finish_traced(r: Y.Read(Sheet), x: S.Holds(Sheet, SheetOk, r)) -> Traced(settled(finish(r))):
  match r:
    case None{}:
      Unit{}
    case Some{(+p, +rest)}:
      closed_traced(Y.all_bytes(rest), p, x)

def unpacked_traced(+old: Bool, m: Maybe<&2, +List<U32>>) -> Traced(unpacked(old, m)):
  match m:
    case None{}:
      Unit{}
    case Some{+xs}:
      finish_traced(read_all(old, xs), all_holds(old, xs))

def versioned_traced(zero: Bool, one: Bool, +rest: +List<U32>) -> Traced(versioned(zero, one, rest)):
  match zero one:
    case True{} _:
      unpacked_traced(True{}, Z.inflate(rest))
    case False{} True{}:
      unpacked_traced(False{}, Z.inflate(rest))
    case False{} False{}:
      Unit{}

def opened_traced(r: Y.Read(Unit)) -> Traced(opened(r)):
  match r:
    case None{}:
      Unit{}
    case Some{(u, Nil{})}:
      Unit{}
    case Some{(u, +v <> +t)}:
      versioned_traced(Y.same(v, 0), Y.same(v, 1), t)

def decode_traced(+input: +List<U32>) -> Traced(decode(input)):
  opened_traced(Y.read_literal(Msch.magic(), input))

# Every accepted file, however odd and of either version, holds the same
# layout as one encode_sheet makes.
law canonical:
  for +input: +List<U32>
  for +l: Layout
  for e: {decode(input) == Some{l} : Print()}
  exs p: Sheet
  Yes(sheet_ok(p)) & ({settle(p) == l : Layout} & {decode(encode_sheet(p)) == decode(input) : Print()})

def canonical_of(+input: +List<U32>, +l: Layout, +e: {decode(input) == Some{l} : Print()}, x: Traced(Some{l})) ->
    &p:Sheet -> Yes(sheet_ok(p)) & ({settle(p) == l : Layout} & {decode(encode_sheet(p)) == decode(input) : Print()}):
  (+p, good) = x
  (+ok, +same) = good
  (p, ok, same,
    %Equal.sym(Print(), decode(input), Some{l}, e) : {decode(encode_sheet(p)) == _ : Print()}
    %same : {decode(encode_sheet(p)) == Some{_} : Print()}
    round_sheet(p, ok))

def canonical(input, l, e):
  +f = e
  canonical_of(input, l, f,
    %f : Traced(_)
    decode_traced(input))

# What a settled sheet looks like
# -------------------------------

def TileShape(t: Tile, g: Game.Tile) -> Type:
  {bare(t) == g : Game.Tile} & Yes(tidy_tile(t))

def shape(-w: Role, +b: Piece, +i: Maybe<&2, Nat>, +x: Nat, +y: Nat, +rot: Game.Rot,
  +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, -out: +List<Game.Link>, +e: {role(b) == w : Role},
  a: {aims(w, to, ls) == out : +List<Game.Link>}, t: Yes(fields_ok(w, i, to, ls))) ->
    TileShape(Tile{b, x, y, rot, i, to, ls}, Game.Tile{Game.Node{}, x, y, rot, out}):
  (%Equal.sym(Role, role(b), w, e) :
    {Game.Tile{Game.Node{}, x, y, rot, aims(_, to, ls)} == Game.Tile{Game.Node{}, x, y, rot, out} : Game.Tile}
    Equal.cong(+List<Game.Link>, Game.Tile, k => Game.Tile{Game.Node{}, x, y, rot, k}, aims(w, to, ls), out, a),
  %Equal.sym(Role, role(b), w, e) : Yes(fields_ok(_, i, to, ls))
    t)

def none_shape(w: Role, +b: Piece, +i: Maybe<&2, Nat>, +at: Y.Two<Y.Signed>, +rot: Game.Rot,
  ls: +List<Y.Two<Y.Signed>>, +x: Nat, +y: Nat, +dx: Nat, +dy: Nat, +e: {role(b) == w : Role},
  a: {aims(w, None{}, Nil{}) == Nil{} : +List<Game.Link>}, t: Yes(fields_ok(w, i, None{}, Nil{})),
  no: Yes(S.no_links(ls))) ->
    TileShape(Tile{b, x, y, rot, i, None{}, S.settle_links(dx, dy, at, ls)},
      Game.Tile{Game.Node{}, x, y, rot, S.settle_links(dx, dy, at, ls)}):
  match ls:
    case Nil{}:
      shape(w, b, i, x, y, rot, None{}, Nil{}, Nil{}, e, a, t)
    case +p <> +q:
      Empty.absurd(TileShape(Tile{b, x, y, rot, i, None{}, S.settle_links(dx, dy, at, p <> q)},
        Game.Tile{Game.Node{}, x, y, rot, S.settle_links(dx, dy, at, p <> q)}), A.false_true(no))

def aim_shape(w: Role, +b: Piece, +i: Maybe<&2, Nat>, +at: Y.Two<Y.Signed>, +rot: Game.Rot,
  ls: +List<Y.Two<Y.Signed>>, +x: Nat, +y: Nat, +dx: Nat, +dy: Nat, +e: {role(b) == w : Role},
  a: {aims(w, None{}, Nil{}) == Nil{} : +List<Game.Link>},
  c: @l:Game.Link -> {aims(w, Some{l}, Nil{}) == [l] : +List<Game.Link>},
  t: Yes(fields_ok(w, i, None{}, Nil{})), u: @l:Game.Link -> Yes(fields_ok(w, i, Some{l}, Nil{})),
  no: Yes(one(ls))) ->
    TileShape(Tile{b, x, y, rot, i, head(S.settle_links(dx, dy, at, ls)), Nil{}},
      Game.Tile{Game.Node{}, x, y, rot, S.settle_links(dx, dy, at, ls)}):
  match ls:
    case Nil{}:
      shape(w, b, i, x, y, rot, None{}, Nil{}, Nil{}, e, a, t)
    case +p <> Nil{}:
      +l = S.settle_link(dx, dy, at, p)
      shape(w, b, i, x, y, rot, Some{l}, Nil{}, [l], e, c(l), u(l))
    case +p <> +q <> +r:
      Empty.absurd(TileShape(Tile{b, x, y, rot, i, head(S.settle_links(dx, dy, at, p <> q <> r)), Nil{}},
        Game.Tile{Game.Node{}, x, y, rot, S.settle_links(dx, dy, at, p <> q <> r)}), A.false_true(no))

def row_shape(w: Role, +b: Piece, +i: Maybe<&2, Nat>, +at: Y.Two<Y.Signed>, +rot: Game.Rot,
  +ls: +List<Y.Two<Y.Signed>>, +x: Nat, +y: Nat, +dx: Nat, +dy: Nat, +e: {role(b) == w : Role},
  +set: Yes(set_ok(w, i, at, ls))) ->
    TileShape(dressed(w, b, i, x, y, rot, S.settle_links(dx, dy, at, ls)),
      Game.Tile{Game.Node{}, x, y, rot, S.settle_links(dx, dy, at, ls)}):
  match w:
    case Idle{}:
      none_shape(Idle{}, b, i, at, rot, ls, x, y, dx, dy, e, {==},
        Y.both(no_item(i), True{}, Y.and_left(no_item(i), S.no_links(ls), set), {==}),
        Y.and_right(no_item(i), S.no_links(ls), set))
    case Sifts{}:
      none_shape(Sifts{}, b, i, at, rot, ls, x, y, dx, dy, e, {==}, {==}, Y.and_right(real_item(i), S.no_links(ls), set))
    case Jumps{}:
      +n = Y.both(no_item(i), True{}, Y.and_left(no_item(i), one(ls), set), {==})
      aim_shape(Jumps{}, b, i, at, rot, ls, x, y, dx, dy, e, {==}, l => {==}, n, l => n,
        Y.and_right(no_item(i), one(ls), set))
    case Throws{}:
      +o = Y.and_left(Bool.and(no_item(i), one(ls)), Bool.and(S.point_fits(up2(at)), S.points_fit(downs(ls))), set)
      +n = Y.both(no_item(i), True{}, Y.and_left(no_item(i), one(ls), o), {==})
      aim_shape(Throws{}, b, i, at, rot, ls, x, y, dx, dy, e, {==}, l => {==}, n, l => n,
        Y.and_right(no_item(i), one(ls), o))
    case Lasers{}:
      +ks = S.settle_links(dx, dy, at, ls)
      shape(Lasers{}, b, i, x, y, rot, None{}, ks, ks, e, {==}, Y.both(no_item(i), True{}, set, {==}))
    case Centred{}:
      +p = Y.and_left(Bool.and(no_item(i), S.no_links(ls)), S.point_fits(up2(at)), set)
      none_shape(Centred{}, b, i, at, rot, ls, x, y, dx, dy, e, {==},
        Y.both(no_item(i), True{}, Y.and_left(no_item(i), S.no_links(ls), p), {==}),
        Y.and_right(no_item(i), S.no_links(ls), p))

def settled_shape(+dx: Nat, +dy: Nat, r: Row, +set: Yes(row_set(r))) ->
    TileShape(settle_row(dx, dy, r), S.settle_mark(dx, dy, mark(r))):
  match r:
    case Row{+b, +i, +at, +rot, +ls}:
      row_shape(role(b), b, i, at, rot, ls, S.slide(dx, S.along(S.X{}, at)), S.slide(dy, S.along(S.Y{}, at)),
        dx, dy, {==}, set)

def TilesShape(ts: +List<Tile>, gs: +List<Game.Tile>) -> Type:
  {bares(ts) == gs : +List<Game.Tile>} & Yes(tidy_tiles(ts))

def shapes_join(+t: Tile, +ts: +List<Tile>, +g: Game.Tile, -gs: +List<Game.Tile>, x: TileShape(t, g),
  y: TilesShape(ts, gs)) -> TilesShape(t <> ts, g <> gs):
  (a, b) = x
  (c, d) = y
  (%Equal.sym(Game.Tile, bare(t), g, a) : {_ <> bares(ts) == g <> gs : +List<Game.Tile>}
    Equal.cong(+List<Game.Tile>, +List<Game.Tile>, k => g <> k, bares(ts), gs, c),
    Y.both(tidy_tile(t), tidy_tiles(ts), b, d))

def settled_shapes(+dx: Nat, +dy: Nat, rs: +List<Row>, +set: Yes(rows_set(rs))) ->
    TilesShape(settle_rows(dx, dy, rs), S.settle_marks(dx, dy, marks(rs))):
  match rs:
    case Nil{}:
      ({==}, {==})
    case +r <> +t:
      shapes_join(settle_row(dx, dy, r), settle_rows(dx, dy, t), S.settle_mark(dx, dy, mark(r)),
        S.settle_marks(dx, dy, marks(t)),
        settled_shape(dx, dy, r, Y.and_left(row_set(r), rows_set(t), set)),
        settled_shapes(dx, dy, t, Y.and_right(row_set(r), rows_set(t), set)))

# Sides up to 128, at most 16384 tiles, positions below 2^17, and only the
# settings a block can have.
def Sound(l: Layout) -> Type:
  Yes(S.within(17n, outline(l))) & Yes(tidy(l))

def layout_sound(+w: Nat, +h: Nat, +ts: +List<Tile>, -gs: +List<Game.Tile>, x: TilesShape(ts, gs),
  y: Yes(S.within(17n, Game.Layout{w, h, gs}))) -> Sound(Layout{w, h, ts}):
  (a, b) = x
  (%Equal.sym(+List<Game.Tile>, bares(ts), gs, a) : Yes(S.within(17n, Game.Layout{w, h, _}))
    y, b)

def settle_sound(p: Sheet, +ok: Yes(sheet_ok(p))) -> Sound(settle(p)):
  match p:
    case Sheet{+w, +h, +rs}:
      +f = {S.Print{w, h, marks(rs)} : S.Print}
      +dx = S.depth(S.X{}, marks(rs))
      +dy = S.depth(S.Y{}, marks(rs))
      layout_sound(w, h, settle_rows(dx, dy, rs), S.settle_marks(dx, dy, marks(rs)),
        settled_shapes(dx, dy, rs, Y.and_right(S.print_ok(f), rows_set(rs), ok)),
        S.settle_range(f, Y.and_left(S.print_ok(f), rows_set(rs), ok)))

law decode_range:
  for +input: +List<U32>
  for +l: Layout
  for e: {decode(input) == Some{l} : Print()}
  Yes(S.within(17n, outline(l))) & Yes(tidy(l))

def traced_sound(-l: Layout, x: Traced(Some{l})) -> Sound(l):
  (+p, good) = x
  (ok, same) = good
  %same : Sound(_)
  settle_sound(p, ok)

def decode_range(input, l, e):
  traced_sound(l,
    %e : Traced(_)
    decode_traced(input))

# If its positions fit a short, encode itself makes such a file.
law canonical_encode:
  for +input: +List<U32>
  for +l: Layout
  for e: {decode(input) == Some{l} : Print()}
  for +ok: Yes(in_range(l))
  {decode(encode(l)) == decode(input) : Print()}

def canonical_encode(input, l, e, ok):
  Equal.trans(Print(), decode(encode(l)), Some{l}, decode(input), round(l, ok),
    Equal.sym(Print(), decode(input), Some{l}, e))

# decode answers on every list of bytes: None, or a layout as in decode_range.
def Answer(m: Print()) -> Type:
  match m:
    case None{}:
      Unit
    case Some{l}:
      Sound(l)

law total:
  for +input: +List<U32>
  Answer(decode(input))

def answered(m: Print(), x: Traced(m)) -> Answer(m):
  match m:
    case None{}:
      Unit{}
    case Some{l}:
      traced_sound(l, x)

def total(input):
  answered(decode(input), decode_traced(input))
