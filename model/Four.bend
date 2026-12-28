import Base

# The 4x3 print for two smelters (12 tiles, the counting floor), rows from the top:
#
#     A G 2 2      A  armored conveyor pointing east: the sand inlet, pushed from the west
#     1 1 2 2      G  overflow gate: the coal inlet, pushed from the north
#     1 1 O N      O  conveyor pointing south: the outlet;  N  the node
#
# This file proves WHERE items can go, for every state of the print, every
# order of each block's neighbours and every value of the gate's flip bit:
#   - a smelter's silicon goes to O or stays                 (dump_s1, dump_s2, seek_good)
#   - the gate sends coal only into a smelter, sand only into a smelter,
#     never has a choice, and refuses silicon                (coal_way, sand_way, silicon_way_*)
#   - A takes items only from the sand pusher                (armored_sources)
#   - O takes items only from the two smelters               (outlet_sources)
# It does NOT prove how fast the print runs. See REPORT.md.
#
# The block rules restate Mindustry v160.9: OverflowGate.getTileTarget,
# ArmoredConveyor.acceptItem, Conveyor.acceptItem, Building.acceptItem and
# Building.dump (GenericCrafter dumps only its output).

type Item is Data:
  Coal{}
  Sand{}
  Silicon{}

# The six blocks of the print and the three outside it: PC pushes coal into G
# from the north, PS pushes sand into A from the west, V takes what O hands south.
type Place is Data:
  S1{}
  S2{}
  G{}
  A{}
  O{}
  N{}
  PC{}
  PS{}
  V{}

# Where a block stands as a belt sees it.
type Seen is Data:
  Behind{}
  Beside{}
  Ahead{}
  Apart{}

# What an overflow gate does with an item.
type Way is Data:
  Front{}
  SideA{}
  SideB{}
  Stay{}

type Hit is Data:
  Miss{}
  To{p: Place}

def both(x: Bool, y: Bool) -> Bool:
  match x:
    case True{}:
      y
    case False{}:
      False{}

def either(x: Bool, y: Bool) -> Bool:
  match x:
    case True{}:
      True{}
    case False{}:
      y

# ---------------------------------------------------------------- block rules

# Building.acceptItem for the silicon smelter: coal while it has room for coal,
# sand while it has room for sand, never silicon.
def smelter_takes(i: Item, coal: Bool, sand: Bool) -> Bool:
  match i:
    case Coal{}:
      coal
    case Sand{}:
      sand
    case Silicon{}:
      False{}

# Conveyor.acceptItem: from behind or from a side while there is room, never
# from the tile it faces.
def belt_takes(s: Seen, room: Bool) -> Bool:
  match s:
    case Behind{}:
      room
    case Beside{}:
      room
    case Ahead{}:
      False{}
    case Apart{}:
      False{}

def is_behind(s: Seen) -> Bool:
  match s:
    case Behind{}:
      True{}
    case Beside{}:
      False{}
    case Ahead{}:
      False{}
    case Apart{}:
      False{}

# ArmoredConveyor.acceptItem: as a conveyor, and only from a conveyor or from
# the block directly behind it.
def armored_takes(+s: Seen, belt: Bool, room: Bool) -> Bool:
  both(either(belt, is_behind(s)), belt_takes(s, room))

# OverflowGate.getTileTarget (not inverted). `front`, `a`, `b`: the block
# opposite the source and the two beside it accept the item. `bit` is the
# gate's flip bit, read only when both sides accept.
def gate(front: Bool, a: Bool, b: Bool, bit: Bool) -> Way:
  match front:
    case True{}:
      Front{}
    case False{}:
      match a:
        case True{}:
          match b:
            case True{}:
              match bit:
                case True{}:
                  SideB{}
                case False{}:
                  SideA{}
            case False{}:
              SideA{}
        case False{}:
          match b:
            case True{}:
              SideB{}
            case False{}:
              Stay{}

def moves(w: Way) -> Bool:
  match w:
    case Front{}:
      True{}
    case SideA{}:
      True{}
    case SideB{}:
      True{}
    case Stay{}:
      False{}

# ------------------------------------------------------------------ the print

def is_belt(p: Place) -> Bool:
  match p:
    case S1{}:
      False{}
    case S2{}:
      False{}
    case G{}:
      False{}
    case A{}:
      True{}
    case O{}:
      True{}
    case N{}:
      False{}
    case PC{}:
      True{}
    case PS{}:
      True{}
    case V{}:
      True{}

