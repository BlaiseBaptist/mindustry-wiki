import Base
import ./GenAutoCert.bend as C
import ./GenBlocks.bend as G

# Does a line of several blocks bring enough? The sums of explore/genlines/README.md, for GenAutoCert.line_ok to use
# when a line has more than one block. Counted as there: an item T, a step of a craft n. Definitions only, nothing is proved here.

# cap: the items it can hold. below: the makers it leads to, 0 for a lane that leads to none. lag: ticks from "a target is open" to
# "it has room again". wait: how long its places must last: the way of an item through it, its lag, one, and the lag of the block before.
type Block is Data:
  Block{cap: Nat, below: Nat, lag: Nat, wait: Nat}

def caps(xs: +List<Block>) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{Block{cap, below, lag, wait}, r}:
      Nat.add(cap, caps(r))

# What is surely there when the first block refuses with a debt under a tick: every block that leads to a maker is full ...
def held(xs: +List<Block>) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{Block{cap, 0n, lag, wait}, r}:
      held(r)
    case Con{Block{cap, 1n+p, lag, wait}, r}:
      Nat.add(cap, held(r))

# ... but for the steps its makers did while it was slow to have room again.
def lost(xs: +List<Block>) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{Block{cap, below, lag, wait}, r}:
      Nat.add(Nat.mul(below, 1n+lag), lost(r))

# From this stock on no maker lacks the item, however much of it is in the blocks. GenAutoCert.brim without the credit.
def brink(+mk: G.Maker, +k: Nat, +item: Nat, +xs: +List<Block>) -> Nat:
  +t = {G.ticks_of(mk) : Nat}
  +n = {C.need(mk, item) : Nat}
  1n+Nat.add(Nat.mul(Nat.sub(k, 1n), Nat.mul(t, Nat.add(G.cap_of(mk), n))), Nat.mul(t, Nat.add(Nat.sub(Nat.add(n, n), 1n), caps(xs))))

# The places of every block that leads to a maker last long enough: GenLineServe.full_owes.
def lasts(+mk: G.Maker, +k: Nat, +item: Nat, xs: +List<Block>) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{Block{cap, 0n, lag, wait}, r}:
      lasts(mk, k, item, r)
    case Con{Block{cap, 1n+p, lag, wait}, r}:
      Nat.is_le(Nat.mul(Nat.mul(k, C.need(mk, item)), wait), Nat.mul(G.ticks_of(mk), cap)) && lasts(mk, k, item, r)

# x: how much is left over.
def long_ok(+mk: G.Maker, +k: Nat, +item: Nat, +xs: +List<Block>, +x: Nat) -> Bool:
  +n = {C.need(mk, item) : Nat}
  lasts(mk, k, item, xs) && Nat.is_le(Nat.add(brink(mk, k, item, xs), Nat.add(Nat.mul(n, Nat.add(k, lost(xs))), x)), Nat.mul(G.ticks_of(mk), Nat.add(Nat.mul(G.cap_of(mk), k), held(xs))))
