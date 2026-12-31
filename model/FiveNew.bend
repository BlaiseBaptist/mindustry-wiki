import Base
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Drift.bend as Dr
import ./FiveBoard.bend as F5
import ./FiveDusk.bend as Du
import ./FiveEight.bend as E8
import ./FiveFacts.bend as Ff
import ./FiveSix.bend as S
import ./FiveState.bend as F
import ./FiveTick.bend as Tk
import ./Game.bend as Game
import ./Machine.bend as M
import ./Ports.bend as P
import ./Timing.bend as T

# The print with five smelters before its first tick, for every luck: it is at
# dawn. Written by explore/three/gen/new5.py.

def Six(+ps: +List<B.Partner>) -> Data:
  Sigma<&2, &2, S.Order, +g => Sigma<&2, &2, Nat, +ua => Sigma<&2, &2, Nat, +ur => Sigma<&2, &2, Nat, +uh => {ps == S.trio(g, ua, ur, uh) : +List<B.Partner>}>>>>

def none(cs: +List<Nat>) -> {B.permute(cs, Nil{}) == Nil{} : +List<B.Way>}:
  match cs:
    case Nil{}:
      {==}
    case Con{c, r}:
      none(r)

# Luck orders the neighbours of 6 and 8 in some way; they are always the same ones.
def six_ARH(+us: +List<Nat>) -> Six(B.ranks(B.partners([B.Way{1n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{5n, Game.North{}}], us))):
  (S.ARH{}, (B.below(B.partners([B.Way{1n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{5n, Game.North{}}], us), P.head0(us)), (B.below(B.partners([B.Way{1n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{5n, Game.North{}}], us), P.head0(P.tail0(us))), (B.below(B.partners([B.Way{1n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{5n, Game.North{}}], us), P.head0(P.tail0(P.tail0(us)))), {==}))))

def six_AHR(+us: +List<Nat>) -> Six(B.ranks(B.partners([B.Way{1n, Game.West{}}, B.Way{5n, Game.North{}}, B.Way{3n, Game.East{}}], us))):
  (S.AHR{}, (B.below(B.partners([B.Way{1n, Game.West{}}, B.Way{5n, Game.North{}}, B.Way{3n, Game.East{}}], us), P.head0(us)), (B.below(B.partners([B.Way{1n, Game.West{}}, B.Way{5n, Game.North{}}, B.Way{3n, Game.East{}}], us), P.head0(P.tail0(P.tail0(us)))), (B.below(B.partners([B.Way{1n, Game.West{}}, B.Way{5n, Game.North{}}, B.Way{3n, Game.East{}}], us), P.head0(P.tail0(us))), {==}))))

def six_RAH(+us: +List<Nat>) -> Six(B.ranks(B.partners([B.Way{3n, Game.East{}}, B.Way{1n, Game.West{}}, B.Way{5n, Game.North{}}], us))):
  (S.RAH{}, (B.below(B.partners([B.Way{3n, Game.East{}}, B.Way{1n, Game.West{}}, B.Way{5n, Game.North{}}], us), P.head0(P.tail0(us))), (B.below(B.partners([B.Way{3n, Game.East{}}, B.Way{1n, Game.West{}}, B.Way{5n, Game.North{}}], us), P.head0(us)), (B.below(B.partners([B.Way{3n, Game.East{}}, B.Way{1n, Game.West{}}, B.Way{5n, Game.North{}}], us), P.head0(P.tail0(P.tail0(us)))), {==}))))

def six_RHA(+us: +List<Nat>) -> Six(B.ranks(B.partners([B.Way{3n, Game.East{}}, B.Way{5n, Game.North{}}, B.Way{1n, Game.West{}}], us))):
  (S.RHA{}, (B.below(B.partners([B.Way{3n, Game.East{}}, B.Way{5n, Game.North{}}, B.Way{1n, Game.West{}}], us), P.head0(P.tail0(P.tail0(us)))), (B.below(B.partners([B.Way{3n, Game.East{}}, B.Way{5n, Game.North{}}, B.Way{1n, Game.West{}}], us), P.head0(us)), (B.below(B.partners([B.Way{3n, Game.East{}}, B.Way{5n, Game.North{}}, B.Way{1n, Game.West{}}], us), P.head0(P.tail0(us))), {==}))))

def six_HAR(+us: +List<Nat>) -> Six(B.ranks(B.partners([B.Way{5n, Game.North{}}, B.Way{1n, Game.West{}}, B.Way{3n, Game.East{}}], us))):
  (S.HAR{}, (B.below(B.partners([B.Way{5n, Game.North{}}, B.Way{1n, Game.West{}}, B.Way{3n, Game.East{}}], us), P.head0(P.tail0(us))), (B.below(B.partners([B.Way{5n, Game.North{}}, B.Way{1n, Game.West{}}, B.Way{3n, Game.East{}}], us), P.head0(P.tail0(P.tail0(us)))), (B.below(B.partners([B.Way{5n, Game.North{}}, B.Way{1n, Game.West{}}, B.Way{3n, Game.East{}}], us), P.head0(us)), {==}))))

def six_HRA(+us: +List<Nat>) -> Six(B.ranks(B.partners([B.Way{5n, Game.North{}}, B.Way{3n, Game.East{}}, B.Way{1n, Game.West{}}], us))):
  (S.HRA{}, (B.below(B.partners([B.Way{5n, Game.North{}}, B.Way{3n, Game.East{}}, B.Way{1n, Game.West{}}], us), P.head0(P.tail0(P.tail0(us)))), (B.below(B.partners([B.Way{5n, Game.North{}}, B.Way{3n, Game.East{}}, B.Way{1n, Game.West{}}], us), P.head0(P.tail0(us))), (B.below(B.partners([B.Way{5n, Game.North{}}, B.Way{3n, Game.East{}}, B.Way{1n, Game.West{}}], us), P.head0(us)), {==}))))

def six_new_AR(cs: +List<Nat>, +us: +List<Nat>) -> Six(B.ranks(B.partners(B.Way{1n, Game.West{}} <> B.Way{3n, Game.East{}} <> B.permute(cs, [B.Way{5n, Game.North{}}]), us))):
  match cs:
    case Nil{}:
      six_ARH(us)
    case Con{c, r}:
      %Equal.sym(+List<B.Way>, B.permute(r, Nil{}), Nil{}, none(r)) : Six(B.ranks(B.partners(B.Way{1n, Game.West{}} <> B.Way{3n, Game.East{}} <> B.Way{5n, Game.North{}} <> _, us)))
      six_ARH(us)

def six_new_AH(cs: +List<Nat>, +us: +List<Nat>) -> Six(B.ranks(B.partners(B.Way{1n, Game.West{}} <> B.Way{5n, Game.North{}} <> B.permute(cs, [B.Way{3n, Game.East{}}]), us))):
  match cs:
    case Nil{}:
      six_AHR(us)
    case Con{c, r}:
      %Equal.sym(+List<B.Way>, B.permute(r, Nil{}), Nil{}, none(r)) : Six(B.ranks(B.partners(B.Way{1n, Game.West{}} <> B.Way{5n, Game.North{}} <> B.Way{3n, Game.East{}} <> _, us)))
      six_AHR(us)

def six_new_A(cs: +List<Nat>, +us: +List<Nat>) -> Six(B.ranks(B.partners(B.Way{1n, Game.West{}} <> B.permute(cs, [B.Way{3n, Game.East{}}, B.Way{5n, Game.North{}}]), us))):
  match cs:
    case Nil{}:
      six_ARH(us)
    case Con{c, r}:
      match c:
        case 0n:
          six_new_AR(r, us)
        case 1n+c:
          six_new_AH(r, us)

def six_new_RA(cs: +List<Nat>, +us: +List<Nat>) -> Six(B.ranks(B.partners(B.Way{3n, Game.East{}} <> B.Way{1n, Game.West{}} <> B.permute(cs, [B.Way{5n, Game.North{}}]), us))):
  match cs:
    case Nil{}:
      six_RAH(us)
    case Con{c, r}:
      %Equal.sym(+List<B.Way>, B.permute(r, Nil{}), Nil{}, none(r)) : Six(B.ranks(B.partners(B.Way{3n, Game.East{}} <> B.Way{1n, Game.West{}} <> B.Way{5n, Game.North{}} <> _, us)))
      six_RAH(us)

def six_new_RH(cs: +List<Nat>, +us: +List<Nat>) -> Six(B.ranks(B.partners(B.Way{3n, Game.East{}} <> B.Way{5n, Game.North{}} <> B.permute(cs, [B.Way{1n, Game.West{}}]), us))):
  match cs:
    case Nil{}:
      six_RHA(us)
    case Con{c, r}:
      %Equal.sym(+List<B.Way>, B.permute(r, Nil{}), Nil{}, none(r)) : Six(B.ranks(B.partners(B.Way{3n, Game.East{}} <> B.Way{5n, Game.North{}} <> B.Way{1n, Game.West{}} <> _, us)))
      six_RHA(us)

def six_new_R(cs: +List<Nat>, +us: +List<Nat>) -> Six(B.ranks(B.partners(B.Way{3n, Game.East{}} <> B.permute(cs, [B.Way{1n, Game.West{}}, B.Way{5n, Game.North{}}]), us))):
  match cs:
    case Nil{}:
      six_RAH(us)
    case Con{c, r}:
      match c:
        case 0n:
          six_new_RA(r, us)
        case 1n+c:
          six_new_RH(r, us)

def six_new_HA(cs: +List<Nat>, +us: +List<Nat>) -> Six(B.ranks(B.partners(B.Way{5n, Game.North{}} <> B.Way{1n, Game.West{}} <> B.permute(cs, [B.Way{3n, Game.East{}}]), us))):
  match cs:
    case Nil{}:
      six_HAR(us)
    case Con{c, r}:
      %Equal.sym(+List<B.Way>, B.permute(r, Nil{}), Nil{}, none(r)) : Six(B.ranks(B.partners(B.Way{5n, Game.North{}} <> B.Way{1n, Game.West{}} <> B.Way{3n, Game.East{}} <> _, us)))
      six_HAR(us)

def six_new_HR(cs: +List<Nat>, +us: +List<Nat>) -> Six(B.ranks(B.partners(B.Way{5n, Game.North{}} <> B.Way{3n, Game.East{}} <> B.permute(cs, [B.Way{1n, Game.West{}}]), us))):
  match cs:
    case Nil{}:
      six_HRA(us)
    case Con{c, r}:
      %Equal.sym(+List<B.Way>, B.permute(r, Nil{}), Nil{}, none(r)) : Six(B.ranks(B.partners(B.Way{5n, Game.North{}} <> B.Way{3n, Game.East{}} <> B.Way{1n, Game.West{}} <> _, us)))
      six_HRA(us)

def six_new_H(cs: +List<Nat>, +us: +List<Nat>) -> Six(B.ranks(B.partners(B.Way{5n, Game.North{}} <> B.permute(cs, [B.Way{1n, Game.West{}}, B.Way{3n, Game.East{}}]), us))):
  match cs:
    case Nil{}:
      six_HAR(us)
    case Con{c, r}:
      match c:
        case 0n:
          six_new_HA(r, us)
        case 1n+c:
          six_new_HR(r, us)

def six_new(cs: +List<Nat>, +us: +List<Nat>) -> Six(B.ranks(B.partners(B.permute(cs, [B.Way{1n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{5n, Game.North{}}]), us))):
  match cs:
    case Nil{}:
      six_ARH(us)
    case Con{c, r}:
      match c:
        case 0n:
          six_new_A(r, us)
        case 1n:
          six_new_R(r, us)
        case 2n+c:
          six_new_H(r, us)

def eight_new_rhe(cs: +List<Nat>, +us: +List<Nat>) -> E8.Ok(B.ranks(B.partners(B.Way{3n, Game.South{}} <> B.Way{5n, Game.West{}} <> B.Way{9n, Game.East{}} <> B.permute(cs, [B.Way{12n, Game.North{}}]), us))):
  match cs:
    case Nil{}:
      ({==}, ({==}, ({==}, {==})))
    case Con{c, r}:
      %Equal.sym(+List<B.Way>, B.permute(r, Nil{}), Nil{}, none(r)) : E8.Ok(B.ranks(B.partners(B.Way{3n, Game.South{}} <> B.Way{5n, Game.West{}} <> B.Way{9n, Game.East{}} <> B.Way{12n, Game.North{}} <> _, us)))
      ({==}, ({==}, ({==}, {==})))

def eight_new_rhp(cs: +List<Nat>, +us: +List<Nat>) -> E8.Ok(B.ranks(B.partners(B.Way{3n, Game.South{}} <> B.Way{5n, Game.West{}} <> B.Way{12n, Game.North{}} <> B.permute(cs, [B.Way{9n, Game.East{}}]), us))):
  match cs:
    case Nil{}:
      ({==}, ({==}, ({==}, {==})))
    case Con{c, r}:
      %Equal.sym(+List<B.Way>, B.permute(r, Nil{}), Nil{}, none(r)) : E8.Ok(B.ranks(B.partners(B.Way{3n, Game.South{}} <> B.Way{5n, Game.West{}} <> B.Way{12n, Game.North{}} <> B.Way{9n, Game.East{}} <> _, us)))
      ({==}, ({==}, ({==}, {==})))

def eight_new_rh(cs: +List<Nat>, +us: +List<Nat>) -> E8.Ok(B.ranks(B.partners(B.Way{3n, Game.South{}} <> B.Way{5n, Game.West{}} <> B.permute(cs, [B.Way{9n, Game.East{}}, B.Way{12n, Game.North{}}]), us))):
  match cs:
    case Nil{}:
      ({==}, ({==}, ({==}, {==})))
    case Con{c, r}:
      match c:
        case 0n:
          eight_new_rhe(r, us)
        case 1n+c:
          eight_new_rhp(r, us)

def eight_new_reh(cs: +List<Nat>, +us: +List<Nat>) -> E8.Ok(B.ranks(B.partners(B.Way{3n, Game.South{}} <> B.Way{9n, Game.East{}} <> B.Way{5n, Game.West{}} <> B.permute(cs, [B.Way{12n, Game.North{}}]), us))):
  match cs:
    case Nil{}:
      ({==}, ({==}, ({==}, {==})))
    case Con{c, r}:
      %Equal.sym(+List<B.Way>, B.permute(r, Nil{}), Nil{}, none(r)) : E8.Ok(B.ranks(B.partners(B.Way{3n, Game.South{}} <> B.Way{9n, Game.East{}} <> B.Way{5n, Game.West{}} <> B.Way{12n, Game.North{}} <> _, us)))
      ({==}, ({==}, ({==}, {==})))

def eight_new_rep(cs: +List<Nat>, +us: +List<Nat>) -> E8.Ok(B.ranks(B.partners(B.Way{3n, Game.South{}} <> B.Way{9n, Game.East{}} <> B.Way{12n, Game.North{}} <> B.permute(cs, [B.Way{5n, Game.West{}}]), us))):
  match cs:
    case Nil{}:
      ({==}, ({==}, ({==}, {==})))
    case Con{c, r}:
      %Equal.sym(+List<B.Way>, B.permute(r, Nil{}), Nil{}, none(r)) : E8.Ok(B.ranks(B.partners(B.Way{3n, Game.South{}} <> B.Way{9n, Game.East{}} <> B.Way{12n, Game.North{}} <> B.Way{5n, Game.West{}} <> _, us)))
      ({==}, ({==}, ({==}, {==})))

def eight_new_re(cs: +List<Nat>, +us: +List<Nat>) -> E8.Ok(B.ranks(B.partners(B.Way{3n, Game.South{}} <> B.Way{9n, Game.East{}} <> B.permute(cs, [B.Way{5n, Game.West{}}, B.Way{12n, Game.North{}}]), us))):
  match cs:
    case Nil{}:
      ({==}, ({==}, ({==}, {==})))
    case Con{c, r}:
      match c:
        case 0n:
          eight_new_reh(r, us)
        case 1n+c:
          eight_new_rep(r, us)

def eight_new_rph(cs: +List<Nat>, +us: +List<Nat>) -> E8.Ok(B.ranks(B.partners(B.Way{3n, Game.South{}} <> B.Way{12n, Game.North{}} <> B.Way{5n, Game.West{}} <> B.permute(cs, [B.Way{9n, Game.East{}}]), us))):
  match cs:
    case Nil{}:
      ({==}, ({==}, ({==}, {==})))
    case Con{c, r}:
      %Equal.sym(+List<B.Way>, B.permute(r, Nil{}), Nil{}, none(r)) : E8.Ok(B.ranks(B.partners(B.Way{3n, Game.South{}} <> B.Way{12n, Game.North{}} <> B.Way{5n, Game.West{}} <> B.Way{9n, Game.East{}} <> _, us)))
      ({==}, ({==}, ({==}, {==})))

def eight_new_rpe(cs: +List<Nat>, +us: +List<Nat>) -> E8.Ok(B.ranks(B.partners(B.Way{3n, Game.South{}} <> B.Way{12n, Game.North{}} <> B.Way{9n, Game.East{}} <> B.permute(cs, [B.Way{5n, Game.West{}}]), us))):
  match cs:
    case Nil{}:
      ({==}, ({==}, ({==}, {==})))
    case Con{c, r}:
      %Equal.sym(+List<B.Way>, B.permute(r, Nil{}), Nil{}, none(r)) : E8.Ok(B.ranks(B.partners(B.Way{3n, Game.South{}} <> B.Way{12n, Game.North{}} <> B.Way{9n, Game.East{}} <> B.Way{5n, Game.West{}} <> _, us)))
      ({==}, ({==}, ({==}, {==})))

def eight_new_rp(cs: +List<Nat>, +us: +List<Nat>) -> E8.Ok(B.ranks(B.partners(B.Way{3n, Game.South{}} <> B.Way{12n, Game.North{}} <> B.permute(cs, [B.Way{5n, Game.West{}}, B.Way{9n, Game.East{}}]), us))):
  match cs:
    case Nil{}:
      ({==}, ({==}, ({==}, {==})))
    case Con{c, r}:
      match c:
        case 0n:
          eight_new_rph(r, us)
        case 1n+c:
          eight_new_rpe(r, us)

def eight_new_r(cs: +List<Nat>, +us: +List<Nat>) -> E8.Ok(B.ranks(B.partners(B.Way{3n, Game.South{}} <> B.permute(cs, [B.Way{5n, Game.West{}}, B.Way{9n, Game.East{}}, B.Way{12n, Game.North{}}]), us))):
  match cs:
    case Nil{}:
      ({==}, ({==}, ({==}, {==})))
    case Con{c, r}:
      match c:
        case 0n:
          eight_new_rh(r, us)
        case 1n:
          eight_new_re(r, us)
        case 2n+c:
          eight_new_rp(r, us)

def eight_new_hre(cs: +List<Nat>, +us: +List<Nat>) -> E8.Ok(B.ranks(B.partners(B.Way{5n, Game.West{}} <> B.Way{3n, Game.South{}} <> B.Way{9n, Game.East{}} <> B.permute(cs, [B.Way{12n, Game.North{}}]), us))):
  match cs:
    case Nil{}:
      ({==}, ({==}, ({==}, {==})))
    case Con{c, r}:
      %Equal.sym(+List<B.Way>, B.permute(r, Nil{}), Nil{}, none(r)) : E8.Ok(B.ranks(B.partners(B.Way{5n, Game.West{}} <> B.Way{3n, Game.South{}} <> B.Way{9n, Game.East{}} <> B.Way{12n, Game.North{}} <> _, us)))
      ({==}, ({==}, ({==}, {==})))

def eight_new_hrp(cs: +List<Nat>, +us: +List<Nat>) -> E8.Ok(B.ranks(B.partners(B.Way{5n, Game.West{}} <> B.Way{3n, Game.South{}} <> B.Way{12n, Game.North{}} <> B.permute(cs, [B.Way{9n, Game.East{}}]), us))):
  match cs:
    case Nil{}:
      ({==}, ({==}, ({==}, {==})))
    case Con{c, r}:
      %Equal.sym(+List<B.Way>, B.permute(r, Nil{}), Nil{}, none(r)) : E8.Ok(B.ranks(B.partners(B.Way{5n, Game.West{}} <> B.Way{3n, Game.South{}} <> B.Way{12n, Game.North{}} <> B.Way{9n, Game.East{}} <> _, us)))
      ({==}, ({==}, ({==}, {==})))

def eight_new_hr(cs: +List<Nat>, +us: +List<Nat>) -> E8.Ok(B.ranks(B.partners(B.Way{5n, Game.West{}} <> B.Way{3n, Game.South{}} <> B.permute(cs, [B.Way{9n, Game.East{}}, B.Way{12n, Game.North{}}]), us))):
  match cs:
    case Nil{}:
      ({==}, ({==}, ({==}, {==})))
    case Con{c, r}:
      match c:
        case 0n:
          eight_new_hre(r, us)
        case 1n+c:
          eight_new_hrp(r, us)

def eight_new_her(cs: +List<Nat>, +us: +List<Nat>) -> E8.Ok(B.ranks(B.partners(B.Way{5n, Game.West{}} <> B.Way{9n, Game.East{}} <> B.Way{3n, Game.South{}} <> B.permute(cs, [B.Way{12n, Game.North{}}]), us))):
  match cs:
    case Nil{}:
      ({==}, ({==}, ({==}, {==})))
    case Con{c, r}:
      %Equal.sym(+List<B.Way>, B.permute(r, Nil{}), Nil{}, none(r)) : E8.Ok(B.ranks(B.partners(B.Way{5n, Game.West{}} <> B.Way{9n, Game.East{}} <> B.Way{3n, Game.South{}} <> B.Way{12n, Game.North{}} <> _, us)))
      ({==}, ({==}, ({==}, {==})))

def eight_new_hep(cs: +List<Nat>, +us: +List<Nat>) -> E8.Ok(B.ranks(B.partners(B.Way{5n, Game.West{}} <> B.Way{9n, Game.East{}} <> B.Way{12n, Game.North{}} <> B.permute(cs, [B.Way{3n, Game.South{}}]), us))):
  match cs:
    case Nil{}:
      ({==}, ({==}, ({==}, {==})))
    case Con{c, r}:
      %Equal.sym(+List<B.Way>, B.permute(r, Nil{}), Nil{}, none(r)) : E8.Ok(B.ranks(B.partners(B.Way{5n, Game.West{}} <> B.Way{9n, Game.East{}} <> B.Way{12n, Game.North{}} <> B.Way{3n, Game.South{}} <> _, us)))
      ({==}, ({==}, ({==}, {==})))

def eight_new_he(cs: +List<Nat>, +us: +List<Nat>) -> E8.Ok(B.ranks(B.partners(B.Way{5n, Game.West{}} <> B.Way{9n, Game.East{}} <> B.permute(cs, [B.Way{3n, Game.South{}}, B.Way{12n, Game.North{}}]), us))):
  match cs:
    case Nil{}:
      ({==}, ({==}, ({==}, {==})))
    case Con{c, r}:
      match c:
        case 0n:
          eight_new_her(r, us)
        case 1n+c:
          eight_new_hep(r, us)

def eight_new_hpr(cs: +List<Nat>, +us: +List<Nat>) -> E8.Ok(B.ranks(B.partners(B.Way{5n, Game.West{}} <> B.Way{12n, Game.North{}} <> B.Way{3n, Game.South{}} <> B.permute(cs, [B.Way{9n, Game.East{}}]), us))):
  match cs:
    case Nil{}:
      ({==}, ({==}, ({==}, {==})))
    case Con{c, r}:
      %Equal.sym(+List<B.Way>, B.permute(r, Nil{}), Nil{}, none(r)) : E8.Ok(B.ranks(B.partners(B.Way{5n, Game.West{}} <> B.Way{12n, Game.North{}} <> B.Way{3n, Game.South{}} <> B.Way{9n, Game.East{}} <> _, us)))
      ({==}, ({==}, ({==}, {==})))

def eight_new_hpe(cs: +List<Nat>, +us: +List<Nat>) -> E8.Ok(B.ranks(B.partners(B.Way{5n, Game.West{}} <> B.Way{12n, Game.North{}} <> B.Way{9n, Game.East{}} <> B.permute(cs, [B.Way{3n, Game.South{}}]), us))):
  match cs:
    case Nil{}:
      ({==}, ({==}, ({==}, {==})))
    case Con{c, r}:
      %Equal.sym(+List<B.Way>, B.permute(r, Nil{}), Nil{}, none(r)) : E8.Ok(B.ranks(B.partners(B.Way{5n, Game.West{}} <> B.Way{12n, Game.North{}} <> B.Way{9n, Game.East{}} <> B.Way{3n, Game.South{}} <> _, us)))
      ({==}, ({==}, ({==}, {==})))

def eight_new_hp(cs: +List<Nat>, +us: +List<Nat>) -> E8.Ok(B.ranks(B.partners(B.Way{5n, Game.West{}} <> B.Way{12n, Game.North{}} <> B.permute(cs, [B.Way{3n, Game.South{}}, B.Way{9n, Game.East{}}]), us))):
  match cs:
    case Nil{}:
      ({==}, ({==}, ({==}, {==})))
    case Con{c, r}:
      match c:
        case 0n:
          eight_new_hpr(r, us)
        case 1n+c:
          eight_new_hpe(r, us)

def eight_new_h(cs: +List<Nat>, +us: +List<Nat>) -> E8.Ok(B.ranks(B.partners(B.Way{5n, Game.West{}} <> B.permute(cs, [B.Way{3n, Game.South{}}, B.Way{9n, Game.East{}}, B.Way{12n, Game.North{}}]), us))):
  match cs:
    case Nil{}:
      ({==}, ({==}, ({==}, {==})))
    case Con{c, r}:
      match c:
        case 0n:
          eight_new_hr(r, us)
        case 1n:
          eight_new_he(r, us)
        case 2n+c:
          eight_new_hp(r, us)

def eight_new_erh(cs: +List<Nat>, +us: +List<Nat>) -> E8.Ok(B.ranks(B.partners(B.Way{9n, Game.East{}} <> B.Way{3n, Game.South{}} <> B.Way{5n, Game.West{}} <> B.permute(cs, [B.Way{12n, Game.North{}}]), us))):
  match cs:
    case Nil{}:
      ({==}, ({==}, ({==}, {==})))
    case Con{c, r}:
      %Equal.sym(+List<B.Way>, B.permute(r, Nil{}), Nil{}, none(r)) : E8.Ok(B.ranks(B.partners(B.Way{9n, Game.East{}} <> B.Way{3n, Game.South{}} <> B.Way{5n, Game.West{}} <> B.Way{12n, Game.North{}} <> _, us)))
      ({==}, ({==}, ({==}, {==})))

def eight_new_erp(cs: +List<Nat>, +us: +List<Nat>) -> E8.Ok(B.ranks(B.partners(B.Way{9n, Game.East{}} <> B.Way{3n, Game.South{}} <> B.Way{12n, Game.North{}} <> B.permute(cs, [B.Way{5n, Game.West{}}]), us))):
  match cs:
    case Nil{}:
      ({==}, ({==}, ({==}, {==})))
    case Con{c, r}:
      %Equal.sym(+List<B.Way>, B.permute(r, Nil{}), Nil{}, none(r)) : E8.Ok(B.ranks(B.partners(B.Way{9n, Game.East{}} <> B.Way{3n, Game.South{}} <> B.Way{12n, Game.North{}} <> B.Way{5n, Game.West{}} <> _, us)))
      ({==}, ({==}, ({==}, {==})))

def eight_new_er(cs: +List<Nat>, +us: +List<Nat>) -> E8.Ok(B.ranks(B.partners(B.Way{9n, Game.East{}} <> B.Way{3n, Game.South{}} <> B.permute(cs, [B.Way{5n, Game.West{}}, B.Way{12n, Game.North{}}]), us))):
  match cs:
    case Nil{}:
      ({==}, ({==}, ({==}, {==})))
    case Con{c, r}:
      match c:
        case 0n:
          eight_new_erh(r, us)
        case 1n+c:
          eight_new_erp(r, us)

def eight_new_ehr(cs: +List<Nat>, +us: +List<Nat>) -> E8.Ok(B.ranks(B.partners(B.Way{9n, Game.East{}} <> B.Way{5n, Game.West{}} <> B.Way{3n, Game.South{}} <> B.permute(cs, [B.Way{12n, Game.North{}}]), us))):
  match cs:
    case Nil{}:
      ({==}, ({==}, ({==}, {==})))
    case Con{c, r}:
      %Equal.sym(+List<B.Way>, B.permute(r, Nil{}), Nil{}, none(r)) : E8.Ok(B.ranks(B.partners(B.Way{9n, Game.East{}} <> B.Way{5n, Game.West{}} <> B.Way{3n, Game.South{}} <> B.Way{12n, Game.North{}} <> _, us)))
      ({==}, ({==}, ({==}, {==})))

def eight_new_ehp(cs: +List<Nat>, +us: +List<Nat>) -> E8.Ok(B.ranks(B.partners(B.Way{9n, Game.East{}} <> B.Way{5n, Game.West{}} <> B.Way{12n, Game.North{}} <> B.permute(cs, [B.Way{3n, Game.South{}}]), us))):
  match cs:
    case Nil{}:
      ({==}, ({==}, ({==}, {==})))
    case Con{c, r}:
      %Equal.sym(+List<B.Way>, B.permute(r, Nil{}), Nil{}, none(r)) : E8.Ok(B.ranks(B.partners(B.Way{9n, Game.East{}} <> B.Way{5n, Game.West{}} <> B.Way{12n, Game.North{}} <> B.Way{3n, Game.South{}} <> _, us)))
      ({==}, ({==}, ({==}, {==})))

def eight_new_eh(cs: +List<Nat>, +us: +List<Nat>) -> E8.Ok(B.ranks(B.partners(B.Way{9n, Game.East{}} <> B.Way{5n, Game.West{}} <> B.permute(cs, [B.Way{3n, Game.South{}}, B.Way{12n, Game.North{}}]), us))):
  match cs:
    case Nil{}:
      ({==}, ({==}, ({==}, {==})))
    case Con{c, r}:
      match c:
        case 0n:
          eight_new_ehr(r, us)
        case 1n+c:
          eight_new_ehp(r, us)

def eight_new_epr(cs: +List<Nat>, +us: +List<Nat>) -> E8.Ok(B.ranks(B.partners(B.Way{9n, Game.East{}} <> B.Way{12n, Game.North{}} <> B.Way{3n, Game.South{}} <> B.permute(cs, [B.Way{5n, Game.West{}}]), us))):
  match cs:
    case Nil{}:
      ({==}, ({==}, ({==}, {==})))
    case Con{c, r}:
      %Equal.sym(+List<B.Way>, B.permute(r, Nil{}), Nil{}, none(r)) : E8.Ok(B.ranks(B.partners(B.Way{9n, Game.East{}} <> B.Way{12n, Game.North{}} <> B.Way{3n, Game.South{}} <> B.Way{5n, Game.West{}} <> _, us)))
      ({==}, ({==}, ({==}, {==})))

def eight_new_eph(cs: +List<Nat>, +us: +List<Nat>) -> E8.Ok(B.ranks(B.partners(B.Way{9n, Game.East{}} <> B.Way{12n, Game.North{}} <> B.Way{5n, Game.West{}} <> B.permute(cs, [B.Way{3n, Game.South{}}]), us))):
  match cs:
    case Nil{}:
      ({==}, ({==}, ({==}, {==})))
    case Con{c, r}:
      %Equal.sym(+List<B.Way>, B.permute(r, Nil{}), Nil{}, none(r)) : E8.Ok(B.ranks(B.partners(B.Way{9n, Game.East{}} <> B.Way{12n, Game.North{}} <> B.Way{5n, Game.West{}} <> B.Way{3n, Game.South{}} <> _, us)))
      ({==}, ({==}, ({==}, {==})))

def eight_new_ep(cs: +List<Nat>, +us: +List<Nat>) -> E8.Ok(B.ranks(B.partners(B.Way{9n, Game.East{}} <> B.Way{12n, Game.North{}} <> B.permute(cs, [B.Way{3n, Game.South{}}, B.Way{5n, Game.West{}}]), us))):
  match cs:
    case Nil{}:
      ({==}, ({==}, ({==}, {==})))
    case Con{c, r}:
      match c:
        case 0n:
          eight_new_epr(r, us)
        case 1n+c:
          eight_new_eph(r, us)

def eight_new_e(cs: +List<Nat>, +us: +List<Nat>) -> E8.Ok(B.ranks(B.partners(B.Way{9n, Game.East{}} <> B.permute(cs, [B.Way{3n, Game.South{}}, B.Way{5n, Game.West{}}, B.Way{12n, Game.North{}}]), us))):
  match cs:
    case Nil{}:
      ({==}, ({==}, ({==}, {==})))
    case Con{c, r}:
      match c:
        case 0n:
          eight_new_er(r, us)
        case 1n:
          eight_new_eh(r, us)
        case 2n+c:
          eight_new_ep(r, us)

def eight_new_prh(cs: +List<Nat>, +us: +List<Nat>) -> E8.Ok(B.ranks(B.partners(B.Way{12n, Game.North{}} <> B.Way{3n, Game.South{}} <> B.Way{5n, Game.West{}} <> B.permute(cs, [B.Way{9n, Game.East{}}]), us))):
  match cs:
    case Nil{}:
      ({==}, ({==}, ({==}, {==})))
    case Con{c, r}:
      %Equal.sym(+List<B.Way>, B.permute(r, Nil{}), Nil{}, none(r)) : E8.Ok(B.ranks(B.partners(B.Way{12n, Game.North{}} <> B.Way{3n, Game.South{}} <> B.Way{5n, Game.West{}} <> B.Way{9n, Game.East{}} <> _, us)))
      ({==}, ({==}, ({==}, {==})))

def eight_new_pre(cs: +List<Nat>, +us: +List<Nat>) -> E8.Ok(B.ranks(B.partners(B.Way{12n, Game.North{}} <> B.Way{3n, Game.South{}} <> B.Way{9n, Game.East{}} <> B.permute(cs, [B.Way{5n, Game.West{}}]), us))):
  match cs:
    case Nil{}:
      ({==}, ({==}, ({==}, {==})))
    case Con{c, r}:
      %Equal.sym(+List<B.Way>, B.permute(r, Nil{}), Nil{}, none(r)) : E8.Ok(B.ranks(B.partners(B.Way{12n, Game.North{}} <> B.Way{3n, Game.South{}} <> B.Way{9n, Game.East{}} <> B.Way{5n, Game.West{}} <> _, us)))
      ({==}, ({==}, ({==}, {==})))

def eight_new_pr(cs: +List<Nat>, +us: +List<Nat>) -> E8.Ok(B.ranks(B.partners(B.Way{12n, Game.North{}} <> B.Way{3n, Game.South{}} <> B.permute(cs, [B.Way{5n, Game.West{}}, B.Way{9n, Game.East{}}]), us))):
  match cs:
    case Nil{}:
      ({==}, ({==}, ({==}, {==})))
    case Con{c, r}:
      match c:
        case 0n:
          eight_new_prh(r, us)
        case 1n+c:
          eight_new_pre(r, us)

def eight_new_phr(cs: +List<Nat>, +us: +List<Nat>) -> E8.Ok(B.ranks(B.partners(B.Way{12n, Game.North{}} <> B.Way{5n, Game.West{}} <> B.Way{3n, Game.South{}} <> B.permute(cs, [B.Way{9n, Game.East{}}]), us))):
  match cs:
    case Nil{}:
      ({==}, ({==}, ({==}, {==})))
    case Con{c, r}:
      %Equal.sym(+List<B.Way>, B.permute(r, Nil{}), Nil{}, none(r)) : E8.Ok(B.ranks(B.partners(B.Way{12n, Game.North{}} <> B.Way{5n, Game.West{}} <> B.Way{3n, Game.South{}} <> B.Way{9n, Game.East{}} <> _, us)))
      ({==}, ({==}, ({==}, {==})))

def eight_new_phe(cs: +List<Nat>, +us: +List<Nat>) -> E8.Ok(B.ranks(B.partners(B.Way{12n, Game.North{}} <> B.Way{5n, Game.West{}} <> B.Way{9n, Game.East{}} <> B.permute(cs, [B.Way{3n, Game.South{}}]), us))):
  match cs:
    case Nil{}:
      ({==}, ({==}, ({==}, {==})))
    case Con{c, r}:
      %Equal.sym(+List<B.Way>, B.permute(r, Nil{}), Nil{}, none(r)) : E8.Ok(B.ranks(B.partners(B.Way{12n, Game.North{}} <> B.Way{5n, Game.West{}} <> B.Way{9n, Game.East{}} <> B.Way{3n, Game.South{}} <> _, us)))
      ({==}, ({==}, ({==}, {==})))

def eight_new_ph(cs: +List<Nat>, +us: +List<Nat>) -> E8.Ok(B.ranks(B.partners(B.Way{12n, Game.North{}} <> B.Way{5n, Game.West{}} <> B.permute(cs, [B.Way{3n, Game.South{}}, B.Way{9n, Game.East{}}]), us))):
  match cs:
    case Nil{}:
      ({==}, ({==}, ({==}, {==})))
    case Con{c, r}:
      match c:
        case 0n:
          eight_new_phr(r, us)
        case 1n+c:
          eight_new_phe(r, us)

def eight_new_per(cs: +List<Nat>, +us: +List<Nat>) -> E8.Ok(B.ranks(B.partners(B.Way{12n, Game.North{}} <> B.Way{9n, Game.East{}} <> B.Way{3n, Game.South{}} <> B.permute(cs, [B.Way{5n, Game.West{}}]), us))):
  match cs:
    case Nil{}:
      ({==}, ({==}, ({==}, {==})))
    case Con{c, r}:
      %Equal.sym(+List<B.Way>, B.permute(r, Nil{}), Nil{}, none(r)) : E8.Ok(B.ranks(B.partners(B.Way{12n, Game.North{}} <> B.Way{9n, Game.East{}} <> B.Way{3n, Game.South{}} <> B.Way{5n, Game.West{}} <> _, us)))
      ({==}, ({==}, ({==}, {==})))

def eight_new_peh(cs: +List<Nat>, +us: +List<Nat>) -> E8.Ok(B.ranks(B.partners(B.Way{12n, Game.North{}} <> B.Way{9n, Game.East{}} <> B.Way{5n, Game.West{}} <> B.permute(cs, [B.Way{3n, Game.South{}}]), us))):
  match cs:
    case Nil{}:
      ({==}, ({==}, ({==}, {==})))
    case Con{c, r}:
      %Equal.sym(+List<B.Way>, B.permute(r, Nil{}), Nil{}, none(r)) : E8.Ok(B.ranks(B.partners(B.Way{12n, Game.North{}} <> B.Way{9n, Game.East{}} <> B.Way{5n, Game.West{}} <> B.Way{3n, Game.South{}} <> _, us)))
      ({==}, ({==}, ({==}, {==})))

def eight_new_pe(cs: +List<Nat>, +us: +List<Nat>) -> E8.Ok(B.ranks(B.partners(B.Way{12n, Game.North{}} <> B.Way{9n, Game.East{}} <> B.permute(cs, [B.Way{3n, Game.South{}}, B.Way{5n, Game.West{}}]), us))):
  match cs:
    case Nil{}:
      ({==}, ({==}, ({==}, {==})))
    case Con{c, r}:
      match c:
        case 0n:
          eight_new_per(r, us)
        case 1n+c:
          eight_new_peh(r, us)

def eight_new_p(cs: +List<Nat>, +us: +List<Nat>) -> E8.Ok(B.ranks(B.partners(B.Way{12n, Game.North{}} <> B.permute(cs, [B.Way{3n, Game.South{}}, B.Way{5n, Game.West{}}, B.Way{9n, Game.East{}}]), us))):
  match cs:
    case Nil{}:
      ({==}, ({==}, ({==}, {==})))
    case Con{c, r}:
      match c:
        case 0n:
          eight_new_pr(r, us)
        case 1n:
          eight_new_ph(r, us)
        case 2n+c:
          eight_new_pe(r, us)

def eight_new(cs: +List<Nat>, +us: +List<Nat>) -> E8.Ok(B.ranks(B.partners(B.permute(cs, [B.Way{3n, Game.South{}}, B.Way{5n, Game.West{}}, B.Way{9n, Game.East{}}, B.Way{12n, Game.North{}}]), us))):
  match cs:
    case Nil{}:
      ({==}, ({==}, ({==}, {==})))
    case Con{c, r}:
      match c:
        case 0n:
          eight_new_r(r, us)
        case 1n:
          eight_new_h(r, us)
        case 2n:
          eight_new_e(r, us)
        case 3n+c:
          eight_new_p(r, us)

# ---- The print ----

def pot0() -> F.Pot:
  F.Pot{0n, 0n, 0n, 0, 0n, 39n, False{}, 0n, 0}

def tank0() -> F.Tank:
  F.Tank{0n, M.Sand{}, 0n, False{}}

def belt0() -> F.Strip:
  F.Strip{M.Empty{}, M.one(), 0n, Dr.D0{}}

def arm0(+l: B.Luck, +k: Nat, +ws: +List<B.Way>) -> F.Arm:
  F.Arm{0, M.Silicon{}, B.ranks(B.partners(F5.near(l, k, ws), B.row_at(F5.used_of(l), k)))}

def new_z(+l: B.Luck) -> F.Z:
  F.Z{pot0(), pot0(), pot0(), pot0(), pot0(), tank0(), tank0(), belt0(), belt0(), belt0(), belt0(), arm0(l, 2n, F5.base_six()), arm0(l, 8n, F5.base_eight()), B.Sides{False{}, False{}, False{}, False{}}, B.Sides{False{}, False{}, False{}, False{}}, B.Sides{False{}, False{}, False{}, False{}}, 0n, 0n, Nil{}, 0n}

def all_todo() -> +List<Nat>:
  [0n, 2n, 3n, 5n, 6n, 7n, 8n, 9n, 12n, 13n, 14n, 15n, 16n, 17n, 18n, 19n, 20n, 21n]

def state_is(+l: B.Luck) -> {Tk.state(F.Cold{}, 0n, new_z(l), all_todo(), 0n, 0n) == F5.new_state(l) : B.State}:
  {==}

def arms_new(+l: B.Luck) -> Ff.Arms(arm0(l, 2n, F5.base_six()), arm0(l, 8n, F5.base_eight())):
  (six_new(B.row_at(B.orders_of(l), 2n), B.row_at(F5.used_of(l), 2n)), eight_new(B.row_at(B.orders_of(l), 8n), B.row_at(F5.used_of(l), 8n)))

def craft0(+t: M.Timing) -> Cr.Craft(t, 39n, 0):
  match t:
    case M.Float{}:
      ({==}, {==})
    case M.Nominal{}:
      ({==}, {==})

law dawn_new:
  for +f: Du.Fix
  Du.Dawn(f, F.Cold{}, 0n, new_z(Du.f_l(f)), all_todo())

def dawn_new(f):
  +k = {craft0(Du.f_t(f)) : Cr.Craft(Du.f_t(f), 39n, 0)}
  ({==}, ((({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, Unit{})))))))))))))))))), (({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, Unit{})))))))))))))))))), ((k, (k, (k, (k, (k, ({==}, ((0n, ({==}, Inl{{==}})), ((0n, ({==}, Inl{{==}})), ((0n, (({==}, Inl{{==}}), (Unit{}, (Inr{Inl{{==}}}, Inl{{==}})))), ((Unit{}, ({==}, (Inl{{==}}, Inl{{==}}))), ((Unit{}, ({==}, (Inl{{==}}, Inl{{==}}))), (Unit{}, ({==}, (Inl{{==}}, Inl{{==}})))))))))))))), (((Unit{}, {==}), Inl{{==}}), (arms_new(Du.f_l(f)), ({==}, (Inl{{==}}, Unit{}))))))), {==}))
