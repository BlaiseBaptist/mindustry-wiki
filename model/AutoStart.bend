import Base
import ./Arith.bend as A
import ./AutoCount.bend as Co
import ./AutoDoor.bend as D
import ./AutoDoze.bend as Dz
import ./AutoDress.bend as Ds
import ./AutoLine.bend as Li
import ./AutoMorn.bend as Mr
import ./AutoPlan.bend as Pl
import ./AutoSites.bend as Si
import ./AutoSpot.bend as Sp
import ./AutoState.bend as S
import ./AutoSums.bend as Su
import ./AutoTally.bend as Ta
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Drift.bend as Dr
import ./Game.bend as Game
import ./Law.bend as L
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Timing.bend as T

# The machine when it starts: no item in it, every block that updates is in
# the order once. What is checked of a print puts every block at its place.

# ---- The blocks and what is in them ----

def smelts(b: B.Block) -> Bool:
  match b:
    case B.Smelter{}:
      True{}
    case B.Node{}:
      False{}
    case B.Conveyor{}:
      False{}
    case B.Titanium{}:
      False{}
    case B.Armored{}:
      False{}
    case B.Plastanium{}:
      False{}
    case B.Junction{}:
      False{}
    case B.Bridge{}:
      False{}
    case B.Phase{}:
      False{}
    case B.Sorter{}:
      False{}
    case B.Inverted{}:
      False{}
    case B.Router{}:
      False{}
    case B.Distributor{}:
      False{}
    case B.Overflow{}:
      False{}
    case B.Underflow{}:
      False{}
    case B.Unloader{}:
      False{}
    case B.Driver{}:
      False{}
    case B.Void{}:
      False{}

def belted(b: B.Block) -> Bool:
  match b:
    case B.Smelter{}:
      False{}
    case B.Node{}:
      False{}
    case B.Conveyor{}:
      True{}
    case B.Titanium{}:
      True{}
    case B.Armored{}:
      True{}
    case B.Plastanium{}:
      False{}
    case B.Junction{}:
      False{}
    case B.Bridge{}:
      False{}
    case B.Phase{}:
      False{}
    case B.Sorter{}:
      False{}
    case B.Inverted{}:
      False{}
    case B.Router{}:
      False{}
    case B.Distributor{}:
      False{}
    case B.Overflow{}:
      False{}
    case B.Underflow{}:
      False{}
    case B.Unloader{}:
      False{}
    case B.Driver{}:
      False{}
    case B.Void{}:
      False{}

def dull(b: B.Block) -> Bool:
  match b:
    case B.Smelter{}:
      False{}
    case B.Node{}:
      False{}
    case B.Conveyor{}:
      False{}
    case B.Titanium{}:
      False{}
    case B.Armored{}:
      False{}
    case B.Plastanium{}:
      False{}
    case B.Junction{}:
      False{}
    case B.Bridge{}:
      False{}
    case B.Phase{}:
      False{}
    case B.Sorter{}:
      False{}
    case B.Inverted{}:
      False{}
    case B.Router{}:
      False{}
    case B.Distributor{}:
      False{}
    case B.Overflow{}:
      False{}
    case B.Underflow{}:
      False{}
    case B.Unloader{}:
      False{}
    case B.Driver{}:
      True{}
    case B.Void{}:
      True{}

def quiet(b: B.Block) -> Bool:
  match b:
    case B.Smelter{}:
      False{}
    case B.Node{}:
      True{}
    case B.Conveyor{}:
      False{}
    case B.Titanium{}:
      False{}
    case B.Armored{}:
      False{}
    case B.Plastanium{}:
      False{}
    case B.Junction{}:
      False{}
    case B.Bridge{}:
      False{}
    case B.Phase{}:
      False{}
    case B.Sorter{}:
      True{}
    case B.Inverted{}:
      True{}
    case B.Router{}:
      False{}
    case B.Distributor{}:
      False{}
    case B.Overflow{}:
      True{}
    case B.Underflow{}:
      True{}
    case B.Unloader{}:
      False{}
    case B.Driver{}:
      False{}
    case B.Void{}:
      False{}

def belt_new(b: B.Block, +rot: Game.Rot, +ws: +List<B.Way>, +us: +List<Nat>, +h: M.Yes(belted(b))) -> {B.fresh(b, rot, ws, us) == B.Belt{M.Empty{}, M.one(), 0n} : B.Cell}:
  match b:
    case B.Smelter{}:
      Empty.absurd({B.fresh(B.Smelter{}, rot, ws, us) == B.Belt{M.Empty{}, M.one(), 0n} : B.Cell}, M.clash(h))
    case B.Node{}:
      Empty.absurd({B.fresh(B.Node{}, rot, ws, us) == B.Belt{M.Empty{}, M.one(), 0n} : B.Cell}, M.clash(h))
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      Empty.absurd({B.fresh(B.Plastanium{}, rot, ws, us) == B.Belt{M.Empty{}, M.one(), 0n} : B.Cell}, M.clash(h))
    case B.Junction{}:
      Empty.absurd({B.fresh(B.Junction{}, rot, ws, us) == B.Belt{M.Empty{}, M.one(), 0n} : B.Cell}, M.clash(h))
    case B.Bridge{}:
      Empty.absurd({B.fresh(B.Bridge{}, rot, ws, us) == B.Belt{M.Empty{}, M.one(), 0n} : B.Cell}, M.clash(h))
    case B.Phase{}:
      Empty.absurd({B.fresh(B.Phase{}, rot, ws, us) == B.Belt{M.Empty{}, M.one(), 0n} : B.Cell}, M.clash(h))
    case B.Sorter{}:
      Empty.absurd({B.fresh(B.Sorter{}, rot, ws, us) == B.Belt{M.Empty{}, M.one(), 0n} : B.Cell}, M.clash(h))
    case B.Inverted{}:
      Empty.absurd({B.fresh(B.Inverted{}, rot, ws, us) == B.Belt{M.Empty{}, M.one(), 0n} : B.Cell}, M.clash(h))
    case B.Router{}:
      Empty.absurd({B.fresh(B.Router{}, rot, ws, us) == B.Belt{M.Empty{}, M.one(), 0n} : B.Cell}, M.clash(h))
    case B.Distributor{}:
      Empty.absurd({B.fresh(B.Distributor{}, rot, ws, us) == B.Belt{M.Empty{}, M.one(), 0n} : B.Cell}, M.clash(h))
    case B.Overflow{}:
      Empty.absurd({B.fresh(B.Overflow{}, rot, ws, us) == B.Belt{M.Empty{}, M.one(), 0n} : B.Cell}, M.clash(h))
    case B.Underflow{}:
      Empty.absurd({B.fresh(B.Underflow{}, rot, ws, us) == B.Belt{M.Empty{}, M.one(), 0n} : B.Cell}, M.clash(h))
    case B.Unloader{}:
      Empty.absurd({B.fresh(B.Unloader{}, rot, ws, us) == B.Belt{M.Empty{}, M.one(), 0n} : B.Cell}, M.clash(h))
    case B.Driver{}:
      Empty.absurd({B.fresh(B.Driver{}, rot, ws, us) == B.Belt{M.Empty{}, M.one(), 0n} : B.Cell}, M.clash(h))
    case B.Void{}:
      Empty.absurd({B.fresh(B.Void{}, rot, ws, us) == B.Belt{M.Empty{}, M.one(), 0n} : B.Cell}, M.clash(h))

def melt_new(b: B.Block, +rot: Game.Rot, +ws: +List<B.Way>, +us: +List<Nat>, +h: M.Yes(smelts(b))) -> {B.fresh(b, rot, ws, us) == B.Smelt{0n, 0n, 0n, 0, 0n} : B.Cell}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      Empty.absurd({B.fresh(B.Node{}, rot, ws, us) == B.Smelt{0n, 0n, 0n, 0, 0n} : B.Cell}, M.clash(h))
    case B.Conveyor{}:
      Empty.absurd({B.fresh(B.Conveyor{}, rot, ws, us) == B.Smelt{0n, 0n, 0n, 0, 0n} : B.Cell}, M.clash(h))
    case B.Titanium{}:
      Empty.absurd({B.fresh(B.Titanium{}, rot, ws, us) == B.Smelt{0n, 0n, 0n, 0, 0n} : B.Cell}, M.clash(h))
    case B.Armored{}:
      Empty.absurd({B.fresh(B.Armored{}, rot, ws, us) == B.Smelt{0n, 0n, 0n, 0, 0n} : B.Cell}, M.clash(h))
    case B.Plastanium{}:
      Empty.absurd({B.fresh(B.Plastanium{}, rot, ws, us) == B.Smelt{0n, 0n, 0n, 0, 0n} : B.Cell}, M.clash(h))
    case B.Junction{}:
      Empty.absurd({B.fresh(B.Junction{}, rot, ws, us) == B.Smelt{0n, 0n, 0n, 0, 0n} : B.Cell}, M.clash(h))
    case B.Bridge{}:
      Empty.absurd({B.fresh(B.Bridge{}, rot, ws, us) == B.Smelt{0n, 0n, 0n, 0, 0n} : B.Cell}, M.clash(h))
    case B.Phase{}:
      Empty.absurd({B.fresh(B.Phase{}, rot, ws, us) == B.Smelt{0n, 0n, 0n, 0, 0n} : B.Cell}, M.clash(h))
    case B.Sorter{}:
      Empty.absurd({B.fresh(B.Sorter{}, rot, ws, us) == B.Smelt{0n, 0n, 0n, 0, 0n} : B.Cell}, M.clash(h))
    case B.Inverted{}:
      Empty.absurd({B.fresh(B.Inverted{}, rot, ws, us) == B.Smelt{0n, 0n, 0n, 0, 0n} : B.Cell}, M.clash(h))
    case B.Router{}:
      Empty.absurd({B.fresh(B.Router{}, rot, ws, us) == B.Smelt{0n, 0n, 0n, 0, 0n} : B.Cell}, M.clash(h))
    case B.Distributor{}:
      Empty.absurd({B.fresh(B.Distributor{}, rot, ws, us) == B.Smelt{0n, 0n, 0n, 0, 0n} : B.Cell}, M.clash(h))
    case B.Overflow{}:
      Empty.absurd({B.fresh(B.Overflow{}, rot, ws, us) == B.Smelt{0n, 0n, 0n, 0, 0n} : B.Cell}, M.clash(h))
    case B.Underflow{}:
      Empty.absurd({B.fresh(B.Underflow{}, rot, ws, us) == B.Smelt{0n, 0n, 0n, 0, 0n} : B.Cell}, M.clash(h))
    case B.Unloader{}:
      Empty.absurd({B.fresh(B.Unloader{}, rot, ws, us) == B.Smelt{0n, 0n, 0n, 0, 0n} : B.Cell}, M.clash(h))
    case B.Driver{}:
      Empty.absurd({B.fresh(B.Driver{}, rot, ws, us) == B.Smelt{0n, 0n, 0n, 0, 0n} : B.Cell}, M.clash(h))
    case B.Void{}:
      Empty.absurd({B.fresh(B.Void{}, rot, ws, us) == B.Smelt{0n, 0n, 0n, 0, 0n} : B.Cell}, M.clash(h))

