# The seam between the two halves of the leak law. This file only says what is
# meant; nothing is proved from it here.
#
#   LeakRun.leak_run  : Setup(d, l, s) and the rate give a contradiction (what the print does in time)
#   LeakGiven.set_up  : a legal print that is Tight.Tighten has a luck l and spots s with Setup(d, l, s)
#
# Timing: Nominal. Supply: the design's own inlets. Order: the file's, as B.init
# makes it (L.start of L.Filed). The luck l is free: it orders each block's
# neighbours and says which neighbour an unloader served last. For unloader k the
# belt o has to be the one served longest ago. The cell holds ranks (B.ranks: how
# many counters are smaller), so with counters 1 for o and 0 for the others, o has
# rank 1+ud with ud two less than the number of neighbours, and the others 0.
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./Timing.bend as T
import ./Yield.bend as Y
import ./LeakVisit.bend as V
import ./LeakStep.bend as S
import ./LeakSelf.bend as O
import ./LeakLift.bend as L
import ./LeakMate.bend as J
import ./LeakPair.bend as P
import ./LeakCook.bend as C
import ./LeakMates.bend as Q
import ./LeakLists.bend as W
import ./LeakQuiet.bend as U
import ./LeakGroup.bend as G
import ./LeakPick.bend as K
import ./LeakStill.bend as R

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

# All numbers are places in the site's list: the print's blocks in the file's
# order, then what stands outside.
# i: the smelter that only k serves. k: the unloader. o: the belt behind the
# outlet that k stands on, turned to rot, ud, v the void at its end, 1+ud its rank.
# ps: k's neighbours, as k's cell lists them at the start.
# js: the other smelters beside k, each with the other unloaders beside it.
# xs: the rest of k's neighbours, neither smelters nor plastanium conveyors.
type Spots is Data:
  Spots{i: Nat, o: Nat, rot: Game.Rot, ud: Nat, v: Nat, k: Nat, ps: +List<B.Partner>, js: +List<G.Mated>, xs: +List<Nat>}

# ---- What the design and the luck fix ----

# No inlet feeds straight into x.
def unfed(fs: +List<B.Feed>, +x: Nat) -> Bool:
  match fs:
    case Nil{}:
      True{}
    case Con{B.Feed{entry, dir, back, item, rate}, r}:
      V.away(entry, x) && unfed(r, x)

# The two blocks k would fill first: nothing but k reaches them.
def Fed(+i: Nat, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +parts: +List<B.Part>, +feeds: +List<B.Feed>) -> Data:
  M.Both(M.Both(M.Both(U.Hidden(i, parts), U.Hidden(o, parts)), M.Both(Yes(unfed(feeds, i)), Yes(unfed(feeds, o)))),
    M.Both(Q.Oven(i, parts), M.Both({List.get(&2, B.Part, parts, o) == K.mouth_part(v, rot) : Maybe<&2, B.Part>}, {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>})))

# The unloader and those beside it. G.Pins: each smelter of js has at most two
# other unloaders, and they are the ones listed with it.
def Ringed(+i: Nat, +o: Nat, +rot: Game.Rot, +ud: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>) -> Data:
  M.Both(M.Both({List.get(&2, B.Part, parts, k) == Some{B.Lifter{None{}, 11, 60}} : Maybe<&2, B.Part>}, M.Both(G.Pins(js, k, parts), R.Places(ps, i, o, rot, ud, js, xs, parts))),
    M.Both(M.Both(Yes(R.allin(js, ps)), No(Nat.is_lt(List.length(&2, B.Partner, ps), 2n))), M.Both(No(Nat.is_eq(k, i)), No(Nat.is_eq(k, o)))))

# At most n smelters have power, and i isn't among them or is one of n + 1.
def Spare(+n: Nat, +i: Nat, +parts: +List<B.Part>) -> Data:
  T.Le(Y.ovens(parts), Nat.add(n, Y.oven_on(List.get(&2, B.Part, parts, i))))

# ---- What holds before the first tick ----

# Block x updates once a tick, and its cell is c.
def First(+x: Nat, +c: B.Cell, +cells: +List<B.Cell>, +order: +List<Nat>) -> Data:
  M.Both({V.cell(cells, x) == Some{c} : Maybe<&2, B.Cell>}, {V.cnt(order, x) == 1n : Nat})

def Unloaders(us: +List<Nat>, +cells: +List<B.Cell>, +order: +List<Nat>) -> Data:
  match us:
    case Nil{}:
      Unit
    case Con{+u, r}:
      M.Both(Sigma<&2, &2, M.Item, last => Sigma<&2, &2, +List<B.Partner>, near => First(u, B.Lift{0, last, near}, cells, order)>>, Unloaders(r, cells, order))

# Smelters are empty, and no unloader but k and the listed ones lists them.
def Ovens(js: +List<G.Mated>, +k: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +order: +List<Nat>) -> Data:
  match js:
    case Nil{}:
      Unit
    case Con{G.Mated{+j, +us}, r}:
      M.Both(M.Both(M.Both(First(j, B.Smelt{0n, 0n, 0n, 0, 0n}, cells, order), Unloaders(us, cells, order)), Yes(W.avoids(List.length(&2, B.Part, parts), parts, cells, k <> us, j))), Ovens(r, k, parts, cells, order))

def Began(+i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +order: +List<Nat>) -> Data:
  M.Both(M.Both(First(k, B.Lift{0, M.Silicon{}, ps}, cells, order), M.Both(First(i, B.Smelt{0n, 0n, 0n, 0, 0n}, cells, order), First(o, B.Belt{M.Empty{}, M.one(), 0n}, cells, order))),
    M.Both(M.Both(Yes(W.avoids(List.length(&2, B.Part, parts), parts, cells, [k], i)), Yes(W.avoids(List.length(&2, B.Part, parts), parts, cells, [k], o))),
      M.Both(Ovens(js, k, parts, cells, order), R.Hollows(xs, B.Work{cells, Nil{}, order, 0n, False{}, False{}}))))

# ---- Both ----

def Given(+n: Nat, s: Spots, x: B.Live) -> Data:
  match s x:
    case Spots{+i, +o, +rot, +ud, +v, +k, +ps, +js, +xs} B.Live{B.Plant{+parts, +feeds}, B.State{+cells, +order, levels, clock, warm, fault}}:
      M.Both(M.Both(Fed(i, o, rot, ud, v, parts, feeds), Ringed(i, o, rot, ud, k, ps, js, xs, parts)), M.Both(Spare(n, i, parts), Began(i, o, k, ps, js, xs, parts, cells, order)))

# How many smelters the print has: SharedSize.smelters_of, without that long file.
def smelters_in(d: B.Design) -> Nat:
  match d:
    case B.Design{B.Layout{w, h, tiles}, ins, os, grid}:
      B.smelters(tiles)

# n in Given is one less than the number of smelters: with i empty, too few to
# serve a request that needs them all.
def Setup(+d: B.Design, +l: B.Luck, +s: Spots) -> Data:
  Given(A.pred(smelters_in(d)), s, B.init(B.Job{d, M.Nominal{}, l}))