# Smelter 1 touches A and G above it, smelter 2 and O to its right.
def touch_s1(p: Place) -> Bool:
  match p:
    case S1{}:
      False{}
    case S2{}:
      True{}
    case G{}:
      True{}
    case A{}:
      True{}
    case O{}:
      True{}
    case N{}:
      False{}
    case PC{}:
      False{}
    case PS{}:
      False{}
    case V{}:
      False{}

# Smelter 2 touches G and smelter 1 to its left, O and N below it.
def touch_s2(p: Place) -> Bool:
  match p:
    case S1{}:
      True{}
    case S2{}:
      False{}
    case G{}:
      True{}
    case A{}:
      False{}
    case O{}:
      True{}
    case N{}:
      True{}
    case PC{}:
      False{}
    case PS{}:
      False{}
    case V{}:
      False{}

# A points east: PS is behind it, G ahead, smelter 1 below.
def seen_a(p: Place) -> Seen:
  match p:
    case S1{}:
      Beside{}
    case S2{}:
      Apart{}
    case G{}:
      Ahead{}
    case A{}:
      Apart{}
    case O{}:
      Apart{}
    case N{}:
      Apart{}
    case PC{}:
      Apart{}
    case PS{}:
      Behind{}
    case V{}:
      Apart{}

# O points south: smelter 2 is behind it, smelter 1 and N beside it, V ahead.
def seen_o(p: Place) -> Seen:
  match p:
    case S1{}:
      Beside{}
    case S2{}:
      Behind{}
    case G{}:
      Apart{}
    case A{}:
      Apart{}
    case O{}:
      Apart{}
    case N{}:
      Beside{}
    case PC{}:
      Apart{}
    case PS{}:
      Apart{}
    case V{}:
      Ahead{}

def is_o(p: Place) -> Bool:
  match p:
    case S1{}:
      False{}
    case S2{}:
      False{}
    case G{}:
      False{}
    case A{}:
      False{}
    case O{}:
      True{}
    case N{}:
      False{}
    case PC{}:
      False{}
    case PS{}:
      False{}
    case V{}:
      False{}

# Does `dst`, when it is not the gate, accept item i from `src`?
# c1 a1 c2 a2: smelter 1 and 2 have room for coal and for sand.
# ra, ro: the belts A and O have room. The node and the pushers accept nothing;
# the taker V accepts from O.
def takes0(+src: Place, dst: Place, i: Item, c1: Bool, a1: Bool, c2: Bool, a2: Bool, ra: Bool, ro: Bool) -> Bool:
  match dst:
    case S1{}:
      both(touch_s1(src), smelter_takes(i, c1, a1))
    case S2{}:
      both(touch_s2(src), smelter_takes(i, c2, a2))
    case G{}:
      False{}
    case A{}:
      armored_takes(seen_a(src), is_belt(src), ra)
    case O{}:
      belt_takes(seen_o(src), ro)
    case N{}:
      False{}
    case PC{}:
      False{}
    case PS{}:
      False{}
    case V{}:
      is_o(src)

# What the gate does with item i that `src` offers it. Around G: PC north,
# smelter 1 south, smelter 2 east, A west. For a source on side `from` the
# game takes a = the side from - 1 and b = the side from + 1 (east 0, north 1,
# west 2, south 3).
def gate_way(src: Place, +i: Item, +c1: Bool, +a1: Bool, +c2: Bool, +a2: Bool, +ra: Bool, +ro: Bool, bit: Bool) -> Way:
  match src:
    case S1{}:
      gate(takes0(G{}, PC{}, i, c1, a1, c2, a2, ra, ro), takes0(G{}, A{}, i, c1, a1, c2, a2, ra, ro),
        takes0(G{}, S2{}, i, c1, a1, c2, a2, ra, ro), bit)
    case S2{}:
      gate(takes0(G{}, A{}, i, c1, a1, c2, a2, ra, ro), takes0(G{}, S1{}, i, c1, a1, c2, a2, ra, ro),
        takes0(G{}, PC{}, i, c1, a1, c2, a2, ra, ro), bit)
    case G{}:
      Stay{}
    case A{}:
      gate(takes0(G{}, S2{}, i, c1, a1, c2, a2, ra, ro), takes0(G{}, PC{}, i, c1, a1, c2, a2, ra, ro),
        takes0(G{}, S1{}, i, c1, a1, c2, a2, ra, ro), bit)
    case O{}:
      Stay{}
    case N{}:
      Stay{}
    case PC{}:
      gate(takes0(G{}, S1{}, i, c1, a1, c2, a2, ra, ro), takes0(G{}, S2{}, i, c1, a1, c2, a2, ra, ro),
        takes0(G{}, A{}, i, c1, a1, c2, a2, ra, ro), bit)
    case PS{}:
      Stay{}
    case V{}:
      Stay{}

