# The seam between the two halves of the tap law, as LeakSetup is for the leak law. Only
# meant here: smelter i is one of the smelters js beside the unloader k, and k moves nothing.
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./Timing.bend as T
import ./LeakVisit.bend as V
import ./LeakLists.bend as W
import ./LeakQuiet.bend as U
import ./LeakGroup.bend as G
import ./LeakPick.bend as K
import ./LeakStill.bend as R
import ./LeakSetup.bend as X

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

# Only k reaches the belt o behind the outlet, and nothing else is told of o.
def Fed(+o: Nat, +rot: Game.Rot, +v: Nat, +parts: +List<B.Part>, +feeds: +List<B.Feed>) -> Data:
  M.Both(M.Both(U.Hidden(o, parts), Yes(X.unfed(feeds, o))),
    M.Both({List.get(&2, B.Part, parts, o) == K.mouth_part(v, rot) : Maybe<&2, B.Part>}, {List.get(&2, B.Part, parts, v) == Some{B.Sink{}} : Maybe<&2, B.Part>}))

def Ringed(+i: Nat, +o: Nat, +rot: Game.Rot, +ud: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>) -> Data:
  M.Both(M.Both({List.get(&2, B.Part, parts, k) == Some{B.Lifter{None{}, 11, 60}} : Maybe<&2, B.Part>}, M.Both(G.Pins(js, k, parts), R.Places(ps, i, o, rot, ud, js, xs, parts))),
    M.Both(M.Both(Yes(R.allin(js, ps)), No(Nat.is_lt(List.length(&2, B.Partner, ps), 2n))), M.Both(Yes(R.mated(js, i)), No(Nat.is_eq(k, o)))))

def Began(+o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +order: +List<Nat>) -> Data:
  M.Both(M.Both(X.First(k, B.Lift{0, M.Silicon{}, ps}, cells, order), X.First(o, B.Belt{M.Empty{}, M.one(), 0n}, cells, order)),
    M.Both(Yes(W.avoids(List.length(&2, B.Part, parts), parts, cells, [k], o)),
      M.Both(X.Ovens(js, k, parts, cells, order), R.Hollows(xs, B.Work{cells, Nil{}, order, 0n, False{}, False{}}))))

def Given(+n: Nat, s: X.Spots, x: B.Live) -> Data:
  match s x:
    case X.Spots{+i, +o, +rot, +ud, +v, +k, +ps, +js, +xs} B.Live{B.Plant{+parts, +feeds}, B.State{+cells, +order, levels, clock, warm, fault}}:
      M.Both(M.Both(Fed(o, rot, v, parts, feeds), Ringed(i, o, rot, ud, k, ps, js, xs, parts)), M.Both(X.Spare(n, i, parts), Began(o, k, ps, js, xs, parts, cells, order)))

def Setup(+d: B.Design, +l: B.Luck, +s: X.Spots) -> Data:
  Given(A.pred(X.smelters_in(d)), s, B.init(B.Job{d, M.Nominal{}, l}))
