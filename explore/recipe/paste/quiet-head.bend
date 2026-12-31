import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# PasteQuiet of claude/bend2-paste (99a01bc) for GenBlocks. Power does nothing for a
# phase conveyor without a link: such an end only hands on what comes in. A
# bridge conveyor needs none. So a print whose unlinked ends get power from a link
# that the game adds runs as before.
#
# quiet takes the power from those. There is one lemma for each function of
# GenBlocks.bend that sees the parts: f_quiet says that f does the same with quiet
# parts. explore/recipe/paste/quiet.py wrote them from the text of GenBlocks.bend, and
# the checker checks each. The last one, tick_quiet, is about a whole tick.

def leads(to: Maybe<&2, B.Way>) -> Bool:
  match to:
    case None{}:
      False{}
    case Some{w}:
      True{}

# Power counts for this end.
def counts(phase: Bool, to: Maybe<&2, B.Way>) -> Bool:
  match phase:
    case True{}:
      leads(to)
    case False{}:
      False{}

def quiet(p: G.Part) -> G.Part:
  match p:
    case G.Track{speed, armored, rot, front, aligned}:
      G.Track{speed, armored, rot, front, aligned}
    case G.Oven{powered, late, gain, full, near}:
      G.Oven{powered, late, gain, full, near}
    case G.Hub{near}:
      G.Hub{near}
    case G.Cross{near}:
      G.Cross{near}
    case G.Span{+phase, powered, +to, open, near}:
      G.Span{phase, counts(phase, to) && powered, to, open, near}
    case G.Gate{kind, item, near}:
      G.Gate{kind, item, near}
    case G.Lifter{item, kinds, grain, unit, full}:
      G.Lifter{item, kinds, grain, unit, full}
    case G.Stack{dock, front, near}:
      G.Stack{dock, front, near}
    case G.Sink{goal}:
      G.Sink{goal}
    case G.Fixed{}:
      G.Fixed{}

def quiets(ps: +List<G.Part>) -> +List<G.Part>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{p, r}:
      quiet(p) <> quiets(r)

def quietm(p: Maybe<&2, G.Part>) -> Maybe<&2, G.Part>:
  match p:
    case None{}:
      None{}
    case Some{x}:
      Some{quiet(x)}

def get_quiet(ps: +List<G.Part>, k: Nat) ->
    {List.get(&2, G.Part, quiets(ps), k) == quietm(List.get(&2, G.Part, ps, k)) : Maybe<&2, G.Part>}:
  match ps:
    case Nil{}:
      {==}
    case Con{p, r}:
      match k:
        case 0n:
          {==}
        case 1n+j:
          get_quiet(r, j)

def part_at_quiet(ps: +List<G.Part>, i: Maybe<&2, Nat>) ->
    {G.part_at(quiets(ps), i) == quietm(G.part_at(ps, i)) : Maybe<&2, G.Part>}:
  match i:
    case None{}:
      {==}
    case Some{k}:
      get_quiet(ps, k)

def length_quiet(ps: +List<G.Part>) -> {List.length(&2, G.Part, quiets(ps)) == List.length(&2, G.Part, ps) : Nat}:
  match ps:
    case Nil{}:
      {==}
    case Con{p, r}:
      %length_quiet(r) : {1n+List.length(&2, G.Part, quiets(r)) == 1n+_ : Nat}
      {==}

# ---- The functions of GenBlocks.bend, one by one ----
