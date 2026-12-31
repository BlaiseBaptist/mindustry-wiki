import Base
import ./Blocks.bend as B
import ./FiveBoard.bend as P
import ./FiveShip.bend as Sh
import ./FiveState.bend as F
import ./Machine.bend as M
import ./Order.bend as Or
import ./Timing.bend as T

# The visits of the print with five smelters where next to nothing happens: the
# two belts that stay empty, and the outlets.

type Bare is Data:
  B17{}
  B18{}

def no(w: Bare) -> Nat:
  match w:
    case B17{}:
      17n
    case B18{}:
      18n

def nap(w: Bare, +z: F.Z) -> Nat:
  match w:
    case B17{}:
      F.z_n1(z)
    case B18{}:
      F.z_n2(z)

def set_nap(w: Bare, +n: Nat, +z: F.Z) -> F.Z:
  match w:
    case B17{}:
      F.set_n1(n, z)
    case B18{}:
      F.set_n2(n, z)

# One visit more without anything on it.
def dozed(+n: Nat) -> Nat:
  M.doze(Nat.is_lt(n, 60n), n)

def rests(+w: Bare, +z: F.Z) -> Bool:
  Nat.is_eq(dozed(nap(w, z)), 60n)

def after(+w: Bare, +z: F.Z) -> F.Z:
  F.set_done(Sh.done_of(rests(w, z), no(w), F.z_done(z)), set_nap(w, dozed(nap(w, z)), z))

def bare_17(+b: F.Beat, +z: F.Z, +rest: +List<Nat>, +n: Nat, off: Bool) -> {B.requeue(off, B.Belt{M.Empty{}, M.one(), n}, 17n, F.work_at(b, z, rest)) == F.work_at(b, F.set_done(Sh.done_of(off, 17n, F.z_done(z)), F.set_n1(n, z)), Sh.todo_of(off, rest)) : B.Work}:
  match off:
    case True{}:
      {==}
    case False{}:
      {==}

def bare_18(+b: F.Beat, +z: F.Z, +rest: +List<Nat>, +n: Nat, off: Bool) -> {B.requeue(off, B.Belt{M.Empty{}, M.one(), n}, 18n, F.work_at(b, z, rest)) == F.work_at(b, F.set_done(Sh.done_of(off, 18n, F.z_done(z)), F.set_n2(n, z)), Sh.todo_of(off, rest)) : B.Work}:
  match off:
    case True{}:
      {==}
    case False{}:
      {==}

law bare_goes:
  for w: Bare
  for +t: M.Timing
  for +l: B.Luck
  for +b: F.Beat
  for +k: B.Tick
  for +z: F.Z
  for +rest: +List<Nat>
  {Or.next(P.parts(t, l), k, F.work_at(b, z, Con{no(w), rest})) == F.work_at(b, after(w, z), Sh.todo_of(rests(w, z), rest)) : B.Work}

def bare_goes(w, t, l, b, k, z, rest):
  match w:
    case B17{}:
      bare_17(b, z, rest, dozed(F.z_n1(z)), rests(B17{}, z))
    case B18{}:
      bare_18(b, z, rest, dozed(F.z_n2(z)), rests(B18{}, z))

# ---- The outlets ----

type Outlet is Data:
  O19{}
  O20{}
  O21{}

def out_no(w: Outlet) -> Nat:
  match w:
    case O19{}:
      19n
    case O20{}:
      20n
    case O21{}:
      21n

law outlet_goes:
  for w: Outlet
  for +t: M.Timing
  for +l: B.Luck
  for +b: F.Beat
  for +k: B.Tick
  for +z: F.Z
  for +rest: +List<Nat>
  {Or.next(P.parts(t, l), k, F.work_at(b, z, Con{out_no(w), rest})) == F.work_at(b, F.set_done(Con{out_no(w), F.z_done(z)}, z), rest) : B.Work}

def outlet_goes(w, t, l, b, k, z, rest):
  match w:
    case O19{}:
      {==}
    case O20{}:
      {==}
    case O21{}:
      {==}
