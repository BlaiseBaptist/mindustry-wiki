import Base

# A candidate is a serialized Mindustry schematic (one U32 per byte) and
# the number of identical copies deployed. Quantify over raw encodings,
# not a generator-defined type or a shortlist of layouts.
#
# Bind these rules once, independently of the generator:
# - legal checks decoding, placement, connections and game restrictions.
# - serves checks sustained production across ALL copies under the same
#   request, including input budgets, power, allowed blocks and waste rules.
# - width and height measure the tight occupied rectangle, including full
#   block footprints. items sums construction requirements for every block.
#   All three are per copy, derived from the schematic, never reported scores.
def is_minimal(
  -Request: Data,
  request: Request,
  legal: +List<U32> -> Type,
  serves: Request -> +List<U32> -> Nat -> Type,
  width: +List<U32> -> Nat,
  height: +List<U32> -> Nat,
  items: +List<U32> -> Nat,
  made: +List<U32>,
  copies: Nat
) -> Type:
  {Nat.is_lt(0n, copies) == True{} : Bool} &
  legal(made) &
  serves(request, made, copies) &
  {Nat.is_lt(0n, Nat.mul(width(made), height(made))) == True{} : Bool} &
  (@other:+List<U32> -> @count:Nat ->
    {Nat.is_lt(0n, count) == True{} : Bool} ->
    legal(other) ->
    serves(request, other, count) ->
    no_worse(
      Nat.mul(copies, Nat.mul(width(made), height(made))),
      Nat.mul(copies, items(made)),
      Nat.mul(count, Nat.mul(width(other), height(other))),
      Nat.mul(count, items(other))))

# Minimize total area first. Cost only breaks ties; equal optima are fine.
def no_worse(a: Nat, cost: Nat, b: Nat, rival_cost: Nat) -> Type:
  {Nat.is_lt(a, b) ||
    (Nat.is_eq(a, b) && Nat.is_le(cost, rival_cost)) == True{} : Bool}
