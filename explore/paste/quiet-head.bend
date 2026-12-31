import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# Power does nothing for a bridge or phase conveyor without a link: such an end
# only hands on what comes in. So a print whose unlinked ends get power from a
# link the game adds runs as before.
#
# quiet takes the power from those ends. There is one lemma for each function of
# Blocks.bend that sees the parts: f_quiet says that f does the same with quiet
# parts. explore/paste/quiet.py wrote them from the text of Blocks.bend, and the
# checker checks each. The last one, tick_quiet, is about a whole tick.

def leads(to: Maybe<&2, B.Way>) -> Bool:
  match to:
    case None{}:
      False{}
    case Some{w}:
      True{}

def quiet(p: B.Part) -> B.Part:
  match p:
    case B.Track{speed, armored, rot, front, aligned}:
      B.Track{speed, armored, rot, front, aligned}
    case B.Oven{powered, gain, full, near}:
      B.Oven{powered, gain, full, near}
    case B.Hub{near}:
      B.Hub{near}
    case B.Cross{near}:
      B.Cross{near}
    case B.Span{phase, powered, +to, open, near}:
      B.Span{phase, Bool.and(leads(to), powered), to, open, near}
    case B.Gate{kind, item, near}:
      B.Gate{kind, item, near}
    case B.Lifter{item, unit, full}:
      B.Lifter{item, unit, full}
    case B.Stack{dock, front, near}:
      B.Stack{dock, front, near}
    case B.Sink{}:
      B.Sink{}
    case B.Fixed{}:
      B.Fixed{}

def quiets(ps: +List<B.Part>) -> +List<B.Part>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{p, r}:
      quiet(p) <> quiets(r)

def quietm(p: Maybe<&2, B.Part>) -> Maybe<&2, B.Part>:
  match p:
    case None{}:
      None{}
    case Some{x}:
      Some{quiet(x)}

def get_quiet(ps: +List<B.Part>, k: Nat) ->
    {List.get(&2, B.Part, quiets(ps), k) == quietm(List.get(&2, B.Part, ps, k)) : Maybe<&2, B.Part>}:
  match ps:
    case Nil{}:
      {==}
    case Con{p, r}:
      match k:
        case 0n:
          {==}
        case 1n+j:
          get_quiet(r, j)

def part_at_quiet(ps: +List<B.Part>, i: Maybe<&2, Nat>) ->
    {B.part_at(quiets(ps), i) == quietm(B.part_at(ps, i)) : Maybe<&2, B.Part>}:
  match i:
    case None{}:
      {==}
    case Some{k}:
      get_quiet(ps, k)

def length_quiet(ps: +List<B.Part>) -> {List.length(&2, B.Part, quiets(ps)) == List.length(&2, B.Part, ps) : Nat}:
  match ps:
    case Nil{}:
      {==}
    case Con{p, r}:
      %length_quiet(r) : {1n+List.length(&2, B.Part, quiets(r)) == 1n+_ : Nat}
      {==}

# ---- The functions of Blocks.bend, one by one ----
