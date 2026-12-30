import Base
import ../Inventory.bend as I
import ./AnySupply.bend as S
import ./AnyUp.bend as AU
import ./Arith.bend as A
import ./Behind.bend as H
import ./Blocks.bend as B
import ./FourRuns.bend as F
import ./Game.bend as Game
import ./KeepUp.bend as KU
import ./Law.bend as L
import ./Machine.bend as M
import ./Rate.bend as R
import ./Table.bend as Tb
import ./Timing.bend as T

# The 4x2 for one smelter keeps up for every arrival pattern (one_any at the end).
# Written by explore/one/gen.py.
#
# FourRuns proves this for steady supply. Its machine, its belts, its smelter and
# its update loop don't look at the supply, and they are used here as they are.
# New is how the backlog of an inlet is counted. A guarantee is gn / (1 + gp)
# items a tick. The inlet holds `level` whole items and is owed g / (1 + gp) of
# one (AnySupply.owed). Together they are `hold`, in units of 1 / (1 + gp). In a
# tick without a full inlet hold grows by at least gn, whether an item came or
# not, and that is all FourRuns asks of a steady supply.

def Le(a: Nat, b: Nat) -> Data:
  T.Le(a, b)

# The backlog and what is owed, in units of 1 / u of an item.
def hold(level: Nat, u: Nat, g: Nat) -> Nat:
  Nat.add(Nat.mul(level, u), g)

def owe(full: Bool, +gn: Nat, +gp: Nat, came: Bool, +g: Nat) -> Nat:
  S.owed(full, R.Rate{gn, gp}, came, g)

# One item or none in a tick.
def rb(b: Bool) -> R.Rate:
  R.Rate{M.ones(b), 0n}

# With no item at hand less than one is owed.
def Low(level: Nat, +u: Nat, +h: Nat) -> Data:
  match level:
    case 0n:
      Le(1n+h, u)
    case 1n+l:
      Unit

def sub_none(a: Nat) -> {Nat.sub(a, 0n) == a : Nat}:
  match a:
    case 0n:
      {==}
    case 1n+p:
      {==}

def sub_all(+a: Nat, +b: Nat) -> Le(a, Nat.add(b, Nat.sub(a, b))):
  A.le_of_covers(a, Nat.add(b, Nat.sub(a, b)), S.sub_covers(a, b))

# The supply of a tick, whether an item comes or not.
def grows(came: Bool, +level: Nat, +gn: Nat, +gp: Nat, +g: Nat) ->
    Le(Nat.add(gn, hold(level, 1n+gp, g)), hold(Nat.add(M.ones(came), level), 1n+gp, owe(False{}, gn, gp, came, g))):
  match came:
    case True{}:
      @lin{{gn + (lu + g) <= 1 + gp + lu + s ||| gn + g <= 1 + gp + s :: sub_all(Nat.add(gn, g), 1n+gp) ||| lu := Nat.mul(level, 1n+gp) ||| s := Nat.sub(Nat.add(gn, g), 1n+gp)}}
    case False{}:
      @lin{{gn + (lu + g) <= lu + (gn + g) ||| lu := Nat.mul(level, 1n+gp)}}

# A release takes one item out of the hold.
def let_go(level: Nat, +u: Nat, +h: Nat, +has: M.Yes(Nat.is_le(1n, level))) ->
    M.Both(Le(u, hold(level, u, h)), Le(Nat.sub(hold(level, u, h), u), hold(Nat.sub(level, 1n), u, h))):
  match level:
    case 0n:
      Empty.absurd(M.Both(Le(u, hold(0n, u, h)), Le(Nat.sub(hold(0n, u, h), u), hold(Nat.sub(0n, 1n), u, h))), M.clash(has))
    case 1n+(+l):
      +le = {@lin{{u <= u + lu + h ||| lu := Nat.mul(l, u)}} : Le(u, hold(1n+l, u, h))}
      %Equal.sym(Nat, Nat.sub(l, 0n), l, sub_none(l)) : M.Both(Le(u, hold(1n+l, u, h)), Le(Nat.sub(hold(1n+l, u, h), u), hold(_, u, h)))
      (le, @lin{{s <= lu + h ||| u + s <= u + lu + h :: A.le_of_eq(Nat.add(u, Nat.sub(hold(1n+l, u, h), u)), hold(1n+l, u, h), A.add_sub_of_le(u, hold(1n+l, u, h), le)) ||| lu := Nat.mul(l, u) ||| s := Nat.sub(hold(1n+l, u, h), u)}})
