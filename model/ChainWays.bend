import Base
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M

# WHICH MACHINES CAN TAKE PART IN A CHAIN. A request for a chain names raw items only, so
# a print may make what is between in any way. ways: of a list of machines those that can
# run when only the raw items come in, and that lead to the goal, directly or through others.
#   X_all    the recipe X of GenRecipes lists every machine without liquids that can take
#            part, and no other. So GenLaw.works and GenBest.Best are about all rivals
#            built of machines that take and make items. (Not so for surge alloy, see there.)
#   X_large  what could take part if every liquid were at hand (the game has pumps):
#            each further machine that makes an item is 2x2 or larger.
# So a rival with such a machine holds it, the last machine of the chain (2x2 or larger,
# with power) and a power node, 9 tiles, and has a tenth for the outlet, which is a carrying block. The
# last sentence is an argument, since liquids aren't part of GenBlocks; ten is the sum.
# The table is from explore/facts/facts.json. Written by explore/chains2/ways.py.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# name: GenBlocks.name_of. Items are the game's ids, liquids 20 and up.
type Way is Data:
  Way{name: Nat, size: Nat, needs: +List<Nat>, makes: +List<Nat>}

def has(xs: +List<Nat>, +i: Nat) -> Bool:
  match xs:
    case Nil{}:
      False{}
    case Con{x, r}:
      Nat.is_eq(x, i) || has(r, i)

def all_in(xs: +List<Nat>, +ys: +List<Nat>) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{x, r}:
      has(ys, x) && all_in(r, ys)

def some_in(xs: +List<Nat>, +ys: +List<Nat>) -> Bool:
  match xs:
    case Nil{}:
      False{}
    case Con{x, r}:
      has(ys, x) || some_in(r, ys)

def keep(yes: Bool, w: Way, r: +List<Way>) -> +List<Way>:
  match yes:
    case True{}:
      w <> r
    case False{}:
      r

# The machines that run on what there is.
def able(ws: +List<Way>, +have: +List<Nat>) -> +List<Way>:
  match ws:
    case Nil{}:
      Nil{}
    case Con{Way{+n, +s, +a, +b}, r}:
      keep(all_in(a, have), Way{n, s, a, b}, able(r, have))

def made(ws: +List<Way>, +have: +List<Nat>) -> +List<Nat>:
  match ws:
    case Nil{}:
      have
    case Con{Way{n, s, a, b}, r}:
      List.append(&2, Nat, b, made(r, have))

# Six steps are more than any chain of the game has.
def reach(k: Nat, +ws: +List<Way>, +have: +List<Nat>) -> +List<Nat>:
  match k:
    case 0n:
      have
    case 1n+j:
      reach(j, ws, made(able(ws, have), have))

# The machines that make something wanted.
def useful(ws: +List<Way>, +want: +List<Nat>) -> +List<Way>:
  match ws:
    case Nil{}:
      Nil{}
    case Con{Way{+n, +s, +a, +b}, r}:
      keep(some_in(b, want), Way{n, s, a, b}, useful(r, want))

def needed(ws: +List<Way>, +want: +List<Nat>) -> +List<Nat>:
  match ws:
    case Nil{}:
      want
    case Con{Way{n, s, a, b}, r}:
      List.append(&2, Nat, a, needed(r, want))

def back(k: Nat, +ws: +List<Way>, +want: +List<Nat>) -> +List<Nat>:
  match k:
    case 0n:
      want
    case 1n+j:
      back(j, ws, needed(useful(ws, want), want))

def ways(+ws: +List<Way>, +raws: +List<Nat>, +goal: Nat) -> +List<Way>:
  +run = able(ws, reach(6n, ws, raws))
  useful(run, back(6n, run, [goal]))

def names(ws: +List<Way>) -> +List<Nat>:
  match ws:
    case Nil{}:
      Nil{}
    case Con{Way{n, s, a, b}, r}:
      n <> names(r)

def called(ms: +List<G.Maker>) -> +List<Nat>:
  match ms:
    case Nil{}:
      Nil{}
    case Con{m, r}:
      G.name_of(m) <> called(r)

def same(+xs: +List<Nat>, +ys: +List<Nat>) -> Bool:
  all_in(xs, ys) && all_in(ys, xs)

def liquids() -> +List<Nat>:
  [20n, 21n, 22n, 23n]

# What isn't in the list and makes an item is 2x2 or larger.
def others_large(ws: +List<Way>, +listed: +List<Nat>) -> Bool:
  match ws:
    case Nil{}:
      True{}
    case Con{Way{n, s, a, b}, r}:
      (has(listed, n) || (Nat.is_le(2n, s) || all_in(b, liquids()))) && others_large(r, listed)

def ten() -> {Nat.add(Nat.mul(2n, 2n), Nat.add(Nat.mul(2n, 2n), Nat.add(1n, 1n))) == 10n : Nat}:
  {==}

# The machines without liquids: graphite-press, silicon-smelter, silicon-crucible, kiln, phase-weaver, surge-smelter, pyratite-mixer, blast-mixer, pulverizer.
def dry() -> +List<Way>:
  [Way{0n, 2n, [5n], [3n]},
   Way{2n, 2n, [4n, 5n], [9n]},
   Way{3n, 3n, [4n, 5n, 15n], [9n]},
   Way{4n, 2n, [1n, 4n], [2n]},
   Way{6n, 2n, [4n, 7n], [11n]},
   Way{7n, 3n, [0n, 1n, 6n, 9n], [12n]},
   Way{9n, 2n, [1n, 4n, 5n], [15n]},
   Way{10n, 2n, [13n, 15n], [14n]},
   Way{15n, 1n, [8n], [4n]}]