def dull_new(b: B.Block, +rot: Game.Rot, +ws: +List<B.Way>, +us: +List<Nat>, +h: M.Yes(dull(b))) -> {B.fresh(b, rot, ws, us) == B.Still{} : B.Cell}:
  match b:
    case B.Smelter{}:
      Empty.absurd({B.fresh(B.Smelter{}, rot, ws, us) == B.Still{} : B.Cell}, M.clash(h))
    case B.Node{}:
      Empty.absurd({B.fresh(B.Node{}, rot, ws, us) == B.Still{} : B.Cell}, M.clash(h))
    case B.Conveyor{}:
      Empty.absurd({B.fresh(B.Conveyor{}, rot, ws, us) == B.Still{} : B.Cell}, M.clash(h))
    case B.Titanium{}:
      Empty.absurd({B.fresh(B.Titanium{}, rot, ws, us) == B.Still{} : B.Cell}, M.clash(h))
    case B.Armored{}:
      Empty.absurd({B.fresh(B.Armored{}, rot, ws, us) == B.Still{} : B.Cell}, M.clash(h))
    case B.Plastanium{}:
      Empty.absurd({B.fresh(B.Plastanium{}, rot, ws, us) == B.Still{} : B.Cell}, M.clash(h))
    case B.Junction{}:
      Empty.absurd({B.fresh(B.Junction{}, rot, ws, us) == B.Still{} : B.Cell}, M.clash(h))
    case B.Bridge{}:
      Empty.absurd({B.fresh(B.Bridge{}, rot, ws, us) == B.Still{} : B.Cell}, M.clash(h))
    case B.Phase{}:
      Empty.absurd({B.fresh(B.Phase{}, rot, ws, us) == B.Still{} : B.Cell}, M.clash(h))
    case B.Sorter{}:
      Empty.absurd({B.fresh(B.Sorter{}, rot, ws, us) == B.Still{} : B.Cell}, M.clash(h))
    case B.Inverted{}:
      Empty.absurd({B.fresh(B.Inverted{}, rot, ws, us) == B.Still{} : B.Cell}, M.clash(h))
    case B.Router{}:
      Empty.absurd({B.fresh(B.Router{}, rot, ws, us) == B.Still{} : B.Cell}, M.clash(h))
    case B.Distributor{}:
      Empty.absurd({B.fresh(B.Distributor{}, rot, ws, us) == B.Still{} : B.Cell}, M.clash(h))
    case B.Overflow{}:
      Empty.absurd({B.fresh(B.Overflow{}, rot, ws, us) == B.Still{} : B.Cell}, M.clash(h))
    case B.Underflow{}:
      Empty.absurd({B.fresh(B.Underflow{}, rot, ws, us) == B.Still{} : B.Cell}, M.clash(h))
    case B.Unloader{}:
      Empty.absurd({B.fresh(B.Unloader{}, rot, ws, us) == B.Still{} : B.Cell}, M.clash(h))
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def flips_quiet(rot: Game.Rot) -> M.Both(M.No(Sp.is_melt(B.flips_of(rot))), M.No(B.cell_asleep(B.flips_of(rot)))):
  match rot:
    case Game.East{}:
      ({==}, {==})
    case Game.North{}:
      ({==}, {==})
    case Game.West{}:
      ({==}, {==})
    case Game.South{}:
      ({==}, {==})

def quiet_new(b: B.Block, +rot: Game.Rot, +ws: +List<B.Way>, +us: +List<Nat>, +h: M.Yes(quiet(b))) -> M.Both(M.No(Sp.is_melt(B.fresh(b, rot, ws, us))), M.No(B.cell_asleep(B.fresh(b, rot, ws, us)))):
  match b:
    case B.Smelter{}:
      Empty.absurd(M.Both(M.No(Sp.is_melt(B.fresh(B.Smelter{}, rot, ws, us))), M.No(B.cell_asleep(B.fresh(B.Smelter{}, rot, ws, us)))), M.clash(h))
    case B.Node{}:
      ({==}, {==})
    case B.Conveyor{}:
      Empty.absurd(M.Both(M.No(Sp.is_melt(B.fresh(B.Conveyor{}, rot, ws, us))), M.No(B.cell_asleep(B.fresh(B.Conveyor{}, rot, ws, us)))), M.clash(h))
    case B.Titanium{}:
      Empty.absurd(M.Both(M.No(Sp.is_melt(B.fresh(B.Titanium{}, rot, ws, us))), M.No(B.cell_asleep(B.fresh(B.Titanium{}, rot, ws, us)))), M.clash(h))
    case B.Armored{}:
      Empty.absurd(M.Both(M.No(Sp.is_melt(B.fresh(B.Armored{}, rot, ws, us))), M.No(B.cell_asleep(B.fresh(B.Armored{}, rot, ws, us)))), M.clash(h))
    case B.Plastanium{}:
      Empty.absurd(M.Both(M.No(Sp.is_melt(B.fresh(B.Plastanium{}, rot, ws, us))), M.No(B.cell_asleep(B.fresh(B.Plastanium{}, rot, ws, us)))), M.clash(h))
    case B.Junction{}:
      Empty.absurd(M.Both(M.No(Sp.is_melt(B.fresh(B.Junction{}, rot, ws, us))), M.No(B.cell_asleep(B.fresh(B.Junction{}, rot, ws, us)))), M.clash(h))
    case B.Bridge{}:
      Empty.absurd(M.Both(M.No(Sp.is_melt(B.fresh(B.Bridge{}, rot, ws, us))), M.No(B.cell_asleep(B.fresh(B.Bridge{}, rot, ws, us)))), M.clash(h))
    case B.Phase{}:
      Empty.absurd(M.Both(M.No(Sp.is_melt(B.fresh(B.Phase{}, rot, ws, us))), M.No(B.cell_asleep(B.fresh(B.Phase{}, rot, ws, us)))), M.clash(h))
    case B.Sorter{}:
      flips_quiet(rot)
    case B.Inverted{}:
      flips_quiet(rot)
    case B.Router{}:
      Empty.absurd(M.Both(M.No(Sp.is_melt(B.fresh(B.Router{}, rot, ws, us))), M.No(B.cell_asleep(B.fresh(B.Router{}, rot, ws, us)))), M.clash(h))
    case B.Distributor{}:
      Empty.absurd(M.Both(M.No(Sp.is_melt(B.fresh(B.Distributor{}, rot, ws, us))), M.No(B.cell_asleep(B.fresh(B.Distributor{}, rot, ws, us)))), M.clash(h))
    case B.Overflow{}:
      flips_quiet(rot)
    case B.Underflow{}:
      flips_quiet(rot)
    case B.Unloader{}:
      Empty.absurd(M.Both(M.No(Sp.is_melt(B.fresh(B.Unloader{}, rot, ws, us))), M.No(B.cell_asleep(B.fresh(B.Unloader{}, rot, ws, us)))), M.clash(h))
    case B.Driver{}:
      Empty.absurd(M.Both(M.No(Sp.is_melt(B.fresh(B.Driver{}, rot, ws, us))), M.No(B.cell_asleep(B.fresh(B.Driver{}, rot, ws, us)))), M.clash(h))
    case B.Void{}:
      Empty.absurd(M.Both(M.No(Sp.is_melt(B.fresh(B.Void{}, rot, ws, us))), M.No(B.cell_asleep(B.fresh(B.Void{}, rot, ws, us)))), M.clash(h))

# ---- The spots ----

def stir(x: Sp.Spot) -> Sp.Spot:
  match x:
    case Sp.Melt{fresh, did, out, gg, coal, sand, made, steps, rest}:
      Sp.Melt{True{}, False{}, out, gg, 0n, 0n, 0n, 0n, 39n}
    case Sp.Head{fresh, item, quick, due, hh}:
      Sp.Head{True{}, item, quick, Dr.D0{}, 0n}
    case Sp.Drain{fresh, quick, side, due, s}:
      Sp.Drain{True{}, quick, side, Dr.D0{}, 4n}
    case Sp.Idle{fresh}:
      Sp.Idle{True{}}
    case Sp.Link{fresh, lit, lk, odd, had, far}:
      Sp.Idle{True{}}
    case Sp.Tail{fresh, lit, lk, lr, lh, from}:
      Sp.Idle{True{}}
    case Sp.Rest{}:
      Sp.Rest{}

def starts(ks: +List<Sp.Spot>) -> +List<Sp.Spot>:
  match ks:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      stir(x) <> starts(r)

def stir_kind(x: Sp.Spot) -> {Pl.kind(stir(x)) == Pl.kind(x) : Sp.Spot}:
  match x:
    case Sp.Melt{+fresh, +did, +out, +gg, +coal, +sand, +made, +steps, +rest}:
      {==}
    case Sp.Head{+fresh, +item, +quick, +due, +hh}:
      {==}
    case Sp.Drain{+fresh, +quick, +side, +due, +s}:
      {==}
    case Sp.Idle{+fresh}:
      {==}
    case Sp.Link{+fresh, +lit, +lk, +odd, +had, +far}:
      {==}
    case Sp.Tail{+fresh, +lit, +lk, +lr, +lh, +from}:
      {==}
    case Sp.Rest{}:
      {==}

def starts_kinds(ks: +List<Sp.Spot>) -> {Pl.kinds_of(starts(ks)) == Pl.kinds_of(ks) : +List<Sp.Spot>}:
  match ks:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      %starts_kinds(r) : {Pl.kind(stir(x)) <> Pl.kinds_of(starts(r)) == Pl.kind(x) <> _ : +List<Sp.Spot>}
      %stir_kind(x) : {Pl.kind(stir(x)) <> Pl.kinds_of(starts(r)) == _ <> Pl.kinds_of(starts(r)) : +List<Sp.Spot>}
      {==}

def kind_twice(x: Sp.Spot) -> {Pl.kind(Pl.kind(x)) == Pl.kind(x) : Sp.Spot}:
  match x:
    case Sp.Melt{+fresh, +did, +out, +gg, +coal, +sand, +made, +steps, +rest}:
      {==}
    case Sp.Head{+fresh, +item, +quick, +due, +hh}:
      {==}
    case Sp.Drain{+fresh, +quick, +side, +due, +s}:
      {==}
    case Sp.Idle{+fresh}:
      {==}
    case Sp.Link{+fresh, +lit, +lk, +odd, +had, +far}:
      {==}
    case Sp.Tail{+fresh, +lit, +lk, +lr, +lh, +from}:
      {==}
    case Sp.Rest{}:
      {==}

def kinds_twice(ks: +List<Sp.Spot>) -> {Pl.kinds_of(Pl.kinds_of(ks)) == Pl.kinds_of(ks) : +List<Sp.Spot>}:
  match ks:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      %kinds_twice(r) : {Pl.kind(Pl.kind(x)) <> Pl.kinds_of(Pl.kinds_of(r)) == Pl.kind(x) <> _ : +List<Sp.Spot>}
      %kind_twice(x) : {Pl.kind(Pl.kind(x)) <> Pl.kinds_of(Pl.kinds_of(r)) == _ <> Pl.kinds_of(Pl.kinds_of(r)) : +List<Sp.Spot>}
      {==}

def starts_get(ks: +List<Sp.Spot>, j: Nat, +x: Sp.Spot, +h: {List.get(&2, Sp.Spot, ks, j) == Some{x} : Maybe<&2, Sp.Spot>}) -> {List.get(&2, Sp.Spot, starts(ks), j) == Some{stir(x)} : Maybe<&2, Sp.Spot>}:
  match ks j:
    case Nil{} +i:
      Empty.absurd({List.get(&2, Sp.Spot, starts(Nil{}), i) == Some{stir(x)} : Maybe<&2, Sp.Spot>}, Su.none_no(~Sp.Spot, x, h))
    case Con{+y, +r} 0n:
      %Su.some_is(~Sp.Spot, y, x, h) : {Some{stir(y)} == Some{stir(_)} : Maybe<&2, Sp.Spot>}
      {==}
    case Con{+y, +r} 1n++i:
      starts_get(r, i, x, h)

