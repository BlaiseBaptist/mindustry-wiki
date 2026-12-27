import Base

# Shared vocabulary for the first real block set: the direct Serpulo silicon
# request (smelters, conveyors, titanium conveyors and power nodes).
# Trusted game data: size and cost restate the block table of the version in
# vendor/VERSION. Everything else about these blocks is proved or modeled
# in the other files of this directory.
type Block is Data:
  Smelter{}
  Conveyor{}
  Titanium{}
  Node{}

# Directions as in the game: east, north, west, south.
type Rot is Data:
  East{}
  North{}
  West{}
  South{}

# A laser link stored in a node's config, as the target's absolute position
# in the schematic (the encoding stores it relative to the node).
type Link is Data:
  Link{x: Nat, y: Nat}

# x, y is the lower left tile of the footprint. Only nodes carry links.
type Tile is Data:
  Tile{block: Block, x: Nat, y: Nat, rot: Rot, links: +List<Link>}

# width and height are the header's, not necessarily tight.
type Layout is Data:
  Layout{width: Nat, height: Nat, tiles: +List<Tile>}

def size(b: Block) -> Nat:
  match b:
    case Smelter{}:
      2n
    case Conveyor{}:
      1n
    case Titanium{}:
      1n
    case Node{}:
      1n

# Construction items, summed over item types.
def cost(b: Block) -> Nat:
  match b:
    case Smelter{}:
      55n
    case Conveyor{}:
      1n
    case Titanium{}:
      3n
    case Node{}:
      8n

# Largest header dimension Schematics.read accepts.
def max_side() -> Nat:
  128n