# Does `dst` accept item i from `src`? The gate accepts what it can pass on.
def takes(+src: Place, dst: Place, +i: Item, +c1: Bool, +a1: Bool, +c2: Bool, +a2: Bool, +ra: Bool, +ro: Bool, bit: Bool) -> Bool:
  match dst:
    case S1{}:
      takes0(src, S1{}, i, c1, a1, c2, a2, ra, ro)
    case S2{}:
      takes0(src, S2{}, i, c1, a1, c2, a2, ra, ro)
    case G{}:
      moves(gate_way(src, i, c1, a1, c2, a2, ra, ro, bit))
    case A{}:
      takes0(src, A{}, i, c1, a1, c2, a2, ra, ro)
    case O{}:
      takes0(src, O{}, i, c1, a1, c2, a2, ra, ro)
    case N{}:
      False{}
    case PC{}:
      False{}
    case PS{}:
      False{}
    case V{}:
      takes0(src, V{}, i, c1, a1, c2, a2, ra, ro)

# ------------------------------------------------------------- silicon: no choice

def only_o(p: Place, ro: Bool) -> Bool:
  match p:
    case S1{}:
      False{}
    case S2{}:
      False{}
    case G{}:
      False{}
    case A{}:
      False{}
    case O{}:
      ro
    case N{}:
      False{}
    case PC{}:
      False{}
    case PS{}:
      False{}
    case V{}:
      False{}

# Of all nine places, only O accepts silicon from smelter 1, and only while it has room.
def silicon_s1(+dst: Place, +c1: Bool, +a1: Bool, +c2: Bool, +a2: Bool, +ra: Bool, +ro: Bool, +bit: Bool) ->
    {takes(S1{}, dst, Silicon{}, c1, a1, c2, a2, ra, ro, bit) == only_o(dst, ro) : Bool}:
  match dst:
    case S1{}:
      {==}
    case S2{}:
      {==}
    case G{}:
      {==}
    case A{}:
      {==}
    case O{}:
      {==}
    case N{}:
      {==}
    case PC{}:
      {==}
    case PS{}:
      {==}
    case V{}:
      {==}

def silicon_s2(+dst: Place, +c1: Bool, +a1: Bool, +c2: Bool, +a2: Bool, +ra: Bool, +ro: Bool, +bit: Bool) ->
    {takes(S2{}, dst, Silicon{}, c1, a1, c2, a2, ra, ro, bit) == only_o(dst, ro) : Bool}:
  match dst:
    case S1{}:
      {==}
    case S2{}:
      {==}
    case G{}:
      {==}
    case A{}:
      {==}
    case O{}:
      {==}
    case N{}:
      {==}
    case PC{}:
      {==}
    case PS{}:
      {==}
    case V{}:
      {==}

def pick(hit: Bool, h: Place, rest: Hit) -> Hit:
  match hit:
    case True{}:
      To{h}
    case False{}:
      rest

# Building.dump: the block hands item i to the first neighbour, in the order
# `ns`, that accepts it. `ns` is any list of places: every order of the real
# neighbours is one such list.
def dump(+src: Place, +i: Item, +ns: +List<Place>, +c1: Bool, +a1: Bool, +c2: Bool, +a2: Bool, +ra: Bool, +ro: Bool, +bit: Bool) -> Hit:
  match ns:
    case []:
      Miss{}
    case h <> t:
      pick(takes(src, h, i, c1, a1, c2, a2, ra, ro, bit), h, dump(src, i, t, c1, a1, c2, a2, ra, ro, bit))

# The first O of the list while O has room, else nothing.
def seek_o(+ns: +List<Place>, +ro: Bool) -> Hit:
  match ns:
    case []:
      Miss{}
    case h <> t:
      pick(only_o(h, ro), h, seek_o(t, ro))