# ---- What is checked of the block i at the start ----

# bl: the block of the print, b its bare part.
def born_at(+bl: B.Block, +b: B.Part, x: Sp.Spot, +order: +List<Nat>, +i: Nat) -> Bool:
  match x:
    case Sp.Melt{+fresh, +did, +out, +gg, +coal, +sand, +made, +steps, +rest}:
      smelts(bl) && Nat.is_eq(L.count(order, i), 1n)
    case Sp.Head{+fresh, +item, +quick, +due, +hh}:
      belted(bl) && Nat.is_eq(L.count(order, i), 1n)
    case Sp.Drain{+fresh, +quick, +side, +due, +s}:
      belted(bl) && Nat.is_eq(L.count(order, i), 1n)
    case Sp.Idle{+fresh}:
      ((belted(bl) && Sp.is_track(b)) || (dull(bl) && Sp.is_end(b))) && Nat.is_eq(L.count(order, i), 1n)
    case Sp.Link{+fresh, +lit, +lk, +odd, +had, +far}:
      ((belted(bl) && Sp.is_track(b)) || (dull(bl) && Sp.is_end(b))) && Nat.is_eq(L.count(order, i), 1n)
    case Sp.Tail{+fresh, +lit, +lk, +lr, +lh, +from}:
      ((belted(bl) && Sp.is_track(b)) || (dull(bl) && Sp.is_end(b))) && Nat.is_eq(L.count(order, i), 1n)
    case Sp.Rest{}:
      quiet(bl) && Nat.is_eq(L.count(order, i), 0n)

def born(tl: +List<B.Tile>, bs: +List<B.Part>, ks: +List<Sp.Spot>, +order: +List<Nat>, +i: Nat) -> Bool:
  match tl bs ks:
    case Con{+q, +qr} Con{+b, +br} Con{+k, +kr}:
      born_at(B.block_of(q), b, k, order, i) && born(qr, br, kr, order, 1n+i)
    case Nil{} Nil{} Nil{}:
      True{}
    case _ _ _:
      False{}

# ---- One block ----

def oven_new(b: B.Part, +t: M.Timing, +zs: +List<B.Way>, +h: M.Yes(Pl.is_run(b))) -> {Ds.dress(b, t, zs) == Sp.oven_part(t, Ds.dress(b, t, zs)) : B.Part}:
  match b t:
    case B.Track{+y0, +y1, +y2, +y3, +y4} M.Float{}:
      Empty.absurd({Ds.dress(B.Track{y0, y1, y2, y3, y4}, M.Float{}, zs) == Sp.oven_part(M.Float{}, Ds.dress(B.Track{y0, y1, y2, y3, y4}, M.Float{}, zs)) : B.Part}, M.clash(h))
    case B.Track{+y0, +y1, +y2, +y3, +y4} M.Nominal{}:
      Empty.absurd({Ds.dress(B.Track{y0, y1, y2, y3, y4}, M.Nominal{}, zs) == Sp.oven_part(M.Nominal{}, Ds.dress(B.Track{y0, y1, y2, y3, y4}, M.Nominal{}, zs)) : B.Part}, M.clash(h))
    case B.Oven{True{}, +y1, +y2, +y3} M.Float{}:
      {==}
    case B.Oven{False{}, +y1, +y2, +y3} M.Float{}:
      Empty.absurd({Ds.dress(B.Oven{False{}, y1, y2, y3}, M.Float{}, zs) == Sp.oven_part(M.Float{}, Ds.dress(B.Oven{False{}, y1, y2, y3}, M.Float{}, zs)) : B.Part}, M.clash(h))
    case B.Oven{True{}, +y1, +y2, +y3} M.Nominal{}:
      {==}
    case B.Oven{False{}, +y1, +y2, +y3} M.Nominal{}:
      Empty.absurd({Ds.dress(B.Oven{False{}, y1, y2, y3}, M.Nominal{}, zs) == Sp.oven_part(M.Nominal{}, Ds.dress(B.Oven{False{}, y1, y2, y3}, M.Nominal{}, zs)) : B.Part}, M.clash(h))
    case B.Hub{+y0} M.Float{}:
      Empty.absurd({Ds.dress(B.Hub{y0}, M.Float{}, zs) == Sp.oven_part(M.Float{}, Ds.dress(B.Hub{y0}, M.Float{}, zs)) : B.Part}, M.clash(h))
    case B.Hub{+y0} M.Nominal{}:
      Empty.absurd({Ds.dress(B.Hub{y0}, M.Nominal{}, zs) == Sp.oven_part(M.Nominal{}, Ds.dress(B.Hub{y0}, M.Nominal{}, zs)) : B.Part}, M.clash(h))
    case B.Cross{+y0} M.Float{}:
      Empty.absurd({Ds.dress(B.Cross{y0}, M.Float{}, zs) == Sp.oven_part(M.Float{}, Ds.dress(B.Cross{y0}, M.Float{}, zs)) : B.Part}, M.clash(h))
    case B.Cross{+y0} M.Nominal{}:
      Empty.absurd({Ds.dress(B.Cross{y0}, M.Nominal{}, zs) == Sp.oven_part(M.Nominal{}, Ds.dress(B.Cross{y0}, M.Nominal{}, zs)) : B.Part}, M.clash(h))
    case B.Span{+y0, +y1, +y2, +y3, +y4} M.Float{}:
      Empty.absurd({Ds.dress(B.Span{y0, y1, y2, y3, y4}, M.Float{}, zs) == Sp.oven_part(M.Float{}, Ds.dress(B.Span{y0, y1, y2, y3, y4}, M.Float{}, zs)) : B.Part}, M.clash(h))
    case B.Span{+y0, +y1, +y2, +y3, +y4} M.Nominal{}:
      Empty.absurd({Ds.dress(B.Span{y0, y1, y2, y3, y4}, M.Nominal{}, zs) == Sp.oven_part(M.Nominal{}, Ds.dress(B.Span{y0, y1, y2, y3, y4}, M.Nominal{}, zs)) : B.Part}, M.clash(h))
    case B.Gate{+y0, +y1, +y2} M.Float{}:
      Empty.absurd({Ds.dress(B.Gate{y0, y1, y2}, M.Float{}, zs) == Sp.oven_part(M.Float{}, Ds.dress(B.Gate{y0, y1, y2}, M.Float{}, zs)) : B.Part}, M.clash(h))
    case B.Gate{+y0, +y1, +y2} M.Nominal{}:
      Empty.absurd({Ds.dress(B.Gate{y0, y1, y2}, M.Nominal{}, zs) == Sp.oven_part(M.Nominal{}, Ds.dress(B.Gate{y0, y1, y2}, M.Nominal{}, zs)) : B.Part}, M.clash(h))
    case B.Lifter{+y0, +y1, +y2} M.Float{}:
      Empty.absurd({Ds.dress(B.Lifter{y0, y1, y2}, M.Float{}, zs) == Sp.oven_part(M.Float{}, Ds.dress(B.Lifter{y0, y1, y2}, M.Float{}, zs)) : B.Part}, M.clash(h))
    case B.Lifter{+y0, +y1, +y2} M.Nominal{}:
      Empty.absurd({Ds.dress(B.Lifter{y0, y1, y2}, M.Nominal{}, zs) == Sp.oven_part(M.Nominal{}, Ds.dress(B.Lifter{y0, y1, y2}, M.Nominal{}, zs)) : B.Part}, M.clash(h))
    case B.Stack{+y0, +y1, +y2} M.Float{}:
      Empty.absurd({Ds.dress(B.Stack{y0, y1, y2}, M.Float{}, zs) == Sp.oven_part(M.Float{}, Ds.dress(B.Stack{y0, y1, y2}, M.Float{}, zs)) : B.Part}, M.clash(h))
    case B.Stack{+y0, +y1, +y2} M.Nominal{}:
      Empty.absurd({Ds.dress(B.Stack{y0, y1, y2}, M.Nominal{}, zs) == Sp.oven_part(M.Nominal{}, Ds.dress(B.Stack{y0, y1, y2}, M.Nominal{}, zs)) : B.Part}, M.clash(h))
    case B.Sink{} M.Float{}:
      Empty.absurd({Ds.dress(B.Sink{}, M.Float{}, zs) == Sp.oven_part(M.Float{}, Ds.dress(B.Sink{}, M.Float{}, zs)) : B.Part}, M.clash(h))
    case B.Sink{} M.Nominal{}:
      Empty.absurd({Ds.dress(B.Sink{}, M.Nominal{}, zs) == Sp.oven_part(M.Nominal{}, Ds.dress(B.Sink{}, M.Nominal{}, zs)) : B.Part}, M.clash(h))
    case B.Fixed{} M.Float{}:
      Empty.absurd({Ds.dress(B.Fixed{}, M.Float{}, zs) == Sp.oven_part(M.Float{}, Ds.dress(B.Fixed{}, M.Float{}, zs)) : B.Part}, M.clash(h))
    case B.Fixed{} M.Nominal{}:
      Empty.absurd({Ds.dress(B.Fixed{}, M.Nominal{}, zs) == Sp.oven_part(M.Nominal{}, Ds.dress(B.Fixed{}, M.Nominal{}, zs)) : B.Part}, M.clash(h))

def aligned_no(a: Bool, +s: U32, +v: Bool, +rot: Game.Rot, +fr: Maybe<&2, Nat>, +quick: Bool, +hs: M.Yes(U32.is_eq(s, Sp.speed(quick))), +h: M.Yes(Bool.not(a))) -> {B.Track{s, v, rot, fr, a} == B.Track{Sp.speed(quick), v, rot, fr, False{}} : B.Part}:
  match a:
    case True{}:
      Empty.absurd({B.Track{s, v, rot, fr, True{}} == B.Track{Sp.speed(quick), v, rot, fr, False{}} : B.Part}, M.clash(h))
    case False{}:
      Equal.cong(U32, B.Part, z => B.Track{z, v, rot, fr, False{}}, s, Sp.speed(quick), M.u32_sound(s, Sp.speed(quick), hs))

def belt_dress(b: B.Part, +t: M.Timing, +zs: +List<B.Way>, +quick: Bool, +h: M.Yes(Pl.is_belt(b, quick))) -> {Ds.dress(b, t, zs) == Sp.belt_part(quick, Ds.dress(b, t, zs)) : B.Part}:
  match b:
    case B.Track{+y0, +y1, +y2, +y3, +y4}:
      aligned_no(y4, y0, y1, y2, y3, quick, M.left(U32.is_eq(y0, Sp.speed(quick)), Bool.not(y4), h), M.right(U32.is_eq(y0, Sp.speed(quick)), Bool.not(y4), h))
    case B.Oven{+y0, +y1, +y2, +y3}:
      Empty.absurd({Ds.dress(B.Oven{y0, y1, y2, y3}, t, zs) == Sp.belt_part(quick, Ds.dress(B.Oven{y0, y1, y2, y3}, t, zs)) : B.Part}, M.clash(h))
    case B.Hub{+y0}:
      Empty.absurd({Ds.dress(B.Hub{y0}, t, zs) == Sp.belt_part(quick, Ds.dress(B.Hub{y0}, t, zs)) : B.Part}, M.clash(h))
    case B.Cross{+y0}:
      Empty.absurd({Ds.dress(B.Cross{y0}, t, zs) == Sp.belt_part(quick, Ds.dress(B.Cross{y0}, t, zs)) : B.Part}, M.clash(h))
    case B.Span{+y0, +y1, +y2, +y3, +y4}:
      Empty.absurd({Ds.dress(B.Span{y0, y1, y2, y3, y4}, t, zs) == Sp.belt_part(quick, Ds.dress(B.Span{y0, y1, y2, y3, y4}, t, zs)) : B.Part}, M.clash(h))
    case B.Gate{+y0, +y1, +y2}:
      Empty.absurd({Ds.dress(B.Gate{y0, y1, y2}, t, zs) == Sp.belt_part(quick, Ds.dress(B.Gate{y0, y1, y2}, t, zs)) : B.Part}, M.clash(h))
    case B.Lifter{+y0, +y1, +y2}:
      Empty.absurd({Ds.dress(B.Lifter{y0, y1, y2}, t, zs) == Sp.belt_part(quick, Ds.dress(B.Lifter{y0, y1, y2}, t, zs)) : B.Part}, M.clash(h))
    case B.Stack{+y0, +y1, +y2}:
      Empty.absurd({Ds.dress(B.Stack{y0, y1, y2}, t, zs) == Sp.belt_part(quick, Ds.dress(B.Stack{y0, y1, y2}, t, zs)) : B.Part}, M.clash(h))
    case B.Sink{}:
      Empty.absurd({Ds.dress(B.Sink{}, t, zs) == Sp.belt_part(quick, Ds.dress(B.Sink{}, t, zs)) : B.Part}, M.clash(h))
    case B.Fixed{}:
      Empty.absurd({Ds.dress(B.Fixed{}, t, zs) == Sp.belt_part(quick, Ds.dress(B.Fixed{}, t, zs)) : B.Part}, M.clash(h))

