import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Handover.bend as H
import ./LastFrame.bend as W
import ./Machine.bend as M

# LastFrame for a trail of blocks: what an update of one block leaves alone in another.
#
# Block j is watched. An eye says what is looked for in its cell: that a block of the trail has handed
# nothing out yet (Unused), that it also has an item and hands it on within 1 + k of its own updates
# (Bearing), or that a smelter is at most n steps into its craft (Young). Whatever another block does, in
# whatever order, what was seen is still there after it (visit_seen). The place of block j in the order
# is counted as well: it stands there once, so it is updated once a tick.

# ---- What is watched ----

type Eye is Data:
  # speed: of a belt. skip: the block that a router hands to first; it never leaves that one out.
  Unused{k: Nat, speed: U32, skip: Nat}
  Bearing{k: Nat, speed: U32, skip: Nat}
  Young{n: Nat}

# The first item of the belt is at its end within 1 + k updates.
def nears(l: M.Load, k: Nat, +speed: U32) -> Bool:
  match l:
    case M.Empty{}:
      False{}
    case M.One{a, p}:
      W.soon(k, speed, p)
    case M.Two{a, p, b, q}:
      W.soon(k, speed, p)
    case M.Three{a, p, b, q, c, r}:
      W.soon(k, speed, p)

def bare(l: M.Load, +low: U32) -> Bool:
  match l:
    case M.Empty{}:
      M.open(low, False{}) && M.open(low, True{})
    case o:
      False{}

def belt_eye(y: Eye, +load: M.Load, +low: U32, +nap: Nat) -> Bool:
  match y:
    case Unused{k, speed, skip}:
      bare(load, low) || (Nat.is_eq(nap, 0n) && nears(load, k, speed))
    case Bearing{k, speed, skip}:
      Nat.is_eq(nap, 0n) && nears(load, k, speed)
    case Young{n}:
      False{}

def loaded(sand: Nat, coal: Nat) -> Bool:
  H.some(sand) || H.some(coal)

# count and had: a linked phase conveyor sends when the count comes to two.
def stock_eye(y: Eye, +sand: Nat, +coal: Nat, +turn: Nat, +count: Nat, +had: Bool) -> Bool:
  match y:
    case Unused{k, speed, skip}:
      Nat.is_eq(turn, 0n)
    case Bearing{k, speed, skip}:
      Nat.is_eq(turn, 0n) && (loaded(sand, coal) && Nat.is_le(2n, Nat.add(k, Nat.add(count, M.ones(had)))))
    case Young{n}:
      False{}

def unturned(+from: Nat, +gate: Bool, +sand: Nat, +coal: Nat, +skip: Nat) -> Bool:
  (Nat.is_eq(sand, 0n) && Nat.is_eq(coal, 0n)) && Bool.not(gate && Nat.is_eq(from, skip))

def held_eye(y: Eye, +held: Maybe<&2, M.Item>, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat) -> Bool:
  match y:
    case Unused{k, speed, skip}:
      unturned(from, gate, sand, coal, skip)
    case Bearing{k, speed, skip}:
      unturned(from, gate, sand, coal, skip) && (held_some(held) && Nat.is_le(7n, Nat.add(k, age)))
    case Young{n}:
      False{}

def held_some(h: Maybe<&2, M.Item>) -> Bool:
  match h:
    case Some{i}:
      True{}
    case None{}:
      False{}

def smelt_eye(y: Eye, +progress: U32) -> Bool:
  match y:
    case Young{n}:
      Nat.is_le(U32.to_nat(progress), n)
    case o:
      False{}

def eye(+y: Eye, c: Maybe<&2, B.Cell>) -> Bool:
  match c:
    case Some{B.Belt{+load, +low, +nap}}:
      belt_eye(y, load, low, nap)
    case Some{B.Stock{+sand, +coal, silicon, take, +turn, buffer, +count, +had}}:
      stock_eye(y, sand, coal, turn, count, had)
    case Some{B.Held{+held, +from, +gate, +age, +sand, +coal, silicon}}:
      held_eye(y, held, from, gate, age, sand, coal)
    case Some{B.Smelt{coal, sand, made, +progress, turn}}:
      smelt_eye(y, progress)
    case o:
      False{}

# ---- What has to be true of the print and of the giver ----

def overflow(p: Maybe<&2, B.Part>) -> Bool:
  match p:
    case Some{B.Gate{+kind, item, near}}:
      B.is_over(kind)
    case o:
      False{}

def quick(+k: Nat, +speed: U32) -> Bool:
  W.soon(k, speed, M.entry(False{})) && W.soon(k, speed, M.entry(True{}))

# An item put on the belt anywhere is at its end in time.
def swift(y: Eye) -> Bool:
  match y:
    case Unused{+k, speed, skip}:
      quick(k, speed)
    case Bearing{+k, speed, skip}:
      quick(k, speed)
    case Young{n}:
      True{}

def skip_of(y: Eye) -> Maybe<&2, Nat>:
  match y:
    case Unused{k, speed, skip}:
      Some{skip}
    case Bearing{k, speed, skip}:
      Some{skip}
    case Young{n}:
      None{}

def clear(+parts: +List<B.Part>, +y: Eye) -> Bool:
  Bool.not(overflow(B.part_at(parts, skip_of(y)))) && swift(y)

# The giver is not the overflow gate that a watched router would leave out.
def fair(+y: Eye, +f: B.From) -> Bool:
  Bool.not(B.over_of(f) && B.is_at(skip_of(y), B.index_of(f)))

def over_there(+parts: +List<B.Part>, me: Maybe<&2, Nat>, s: Maybe<&2, Nat>, +e: M.Yes(overflow(B.part_at(parts, me))), +n: M.Yes(Bool.not(overflow(B.part_at(parts, s)))), +h: M.Yes(B.is_at(s, B.or0(me)))) -> Empty:
  match me s:
    case None{} s:
      M.clash(e)
    case Some{+i} None{}:
      M.clash(h)
    case Some{+i} Some{+k}:
      not_and(overflow(List.get(&2, B.Part, parts, i)), e, (%Equal.sym(Nat, k, i, M.nat_sound(k, i, h)) : M.Yes(Bool.not(overflow(List.get(&2, B.Part, parts, k))))
        n))