# NO CHOICE, smelter 1: whatever the order of its neighbours and whatever the
# state, its silicon goes where seek_o says: to O, or nowhere.
def dump_s1(+ns: +List<Place>, +c1: Bool, +a1: Bool, +c2: Bool, +a2: Bool, +ra: Bool, +ro: Bool, +bit: Bool) ->
    {dump(S1{}, Silicon{}, ns, c1, a1, c2, a2, ra, ro, bit) == seek_o(ns, ro) : Hit}:
  match ns:
    case []:
      {==}
    case h <> t:
      %Equal.sym(Bool, takes(S1{}, h, Silicon{}, c1, a1, c2, a2, ra, ro, bit), only_o(h, ro), silicon_s1(h, c1, a1, c2, a2, ra, ro, bit)) :
        {pick(_, h, dump(S1{}, Silicon{}, t, c1, a1, c2, a2, ra, ro, bit)) == pick(only_o(h, ro), h, seek_o(t, ro)) : Hit}
      %Equal.sym(Hit, dump(S1{}, Silicon{}, t, c1, a1, c2, a2, ra, ro, bit), seek_o(t, ro), dump_s1(t, c1, a1, c2, a2, ra, ro, bit)) :
        {pick(only_o(h, ro), h, _) == pick(only_o(h, ro), h, seek_o(t, ro)) : Hit}
      {==}

def dump_s2(+ns: +List<Place>, +c1: Bool, +a1: Bool, +c2: Bool, +a2: Bool, +ra: Bool, +ro: Bool, +bit: Bool) ->
    {dump(S2{}, Silicon{}, ns, c1, a1, c2, a2, ra, ro, bit) == seek_o(ns, ro) : Hit}:
  match ns:
    case []:
      {==}
    case h <> t:
      %Equal.sym(Bool, takes(S2{}, h, Silicon{}, c1, a1, c2, a2, ra, ro, bit), only_o(h, ro), silicon_s2(h, c1, a1, c2, a2, ra, ro, bit)) :
        {pick(_, h, dump(S2{}, Silicon{}, t, c1, a1, c2, a2, ra, ro, bit)) == pick(only_o(h, ro), h, seek_o(t, ro)) : Hit}
      %Equal.sym(Hit, dump(S2{}, Silicon{}, t, c1, a1, c2, a2, ra, ro, bit), seek_o(t, ro), dump_s2(t, c1, a1, c2, a2, ra, ro, bit)) :
        {pick(only_o(h, ro), h, _) == pick(only_o(h, ro), h, seek_o(t, ro)) : Hit}
      {==}

def good(x: Hit) -> Bool:
  match x:
    case Miss{}:
      True{}
    case To{p}:
      is_o(p)

# seek_o names O or nothing, for every list.
def seek_good(+ns: +List<Place>, +ro: Bool) -> {good(seek_o(ns, ro)) == True{} : Bool}:
  match ns:
    case []:
      {==}
    case h <> t:
      match h:
        case S1{}:
          seek_good(t, ro)
        case S2{}:
          seek_good(t, ro)
        case G{}:
          seek_good(t, ro)
        case A{}:
          seek_good(t, ro)
        case O{}:
          match ro:
            case True{}:
              {==}
            case False{}:
              seek_good(t, False{})
        case N{}:
          seek_good(t, ro)
        case PC{}:
          seek_good(t, ro)
        case PS{}:
          seek_good(t, ro)
        case V{}:
          seek_good(t, ro)

# ------------------------------------------------------------- the gate: no choice

# Coal from the pusher: into smelter 1 if it has room, else into smelter 2 if
# that has room, else it stays outside.
def coal_plan(c1: Bool, c2: Bool) -> Way:
  match c1:
    case True{}:
      Front{}
    case False{}:
      match c2:
        case True{}:
          SideA{}
        case False{}:
          Stay{}

# The plan does not mention the flip bit, the sand flags or the belts: the gate
# never has two accepting sides for coal.
def coal_way(+c1: Bool, +a1: Bool, +c2: Bool, +a2: Bool, +ra: Bool, +ro: Bool, +bit: Bool) ->
    {gate_way(PC{}, Coal{}, c1, a1, c2, a2, ra, ro, bit) == coal_plan(c1, c2) : Way}:
  match c1:
    case True{}:
      {==}
    case False{}:
      match c2:
        case True{}:
          {==}
        case False{}:
          {==}