def dress_track(b: B.Part, +t: M.Timing, +zs: +List<B.Way>, +h: M.Yes(Sp.is_track(b))) -> M.Yes(Sp.is_track(Ds.dress(b, t, zs))):
  match b:
    case B.Track{+y0, +y1, +y2, +y3, +y4}:
      {==}
    case B.Oven{+y0, +y1, +y2, +y3}:
      Empty.absurd(M.Yes(Sp.is_track(Ds.dress(B.Oven{y0, y1, y2, y3}, t, zs))), M.clash(h))
    case B.Hub{+y0}:
      Empty.absurd(M.Yes(Sp.is_track(Ds.dress(B.Hub{y0}, t, zs))), M.clash(h))
    case B.Cross{+y0}:
      Empty.absurd(M.Yes(Sp.is_track(Ds.dress(B.Cross{y0}, t, zs))), M.clash(h))
    case B.Span{+y0, +y1, +y2, +y3, +y4}:
      Empty.absurd(M.Yes(Sp.is_track(Ds.dress(B.Span{y0, y1, y2, y3, y4}, t, zs))), M.clash(h))
    case B.Gate{+y0, +y1, +y2}:
      Empty.absurd(M.Yes(Sp.is_track(Ds.dress(B.Gate{y0, y1, y2}, t, zs))), M.clash(h))
    case B.Lifter{+y0, +y1, +y2}:
      Empty.absurd(M.Yes(Sp.is_track(Ds.dress(B.Lifter{y0, y1, y2}, t, zs))), M.clash(h))
    case B.Stack{+y0, +y1, +y2}:
      Empty.absurd(M.Yes(Sp.is_track(Ds.dress(B.Stack{y0, y1, y2}, t, zs))), M.clash(h))
    case B.Sink{}:
      Empty.absurd(M.Yes(Sp.is_track(Ds.dress(B.Sink{}, t, zs))), M.clash(h))
    case B.Fixed{}:
      Empty.absurd(M.Yes(Sp.is_track(Ds.dress(B.Fixed{}, t, zs))), M.clash(h))

def dress_end(b: B.Part, +t: M.Timing, +zs: +List<B.Way>, +h: M.Yes(Sp.is_end(b))) -> M.Yes(Sp.is_end(Ds.dress(b, t, zs))):
  match b:
    case B.Track{+y0, +y1, +y2, +y3, +y4}:
      Empty.absurd(M.Yes(Sp.is_end(Ds.dress(B.Track{y0, y1, y2, y3, y4}, t, zs))), M.clash(h))
    case B.Oven{+y0, +y1, +y2, +y3}:
      Empty.absurd(M.Yes(Sp.is_end(Ds.dress(B.Oven{y0, y1, y2, y3}, t, zs))), M.clash(h))
    case B.Hub{+y0}:
      Empty.absurd(M.Yes(Sp.is_end(Ds.dress(B.Hub{y0}, t, zs))), M.clash(h))
    case B.Cross{+y0}:
      Empty.absurd(M.Yes(Sp.is_end(Ds.dress(B.Cross{y0}, t, zs))), M.clash(h))
    case B.Span{+y0, +y1, +y2, +y3, +y4}:
      Empty.absurd(M.Yes(Sp.is_end(Ds.dress(B.Span{y0, y1, y2, y3, y4}, t, zs))), M.clash(h))
    case B.Gate{+y0, +y1, +y2}:
      Empty.absurd(M.Yes(Sp.is_end(Ds.dress(B.Gate{y0, y1, y2}, t, zs))), M.clash(h))
    case B.Lifter{+y0, +y1, +y2}:
      Empty.absurd(M.Yes(Sp.is_end(Ds.dress(B.Lifter{y0, y1, y2}, t, zs))), M.clash(h))
    case B.Stack{+y0, +y1, +y2}:
      Empty.absurd(M.Yes(Sp.is_end(Ds.dress(B.Stack{y0, y1, y2}, t, zs))), M.clash(h))
    case B.Sink{}:
      {==}
    case B.Fixed{}:
      {==}

def craft_new(t: M.Timing) -> Cr.Craft(t, 39n, 0):
  match t:
    case M.Float{}:
      ({==}, {==})
    case M.Nominal{}:
      ({==}, {==})

def split_or(a: Bool, b: Bool, h: M.Yes(a || b)) -> M.Yes(a) | M.Yes(b):
  match a:
    case True{}:
      Inl{{==}}
    case False{}:
      Inr{h}

def calm_new(+owed: Nat, +q: Nat, +z: Nat) -> Li.Calm(0n, owed, q, z, 0n, 0n):
  A.zero_le(Nat.add(Nat.mul(5n, q), 0n))

def due_once(+order: +List<Nat>, +i: Nat, +n: Nat, +h: M.Yes(Nat.is_eq(L.count(order, i), n))) -> {L.count(order, i) == n : Nat}:
  A.eq_of_is_eq(L.count(order, i), n, h)

def lazy_new(+bl: B.Block, +b: B.Part, +rot: Game.Rot, +ws: +List<B.Way>, +us: +List<Nat>, +t: M.Timing, +zs: +List<B.Way>, h: M.Yes(belted(bl) && Sp.is_track(b)) | M.Yes(dull(bl) && Sp.is_end(b))) -> Sp.Lazy(Ds.dress(b, t, zs), B.fresh(bl, rot, ws, us)):
  match h:
    case Inl{+x}:
      %Equal.sym(B.Cell, B.fresh(bl, rot, ws, us), B.Belt{M.Empty{}, M.one(), 0n}, belt_new(bl, rot, ws, us, M.left(belted(bl), Sp.is_track(b), x))) : Sp.Lazy(Ds.dress(b, t, zs), _)
      Inl{(dress_track(b, t, zs, M.right(belted(bl), Sp.is_track(b), x)), {==})}
    case Inr{+x}:
      %Equal.sym(B.Cell, B.fresh(bl, rot, ws, us), B.Still{}, dull_new(bl, rot, ws, us, M.left(dull(bl), Sp.is_end(b), x))) : Sp.Lazy(Ds.dress(b, t, zs), _)
      Inr{(dress_end(b, t, zs, M.right(dull(bl), Sp.is_end(b), x)), {==})}

def belt_q(+q: B.Part, +b: B.Part, +t: M.Timing, +zs: +List<B.Way>, +quick: Bool, +hq: {q == Ds.dress(b, t, zs) : B.Part}, +h: M.Yes(Pl.is_belt(b, quick))) -> {q == Sp.belt_part(quick, q) : B.Part}:
  %Equal.sym(B.Part, q, Ds.dress(b, t, zs), hq) : {_ == Sp.belt_part(quick, _) : B.Part}
  belt_dress(b, t, zs, quick, h)

def oven_q(+q: B.Part, +b: B.Part, +t: M.Timing, +zs: +List<B.Way>, +hq: {q == Ds.dress(b, t, zs) : B.Part}, +h: M.Yes(Pl.is_run(b))) -> {q == Sp.oven_part(t, q) : B.Part}:
  %Equal.sym(B.Part, q, Ds.dress(b, t, zs), hq) : {_ == Sp.oven_part(t, _) : B.Part}
  oven_new(b, t, zs, h)

def lazy_calm(+p: B.Part, +c: B.Cell, +hn: {Sp.nap_of(c) == 0n : Nat}, h: Sp.Lazy(p, c)) -> M.Both(M.No(Sp.is_melt(c)), M.No(B.cell_asleep(c))):
  match h:
    case Inl{x}:
      (a, e) = x
      %Equal.sym(B.Cell, c, B.Belt{M.Empty{}, M.one(), Sp.nap_of(c)}, e) : M.Both(M.No(Sp.is_melt(_)), M.No(B.cell_asleep(_)))
      %Equal.sym(Nat, Sp.nap_of(c), 0n, hn) : M.Both(M.No(Sp.is_melt(B.Belt{M.Empty{}, M.one(), _})), M.No(B.cell_asleep(B.Belt{M.Empty{}, M.one(), _})))
      ({==}, {==})
    case Inr{x}:
      (a, e) = x
      %Equal.sym(B.Cell, c, B.Still{}, e) : M.Both(M.No(Sp.is_melt(_)), M.No(B.cell_asleep(_)))
      ({==}, {==})

def flips_nap(rot: Game.Rot) -> {Sp.nap_of(B.flips_of(rot)) == 0n : Nat}:
  match rot:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def fresh_nap(b: B.Block, +rot: Game.Rot, +ws: +List<B.Way>, +us: +List<Nat>) -> {Sp.nap_of(B.fresh(b, rot, ws, us)) == 0n : Nat}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      flips_nap(rot)
    case B.Inverted{}:
      flips_nap(rot)
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      flips_nap(rot)
    case B.Underflow{}:
      flips_nap(rot)
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def idle_new(+q: B.Part, +c: B.Cell, +i: Nat, +order: +List<Nat>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +lz: Sp.Lazy(q, c), +e: {L.count(order, i) == 1n : Nat}, h: M.Both(M.No(Sp.is_melt(c)), M.No(B.cell_asleep(c)))) -> M.Both(Sp.Fit(Sp.Rule{ts, o, g, vq, vs, m, owed, 1n, Sp.Free{}}, q, Sp.Idle{True{}}, c, c), Sp.Queue(i, Sp.Idle{True{}}, c, order, Nil{})):
  (a, b) = h
  ((a, lz), (e, ({==}, b)))

def rest_new(+q: B.Part, +c: B.Cell, +i: Nat, +order: +List<Nat>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +e: {L.count(order, i) == 0n : Nat}, h: M.Both(M.No(Sp.is_melt(c)), M.No(B.cell_asleep(c)))) -> M.Both(Sp.Fit(Sp.Rule{ts, o, g, vq, vs, m, owed, 1n, Sp.Free{}}, q, Sp.Rest{}, c, c), Sp.Queue(i, Sp.Rest{}, c, order, Nil{})):
  (+a, b) = h
  ((a, (a, b)), (e, ({==}, {==})))