# All machines: graphite-press, multi-press, silicon-smelter, silicon-crucible, kiln, plastanium-compressor, phase-weaver, surge-smelter, cryofluid-mixer, pyratite-mixer, blast-mixer, melter, separator, disassembler, spore-press, pulverizer, coal-centrifuge, cultivator.
def all() -> +List<Way>:
  [Way{0n, 2n, [5n], [3n]},
   Way{1n, 3n, [5n, 20n], [3n]},
   Way{2n, 2n, [4n, 5n], [9n]},
   Way{3n, 3n, [4n, 5n, 15n], [9n]},
   Way{4n, 2n, [1n, 4n], [2n]},
   Way{5n, 2n, [6n, 22n], [10n]},
   Way{6n, 2n, [4n, 7n], [11n]},
   Way{7n, 3n, [0n, 1n, 6n, 9n], [12n]},
   Way{8n, 2n, [6n, 20n], [23n]},
   Way{9n, 2n, [1n, 4n, 5n], [15n]},
   Way{10n, 2n, [13n, 15n], [14n]},
   Way{11n, 1n, [8n], [21n]},
   Way{12n, 2n, [21n], [0n, 1n, 3n, 6n]},
   Way{13n, 3n, [8n, 21n], [3n, 4n, 6n, 7n]},
   Way{14n, 2n, [13n], [22n]},
   Way{15n, 1n, [8n], [4n]},
   Way{16n, 2n, [22n], [5n]},
   Way{18n, 2n, [20n], [13n]}]

# silicon from coal, scrap: silicon-smelter, pulverizer.
law silicon_from_scrap_all:
  Yes(same(names(ways(dry(), [5n, 8n], 9n)), called(G.makers_of(Rs.silicon_from_scrap()))))

def silicon_from_scrap_all():
  {==}

# With liquids also: silicon-crucible, pyratite-mixer, melter, separator, disassembler, spore-press, coal-centrifuge, cultivator.
law silicon_from_scrap_large:
  Yes(others_large(ways(all(), List.append(&2, Nat, [5n, 8n], liquids()), 9n), called(G.makers_of(Rs.silicon_from_scrap()))))

def silicon_from_scrap_large():
  {==}

# metaglass from lead, scrap: kiln, pulverizer.
law metaglass_from_scrap_all:
  Yes(same(names(ways(dry(), [1n, 8n], 2n)), called(G.makers_of(Rs.metaglass_from_scrap()))))

def metaglass_from_scrap_all():
  {==}

# With liquids also: melter, separator, disassembler.
law metaglass_from_scrap_large:
  Yes(others_large(ways(all(), List.append(&2, Nat, [1n, 8n], liquids()), 2n), called(G.makers_of(Rs.metaglass_from_scrap()))))

def metaglass_from_scrap_large():
  {==}

# pyratite from coal, lead, scrap: pyratite-mixer, pulverizer.
law pyratite_from_scrap_all:
  Yes(same(names(ways(dry(), [5n, 1n, 8n], 15n)), called(G.makers_of(Rs.pyratite_from_scrap()))))

def pyratite_from_scrap_all():
  {==}

# With liquids also: melter, separator, disassembler, spore-press, coal-centrifuge, cultivator.
law pyratite_from_scrap_large:
  Yes(others_large(ways(all(), List.append(&2, Nat, [5n, 1n, 8n], liquids()), 15n), called(G.makers_of(Rs.pyratite_from_scrap()))))

def pyratite_from_scrap_large():
  {==}

# blast-compound from coal, lead, sand, spore-pod: pyratite-mixer, blast-mixer.
law blast_from_coal_all:
  Yes(same(names(ways(dry(), [5n, 1n, 4n, 13n], 14n)), called(G.makers_of(Rs.blast_from_coal()))))

def blast_from_coal_all():
  {==}

# With liquids also: separator, spore-press, coal-centrifuge, cultivator.
law blast_from_coal_large:
  Yes(others_large(ways(all(), List.append(&2, Nat, [5n, 1n, 4n, 13n], liquids()), 14n), called(G.makers_of(Rs.blast_from_coal()))))

def blast_from_coal_large():
  {==}

# surge-alloy from copper, lead, sand, coal, titanium: silicon-smelter, silicon-crucible, surge-smelter, pyratite-mixer.
# THE RECIPE LISTS LESS: the crucible, with pyratite of its own, is missing. A best print
# for this request is best only among prints without a crucible (3x3), until the list
# has it or its size is counted.
law surge_from_coal_short:
  {same(names(ways(dry(), [0n, 1n, 4n, 5n, 6n], 12n)), called(G.makers_of(Rs.surge_from_coal()))) == False{} : Bool}

def surge_from_coal_short():
  {==}

# phase-fabric from thorium, scrap: phase-weaver, pulverizer.
law phase_from_scrap_all:
  Yes(same(names(ways(dry(), [7n, 8n], 11n)), called(G.makers_of(Rs.phase_from_scrap()))))

def phase_from_scrap_all():
  {==}

# With liquids also: melter, disassembler.
law phase_from_scrap_large:
  Yes(others_large(ways(all(), List.append(&2, Nat, [7n, 8n], liquids()), 11n), called(G.makers_of(Rs.phase_from_scrap()))))

def phase_from_scrap_large():
  {==}