# Sand from A: into smelter 2 if it has room, else into smelter 1, else it stays on A.
def sand_plan(a2: Bool, a1: Bool) -> Way:
  match a2:
    case True{}:
      Front{}
    case False{}:
      match a1:
        case True{}:
          SideB{}
        case False{}:
          Stay{}

def sand_way(+c1: Bool, +a1: Bool, +c2: Bool, +a2: Bool, +ra: Bool, +ro: Bool, +bit: Bool) ->
    {gate_way(A{}, Sand{}, c1, a1, c2, a2, ra, ro, bit) == sand_plan(a2, a1) : Way}:
  match a1:
    case True{}:
      match a2:
        case True{}:
          {==}
        case False{}:
          {==}
    case False{}:
      match a2:
        case True{}:
          {==}
        case False{}:
          {==}

# The gate refuses silicon from both smelters, in every state.
def silicon_way_s1(+c1: Bool, +a1: Bool, +c2: Bool, +a2: Bool, +ra: Bool, +ro: Bool, +bit: Bool) ->
    {gate_way(S1{}, Silicon{}, c1, a1, c2, a2, ra, ro, bit) == Stay{} : Way}:
  {==}

def silicon_way_s2(+c1: Bool, +a1: Bool, +c2: Bool, +a2: Bool, +ra: Bool, +ro: Bool, +bit: Bool) ->
    {gate_way(S2{}, Silicon{}, c1, a1, c2, a2, ra, ro, bit) == Stay{} : Way}:
  {==}

# ------------------------------------------------------------- no leak

def from_ps(p: Place, ra: Bool) -> Bool:
  match p:
    case S1{}:
      False{}
    case S2{}:
      False{}
    case G{}:
      False{}
    case A{}:
      False{}
    case O{}:
      False{}
    case N{}:
      False{}
    case PC{}:
      False{}
    case PS{}:
      ra
    case V{}:
      False{}

# A accepts an item only from the sand pusher, whatever the item: no silicon
# from smelter 1 beside it, nothing back from the gate.
def armored_sources(+src: Place, +i: Item, +c1: Bool, +a1: Bool, +c2: Bool, +a2: Bool, +ra: Bool, +ro: Bool, +bit: Bool) ->
    {takes(src, A{}, i, c1, a1, c2, a2, ra, ro, bit) == from_ps(src, ra) : Bool}:
  match src:
    case S1{}:
      match ra:
        case True{}:
          {==}
        case False{}:
          {==}
    case S2{}:
      {==}
    case G{}:
      {==}
    case A{}:
      {==}
    case O{}:
      {==}
    case N{}:
      {==}
    case PC{}:
      {==}
    case PS{}:
      match ra:
        case True{}:
          {==}
        case False{}:
          {==}
    case V{}:
      {==}

def from_smelter_or_node(p: Place, ro: Bool) -> Bool:
  match p:
    case S1{}:
      ro
    case S2{}:
      ro
    case G{}:
      False{}
    case A{}:
      False{}
    case O{}:
      False{}
    case N{}:
      ro
    case PC{}:
      False{}
    case PS{}:
      False{}
    case V{}:
      False{}

# O accepts items only from the two smelters and from the node's side. A node
# holds no items and a smelter hands on only silicon (GenericCrafter dumps its
# output), so only silicon reaches O, and V takes only from O.
def outlet_sources(+src: Place, +i: Item, +c1: Bool, +a1: Bool, +c2: Bool, +a2: Bool, +ra: Bool, +ro: Bool, +bit: Bool) ->
    {takes(src, O{}, i, c1, a1, c2, a2, ra, ro, bit) == from_smelter_or_node(src, ro) : Bool}:
  match src:
    case S1{}:
      {==}
    case S2{}:
      {==}
    case G{}:
      {==}
    case A{}:
      {==}
    case O{}:
      {==}
    case N{}:
      {==}
    case PC{}:
      {==}
    case PS{}:
      {==}
    case V{}:
      {==}

def taker_sources(+src: Place, +i: Item, +c1: Bool, +a1: Bool, +c2: Bool, +a2: Bool, +ra: Bool, +ro: Bool, +bit: Bool) ->
    {takes(src, V{}, i, c1, a1, c2, a2, ra, ro, bit) == is_o(src) : Bool}:
  {==}