# The block i, awake at the start, fits its spot and is due once.
def one_new(x: Sp.Spot, +p: Pl.Plan, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +i: Nat, +bl: B.Block, +rot: Game.Rot, +ws: +List<B.Way>, +us: +List<Nat>, +q: B.Part, +b: B.Part, +w: Pl.Ways, +zs: +List<B.Way>, +order: +List<Nat>, +hq: {q == Ds.dress(b, ts, zs) : B.Part}, +hf: M.Yes(Si.fit_at(p, i, b, w, x)), +hb: M.Yes(born_at(bl, b, x, order, i))) -> M.Both(Sp.Fit(Sp.Rule{ts, o, g, vq, vs, m, owed, 1n, Sp.Free{}}, q, stir(x), B.fresh(bl, rot, ws, us), B.fresh(bl, rot, ws, us)), Sp.Queue(i, stir(x), B.fresh(bl, rot, ws, us), order, Nil{})):
  match x:
    case Sp.Melt{+fresh, +did, +out, +gg, +coal, +sand, +made, +steps, +rest}:
      %Equal.sym(B.Cell, B.fresh(bl, rot, ws, us), B.Smelt{0n, 0n, 0n, 0, 0n}, melt_new(bl, rot, ws, us, M.left(smelts(bl), Nat.is_eq(L.count(order, i), 1n), hb))) : M.Both(Sp.Fit(Sp.Rule{ts, o, g, vq, vs, m, owed, 1n, Sp.Free{}}, q, Sp.Melt{True{}, False{}, out, gg, 0n, 0n, 0n, 0n, 39n}, _, _), Sp.Queue(i, Sp.Melt{True{}, False{}, out, gg, 0n, 0n, 0n, 0n, 39n}, _, order, Nil{}))
      ((oven_q(q, b, ts, zs, hq, M.left(Pl.is_run(b), Pl.is_drain(List.get(&2, Sp.Spot, Pl.p_kinds(p), out)) && (B.has_nat(Pl.p_outs(p), out) && (Nat.is_le(1n, gg) && (Pl.all_ways(Ds.ways_in(w), Pl.Drops{out, gg, Pl.quick_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out)), Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, Pl.p_bare(p), i) && (Pl.some_way(Ds.ways_in(w), Pl.Opens{out, Pl.side_at(List.get(&2, Sp.Spot, Pl.p_kinds(p), out))}, Pl.p_bare(p), i))))), hf)), ({==}, (({==}, {==}), (craft_new(ts), ({==}, (({==}, {==}), {==})))))), (due_once(order, i, 1n, M.right(smelts(bl), Nat.is_eq(L.count(order, i), 1n), hb)), ({==}, {==})))
    case Sp.Head{+fresh, +item, +quick, +due, +hh}:
      %Equal.sym(B.Cell, B.fresh(bl, rot, ws, us), B.Belt{M.Empty{}, M.one(), 0n}, belt_new(bl, rot, ws, us, M.left(belted(bl), Nat.is_eq(L.count(order, i), 1n), hb))) : M.Both(Sp.Fit(Sp.Rule{ts, o, g, vq, vs, m, owed, 1n, Sp.Free{}}, q, Sp.Head{True{}, item, quick, Dr.D0{}, 0n}, _, _), Sp.Queue(i, Sp.Head{True{}, item, quick, Dr.D0{}, 0n}, _, order, Nil{}))
      ((({==}, Unit{}), (Dz.empty_runs(Sp.Rule{ts, o, g, vq, vs, m, owed, 1n, Sp.Free{}}, item, quick, q, M.Empty{}, M.one(), 0n, belt_q(q, b, ts, zs, quick, hq, M.left(Pl.is_belt(b, quick), Co.solid(item) && (Pl.line_ok(Pl.p_k(p), item, quick) && (Pl.every(Pl.Melts{Pl.p_kinds(p), item}, D.ends(Pl.p_bare(p), Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), item)) && (Pl.reaches(Pl.p_kinds(p), 0n, D.ends(Pl.p_bare(p), Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), item))))), hf)), {==}, Unit{}), calm_new(owed, Nat.mul(m, Sp.worth(item)), Sp.room(quick, False{})))), (due_once(order, i, 1n, M.right(belted(bl), Nat.is_eq(L.count(order, i), 1n), hb)), ({==}, {==})))
    case Sp.Drain{+fresh, +quick, +side, +due, +s}:
      %Equal.sym(B.Cell, B.fresh(bl, rot, ws, us), B.Belt{M.Empty{}, M.one(), 0n}, belt_new(bl, rot, ws, us, M.left(belted(bl), Nat.is_eq(L.count(order, i), 1n), hb))) : M.Both(Sp.Fit(Sp.Rule{ts, o, g, vq, vs, m, owed, 1n, Sp.Free{}}, q, Sp.Drain{True{}, quick, side, Dr.D0{}, 4n}, _, _), Sp.Queue(i, Sp.Drain{True{}, quick, side, Dr.D0{}, 4n}, _, order, Nil{}))
      (({==}, (Dz.empty_runs(Sp.Rule{ts, o, g, vq, vs, m, owed, 1n, Sp.Free{}}, M.Silicon{}, quick, q, M.Empty{}, M.one(), 0n, belt_q(q, b, ts, zs, quick, hq, M.left(Pl.is_belt(b, quick), Pl.is_con(D.ends(Pl.p_bare(p), Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), M.Silicon{})) && (Pl.every(Pl.Sells{}, D.ends(Pl.p_bare(p), Sp.front_of(b), Sp.rot_of(b), Pl.on_belt(i), M.Silicon{}))), hf)), {==}, Unit{}), (A.le_add_l(Nat.add(Sp.room(quick, side), 4n), 1n), {==}))), (due_once(order, i, 1n, M.right(belted(bl), Nat.is_eq(L.count(order, i), 1n), hb)), ({==}, {==})))
    case Sp.Idle{+fresh}:
      +lz = {(%Equal.sym(B.Part, q, Ds.dress(b, ts, zs), hq) : Sp.Lazy(_, B.fresh(bl, rot, ws, us))
        lazy_new(bl, b, rot, ws, us, ts, zs, split_or((belted(bl) && Sp.is_track(b)), (dull(bl) && Sp.is_end(b)), M.left(((belted(bl) && Sp.is_track(b)) || (dull(bl) && Sp.is_end(b))), Nat.is_eq(L.count(order, i), 1n), hb)))) : Sp.Lazy(q, B.fresh(bl, rot, ws, us))}
      idle_new(q, B.fresh(bl, rot, ws, us), i, order, ts, o, g, vq, vs, m, owed, lz, due_once(order, i, 1n, M.right(((belted(bl) && Sp.is_track(b)) || (dull(bl) && Sp.is_end(b))), Nat.is_eq(L.count(order, i), 1n), hb)), lazy_calm(q, B.fresh(bl, rot, ws, us), fresh_nap(bl, rot, ws, us), lz))
    case Sp.Link{+fresh, +lit, +lk, +odd, +had, +far}:
      +lz = {(%Equal.sym(B.Part, q, Ds.dress(b, ts, zs), hq) : Sp.Lazy(_, B.fresh(bl, rot, ws, us))
        lazy_new(bl, b, rot, ws, us, ts, zs, split_or((belted(bl) && Sp.is_track(b)), (dull(bl) && Sp.is_end(b)), M.left(((belted(bl) && Sp.is_track(b)) || (dull(bl) && Sp.is_end(b))), Nat.is_eq(L.count(order, i), 1n), hb)))) : Sp.Lazy(q, B.fresh(bl, rot, ws, us))}
      idle_new(q, B.fresh(bl, rot, ws, us), i, order, ts, o, g, vq, vs, m, owed, lz, due_once(order, i, 1n, M.right(((belted(bl) && Sp.is_track(b)) || (dull(bl) && Sp.is_end(b))), Nat.is_eq(L.count(order, i), 1n), hb)), lazy_calm(q, B.fresh(bl, rot, ws, us), fresh_nap(bl, rot, ws, us), lz))
    case Sp.Tail{+fresh, +lit, +lk, +lr, +lh, +from}:
      +lz = {(%Equal.sym(B.Part, q, Ds.dress(b, ts, zs), hq) : Sp.Lazy(_, B.fresh(bl, rot, ws, us))
        lazy_new(bl, b, rot, ws, us, ts, zs, split_or((belted(bl) && Sp.is_track(b)), (dull(bl) && Sp.is_end(b)), M.left(((belted(bl) && Sp.is_track(b)) || (dull(bl) && Sp.is_end(b))), Nat.is_eq(L.count(order, i), 1n), hb)))) : Sp.Lazy(q, B.fresh(bl, rot, ws, us))}
      idle_new(q, B.fresh(bl, rot, ws, us), i, order, ts, o, g, vq, vs, m, owed, lz, due_once(order, i, 1n, M.right(((belted(bl) && Sp.is_track(b)) || (dull(bl) && Sp.is_end(b))), Nat.is_eq(L.count(order, i), 1n), hb)), lazy_calm(q, B.fresh(bl, rot, ws, us), fresh_nap(bl, rot, ws, us), lz))
    case Sp.Rest{}:
      rest_new(q, B.fresh(bl, rot, ws, us), i, order, ts, o, g, vq, vs, m, owed, due_once(order, i, 0n, M.right(quiet(bl), Nat.is_eq(L.count(order, i), 0n), hb)), quiet_new(bl, rot, ws, us, M.left(quiet(bl), Nat.is_eq(L.count(order, i), 0n), hb)))

def one_worn(+x: Sp.Spot, +p: Pl.Plan, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +i: Nat, +bl: B.Block, +rot: Game.Rot, +ws: +List<B.Way>, +us: +List<Nat>, +q: B.Part, +b: B.Part, +w: Pl.Ways, +order: +List<Nat>, +hf: M.Yes(Si.fit_at(p, i, b, w, x)), +hb: M.Yes(born_at(bl, b, x, order, i)), hq: Ds.Worn(ts, q, b, w)) -> M.Both(Sp.Fit(Sp.Rule{ts, o, g, vq, vs, m, owed, 1n, Sp.Free{}}, q, stir(x), B.fresh(bl, rot, ws, us), B.fresh(bl, rot, ws, us)), Sp.Queue(i, stir(x), B.fresh(bl, rot, ws, us), order, Nil{})):
  (+cs, +e) = hq
  one_new(x, p, ts, o, g, vq, vs, m, owed, i, bl, rot, ws, us, q, b, w, B.permute(cs, Ds.ways_in(w)), order, e, hf, hb)

def one_hyp(+x: Sp.Spot, +p: Pl.Plan, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +i: Nat, +bl: B.Block, +rot: Game.Rot, +ws: +List<B.Way>, +us: +List<Nat>, +q: B.Part, +b: B.Part, +w: Pl.Ways, +order: +List<Nat>, +hf: M.Yes(Si.fit_at(p, i, b, w, x)), +hb: M.Yes(born_at(bl, b, x, order, i)), hx: M.Both(Ds.Worn(ts, q, b, w), {D.bare(q) == b : B.Part})) -> M.Both(Sp.Fit(Sp.Rule{ts, o, g, vq, vs, m, owed, 1n, Sp.Free{}}, q, stir(x), B.fresh(bl, rot, ws, us), B.fresh(bl, rot, ws, us)), Sp.Queue(i, stir(x), B.fresh(bl, rot, ws, us), order, Nil{})):
  (hq, e) = hx
  one_worn(x, p, ts, o, g, vq, vs, m, owed, i, bl, rot, ws, us, q, b, w, order, hf, hb, hq)

law good_new:
  for tl: +List<B.Tile>
  for ps: +List<B.Part>
  for bs: +List<B.Part>
  for ns: +List<Pl.Ways>
  for ks: +List<Sp.Spot>
  for +p: Pl.Plan
  for +ts: M.Timing
  for +o: U32
  for +g: U32
  for +vq: Nat
  for +vs: Nat
  for +m: Nat
  for +owed: Nat
  for +i: Nat
  for +places: +List<B.Tile>
  for +orders: +List<B.Row>
  for +used: +List<B.Row>
  for +order: +List<Nat>
  for hd: Ds.Dressed(ts, ps, bs, ns)
  for +hf: M.Yes(Si.fits(p, bs, ns, ks, i))
  for +hb: M.Yes(born(tl, bs, ks, order, i))
  Sp.Good(ps, starts(ks), B.cells(tl, i, places, orders, used), B.cells(tl, i, places, orders, used), Sp.Rule{ts, o, g, vq, vs, m, owed, 1n, Sp.Free{}}, order, Nil{}, i)

def good_new(tl, ps, bs, ns, ks, p, ts, o, g, vq, vs, m, owed, i, places, orders, used, order, hd, hf, hb):
  match tl ps bs ns ks:
    case Con{+a, +ar} Con{+q, +qr} Con{+b, +br} Con{+w, +wr} Con{+k, +kr}:
      (hx, hy) = hd
      (one_hyp(k, p, ts, o, g, vq, vs, m, owed, i, B.block_of(a), B.rot_of(a), B.permute(B.row_at(orders, i), B.near(places, 0n, a)), B.row_at(used, i), q, b, w, order, M.left(Si.fit_at(p, i, b, w, k), Si.fits(p, br, wr, kr, 1n+i), hf), M.left(born_at(B.block_of(a), b, k, order, i), born(ar, br, kr, order, 1n+i), hb), hx),
        good_new(ar, qr, br, wr, kr, p, ts, o, g, vq, vs, m, owed, 1n+i, places, orders, used, order, hy, M.right(Si.fit_at(p, i, b, w, k), Si.fits(p, br, wr, kr, 1n+i), hf), M.right(born_at(B.block_of(a), b, k, order, i), born(ar, br, kr, order, 1n+i), hb)))
    case Con{+a, +ar} Con{+q, +qr} Con{+b, +br} Con{+w, +wr} Nil{}:
      Empty.absurd(Sp.Good(q <> qr, starts(Nil{}), B.cells(a <> ar, i, places, orders, used), B.cells(a <> ar, i, places, orders, used), Sp.Rule{ts, o, g, vq, vs, m, owed, 1n, Sp.Free{}}, order, Nil{}, i), M.clash(hf))
    case Con{+a, +ar} Con{+q, +qr} Con{+b, +br} Nil{} Con{+k, +kr}:
      Empty.absurd(Sp.Good(q <> qr, starts(k <> kr), B.cells(a <> ar, i, places, orders, used), B.cells(a <> ar, i, places, orders, used), Sp.Rule{ts, o, g, vq, vs, m, owed, 1n, Sp.Free{}}, order, Nil{}, i), hd)
    case Con{+a, +ar} Con{+q, +qr} Con{+b, +br} Nil{} Nil{}:
      Empty.absurd(Sp.Good(q <> qr, starts(Nil{}), B.cells(a <> ar, i, places, orders, used), B.cells(a <> ar, i, places, orders, used), Sp.Rule{ts, o, g, vq, vs, m, owed, 1n, Sp.Free{}}, order, Nil{}, i), hd)
    case Con{+a, +ar} Con{+q, +qr} Nil{} Con{+w, +wr} Con{+k, +kr}:
      Empty.absurd(Sp.Good(q <> qr, starts(k <> kr), B.cells(a <> ar, i, places, orders, used), B.cells(a <> ar, i, places, orders, used), Sp.Rule{ts, o, g, vq, vs, m, owed, 1n, Sp.Free{}}, order, Nil{}, i), hd)
    case Con{+a, +ar} Con{+q, +qr} Nil{} Con{+w, +wr} Nil{}:
      Empty.absurd(Sp.Good(q <> qr, starts(Nil{}), B.cells(a <> ar, i, places, orders, used), B.cells(a <> ar, i, places, orders, used), Sp.Rule{ts, o, g, vq, vs, m, owed, 1n, Sp.Free{}}, order, Nil{}, i), hd)
    case Con{+a, +ar} Con{+q, +qr} Nil{} Nil{} Con{+k, +kr}:
      Empty.absurd(Sp.Good(q <> qr, starts(k <> kr), B.cells(a <> ar, i, places, orders, used), B.cells(a <> ar, i, places, orders, used), Sp.Rule{ts, o, g, vq, vs, m, owed, 1n, Sp.Free{}}, order, Nil{}, i), hd)
    case Con{+a, +ar} Con{+q, +qr} Nil{} Nil{} Nil{}:
      Empty.absurd(Sp.Good(q <> qr, starts(Nil{}), B.cells(a <> ar, i, places, orders, used), B.cells(a <> ar, i, places, orders, used), Sp.Rule{ts, o, g, vq, vs, m, owed, 1n, Sp.Free{}}, order, Nil{}, i), hd)
    case Con{+a, +ar} Nil{} Con{+b, +br} Con{+w, +wr} Con{+k, +kr}:
      Empty.absurd(Sp.Good(Nil{}, starts(k <> kr), B.cells(a <> ar, i, places, orders, used), B.cells(a <> ar, i, places, orders, used), Sp.Rule{ts, o, g, vq, vs, m, owed, 1n, Sp.Free{}}, order, Nil{}, i), hd)
    case Con{+a, +ar} Nil{} Con{+b, +br} Con{+w, +wr} Nil{}:
      Empty.absurd(Sp.Good(Nil{}, starts(Nil{}), B.cells(a <> ar, i, places, orders, used), B.cells(a <> ar, i, places, orders, used), Sp.Rule{ts, o, g, vq, vs, m, owed, 1n, Sp.Free{}}, order, Nil{}, i), hd)
    case Con{+a, +ar} Nil{} Con{+b, +br} Nil{} Con{+k, +kr}:
      Empty.absurd(Sp.Good(Nil{}, starts(k <> kr), B.cells(a <> ar, i, places, orders, used), B.cells(a <> ar, i, places, orders, used), Sp.Rule{ts, o, g, vq, vs, m, owed, 1n, Sp.Free{}}, order, Nil{}, i), hd)
    case Con{+a, +ar} Nil{} Con{+b, +br} Nil{} Nil{}:
      Empty.absurd(Sp.Good(Nil{}, starts(Nil{}), B.cells(a <> ar, i, places, orders, used), B.cells(a <> ar, i, places, orders, used), Sp.Rule{ts, o, g, vq, vs, m, owed, 1n, Sp.Free{}}, order, Nil{}, i), hd)
    case Con{+a, +ar} Nil{} Nil{} Con{+w, +wr} Con{+k, +kr}:
      Empty.absurd(Sp.Good(Nil{}, starts(k <> kr), B.cells(a <> ar, i, places, orders, used), B.cells(a <> ar, i, places, orders, used), Sp.Rule{ts, o, g, vq, vs, m, owed, 1n, Sp.Free{}}, order, Nil{}, i), hd)
    case Con{+a, +ar} Nil{} Nil{} Con{+w, +wr} Nil{}:
      Empty.absurd(Sp.Good(Nil{}, starts(Nil{}), B.cells(a <> ar, i, places, orders, used), B.cells(a <> ar, i, places, orders, used), Sp.Rule{ts, o, g, vq, vs, m, owed, 1n, Sp.Free{}}, order, Nil{}, i), hd)
    case Con{+a, +ar} Nil{} Nil{} Nil{} Con{+k, +kr}:
      Empty.absurd(Sp.Good(Nil{}, starts(k <> kr), B.cells(a <> ar, i, places, orders, used), B.cells(a <> ar, i, places, orders, used), Sp.Rule{ts, o, g, vq, vs, m, owed, 1n, Sp.Free{}}, order, Nil{}, i), M.clash(hf))
    case Con{+a, +ar} Nil{} Nil{} Nil{} Nil{}:
      Empty.absurd(Sp.Good(Nil{}, starts(Nil{}), B.cells(a <> ar, i, places, orders, used), B.cells(a <> ar, i, places, orders, used), Sp.Rule{ts, o, g, vq, vs, m, owed, 1n, Sp.Free{}}, order, Nil{}, i), M.clash(hb))
    case Nil{} Con{+q, +qr} Con{+b, +br} Con{+w, +wr} Con{+k, +kr}:
      Empty.absurd(Sp.Good(q <> qr, starts(k <> kr), B.cells(Nil{}, i, places, orders, used), B.cells(Nil{}, i, places, orders, used), Sp.Rule{ts, o, g, vq, vs, m, owed, 1n, Sp.Free{}}, order, Nil{}, i), M.clash(hb))
    case Nil{} Con{+q, +qr} Con{+b, +br} Con{+w, +wr} Nil{}:
      Empty.absurd(Sp.Good(q <> qr, starts(Nil{}), B.cells(Nil{}, i, places, orders, used), B.cells(Nil{}, i, places, orders, used), Sp.Rule{ts, o, g, vq, vs, m, owed, 1n, Sp.Free{}}, order, Nil{}, i), M.clash(hf))
    case Nil{} Con{+q, +qr} Con{+b, +br} Nil{} Con{+k, +kr}:
      Empty.absurd(Sp.Good(q <> qr, starts(k <> kr), B.cells(Nil{}, i, places, orders, used), B.cells(Nil{}, i, places, orders, used), Sp.Rule{ts, o, g, vq, vs, m, owed, 1n, Sp.Free{}}, order, Nil{}, i), hd)
    case Nil{} Con{+q, +qr} Con{+b, +br} Nil{} Nil{}:
      Empty.absurd(Sp.Good(q <> qr, starts(Nil{}), B.cells(Nil{}, i, places, orders, used), B.cells(Nil{}, i, places, orders, used), Sp.Rule{ts, o, g, vq, vs, m, owed, 1n, Sp.Free{}}, order, Nil{}, i), hd)
    case Nil{} Con{+q, +qr} Nil{} Con{+w, +wr} Con{+k, +kr}:
      Empty.absurd(Sp.Good(q <> qr, starts(k <> kr), B.cells(Nil{}, i, places, orders, used), B.cells(Nil{}, i, places, orders, used), Sp.Rule{ts, o, g, vq, vs, m, owed, 1n, Sp.Free{}}, order, Nil{}, i), hd)
    case Nil{} Con{+q, +qr} Nil{} Con{+w, +wr} Nil{}:
      Empty.absurd(Sp.Good(q <> qr, starts(Nil{}), B.cells(Nil{}, i, places, orders, used), B.cells(Nil{}, i, places, orders, used), Sp.Rule{ts, o, g, vq, vs, m, owed, 1n, Sp.Free{}}, order, Nil{}, i), hd)
    case Nil{} Con{+q, +qr} Nil{} Nil{} Con{+k, +kr}:
      Empty.absurd(Sp.Good(q <> qr, starts(k <> kr), B.cells(Nil{}, i, places, orders, used), B.cells(Nil{}, i, places, orders, used), Sp.Rule{ts, o, g, vq, vs, m, owed, 1n, Sp.Free{}}, order, Nil{}, i), hd)
    case Nil{} Con{+q, +qr} Nil{} Nil{} Nil{}:
      Empty.absurd(Sp.Good(q <> qr, starts(Nil{}), B.cells(Nil{}, i, places, orders, used), B.cells(Nil{}, i, places, orders, used), Sp.Rule{ts, o, g, vq, vs, m, owed, 1n, Sp.Free{}}, order, Nil{}, i), hd)
    case Nil{} Nil{} Con{+b, +br} Con{+w, +wr} Con{+k, +kr}:
      Empty.absurd(Sp.Good(Nil{}, starts(k <> kr), B.cells(Nil{}, i, places, orders, used), B.cells(Nil{}, i, places, orders, used), Sp.Rule{ts, o, g, vq, vs, m, owed, 1n, Sp.Free{}}, order, Nil{}, i), hd)
    case Nil{} Nil{} Con{+b, +br} Con{+w, +wr} Nil{}:
      Empty.absurd(Sp.Good(Nil{}, starts(Nil{}), B.cells(Nil{}, i, places, orders, used), B.cells(Nil{}, i, places, orders, used), Sp.Rule{ts, o, g, vq, vs, m, owed, 1n, Sp.Free{}}, order, Nil{}, i), hd)
    case Nil{} Nil{} Con{+b, +br} Nil{} Con{+k, +kr}:
      Empty.absurd(Sp.Good(Nil{}, starts(k <> kr), B.cells(Nil{}, i, places, orders, used), B.cells(Nil{}, i, places, orders, used), Sp.Rule{ts, o, g, vq, vs, m, owed, 1n, Sp.Free{}}, order, Nil{}, i), hd)
    case Nil{} Nil{} Con{+b, +br} Nil{} Nil{}:
      Empty.absurd(Sp.Good(Nil{}, starts(Nil{}), B.cells(Nil{}, i, places, orders, used), B.cells(Nil{}, i, places, orders, used), Sp.Rule{ts, o, g, vq, vs, m, owed, 1n, Sp.Free{}}, order, Nil{}, i), hd)
    case Nil{} Nil{} Nil{} Con{+w, +wr} Con{+k, +kr}:
      Empty.absurd(Sp.Good(Nil{}, starts(k <> kr), B.cells(Nil{}, i, places, orders, used), B.cells(Nil{}, i, places, orders, used), Sp.Rule{ts, o, g, vq, vs, m, owed, 1n, Sp.Free{}}, order, Nil{}, i), hd)
    case Nil{} Nil{} Nil{} Con{+w, +wr} Nil{}:
      Empty.absurd(Sp.Good(Nil{}, starts(Nil{}), B.cells(Nil{}, i, places, orders, used), B.cells(Nil{}, i, places, orders, used), Sp.Rule{ts, o, g, vq, vs, m, owed, 1n, Sp.Free{}}, order, Nil{}, i), hd)
    case Nil{} Nil{} Nil{} Nil{} Con{+k, +kr}:
      Empty.absurd(Sp.Good(Nil{}, starts(k <> kr), B.cells(Nil{}, i, places, orders, used), B.cells(Nil{}, i, places, orders, used), Sp.Rule{ts, o, g, vq, vs, m, owed, 1n, Sp.Free{}}, order, Nil{}, i), M.clash(hf))
    case Nil{} Nil{} Nil{} Nil{} Nil{}:
      Unit{}

# ---- Gates and what is in them, sleepers, and who is due ----

def flips_sound(rot: Game.Rot, +v: B.Valve, +it: Maybe<&2, M.Item>, +f: B.Four) -> Mo.Sound(Some{B.Gate{v, it, f}}, Some{B.flips_of(rot)}):
  match rot:
    case Game.East{}:
      Unit{}
    case Game.North{}:
      Unit{}
    case Game.West{}:
      Unit{}
    case Game.South{}:
      Unit{}

def oven_sound(t: M.Timing, +on: Bool, +ws: +List<B.Way>, +c: B.Cell) -> Mo.Sound(Some{B.oven(t, on, ws)}, Some{c}):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      Unit{}

def one_sound(b: B.Block, +rot: Game.Rot, +ws: +List<B.Way>, +us: +List<Nat>, +r2: Game.Rot, +it: Maybe<&2, M.Item>, +tl: B.Tile, +t: M.Timing, +places: +List<B.Tile>, +i: Nat, +on: Bool, +w2: +List<B.Way>, +kn: M.Yes(Ds.known(b))) -> Mo.Sound(Some{B.part_of(b, r2, it, tl, t, places, i, on, w2)}, Some{B.fresh(b, rot, ws, us)}):
  match b:
    case B.Smelter{}:
      oven_sound(t, on, w2, B.Smelt{0n, 0n, 0n, 0, 0n})
    case B.Node{}:
      Unit{}
    case B.Conveyor{}:
      Unit{}
    case B.Titanium{}:
      Unit{}
    case B.Armored{}:
      Unit{}
    case B.Plastanium{}:
      Empty.absurd(Mo.Sound(Some{B.part_of(B.Plastanium{}, r2, it, tl, t, places, i, on, w2)}, Some{B.fresh(B.Plastanium{}, rot, ws, us)}), M.clash(kn))
    case B.Junction{}:
      Empty.absurd(Mo.Sound(Some{B.part_of(B.Junction{}, r2, it, tl, t, places, i, on, w2)}, Some{B.fresh(B.Junction{}, rot, ws, us)}), M.clash(kn))
    case B.Bridge{}:
      Empty.absurd(Mo.Sound(Some{B.part_of(B.Bridge{}, r2, it, tl, t, places, i, on, w2)}, Some{B.fresh(B.Bridge{}, rot, ws, us)}), M.clash(kn))
    case B.Phase{}:
      Empty.absurd(Mo.Sound(Some{B.part_of(B.Phase{}, r2, it, tl, t, places, i, on, w2)}, Some{B.fresh(B.Phase{}, rot, ws, us)}), M.clash(kn))
    case B.Sorter{}:
      flips_sound(rot, B.Sort{}, it, B.four(w2))
    case B.Inverted{}:
      flips_sound(rot, B.Invert{}, it, B.four(w2))
    case B.Router{}:
      Empty.absurd(Mo.Sound(Some{B.part_of(B.Router{}, r2, it, tl, t, places, i, on, w2)}, Some{B.fresh(B.Router{}, rot, ws, us)}), M.clash(kn))
    case B.Distributor{}:
      Empty.absurd(Mo.Sound(Some{B.part_of(B.Distributor{}, r2, it, tl, t, places, i, on, w2)}, Some{B.fresh(B.Distributor{}, rot, ws, us)}), M.clash(kn))
    case B.Overflow{}:
      flips_sound(rot, B.Over{}, it, B.four(w2))
    case B.Underflow{}:
      flips_sound(rot, B.Under{}, it, B.four(w2))
    case B.Unloader{}:
      Empty.absurd(Mo.Sound(Some{B.part_of(B.Unloader{}, r2, it, tl, t, places, i, on, w2)}, Some{B.fresh(B.Unloader{}, rot, ws, us)}), M.clash(kn))
    case B.Driver{}:
      Unit{}
    case B.Void{}:
      Unit{}

law valves_new:
  for tl: +List<B.Tile>
  for +i: Nat
  for +places: +List<B.Tile>
  for +t: M.Timing
  for +on: +List<Bool>
  for +orders: +List<B.Row>
  for +used: +List<B.Row>
  for +ok: M.Yes(Ds.plain_all(tl, places))
  Mo.Valves(B.parts(tl, i, places, t, on, orders), B.cells(tl, i, places, orders, used))

def valves_new(tl, i, places, t, on, orders, used, ok):
  match tl:
    case Nil{}:
      Unit{}
    case Con{+a, +r}:
      (one_sound(B.block_of(a), B.rot_of(a), B.permute(B.row_at(orders, i), B.near(places, 0n, a)), B.row_at(used, i), B.rot_of(a), B.set_of(a), a, t, places, i, B.bool_at(on, i), B.permute(B.row_at(orders, i), B.near(places, 0n, a)),
          M.left(Ds.known(B.block_of(a)), Ds.single(B.block_of(a), B.near(places, 0n, a)), M.left(Ds.known(B.block_of(a)) && Ds.single(B.block_of(a), B.near(places, 0n, a)), Ds.plain_all(r, places), ok))),
        valves_new(r, 1n+i, places, t, on, orders, used, M.right(Ds.known(B.block_of(a)) && Ds.single(B.block_of(a), B.near(places, 0n, a)), Ds.plain_all(r, places), ok)))

def flips_wake(rot: Game.Rot) -> {S.nap(B.flips_of(rot)) == 0n : Nat}:
  match rot:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def one_wake(b: B.Block, +rot: Game.Rot, +ws: +List<B.Way>, +us: +List<Nat>) -> {S.nap(B.fresh(b, rot, ws, us)) == 0n : Nat}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      flips_wake(rot)
    case B.Inverted{}:
      flips_wake(rot)
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      flips_wake(rot)
    case B.Underflow{}:
      flips_wake(rot)
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

# Nobody sleeps.
def naps_new(tl: +List<B.Tile>, +i: Nat, +places: +List<B.Tile>, +orders: +List<B.Row>, +used: +List<B.Row>) -> {S.naps(B.cells(tl, i, places, orders, used)) == 0n : Nat}:
  match tl:
    case Nil{}:
      {==}
    case Con{+a, +r}:
      %Equal.sym(Nat, S.nap(B.fresh(B.block_of(a), B.rot_of(a), B.permute(B.row_at(orders, i), B.near(places, 0n, a)), B.row_at(used, i))), 0n, one_wake(B.block_of(a), B.rot_of(a), B.permute(B.row_at(orders, i), B.near(places, 0n, a)), B.row_at(used, i))) : {Nat.add(_, S.naps(B.cells(r, 1n+i, places, orders, used))) == 0n : Nat}
      naps_new(r, 1n+i, places, orders, used)

# Everybody that is due has a spot with updates.
def dues(order: +List<Nat>, +ks: +List<Sp.Spot>) -> Bool:
  match order:
    case Nil{}:
      True{}
    case Con{+x, +r}:
      S.known(ks, x) && dues(r, ks)

def all_new(order: +List<Nat>, +ks: +List<Sp.Spot>, +h: M.Yes(dues(order, ks))) -> S.All(order, ks):
  match order:
    case Nil{}:
      Unit{}
    case Con{+x, +r}:
      (M.left(S.known(ks, x), dues(r, ks), h), all_new(r, ks, M.right(S.known(ks, x), dues(r, ks), h)))

# ---- The outlets and the heads ----

# Before the first tick an outlet is open, or nobody waits for it.
def outs_new(bs: +List<Nat>, +xs: +List<Sp.Spot>) -> Bool:
  match bs:
    case Nil{}:
      True{}
    case Con{+b, +r}:
      (Nat.is_le(Nat.add(Nat.add(Ta.sum(xs, Ta.Pot{b}), Ta.sum(xs, Ta.Adds{b})), Nat.mul(40n, Ta.open_in(xs, b))), 1760n) && Nat.is_eq(Ta.sum(xs, Ta.Waits{b}), 0n)) && outs_new(r, xs)

def outlets_new(bs: +List<Nat>, +xs: +List<Sp.Spot>, +h: M.Yes(outs_new(bs, xs))) -> Ta.Outlets(bs, xs, 0n, 0n):
  match bs:
    case Nil{}:
      Unit{}
    case Con{+b, +r}:
      +u = {Nat.is_le(Nat.add(Nat.add(Ta.sum(xs, Ta.Pot{b}), Ta.sum(xs, Ta.Adds{b})), Nat.mul(40n, Ta.open_in(xs, b))), 1760n) : Bool}
      +v = {Nat.is_eq(Ta.sum(xs, Ta.Waits{b}), 0n) : Bool}
      +k = {M.left(u && v, outs_new(r, xs), h) : M.Yes(u && v)}
      ((A.le_trans(Nat.add(Nat.add(Ta.sum(xs, Ta.Pot{b}), Ta.sum(xs, Ta.Adds{b})), Nat.mul(40n, Ta.open_in(xs, b))), 1760n, Nat.add(1760n, Ta.when(Nat.is_eq(0n, b), 0n)), M.left(u, v, k), A.le_add_r(1760n, Ta.when(Nat.is_eq(0n, b), 0n))),
          Inr{A.eq_of_is_eq(Ta.sum(xs, Ta.Waits{b}), 0n, M.right(u, v, k))}), outlets_new(r, xs, M.right(u && v, outs_new(r, xs), h)))

def front_new(+ks: +List<Sp.Spot>, +j: Nat, +item: M.Item, +quick: Bool, +owed: Nat, +q: Nat, +h: {List.get(&2, Sp.Spot, ks, j) == Some{Sp.Head{False{}, item, quick, Dr.D0{}, 0n}} : Maybe<&2, Sp.Spot>}) -> Mr.Front(starts(ks), j, item, quick, owed, q, 0n):
  (True{}, (Dr.D0{}, (starts_get(ks, j, Sp.Head{False{}, item, quick, Dr.D0{}, 0n}, h), calm_new(owed, q, Sp.room(quick, False{})))))

# ---- The first morning ----

# top: a bound on the blocks that are due.
def ready(+p: Pl.Plan, +order: +List<Nat>, +top: Nat) -> Bool:
  dues(order, Pl.p_kinds(p)) && (outs_new(Pl.p_outs(p), starts(Pl.p_kinds(p))) && (Nat.is_le(M.len(order), top) &&
    (Nat.is_eq(Ta.sum(starts(Pl.p_kinds(p)), Ta.Yet{}), Pl.p_k(p)) && Nat.is_eq(Ta.sum(starts(Pl.p_kinds(p)), Ta.Did{}), 0n))))

def size_new(+n: Nat, +top: Nat, +cells: +List<B.Cell>, +order: +List<Nat>, +z: {S.naps(cells) == 0n : Nat}, +h: T.Le(M.len(order), top)) -> S.Size(Nat.mul(3n, top), top, cells, order, Nil{}):
  %Equal.sym(Nat, S.naps(cells), 0n, z) : M.Both(T.Le(Nat.add(Nat.mul(3n, M.len(order)), Nat.mul(2n, _)), Nat.mul(3n, top)), T.Le(Nat.add(Nat.add(M.len(order), 0n), _), top))
  (T.lin(T.Claim{T.Plus{T.Times{3n, T.V{0n}}, T.K{0n}}, T.Times{3n, T.V{1n}}}, [T.Claim{T.Times{3n, T.V{0n}}, T.Times{3n, T.V{1n}}}], [M.len(order), top], (A.mul_le_mul_l(3n, M.len(order), top, h), Unit{}), {==}),
    T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.K{0n}}, T.V{1n}}, [T.Claim{T.V{0n}, T.V{1n}}], [M.len(order), top], (h, Unit{}), {==}))

law morn_new:
  for +p: Pl.Plan
  for +ts: M.Timing
  for +o: U32
  for +g: U32
  for +vq: Nat
  for +vs: Nat
  for +m: Nat
  for +owed: Nat
  for +jc: Nat
  for +qc: Bool
  for +js: Nat
  for +qs: Bool
  for +top: Nat
  for +places: +List<B.Tile>
  for +on: +List<Bool>
  for +orders: +List<B.Row>
  for +used: +List<B.Row>
  for +order: +List<Nat>
  for +ek: {Pl.kinds_of(Pl.p_kinds(p)) == Pl.p_kinds(p) : +List<Sp.Spot>}
  for +hp: M.Yes(Ds.plain_all(places, places))
  for +hf: M.Yes(Si.fits(p, Ds.bares(places, 0n, places, on), Ds.nears(places, places), Pl.p_kinds(p), 0n))
  for +hb: M.Yes(born(places, Ds.bares(places, 0n, places, on), Pl.p_kinds(p), order, 0n))
  for +hr: M.Yes(ready(p, order, top))
  for +kc: {List.get(&2, Sp.Spot, Pl.p_kinds(p), jc) == Some{Sp.Head{False{}, M.Coal{}, qc, Dr.D0{}, 0n}} : Maybe<&2, Sp.Spot>}
  for +ks: {List.get(&2, Sp.Spot, Pl.p_kinds(p), js) == Some{Sp.Head{False{}, M.Sand{}, qs, Dr.D0{}, 0n}} : Maybe<&2, Sp.Spot>}
  Mr.Morn(p, B.parts(places, 0n, places, ts, on, orders), ts, o, g, vq, vs, m, owed, jc, qc, js, qs, top, 1n, B.cells(places, 0n, places, orders, used), order, starts(Pl.p_kinds(p)), 0n, 0n)

def morn_new(p, ts, o, g, vq, vs, m, owed, jc, qc, js, qs, top, places, on, orders, used, order, ek, hp, hf, hb, hr, kc, ks):
  (((good_new(places, B.parts(places, 0n, places, ts, on, orders), Ds.bares(places, 0n, places, on), Ds.nears(places, places), Pl.p_kinds(p), p, ts, o, g, vq, vs, m, owed, 0n, places, orders, used, order, Ds.parts_dressed(places, 0n, places, ts, on, orders, hp), hf, hb),
      (Equal.trans(+List<Sp.Spot>, Pl.kinds_of(starts(Pl.p_kinds(p))), Pl.kinds_of(Pl.p_kinds(p)), Pl.p_kinds(p), starts_kinds(Pl.p_kinds(p)), ek), (valves_new(places, 0n, places, ts, on, orders, used, hp), (all_new(order, Pl.p_kinds(p), M.left(dues(order, Pl.p_kinds(p)), outs_new(Pl.p_outs(p), starts(Pl.p_kinds(p))) && (Nat.is_le(M.len(order), top) && (Nat.is_eq(Ta.sum(starts(Pl.p_kinds(p)), Ta.Yet{}), Pl.p_k(p)) && (Nat.is_eq(Ta.sum(starts(Pl.p_kinds(p)), Ta.Did{}), 0n)))), hr)), Unit{})))), ({==}, {==})),
    (outlets_new(Pl.p_outs(p), starts(Pl.p_kinds(p)), M.left(outs_new(Pl.p_outs(p), starts(Pl.p_kinds(p))), Nat.is_le(M.len(order), top) && (Nat.is_eq(Ta.sum(starts(Pl.p_kinds(p)), Ta.Yet{}), Pl.p_k(p)) && (Nat.is_eq(Ta.sum(starts(Pl.p_kinds(p)), Ta.Did{}), 0n))), M.right(dues(order, Pl.p_kinds(p)), outs_new(Pl.p_outs(p), starts(Pl.p_kinds(p))) && (Nat.is_le(M.len(order), top) && (Nat.is_eq(Ta.sum(starts(Pl.p_kinds(p)), Ta.Yet{}), Pl.p_k(p)) && (Nat.is_eq(Ta.sum(starts(Pl.p_kinds(p)), Ta.Did{}), 0n)))), hr))), (size_new(0n, top, B.cells(places, 0n, places, orders, used), order, naps_new(places, 0n, places, orders, used), M.left(Nat.is_le(M.len(order), top), Nat.is_eq(Ta.sum(starts(Pl.p_kinds(p)), Ta.Yet{}), Pl.p_k(p)) && (Nat.is_eq(Ta.sum(starts(Pl.p_kinds(p)), Ta.Did{}), 0n)), M.right(outs_new(Pl.p_outs(p), starts(Pl.p_kinds(p))), Nat.is_le(M.len(order), top) && (Nat.is_eq(Ta.sum(starts(Pl.p_kinds(p)), Ta.Yet{}), Pl.p_k(p)) && (Nat.is_eq(Ta.sum(starts(Pl.p_kinds(p)), Ta.Did{}), 0n))), M.right(dues(order, Pl.p_kinds(p)), outs_new(Pl.p_outs(p), starts(Pl.p_kinds(p))) && (Nat.is_le(M.len(order), top) && (Nat.is_eq(Ta.sum(starts(Pl.p_kinds(p)), Ta.Yet{}), Pl.p_k(p)) && (Nat.is_eq(Ta.sum(starts(Pl.p_kinds(p)), Ta.Did{}), 0n)))), hr)))),
      ((A.eq_of_is_eq(Ta.sum(starts(Pl.p_kinds(p)), Ta.Yet{}), Pl.p_k(p), M.left(Nat.is_eq(Ta.sum(starts(Pl.p_kinds(p)), Ta.Yet{}), Pl.p_k(p)), Nat.is_eq(Ta.sum(starts(Pl.p_kinds(p)), Ta.Did{}), 0n), M.right(Nat.is_le(M.len(order), top), Nat.is_eq(Ta.sum(starts(Pl.p_kinds(p)), Ta.Yet{}), Pl.p_k(p)) && (Nat.is_eq(Ta.sum(starts(Pl.p_kinds(p)), Ta.Did{}), 0n)), M.right(outs_new(Pl.p_outs(p), starts(Pl.p_kinds(p))), Nat.is_le(M.len(order), top) && (Nat.is_eq(Ta.sum(starts(Pl.p_kinds(p)), Ta.Yet{}), Pl.p_k(p)) && (Nat.is_eq(Ta.sum(starts(Pl.p_kinds(p)), Ta.Did{}), 0n))), M.right(dues(order, Pl.p_kinds(p)), outs_new(Pl.p_outs(p), starts(Pl.p_kinds(p))) && (Nat.is_le(M.len(order), top) && (Nat.is_eq(Ta.sum(starts(Pl.p_kinds(p)), Ta.Yet{}), Pl.p_k(p)) && (Nat.is_eq(Ta.sum(starts(Pl.p_kinds(p)), Ta.Did{}), 0n)))), hr))))), A.eq_of_is_eq(Ta.sum(starts(Pl.p_kinds(p)), Ta.Did{}), 0n, M.right(Nat.is_eq(Ta.sum(starts(Pl.p_kinds(p)), Ta.Yet{}), Pl.p_k(p)), Nat.is_eq(Ta.sum(starts(Pl.p_kinds(p)), Ta.Did{}), 0n), M.right(Nat.is_le(M.len(order), top), Nat.is_eq(Ta.sum(starts(Pl.p_kinds(p)), Ta.Yet{}), Pl.p_k(p)) && (Nat.is_eq(Ta.sum(starts(Pl.p_kinds(p)), Ta.Did{}), 0n)), M.right(outs_new(Pl.p_outs(p), starts(Pl.p_kinds(p))), Nat.is_le(M.len(order), top) && (Nat.is_eq(Ta.sum(starts(Pl.p_kinds(p)), Ta.Yet{}), Pl.p_k(p)) && (Nat.is_eq(Ta.sum(starts(Pl.p_kinds(p)), Ta.Did{}), 0n))), M.right(dues(order, Pl.p_kinds(p)), outs_new(Pl.p_outs(p), starts(Pl.p_kinds(p))) && (Nat.is_le(M.len(order), top) && (Nat.is_eq(Ta.sum(starts(Pl.p_kinds(p)), Ta.Yet{}), Pl.p_k(p)) && (Nat.is_eq(Ta.sum(starts(Pl.p_kinds(p)), Ta.Did{}), 0n)))), hr)))))),
        (front_new(Pl.p_kinds(p), jc, M.Coal{}, qc, owed, Nat.mul(m, 40n), kc), front_new(Pl.p_kinds(p), js, M.Sand{}, qs, owed, Nat.mul(m, 20n), ks))))))
