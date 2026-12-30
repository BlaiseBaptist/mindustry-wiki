import Base
import ./Game.bend as Game
import ./LastBoard.bend as B
import ./LastCheck.bend as C
import ./Machine.bend as M
import ./LastTreesC.bend as T

# The trees for one drawing of four smelters: a pair of boxes each.
# Printed by explore/columns/emit.py; the kernel checks it.

def r0_0m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{4n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r0_0e() -> {r0_0m() == B.meld(T.a0(), T.b0()) : +List<B.Mask>}:
  {==}

def r0_0() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Cut{3n, B.Aims{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Coal{}, 0n}}}}}}}}, B.Full{}}}

def r0_0_ok() -> M.Yes(B.check(r0_0(), T.foot(), r0_0m(), Nil{})):
  {==}

def r0_1m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r0_1e() -> {r0_1m() == B.meld(T.a0(), T.b1()) : +List<B.Mask>}:
  {==}

def r0_1() -> B.Tree:
  B.Cut{5n, B.To{1n}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Cut{3n, B.Dead{}, B.Starve{B.Sil{}, 3n}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Starve{B.Coal{}, 0n}}}}}}}}, B.Full{}}}}

def r0_1_ok() -> M.Yes(B.check(r0_1(), T.foot(), r0_1m(), Nil{})):
  {==}

def r0_2m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r0_2e() -> {r0_2m() == B.meld(T.a0(), T.b2()) : +List<B.Mask>}:
  {==}

def r0_2() -> B.Tree:
  B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Ends{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Links{}, B.Cut{2n, B.Aims{Game.East{}}, B.Cut{2n, B.To{2n}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Dead{}, B.Starve{B.Sil{}, 2n}, B.Full{}}}, B.Starve{B.Coal{}, 3n}}, B.Starve{B.Coal{}, 3n}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Overs{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Gates{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Unls{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Ends{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Links{}, B.Cut{2n, B.Aims{Game.East{}}, B.Cut{2n, B.To{2n}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Dead{}, B.Starve{B.Sil{}, 2n}, B.Full{}}}, B.Starve{B.Sand{}, 3n}}, B.Starve{B.Sand{}, 3n}}}}}}}}}}

def r0_2_ok() -> M.Yes(B.check(r0_2(), T.foot(), r0_2m(), Nil{})):
  {==}

def r0_3m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{5n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r0_3e() -> {r0_3m() == B.meld(T.a0(), T.b3()) : +List<B.Mask>}:
  {==}

def r0_3() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Cut{3n, B.Aims{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Coal{}, 0n}}}}}}}}, B.Full{}}}

def r0_3_ok() -> M.Yes(B.check(r0_3(), T.foot(), r0_3m(), Nil{})):
  {==}

def r0_4m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r0_4e() -> {r0_4m() == B.meld(T.a0(), T.b4()) : +List<B.Mask>}:
  {==}

def r0_4() -> B.Tree:
  B.Cut{3n, B.To{1n}, B.Cut{2n, B.Dead{}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Starve{B.Coal{}, 0n}}}, B.Full{}}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Aims{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Aims{Game.West{}}, B.Cut{2n, B.To{0n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{2n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Full{}}}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}

def r0_4_ok() -> M.Yes(B.check(r0_4(), T.foot(), r0_4m(), Nil{})):
  {==}

def r0_5m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r0_5e() -> {r0_5m() == B.meld(T.a0(), T.b5()) : +List<B.Mask>}:
  {==}

def r0_5() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Starve{B.Coal{}, 0n}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Starve{B.Coal{}, 0n}}}}}}}}, B.Full{}}}

def r0_5_ok() -> M.Yes(B.check(r0_5(), T.foot(), r0_5m(), Nil{})):
  {==}

def r0_6m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r0_6e() -> {r0_6m() == B.meld(T.a0(), T.b6()) : +List<B.Mask>}:
  {==}

def r0_6() -> B.Tree:
  B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Links{}, B.Cut{3n, B.Aims{Game.East{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Coal{}, 3n}}}}}}}}, B.Full{}}}, B.Cut{3n, B.Dead{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Hubs{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Sand{}, 2n}, B.Cut{3n, B.Overs{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Gates{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Unls{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Links{}, B.Cut{3n, B.Aims{Game.East{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Sand{}, 2n}}, B.Starve{B.Sand{}, 3n}}}}}}}}, B.Full{}}}}

def r0_6_ok() -> M.Yes(B.check(r0_6(), T.foot(), r0_6m(), Nil{})):
  {==}

def r0_7m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r0_7e() -> {r0_7m() == B.meld(T.a0(), T.b7()) : +List<B.Mask>}:
  {==}

def r0_7() -> B.Tree:
  B.Cut{3n, B.To{1n}, B.Cut{2n, B.Dead{}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Starve{B.Coal{}, 0n}}}, B.Full{}}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Aims{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Aims{Game.West{}}, B.Cut{2n, B.To{0n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{2n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Full{}}}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}

def r0_7_ok() -> M.Yes(B.check(r0_7(), T.foot(), r0_7m(), Nil{})):
  {==}

def r0_8m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r0_8e() -> {r0_8m() == B.meld(T.a0(), T.b8()) : +List<B.Mask>}:
  {==}

def r0_8() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Starve{B.Coal{}, 0n}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Starve{B.Coal{}, 0n}}}}}}}}, B.Full{}}}

def r0_8_ok() -> M.Yes(B.check(r0_8(), T.foot(), r0_8m(), Nil{})):
  {==}

def r0_9m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r0_9e() -> {r0_9m() == B.meld(T.a0(), T.b9()) : +List<B.Mask>}:
  {==}

def r0_9() -> B.Tree:
  B.Cut{4n, B.To{0n}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Starve{B.Coal{}, 0n}}}}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Coal{}, 0n}}}}}}}}, B.Full{}}}}

def r0_9_ok() -> M.Yes(B.check(r0_9(), T.foot(), r0_9m(), Nil{})):
  {==}

def r0_10m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r0_10e() -> {r0_10m() == B.meld(T.a0(), T.b10()) : +List<B.Mask>}:
  {==}

def r0_10xm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r0_10xe() -> {r0_10xm() == B.cut(r0_10m(), 3n, B.To{1n}, True{}) : +List<B.Mask>}:
  {==}

def r0_10x() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{3n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Cut{4n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Links{}, B.Cut{4n, B.To{0n}, B.Cut{5n, B.Sorts{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}}}, B.Full{}}

def r0_10x_ok() -> M.Yes(B.check(r0_10x(), T.foot(), r0_10xm(), Nil{})):
  {==}

def r0_10ym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r0_10ye() -> {r0_10ym() == B.cut(r0_10m(), 3n, B.To{1n}, False{}) : +List<B.Mask>}:
  {==}

def r0_10yxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r0_10yxe() -> {r0_10yxm() == B.cut(r0_10ym(), 2n, B.Links{}, True{}) : +List<B.Mask>}:
  {==}

def r0_10yx() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Cut{2n, B.Aims{Game.East{}}, B.Cut{2n, B.To{2n}, B.Starve{B.Coal{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Cut{4n, B.Hubs{}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Overs{}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Unls{}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}}}}}}, B.Starve{B.Coal{}, 0n}}}}, B.Starve{B.Coal{}, 2n}}, B.Cut{2n, B.Aims{Game.East{}}, B.Cut{2n, B.To{2n}, B.Starve{B.Sand{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, B.Cut{4n, B.Hubs{}, B.Leak{B.Sand{}, [B.At{2n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Overs{}, B.Leak{B.Sand{}, [B.At{2n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Unls{}, B.Leak{B.Sand{}, [B.At{2n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Links{}, B.Starve{B.Sand{}, 2n}, B.Leak{B.Sand{}, [B.At{2n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}}}}}}, B.Starve{B.Sand{}, 0n}}}}}, B.Starve{B.Sand{}, 2n}}}, B.Full{}}

def r0_10yx_ok() -> M.Yes(B.check(r0_10yx(), T.foot(), r0_10yxm(), Nil{})):
  {==}

def r0_10yym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r0_10yye() -> {r0_10yym() == B.cut(r0_10ym(), 2n, B.Links{}, False{}) : +List<B.Mask>}:
  {==}

def r0_10yy() -> B.Tree:
  B.Cut{4n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Links{}, B.Cut{4n, B.To{0n}, B.Cut{5n, B.Sorts{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Cut{3n, B.Aims{Game.East{}}, B.Cut{3n, B.To{3n}, B.Starve{B.Coal{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Starve{B.Coal{}, 0n}}}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}}}, B.Full{}}}, B.Cut{3n, B.Dead{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Links{}, B.Cut{3n, B.Aims{Game.East{}}, B.Cut{3n, B.To{3n}, B.Starve{B.Sand{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{3n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Starve{B.Sand{}, 0n}}}}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Sand{}, 0n}}}}}}}}, B.Full{}}}}}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}

def r0_10yy_ok() -> M.Yes(B.check(r0_10yy(), T.foot(), r0_10yym(), Nil{})):
  {==}

def r0_10y_ok() -> M.Yes(B.check(B.Cut{2n, B.Links{}, r0_10yx(), r0_10yy()}, T.foot(), r0_10ym(), Nil{})):
  C.cut_ok(2n, B.Links{}, r0_10yx(), r0_10yy(), T.foot(), r0_10ym(), Nil{}, r0_10yxm(), r0_10yym(), r0_10yxe(), r0_10yye(), r0_10yx_ok(), r0_10yy_ok())

def r0_10_ok() -> M.Yes(B.check(B.Cut{3n, B.To{1n}, r0_10x(), B.Cut{2n, B.Links{}, r0_10yx(), r0_10yy()}}, T.foot(), r0_10m(), Nil{})):
  C.cut_ok(3n, B.To{1n}, r0_10x(), B.Cut{2n, B.Links{}, r0_10yx(), r0_10yy()}, T.foot(), r0_10m(), Nil{}, r0_10xm(), r0_10ym(), r0_10xe(), r0_10ye(), r0_10x_ok(), r0_10y_ok())

def r0_11m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r0_11e() -> {r0_11m() == B.meld(T.a0(), T.b11()) : +List<B.Mask>}:
  {==}

def r0_11() -> B.Tree:
  B.Cut{4n, B.To{0n}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Cut{2n, B.Dead{}, B.Starve{B.Sil{}, 3n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Sil{}, 3n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Sil{}, 3n}, B.Cut{2n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 3n}, B.Cut{2n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 3n}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Sil{}, 3n}, B.Cut{2n, B.Aims{Game.South{}}, B.Starve{B.Sil{}, 3n}, B.Cut{2n, B.To{0n}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{2n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Cut{2n, B.Aims{Game.West{}}, B.Starve{B.Sil{}, 3n}, B.Cut{2n, B.To{2n}, B.Starve{B.Sil{}, 3n}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Full{}}}}}}}}}}}}}

def r0_11_ok() -> M.Yes(B.check(r0_11(), T.foot(), r0_11m(), Nil{})):
  {==}

def row0() -> +List<B.Tree>:
  [r0_0(), r0_1(), r0_2(), r0_3(), r0_4(), r0_5(), r0_6(), r0_7(), r0_8(), r0_9(), B.Cut{3n, B.To{1n}, r0_10x(), B.Cut{2n, B.Links{}, r0_10yx(), r0_10yy()}}, r0_11()]

def row0_is() -> {[r0_0(), r0_1(), r0_2(), r0_3(), r0_4(), r0_5(), r0_6(), r0_7(), r0_8(), r0_9(), B.Cut{3n, B.To{1n}, r0_10x(), B.Cut{2n, B.Links{}, r0_10yx(), r0_10yy()}}, r0_11()] == row0() : +List<B.Tree>}:
  {==}

def row0_bs() -> {[T.b0(), T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()] == T.bs() : +List<+List<B.Mask>>}:
  {==}

def row0_ok() -> M.Yes(B.row(row0(), T.foot(), T.a0(), T.bs())):
  %row0_is() : M.Yes(B.row(_, T.foot(), T.a0(), T.bs()))
  %row0_bs() : M.Yes(B.row([r0_0(), r0_1(), r0_2(), r0_3(), r0_4(), r0_5(), r0_6(), r0_7(), r0_8(), r0_9(), B.Cut{3n, B.To{1n}, r0_10x(), B.Cut{2n, B.Links{}, r0_10yx(), r0_10yy()}}, r0_11()], T.foot(), T.a0(), _))
  C.row_ok(r0_0(), [r0_1(), r0_2(), r0_3(), r0_4(), r0_5(), r0_6(), r0_7(), r0_8(), r0_9(), B.Cut{3n, B.To{1n}, r0_10x(), B.Cut{2n, B.Links{}, r0_10yx(), r0_10yy()}}, r0_11()], T.foot(), T.a0(), T.b0(), [T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r0_0m(), r0_0e(), r0_0_ok(), C.row_ok(r0_1(), [r0_2(), r0_3(), r0_4(), r0_5(), r0_6(), r0_7(), r0_8(), r0_9(), B.Cut{3n, B.To{1n}, r0_10x(), B.Cut{2n, B.Links{}, r0_10yx(), r0_10yy()}}, r0_11()], T.foot(), T.a0(), T.b1(), [T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r0_1m(), r0_1e(), r0_1_ok(), C.row_ok(r0_2(), [r0_3(), r0_4(), r0_5(), r0_6(), r0_7(), r0_8(), r0_9(), B.Cut{3n, B.To{1n}, r0_10x(), B.Cut{2n, B.Links{}, r0_10yx(), r0_10yy()}}, r0_11()], T.foot(), T.a0(), T.b2(), [T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r0_2m(), r0_2e(), r0_2_ok(), C.row_ok(r0_3(), [r0_4(), r0_5(), r0_6(), r0_7(), r0_8(), r0_9(), B.Cut{3n, B.To{1n}, r0_10x(), B.Cut{2n, B.Links{}, r0_10yx(), r0_10yy()}}, r0_11()], T.foot(), T.a0(), T.b3(), [T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r0_3m(), r0_3e(), r0_3_ok(), C.row_ok(r0_4(), [r0_5(), r0_6(), r0_7(), r0_8(), r0_9(), B.Cut{3n, B.To{1n}, r0_10x(), B.Cut{2n, B.Links{}, r0_10yx(), r0_10yy()}}, r0_11()], T.foot(), T.a0(), T.b4(), [T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r0_4m(), r0_4e(), r0_4_ok(), C.row_ok(r0_5(), [r0_6(), r0_7(), r0_8(), r0_9(), B.Cut{3n, B.To{1n}, r0_10x(), B.Cut{2n, B.Links{}, r0_10yx(), r0_10yy()}}, r0_11()], T.foot(), T.a0(), T.b5(), [T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r0_5m(), r0_5e(), r0_5_ok(), C.row_ok(r0_6(), [r0_7(), r0_8(), r0_9(), B.Cut{3n, B.To{1n}, r0_10x(), B.Cut{2n, B.Links{}, r0_10yx(), r0_10yy()}}, r0_11()], T.foot(), T.a0(), T.b6(), [T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r0_6m(), r0_6e(), r0_6_ok(), C.row_ok(r0_7(), [r0_8(), r0_9(), B.Cut{3n, B.To{1n}, r0_10x(), B.Cut{2n, B.Links{}, r0_10yx(), r0_10yy()}}, r0_11()], T.foot(), T.a0(), T.b7(), [T.b8(), T.b9(), T.b10(), T.b11()], r0_7m(), r0_7e(), r0_7_ok(), C.row_ok(r0_8(), [r0_9(), B.Cut{3n, B.To{1n}, r0_10x(), B.Cut{2n, B.Links{}, r0_10yx(), r0_10yy()}}, r0_11()], T.foot(), T.a0(), T.b8(), [T.b9(), T.b10(), T.b11()], r0_8m(), r0_8e(), r0_8_ok(), C.row_ok(r0_9(), [B.Cut{3n, B.To{1n}, r0_10x(), B.Cut{2n, B.Links{}, r0_10yx(), r0_10yy()}}, r0_11()], T.foot(), T.a0(), T.b9(), [T.b10(), T.b11()], r0_9m(), r0_9e(), r0_9_ok(), C.row_ok(B.Cut{3n, B.To{1n}, r0_10x(), B.Cut{2n, B.Links{}, r0_10yx(), r0_10yy()}}, [r0_11()], T.foot(), T.a0(), T.b10(), [T.b11()], r0_10m(), r0_10e(), r0_10_ok(), C.row_ok(r0_11(), [], T.foot(), T.a0(), T.b11(), [], r0_11m(), r0_11e(), r0_11_ok(), {==}))))))))))))

def r1_0m() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{4n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r1_0e() -> {r1_0m() == B.meld(T.a1(), T.b0()) : +List<B.Mask>}:
  {==}

def r1_0() -> B.Tree:
  B.Cut{1n, B.To{3n}, B.Cut{3n, B.Dead{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 3n}}}}}}}}, B.Full{}}}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}}

def r1_0_ok() -> M.Yes(B.check(r1_0(), T.foot(), r1_0m(), Nil{})):
  {==}

def r1_1m() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r1_1e() -> {r1_1m() == B.meld(T.a1(), T.b1()) : +List<B.Mask>}:
  {==}

def r1_1() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, B.Starve{B.Sil{}, 0n}, B.Cut{1n, B.To{3n}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{3n, Game.East{}, 0n}]}, B.Cut{5n, B.To{1n}, B.Starve{B.Coal{}, 0n}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{3n, Game.East{}, 0n}]}}}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}, B.Full{}}}

def r1_1_ok() -> M.Yes(B.check(r1_1(), T.foot(), r1_1m(), Nil{})):
  {==}

def r1_2m() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r1_2e() -> {r1_2m() == B.meld(T.a1(), T.b2()) : +List<B.Mask>}:
  {==}

def r1_2() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Belts{}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Cut{3n, B.Lets{B.Coal{}}, B.Cut{3n, B.Lets{B.Sand{}}, B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, B.Starve{B.Sil{}, 0n}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}]}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}, B.Full{}}}

def r1_2_ok() -> M.Yes(B.check(r1_2(), T.foot(), r1_2m(), Nil{})):
  {==}

def r1_3m() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{5n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r1_3e() -> {r1_3m() == B.meld(T.a1(), T.b3()) : +List<B.Mask>}:
  {==}

def r1_3() -> B.Tree:
  B.Cut{1n, B.To{3n}, B.Cut{3n, B.Dead{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 3n}}}}}}}}, B.Full{}}}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}}

def r1_3_ok() -> M.Yes(B.check(r1_3(), T.foot(), r1_3m(), Nil{})):
  {==}

def r1_4m() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r1_4e() -> {r1_4m() == B.meld(T.a1(), T.b4()) : +List<B.Mask>}:
  {==}

def r1_4xm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r1_4xe() -> {r1_4xm() == B.cut(r1_4m(), 3n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r1_4x() -> B.Tree:
  B.Cut{1n, B.To{3n}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{5n, Game.North{}, B.Outs{}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 3n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 3n}, B.Starve{B.Coal{}, 3n}}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Starve{B.Sil{}, 0n}, B.Cut{5n, B.Hubs{}, B.Starve{B.Sil{}, 0n}, B.Cut{5n, B.Overs{}, B.Starve{B.Sil{}, 0n}, B.Cut{5n, B.Gates{}, B.Starve{B.Sil{}, 0n}, B.Cut{5n, B.Unls{}, B.Starve{B.Sil{}, 0n}, B.Cut{5n, B.Belts{}, B.Starve{B.Sil{}, 0n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 3n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 3n}, B.Starve{B.Coal{}, 3n}}}}}}}}}}}}}}}}}}}}}

def r1_4x_ok() -> M.Yes(B.check(r1_4x(), T.foot(), r1_4xm(), Nil{})):
  {==}

def r1_4ym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r1_4ye() -> {r1_4ym() == B.cut(r1_4m(), 3n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r1_4y() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 3n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 3n}, B.Starve{B.Coal{}, 3n}}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 3n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 3n}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 3n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 3n}, B.Cut{5n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 3n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 3n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 3n}, B.Starve{B.Coal{}, 3n}}}}}}, B.Starve{B.Sand{}, 3n}}}}}}}}}}}}, B.Full{}}

def r1_4y_ok() -> M.Yes(B.check(r1_4y(), T.foot(), r1_4ym(), Nil{})):
  {==}

def r1_4_ok() -> M.Yes(B.check(B.Cut{3n, B.Dead{}, r1_4x(), r1_4y()}, T.foot(), r1_4m(), Nil{})):
  C.cut_ok(3n, B.Dead{}, r1_4x(), r1_4y(), T.foot(), r1_4m(), Nil{}, r1_4xm(), r1_4ym(), r1_4xe(), r1_4ye(), r1_4x_ok(), r1_4y_ok())

def r1_5m() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_5e() -> {r1_5m() == B.meld(T.a1(), T.b5()) : +List<B.Mask>}:
  {==}

def r1_5() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, B.Cut{1n, B.To{3n}, B.Starve{B.Sil{}, 0n}, B.Starve{B.Coal{}, 0n}}, B.Cut{1n, B.To{3n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, B.Cut{3n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Ends{}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{3n, Game.East{}, 0n}]}}}, B.Starve{B.Sand{}, 0n}}}}}, B.Starve{B.Sand{}, 0n}}}}, B.Starve{B.Sand{}, 0n}}}}}}}}}}, B.Full{}}}

def r1_5_ok() -> M.Yes(B.check(r1_5(), T.foot(), r1_5m(), Nil{})):
  {==}

def r1_6m() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r1_6e() -> {r1_6m() == B.meld(T.a1(), T.b6()) : +List<B.Mask>}:
  {==}

def r1_6xm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r1_6xe() -> {r1_6xm() == B.cut(r1_6m(), 3n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r1_6x() -> B.Tree:
  B.Cut{1n, B.To{3n}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 2n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 2n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Cut{2n, B.Lets{B.Coal{}}, B.Cut{2n, B.Lets{B.Sand{}}, B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, B.Starve{B.Sil{}, 2n}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}]}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}}}

def r1_6x_ok() -> M.Yes(B.check(r1_6x(), T.foot(), r1_6xm(), Nil{})):
  {==}

def r1_6ym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r1_6ye() -> {r1_6ym() == B.cut(r1_6m(), 3n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r1_6y() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Belts{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 2n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 2n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Cut{3n, B.Lets{B.Coal{}}, B.Cut{3n, B.Lets{B.Sand{}}, B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, B.Starve{B.Sil{}, 2n}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}]}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}, B.Full{}}

def r1_6y_ok() -> M.Yes(B.check(r1_6y(), T.foot(), r1_6ym(), Nil{})):
  {==}

def r1_6_ok() -> M.Yes(B.check(B.Cut{3n, B.Dead{}, r1_6x(), r1_6y()}, T.foot(), r1_6m(), Nil{})):
  C.cut_ok(3n, B.Dead{}, r1_6x(), r1_6y(), T.foot(), r1_6m(), Nil{}, r1_6xm(), r1_6ym(), r1_6xe(), r1_6ye(), r1_6x_ok(), r1_6y_ok())

def r1_7m() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r1_7e() -> {r1_7m() == B.meld(T.a1(), T.b7()) : +List<B.Mask>}:
  {==}

def r1_7() -> B.Tree:
  B.Cut{1n, B.To{3n}, B.Cut{3n, B.Dead{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Belts{}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Trays{}, B.Starve{B.Coal{}, 0n}, B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, B.Starve{B.Sil{}, 0n}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{3n, Game.East{}, 0n}]}}}}}}}}}}}}}}}}, B.Full{}}}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}}

def r1_7_ok() -> M.Yes(B.check(r1_7(), T.foot(), r1_7m(), Nil{})):
  {==}

def r1_8m() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r1_8e() -> {r1_8m() == B.meld(T.a1(), T.b8()) : +List<B.Mask>}:
  {==}

def r1_8() -> B.Tree:
  B.Cut{1n, B.To{3n}, B.Cut{3n, B.Dead{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, B.Starve{B.Sil{}, 0n}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{3n, Game.East{}, 0n}]}}, B.Starve{B.Coal{}, 0n}}}}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}, B.Full{}}}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}}

def r1_8_ok() -> M.Yes(B.check(r1_8(), T.foot(), r1_8m(), Nil{})):
  {==}

def r1_9m() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_9e() -> {r1_9m() == B.meld(T.a1(), T.b9()) : +List<B.Mask>}:
  {==}

def r1_9() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Cut{4n, B.To{2n}, B.Starve{B.Sil{}, 3n}, B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, B.Cut{1n, B.To{3n}, B.Starve{B.Sil{}, 0n}, B.Starve{B.Coal{}, 0n}}, B.Cut{1n, B.To{3n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, B.Cut{3n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Ends{}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{3n, Game.East{}, 0n}]}}}, B.Starve{B.Sand{}, 0n}}}}}, B.Starve{B.Sand{}, 0n}}}}, B.Starve{B.Sand{}, 0n}}}}}}}}}}}, B.Full{}}}

def r1_9_ok() -> M.Yes(B.check(r1_9(), T.foot(), r1_9m(), Nil{})):
  {==}

def r1_10m() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10e() -> {r1_10m() == B.meld(T.a1(), T.b10()) : +List<B.Mask>}:
  {==}

def r1_10xm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10xe() -> {r1_10xm() == B.cut(r1_10m(), 3n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r1_10xxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{3n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10xxe() -> {r1_10xxm() == B.cut(r1_10xm(), 1n, B.To{3n}, True{}) : +List<B.Mask>}:
  {==}

def r1_10xx() -> B.Tree:
  B.Starve{B.Sil{}, 0n}

def r1_10xx_ok() -> M.Yes(B.check(r1_10xx(), T.foot(), r1_10xxm(), Nil{})):
  {==}

def r1_10xym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10xye() -> {r1_10xym() == B.cut(r1_10xm(), 1n, B.To{3n}, False{}) : +List<B.Mask>}:
  {==}

def r1_10xyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10xyxe() -> {r1_10xyxm() == B.cut(r1_10xym(), 2n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r1_10xyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r1_10xyx_ok() -> M.Yes(B.check(r1_10xyx(), T.foot(), r1_10xyxm(), Nil{})):
  {==}

def r1_10xyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10xyye() -> {r1_10xyym() == B.cut(r1_10xym(), 2n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r1_10xyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10xyyxe() -> {r1_10xyyxm() == B.cut(r1_10xyym(), 2n, B.Crosses{}, True{}) : +List<B.Mask>}:
  {==}

def r1_10xyyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r1_10xyyx_ok() -> M.Yes(B.check(r1_10xyyx(), T.foot(), r1_10xyyxm(), Nil{})):
  {==}

def r1_10xyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10xyyye() -> {r1_10xyyym() == B.cut(r1_10xyym(), 2n, B.Crosses{}, False{}) : +List<B.Mask>}:
  {==}

def r1_10xyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10xyyyxe() -> {r1_10xyyyxm() == B.cut(r1_10xyyym(), 2n, B.Links{}, True{}) : +List<B.Mask>}:
  {==}

def r1_10xyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r1_10xyyyx_ok() -> M.Yes(B.check(r1_10xyyyx(), T.foot(), r1_10xyyyxm(), Nil{})):
  {==}

def r1_10xyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10xyyyye() -> {r1_10xyyyym() == B.cut(r1_10xyyym(), 2n, B.Links{}, False{}) : +List<B.Mask>}:
  {==}

def r1_10xyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Belt{Game.East{}}, B.Arm{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10xyyyyxe() -> {r1_10xyyyyxm() == B.cut(r1_10xyyyym(), 2n, B.Points{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r1_10xyyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r1_10xyyyyx_ok() -> M.Yes(B.check(r1_10xyyyyx(), T.foot(), r1_10xyyyyxm(), Nil{})):
  {==}

def r1_10xyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10xyyyyye() -> {r1_10xyyyyym() == B.cut(r1_10xyyyym(), 2n, B.Points{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r1_10xyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Belt{Game.North{}}, B.Arm{Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10xyyyyyxe() -> {r1_10xyyyyyxm() == B.cut(r1_10xyyyyym(), 2n, B.Points{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r1_10xyyyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r1_10xyyyyyx_ok() -> M.Yes(B.check(r1_10xyyyyyx(), T.foot(), r1_10xyyyyyxm(), Nil{})):
  {==}

def r1_10xyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10xyyyyyye() -> {r1_10xyyyyyym() == B.cut(r1_10xyyyyym(), 2n, B.Points{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r1_10xyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Belt{Game.South{}}, B.Arm{Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10xyyyyyyxe() -> {r1_10xyyyyyyxm() == B.cut(r1_10xyyyyyym(), 2n, B.Points{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r1_10xyyyyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r1_10xyyyyyyx_ok() -> M.Yes(B.check(r1_10xyyyyyyx(), T.foot(), r1_10xyyyyyyxm(), Nil{})):
  {==}

def r1_10xyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10xyyyyyyye() -> {r1_10xyyyyyyym() == B.cut(r1_10xyyyyyym(), 2n, B.Points{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r1_10xyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{True{}, False{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{True{}, False{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10xyyyyyyyxe() -> {r1_10xyyyyyyyxm() == B.cut(r1_10xyyyyyyym(), 2n, B.Passes{B.Coal{}}, True{}) : +List<B.Mask>}:
  {==}

def r1_10xyyyyyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r1_10xyyyyyyyx_ok() -> M.Yes(B.check(r1_10xyyyyyyyx(), T.foot(), r1_10xyyyyyyyxm(), Nil{})):
  {==}

def r1_10xyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10xyyyyyyyye() -> {r1_10xyyyyyyyym() == B.cut(r1_10xyyyyyyym(), 2n, B.Passes{B.Coal{}}, False{}) : +List<B.Mask>}:
  {==}

def r1_10xyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, True{}, False{}}, B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10xyyyyyyyyxe() -> {r1_10xyyyyyyyyxm() == B.cut(r1_10xyyyyyyyym(), 2n, B.Passes{B.Sand{}}, True{}) : +List<B.Mask>}:
  {==}

def r1_10xyyyyyyyyx() -> B.Tree:
  B.Starve{B.Sand{}, 0n}

def r1_10xyyyyyyyyx_ok() -> M.Yes(B.check(r1_10xyyyyyyyyx(), T.foot(), r1_10xyyyyyyyyxm(), Nil{})):
  {==}

def r1_10xyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10xyyyyyyyyye() -> {r1_10xyyyyyyyyym() == B.cut(r1_10xyyyyyyyym(), 2n, B.Passes{B.Sand{}}, False{}) : +List<B.Mask>}:
  {==}

def r1_10xyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10xyyyyyyyyyxe() -> {r1_10xyyyyyyyyyxm() == B.cut(r1_10xyyyyyyyyym(), 4n, B.To{0n}, True{}) : +List<B.Mask>}:
  {==}

def r1_10xyyyyyyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 0n}

def r1_10xyyyyyyyyyx_ok() -> M.Yes(B.check(r1_10xyyyyyyyyyx(), T.foot(), r1_10xyyyyyyyyyxm(), Nil{})):
  {==}

def r1_10xyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10xyyyyyyyyyye() -> {r1_10xyyyyyyyyyym() == B.cut(r1_10xyyyyyyyyym(), 4n, B.To{0n}, False{}) : +List<B.Mask>}:
  {==}

def r1_10xyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Belt{Game.East{}}, B.Arm{Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10xyyyyyyyyyyxe() -> {r1_10xyyyyyyyyyyxm() == B.cut(r1_10xyyyyyyyyyym(), 5n, B.Belts{}, True{}) : +List<B.Mask>}:
  {==}

def r1_10xyyyyyyyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 0n}

def r1_10xyyyyyyyyyyx_ok() -> M.Yes(B.check(r1_10xyyyyyyyyyyx(), T.foot(), r1_10xyyyyyyyyyyxm(), Nil{})):
  {==}

def r1_10xyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10xyyyyyyyyyyye() -> {r1_10xyyyyyyyyyyym() == B.cut(r1_10xyyyyyyyyyym(), 5n, B.Belts{}, False{}) : +List<B.Mask>}:
  {==}

def r1_10xyyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10xyyyyyyyyyyyxe() -> {r1_10xyyyyyyyyyyyxm() == B.cut(r1_10xyyyyyyyyyyym(), 4n, B.Hubs{}, True{}) : +List<B.Mask>}:
  {==}

def r1_10xyyyyyyyyyyyx() -> B.Tree:
  B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}

def r1_10xyyyyyyyyyyyx_ok() -> M.Yes(B.check(r1_10xyyyyyyyyyyyx(), T.foot(), r1_10xyyyyyyyyyyyxm(), Nil{})):
  {==}

def r1_10xyyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10xyyyyyyyyyyyye() -> {r1_10xyyyyyyyyyyyym() == B.cut(r1_10xyyyyyyyyyyym(), 4n, B.Hubs{}, False{}) : +List<B.Mask>}:
  {==}

def r1_10xyyyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10xyyyyyyyyyyyyxe() -> {r1_10xyyyyyyyyyyyyxm() == B.cut(r1_10xyyyyyyyyyyyym(), 4n, B.Overs{}, True{}) : +List<B.Mask>}:
  {==}

def r1_10xyyyyyyyyyyyyx() -> B.Tree:
  B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.South{}, 1n}]}

def r1_10xyyyyyyyyyyyyx_ok() -> M.Yes(B.check(r1_10xyyyyyyyyyyyyx(), T.foot(), r1_10xyyyyyyyyyyyyxm(), Nil{})):
  {==}

def r1_10xyyyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10xyyyyyyyyyyyyye() -> {r1_10xyyyyyyyyyyyyym() == B.cut(r1_10xyyyyyyyyyyyym(), 4n, B.Overs{}, False{}) : +List<B.Mask>}:
  {==}

def r1_10xyyyyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Belt{Game.South{}}, B.Arm{Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10xyyyyyyyyyyyyyxe() -> {r1_10xyyyyyyyyyyyyyxm() == B.cut(r1_10xyyyyyyyyyyyyym(), 4n, B.Belts{}, True{}) : +List<B.Mask>}:
  {==}

def r1_10xyyyyyyyyyyyyyx() -> B.Tree:
  B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}

def r1_10xyyyyyyyyyyyyyx_ok() -> M.Yes(B.check(r1_10xyyyyyyyyyyyyyx(), T.foot(), r1_10xyyyyyyyyyyyyyxm(), Nil{})):
  {==}

def r1_10xyyyyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Tray{}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10xyyyyyyyyyyyyyye() -> {r1_10xyyyyyyyyyyyyyym() == B.cut(r1_10xyyyyyyyyyyyyym(), 4n, B.Belts{}, False{}) : +List<B.Mask>}:
  {==}

def r1_10xyyyyyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Tray{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10xyyyyyyyyyyyyyyxe() -> {r1_10xyyyyyyyyyyyyyyxm() == B.cut(r1_10xyyyyyyyyyyyyyym(), 4n, B.Trays{}, True{}) : +List<B.Mask>}:
  {==}

def r1_10xyyyyyyyyyyyyyyx() -> B.Tree:
  B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}

def r1_10xyyyyyyyyyyyyyyx_ok() -> M.Yes(B.check(r1_10xyyyyyyyyyyyyyyx(), T.foot(), r1_10xyyyyyyyyyyyyyyxm(), Nil{})):
  {==}

def r1_10xyyyyyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10xyyyyyyyyyyyyyyye() -> {r1_10xyyyyyyyyyyyyyyym() == B.cut(r1_10xyyyyyyyyyyyyyym(), 4n, B.Trays{}, False{}) : +List<B.Mask>}:
  {==}

def r1_10xyyyyyyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{True{}, False{}, False{}}, B.Sort{True{}, True{}, False{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10xyyyyyyyyyyyyyyyxe() -> {r1_10xyyyyyyyyyyyyyyyxm() == B.cut(r1_10xyyyyyyyyyyyyyyym(), 4n, B.Passes{B.Coal{}}, True{}) : +List<B.Mask>}:
  {==}

def r1_10xyyyyyyyyyyyyyyyx() -> B.Tree:
  B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.South{}, 1n}]}

def r1_10xyyyyyyyyyyyyyyyx_ok() -> M.Yes(B.check(r1_10xyyyyyyyyyyyyyyyx(), T.foot(), r1_10xyyyyyyyyyyyyyyyxm(), Nil{})):
  {==}

def r1_10xyyyyyyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10xyyyyyyyyyyyyyyyye() -> {r1_10xyyyyyyyyyyyyyyyym() == B.cut(r1_10xyyyyyyyyyyyyyyym(), 4n, B.Passes{B.Coal{}}, False{}) : +List<B.Mask>}:
  {==}

def r1_10xyyyyyyyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, True{}, False{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10xyyyyyyyyyyyyyyyyxe() -> {r1_10xyyyyyyyyyyyyyyyyxm() == B.cut(r1_10xyyyyyyyyyyyyyyyym(), 4n, B.Passes{B.Sand{}}, True{}) : +List<B.Mask>}:
  {==}

def r1_10xyyyyyyyyyyyyyyyyx() -> B.Tree:
  B.Leak{B.Sand{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.South{}, 1n}]}

def r1_10xyyyyyyyyyyyyyyyyx_ok() -> M.Yes(B.check(r1_10xyyyyyyyyyyyyyyyyx(), T.foot(), r1_10xyyyyyyyyyyyyyyyyxm(), Nil{})):
  {==}

def r1_10xyyyyyyyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10xyyyyyyyyyyyyyyyyye() -> {r1_10xyyyyyyyyyyyyyyyyym() == B.cut(r1_10xyyyyyyyyyyyyyyyym(), 4n, B.Passes{B.Sand{}}, False{}) : +List<B.Mask>}:
  {==}

def r1_10xyyyyyyyyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10xyyyyyyyyyyyyyyyyyxe() -> {r1_10xyyyyyyyyyyyyyyyyyxm() == B.cut(r1_10xyyyyyyyyyyyyyyyyym(), 5n, B.Passes{B.Sil{}}, True{}) : +List<B.Mask>}:
  {==}

def r1_10xyyyyyyyyyyyyyyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 0n}

def r1_10xyyyyyyyyyyyyyyyyyx_ok() -> M.Yes(B.check(r1_10xyyyyyyyyyyyyyyyyyx(), T.foot(), r1_10xyyyyyyyyyyyyyyyyyxm(), Nil{})):
  {==}

def r1_10xyyyyyyyyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10xyyyyyyyyyyyyyyyyyye() -> {r1_10xyyyyyyyyyyyyyyyyyym() == B.cut(r1_10xyyyyyyyyyyyyyyyyym(), 5n, B.Passes{B.Sil{}}, False{}) : +List<B.Mask>}:
  {==}

def r1_10xyyyyyyyyyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10xyyyyyyyyyyyyyyyyyyxe() -> {r1_10xyyyyyyyyyyyyyyyyyyxm() == B.gap(r1_10xyyyyyyyyyyyyyyyyyym(), 2n, Game.South{}, B.Of{B.Sand{}}, True{}) : +List<B.Mask>}:
  {==}

def r1_10xyyyyyyyyyyyyyyyyyyx() -> B.Tree:
  B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Trays{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Links{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Unls{}, B.Cut{2n, B.Lets{B.Coal{}}, B.Cut{2n, B.Lets{B.Sand{}}, B.Cut{5n, B.Hubs{}, B.Starve{B.Sil{}, 0n}, B.Cut{5n, B.Overs{}, B.Starve{B.Sil{}, 0n}, B.Cut{5n, B.Gates{}, B.Starve{B.Sil{}, 0n}, B.Cut{5n, B.Ends{}, B.Starve{B.Sil{}, 0n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}}}

def r1_10xyyyyyyyyyyyyyyyyyyx_ok() -> M.Yes(B.check(r1_10xyyyyyyyyyyyyyyyyyyx(), T.foot(), r1_10xyyyyyyyyyyyyyyyyyyxm(), Nil{})):
  {==}

def r1_10xyyyyyyyyyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10xyyyyyyyyyyyyyyyyyyye() -> {r1_10xyyyyyyyyyyyyyyyyyyym() == B.gap(r1_10xyyyyyyyyyyyyyyyyyym(), 2n, Game.South{}, B.Of{B.Sand{}}, False{}) : +List<B.Mask>}:
  {==}

def r1_10xyyyyyyyyyyyyyyyyyyy() -> B.Tree:
  B.Cut{2n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Belts{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Trays{}, B.Starve{B.Sand{}, 0n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, B.Cut{5n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{5n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{5n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{5n, B.Ends{}, B.Cut{4n, B.Gates{}, B.Starve{B.Sil{}, 0n}, B.Cut{4n, B.Unls{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Unls{}, B.Cut{2n, B.Lets{B.Coal{}}, B.Cut{2n, B.Lets{B.Sand{}}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}]}}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Sil{}, 2n}}}}, B.Starve{B.Sand{}, 0n}}}}}, B.Starve{B.Sand{}, 0n}}}}, B.Cut{5n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{5n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{5n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{5n, B.Ends{}, B.Cut{4n, B.Gates{}, B.Starve{B.Sil{}, 0n}, B.Cut{4n, B.Unls{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Unls{}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Cut{2n, B.Lets{B.Coal{}}, B.Cut{2n, B.Lets{B.Sand{}}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}]}}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}, B.Starve{B.Sil{}, 2n}}}}, B.Starve{B.Coal{}, 3n}}}}}}}}}}}

def r1_10xyyyyyyyyyyyyyyyyyyy_ok() -> M.Yes(B.check(r1_10xyyyyyyyyyyyyyyyyyyy(), T.foot(), r1_10xyyyyyyyyyyyyyyyyyyym(), Nil{})):
  {==}

def r1_10xyyyyyyyyyyyyyyyyyy_ok() -> M.Yes(B.check(B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}, T.foot(), r1_10xyyyyyyyyyyyyyyyyyym(), Nil{})):
  C.gap_ok(2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy(), T.foot(), r1_10xyyyyyyyyyyyyyyyyyym(), Nil{}, r1_10xyyyyyyyyyyyyyyyyyyxm(), r1_10xyyyyyyyyyyyyyyyyyyym(), r1_10xyyyyyyyyyyyyyyyyyyxe(), r1_10xyyyyyyyyyyyyyyyyyyye(), r1_10xyyyyyyyyyyyyyyyyyyx_ok(), r1_10xyyyyyyyyyyyyyyyyyyy_ok())

def r1_10xyyyyyyyyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}, T.foot(), r1_10xyyyyyyyyyyyyyyyyym(), Nil{})):
  C.cut_ok(5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}, T.foot(), r1_10xyyyyyyyyyyyyyyyyym(), Nil{}, r1_10xyyyyyyyyyyyyyyyyyxm(), r1_10xyyyyyyyyyyyyyyyyyym(), r1_10xyyyyyyyyyyyyyyyyyxe(), r1_10xyyyyyyyyyyyyyyyyyye(), r1_10xyyyyyyyyyyyyyyyyyx_ok(), r1_10xyyyyyyyyyyyyyyyyyy_ok())

def r1_10xyyyyyyyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}, T.foot(), r1_10xyyyyyyyyyyyyyyyym(), Nil{})):
  C.cut_ok(4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}, T.foot(), r1_10xyyyyyyyyyyyyyyyym(), Nil{}, r1_10xyyyyyyyyyyyyyyyyxm(), r1_10xyyyyyyyyyyyyyyyyym(), r1_10xyyyyyyyyyyyyyyyyxe(), r1_10xyyyyyyyyyyyyyyyyye(), r1_10xyyyyyyyyyyyyyyyyx_ok(), r1_10xyyyyyyyyyyyyyyyyy_ok())

def r1_10xyyyyyyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}}, T.foot(), r1_10xyyyyyyyyyyyyyyym(), Nil{})):
  C.cut_ok(4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}, T.foot(), r1_10xyyyyyyyyyyyyyyym(), Nil{}, r1_10xyyyyyyyyyyyyyyyxm(), r1_10xyyyyyyyyyyyyyyyym(), r1_10xyyyyyyyyyyyyyyyxe(), r1_10xyyyyyyyyyyyyyyyye(), r1_10xyyyyyyyyyyyyyyyx_ok(), r1_10xyyyyyyyyyyyyyyyy_ok())

def r1_10xyyyyyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{4n, B.Trays{}, r1_10xyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}}}, T.foot(), r1_10xyyyyyyyyyyyyyym(), Nil{})):
  C.cut_ok(4n, B.Trays{}, r1_10xyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}}, T.foot(), r1_10xyyyyyyyyyyyyyym(), Nil{}, r1_10xyyyyyyyyyyyyyyxm(), r1_10xyyyyyyyyyyyyyyym(), r1_10xyyyyyyyyyyyyyyxe(), r1_10xyyyyyyyyyyyyyyye(), r1_10xyyyyyyyyyyyyyyx_ok(), r1_10xyyyyyyyyyyyyyyy_ok())

def r1_10xyyyyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{4n, B.Belts{}, r1_10xyyyyyyyyyyyyyx(), B.Cut{4n, B.Trays{}, r1_10xyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}}}}, T.foot(), r1_10xyyyyyyyyyyyyym(), Nil{})):
  C.cut_ok(4n, B.Belts{}, r1_10xyyyyyyyyyyyyyx(), B.Cut{4n, B.Trays{}, r1_10xyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}}}, T.foot(), r1_10xyyyyyyyyyyyyym(), Nil{}, r1_10xyyyyyyyyyyyyyxm(), r1_10xyyyyyyyyyyyyyym(), r1_10xyyyyyyyyyyyyyxe(), r1_10xyyyyyyyyyyyyyye(), r1_10xyyyyyyyyyyyyyx_ok(), r1_10xyyyyyyyyyyyyyy_ok())

def r1_10xyyyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{4n, B.Overs{}, r1_10xyyyyyyyyyyyyx(), B.Cut{4n, B.Belts{}, r1_10xyyyyyyyyyyyyyx(), B.Cut{4n, B.Trays{}, r1_10xyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}}}}}, T.foot(), r1_10xyyyyyyyyyyyym(), Nil{})):
  C.cut_ok(4n, B.Overs{}, r1_10xyyyyyyyyyyyyx(), B.Cut{4n, B.Belts{}, r1_10xyyyyyyyyyyyyyx(), B.Cut{4n, B.Trays{}, r1_10xyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}}}}, T.foot(), r1_10xyyyyyyyyyyyym(), Nil{}, r1_10xyyyyyyyyyyyyxm(), r1_10xyyyyyyyyyyyyym(), r1_10xyyyyyyyyyyyyxe(), r1_10xyyyyyyyyyyyyye(), r1_10xyyyyyyyyyyyyx_ok(), r1_10xyyyyyyyyyyyyy_ok())

def r1_10xyyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{4n, B.Hubs{}, r1_10xyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r1_10xyyyyyyyyyyyyx(), B.Cut{4n, B.Belts{}, r1_10xyyyyyyyyyyyyyx(), B.Cut{4n, B.Trays{}, r1_10xyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}}}}}}, T.foot(), r1_10xyyyyyyyyyyym(), Nil{})):
  C.cut_ok(4n, B.Hubs{}, r1_10xyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r1_10xyyyyyyyyyyyyx(), B.Cut{4n, B.Belts{}, r1_10xyyyyyyyyyyyyyx(), B.Cut{4n, B.Trays{}, r1_10xyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}}}}}, T.foot(), r1_10xyyyyyyyyyyym(), Nil{}, r1_10xyyyyyyyyyyyxm(), r1_10xyyyyyyyyyyyym(), r1_10xyyyyyyyyyyyxe(), r1_10xyyyyyyyyyyyye(), r1_10xyyyyyyyyyyyx_ok(), r1_10xyyyyyyyyyyyy_ok())

def r1_10xyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{5n, B.Belts{}, r1_10xyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r1_10xyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r1_10xyyyyyyyyyyyyx(), B.Cut{4n, B.Belts{}, r1_10xyyyyyyyyyyyyyx(), B.Cut{4n, B.Trays{}, r1_10xyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}}}}}}}, T.foot(), r1_10xyyyyyyyyyym(), Nil{})):
  C.cut_ok(5n, B.Belts{}, r1_10xyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r1_10xyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r1_10xyyyyyyyyyyyyx(), B.Cut{4n, B.Belts{}, r1_10xyyyyyyyyyyyyyx(), B.Cut{4n, B.Trays{}, r1_10xyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}}}}}}, T.foot(), r1_10xyyyyyyyyyym(), Nil{}, r1_10xyyyyyyyyyyxm(), r1_10xyyyyyyyyyyym(), r1_10xyyyyyyyyyyxe(), r1_10xyyyyyyyyyyye(), r1_10xyyyyyyyyyyx_ok(), r1_10xyyyyyyyyyyy_ok())

def r1_10xyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{4n, B.To{0n}, r1_10xyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r1_10xyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r1_10xyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r1_10xyyyyyyyyyyyyx(), B.Cut{4n, B.Belts{}, r1_10xyyyyyyyyyyyyyx(), B.Cut{4n, B.Trays{}, r1_10xyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}, T.foot(), r1_10xyyyyyyyyym(), Nil{})):
  C.cut_ok(4n, B.To{0n}, r1_10xyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r1_10xyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r1_10xyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r1_10xyyyyyyyyyyyyx(), B.Cut{4n, B.Belts{}, r1_10xyyyyyyyyyyyyyx(), B.Cut{4n, B.Trays{}, r1_10xyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}}}}}}}, T.foot(), r1_10xyyyyyyyyym(), Nil{}, r1_10xyyyyyyyyyxm(), r1_10xyyyyyyyyyym(), r1_10xyyyyyyyyyxe(), r1_10xyyyyyyyyyye(), r1_10xyyyyyyyyyx_ok(), r1_10xyyyyyyyyyy_ok())

def r1_10xyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyx(), B.Cut{4n, B.To{0n}, r1_10xyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r1_10xyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r1_10xyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r1_10xyyyyyyyyyyyyx(), B.Cut{4n, B.Belts{}, r1_10xyyyyyyyyyyyyyx(), B.Cut{4n, B.Trays{}, r1_10xyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}, T.foot(), r1_10xyyyyyyyym(), Nil{})):
  C.cut_ok(2n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyx(), B.Cut{4n, B.To{0n}, r1_10xyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r1_10xyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r1_10xyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r1_10xyyyyyyyyyyyyx(), B.Cut{4n, B.Belts{}, r1_10xyyyyyyyyyyyyyx(), B.Cut{4n, B.Trays{}, r1_10xyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}, T.foot(), r1_10xyyyyyyyym(), Nil{}, r1_10xyyyyyyyyxm(), r1_10xyyyyyyyyym(), r1_10xyyyyyyyyxe(), r1_10xyyyyyyyyye(), r1_10xyyyyyyyyx_ok(), r1_10xyyyyyyyyy_ok())

def r1_10xyyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Passes{B.Coal{}}, r1_10xyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyx(), B.Cut{4n, B.To{0n}, r1_10xyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r1_10xyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r1_10xyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r1_10xyyyyyyyyyyyyx(), B.Cut{4n, B.Belts{}, r1_10xyyyyyyyyyyyyyx(), B.Cut{4n, B.Trays{}, r1_10xyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}, T.foot(), r1_10xyyyyyyym(), Nil{})):
  C.cut_ok(2n, B.Passes{B.Coal{}}, r1_10xyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyx(), B.Cut{4n, B.To{0n}, r1_10xyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r1_10xyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r1_10xyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r1_10xyyyyyyyyyyyyx(), B.Cut{4n, B.Belts{}, r1_10xyyyyyyyyyyyyyx(), B.Cut{4n, B.Trays{}, r1_10xyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}, T.foot(), r1_10xyyyyyyym(), Nil{}, r1_10xyyyyyyyxm(), r1_10xyyyyyyyym(), r1_10xyyyyyyyxe(), r1_10xyyyyyyyye(), r1_10xyyyyyyyx_ok(), r1_10xyyyyyyyy_ok())

def r1_10xyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Points{Game.South{}}, r1_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r1_10xyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyx(), B.Cut{4n, B.To{0n}, r1_10xyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r1_10xyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r1_10xyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r1_10xyyyyyyyyyyyyx(), B.Cut{4n, B.Belts{}, r1_10xyyyyyyyyyyyyyx(), B.Cut{4n, B.Trays{}, r1_10xyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}, T.foot(), r1_10xyyyyyym(), Nil{})):
  C.cut_ok(2n, B.Points{Game.South{}}, r1_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r1_10xyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyx(), B.Cut{4n, B.To{0n}, r1_10xyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r1_10xyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r1_10xyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r1_10xyyyyyyyyyyyyx(), B.Cut{4n, B.Belts{}, r1_10xyyyyyyyyyyyyyx(), B.Cut{4n, B.Trays{}, r1_10xyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}, T.foot(), r1_10xyyyyyym(), Nil{}, r1_10xyyyyyyxm(), r1_10xyyyyyyym(), r1_10xyyyyyyxe(), r1_10xyyyyyyye(), r1_10xyyyyyyx_ok(), r1_10xyyyyyyy_ok())

def r1_10xyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Points{Game.North{}}, r1_10xyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r1_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r1_10xyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyx(), B.Cut{4n, B.To{0n}, r1_10xyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r1_10xyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r1_10xyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r1_10xyyyyyyyyyyyyx(), B.Cut{4n, B.Belts{}, r1_10xyyyyyyyyyyyyyx(), B.Cut{4n, B.Trays{}, r1_10xyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}, T.foot(), r1_10xyyyyym(), Nil{})):
  C.cut_ok(2n, B.Points{Game.North{}}, r1_10xyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r1_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r1_10xyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyx(), B.Cut{4n, B.To{0n}, r1_10xyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r1_10xyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r1_10xyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r1_10xyyyyyyyyyyyyx(), B.Cut{4n, B.Belts{}, r1_10xyyyyyyyyyyyyyx(), B.Cut{4n, B.Trays{}, r1_10xyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}, T.foot(), r1_10xyyyyym(), Nil{}, r1_10xyyyyyxm(), r1_10xyyyyyym(), r1_10xyyyyyxe(), r1_10xyyyyyye(), r1_10xyyyyyx_ok(), r1_10xyyyyyy_ok())

def r1_10xyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Points{Game.East{}}, r1_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r1_10xyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r1_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r1_10xyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyx(), B.Cut{4n, B.To{0n}, r1_10xyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r1_10xyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r1_10xyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r1_10xyyyyyyyyyyyyx(), B.Cut{4n, B.Belts{}, r1_10xyyyyyyyyyyyyyx(), B.Cut{4n, B.Trays{}, r1_10xyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, T.foot(), r1_10xyyyym(), Nil{})):
  C.cut_ok(2n, B.Points{Game.East{}}, r1_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r1_10xyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r1_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r1_10xyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyx(), B.Cut{4n, B.To{0n}, r1_10xyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r1_10xyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r1_10xyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r1_10xyyyyyyyyyyyyx(), B.Cut{4n, B.Belts{}, r1_10xyyyyyyyyyyyyyx(), B.Cut{4n, B.Trays{}, r1_10xyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}, T.foot(), r1_10xyyyym(), Nil{}, r1_10xyyyyxm(), r1_10xyyyyym(), r1_10xyyyyxe(), r1_10xyyyyye(), r1_10xyyyyx_ok(), r1_10xyyyyy_ok())

def r1_10xyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Links{}, r1_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r1_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r1_10xyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r1_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r1_10xyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyx(), B.Cut{4n, B.To{0n}, r1_10xyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r1_10xyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r1_10xyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r1_10xyyyyyyyyyyyyx(), B.Cut{4n, B.Belts{}, r1_10xyyyyyyyyyyyyyx(), B.Cut{4n, B.Trays{}, r1_10xyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}, T.foot(), r1_10xyyym(), Nil{})):
  C.cut_ok(2n, B.Links{}, r1_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r1_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r1_10xyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r1_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r1_10xyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyx(), B.Cut{4n, B.To{0n}, r1_10xyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r1_10xyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r1_10xyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r1_10xyyyyyyyyyyyyx(), B.Cut{4n, B.Belts{}, r1_10xyyyyyyyyyyyyyx(), B.Cut{4n, B.Trays{}, r1_10xyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, T.foot(), r1_10xyyym(), Nil{}, r1_10xyyyxm(), r1_10xyyyym(), r1_10xyyyxe(), r1_10xyyyye(), r1_10xyyyx_ok(), r1_10xyyyy_ok())

def r1_10xyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Crosses{}, r1_10xyyx(), B.Cut{2n, B.Links{}, r1_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r1_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r1_10xyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r1_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r1_10xyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyx(), B.Cut{4n, B.To{0n}, r1_10xyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r1_10xyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r1_10xyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r1_10xyyyyyyyyyyyyx(), B.Cut{4n, B.Belts{}, r1_10xyyyyyyyyyyyyyx(), B.Cut{4n, B.Trays{}, r1_10xyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}, T.foot(), r1_10xyym(), Nil{})):
  C.cut_ok(2n, B.Crosses{}, r1_10xyyx(), B.Cut{2n, B.Links{}, r1_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r1_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r1_10xyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r1_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r1_10xyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyx(), B.Cut{4n, B.To{0n}, r1_10xyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r1_10xyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r1_10xyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r1_10xyyyyyyyyyyyyx(), B.Cut{4n, B.Belts{}, r1_10xyyyyyyyyyyyyyx(), B.Cut{4n, B.Trays{}, r1_10xyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}, T.foot(), r1_10xyym(), Nil{}, r1_10xyyxm(), r1_10xyyym(), r1_10xyyxe(), r1_10xyyye(), r1_10xyyx_ok(), r1_10xyyy_ok())

def r1_10xy_ok() -> M.Yes(B.check(B.Cut{2n, B.Dead{}, r1_10xyx(), B.Cut{2n, B.Crosses{}, r1_10xyyx(), B.Cut{2n, B.Links{}, r1_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r1_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r1_10xyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r1_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r1_10xyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyx(), B.Cut{4n, B.To{0n}, r1_10xyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r1_10xyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r1_10xyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r1_10xyyyyyyyyyyyyx(), B.Cut{4n, B.Belts{}, r1_10xyyyyyyyyyyyyyx(), B.Cut{4n, B.Trays{}, r1_10xyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}, T.foot(), r1_10xym(), Nil{})):
  C.cut_ok(2n, B.Dead{}, r1_10xyx(), B.Cut{2n, B.Crosses{}, r1_10xyyx(), B.Cut{2n, B.Links{}, r1_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r1_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r1_10xyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r1_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r1_10xyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyx(), B.Cut{4n, B.To{0n}, r1_10xyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r1_10xyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r1_10xyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r1_10xyyyyyyyyyyyyx(), B.Cut{4n, B.Belts{}, r1_10xyyyyyyyyyyyyyx(), B.Cut{4n, B.Trays{}, r1_10xyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}, T.foot(), r1_10xym(), Nil{}, r1_10xyxm(), r1_10xyym(), r1_10xyxe(), r1_10xyye(), r1_10xyx_ok(), r1_10xyy_ok())

def r1_10x_ok() -> M.Yes(B.check(B.Cut{1n, B.To{3n}, r1_10xx(), B.Cut{2n, B.Dead{}, r1_10xyx(), B.Cut{2n, B.Crosses{}, r1_10xyyx(), B.Cut{2n, B.Links{}, r1_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r1_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r1_10xyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r1_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r1_10xyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyx(), B.Cut{4n, B.To{0n}, r1_10xyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r1_10xyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r1_10xyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r1_10xyyyyyyyyyyyyx(), B.Cut{4n, B.Belts{}, r1_10xyyyyyyyyyyyyyx(), B.Cut{4n, B.Trays{}, r1_10xyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}}, T.foot(), r1_10xm(), Nil{})):
  C.cut_ok(1n, B.To{3n}, r1_10xx(), B.Cut{2n, B.Dead{}, r1_10xyx(), B.Cut{2n, B.Crosses{}, r1_10xyyx(), B.Cut{2n, B.Links{}, r1_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r1_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r1_10xyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r1_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r1_10xyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyx(), B.Cut{4n, B.To{0n}, r1_10xyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r1_10xyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r1_10xyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r1_10xyyyyyyyyyyyyx(), B.Cut{4n, B.Belts{}, r1_10xyyyyyyyyyyyyyx(), B.Cut{4n, B.Trays{}, r1_10xyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}, T.foot(), r1_10xm(), Nil{}, r1_10xxm(), r1_10xym(), r1_10xxe(), r1_10xye(), r1_10xx_ok(), r1_10xy_ok())

def r1_10ym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10ye() -> {r1_10ym() == B.cut(r1_10m(), 3n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r1_10yxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10yxe() -> {r1_10yxm() == B.cut(r1_10ym(), 2n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r1_10yxxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Cross{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10yxxe() -> {r1_10yxxm() == B.cut(r1_10yxm(), 3n, B.Crosses{}, True{}) : +List<B.Mask>}:
  {==}

def r1_10yxx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r1_10yxx_ok() -> M.Yes(B.check(r1_10yxx(), T.foot(), r1_10yxxm(), Nil{})):
  {==}

def r1_10yxym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10yxye() -> {r1_10yxym() == B.cut(r1_10yxm(), 3n, B.Crosses{}, False{}) : +List<B.Mask>}:
  {==}

def r1_10yxyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10yxyxe() -> {r1_10yxyxm() == B.cut(r1_10yxym(), 3n, B.Links{}, True{}) : +List<B.Mask>}:
  {==}

def r1_10yxyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r1_10yxyx_ok() -> M.Yes(B.check(r1_10yxyx(), T.foot(), r1_10yxyxm(), Nil{})):
  {==}

def r1_10yxyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10yxyye() -> {r1_10yxyym() == B.cut(r1_10yxym(), 3n, B.Links{}, False{}) : +List<B.Mask>}:
  {==}

def r1_10yxyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Belt{Game.East{}}, B.Arm{Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10yxyyxe() -> {r1_10yxyyxm() == B.cut(r1_10yxyym(), 3n, B.Points{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r1_10yxyyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r1_10yxyyx_ok() -> M.Yes(B.check(r1_10yxyyx(), T.foot(), r1_10yxyyxm(), Nil{})):
  {==}

def r1_10yxyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10yxyyye() -> {r1_10yxyyym() == B.cut(r1_10yxyym(), 3n, B.Points{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r1_10yxyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Belt{Game.North{}}, B.Arm{Game.North{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10yxyyyxe() -> {r1_10yxyyyxm() == B.cut(r1_10yxyyym(), 3n, B.Points{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r1_10yxyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r1_10yxyyyx_ok() -> M.Yes(B.check(r1_10yxyyyx(), T.foot(), r1_10yxyyyxm(), Nil{})):
  {==}

def r1_10yxyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10yxyyyye() -> {r1_10yxyyyym() == B.cut(r1_10yxyyym(), 3n, B.Points{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r1_10yxyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Belt{Game.South{}}, B.Arm{Game.South{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10yxyyyyxe() -> {r1_10yxyyyyxm() == B.cut(r1_10yxyyyym(), 3n, B.Points{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r1_10yxyyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r1_10yxyyyyx_ok() -> M.Yes(B.check(r1_10yxyyyyx(), T.foot(), r1_10yxyyyyxm(), Nil{})):
  {==}

def r1_10yxyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10yxyyyyye() -> {r1_10yxyyyyym() == B.cut(r1_10yxyyyym(), 3n, B.Points{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r1_10yxyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Sort{True{}, False{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{True{}, False{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10yxyyyyyxe() -> {r1_10yxyyyyyxm() == B.cut(r1_10yxyyyyym(), 3n, B.Passes{B.Coal{}}, True{}) : +List<B.Mask>}:
  {==}

def r1_10yxyyyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r1_10yxyyyyyx_ok() -> M.Yes(B.check(r1_10yxyyyyyx(), T.foot(), r1_10yxyyyyyxm(), Nil{})):
  {==}

def r1_10yxyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10yxyyyyyye() -> {r1_10yxyyyyyym() == B.cut(r1_10yxyyyyym(), 3n, B.Passes{B.Coal{}}, False{}) : +List<B.Mask>}:
  {==}

def r1_10yxyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Sort{False{}, True{}, False{}}, B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10yxyyyyyyxe() -> {r1_10yxyyyyyyxm() == B.cut(r1_10yxyyyyyym(), 3n, B.Passes{B.Sand{}}, True{}) : +List<B.Mask>}:
  {==}

def r1_10yxyyyyyyx() -> B.Tree:
  B.Starve{B.Sand{}, 0n}

def r1_10yxyyyyyyx_ok() -> M.Yes(B.check(r1_10yxyyyyyyx(), T.foot(), r1_10yxyyyyyyxm(), Nil{})):
  {==}

def r1_10yxyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10yxyyyyyyye() -> {r1_10yxyyyyyyym() == B.cut(r1_10yxyyyyyym(), 3n, B.Passes{B.Sand{}}, False{}) : +List<B.Mask>}:
  {==}

def r1_10yxyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10yxyyyyyyyxe() -> {r1_10yxyyyyyyyxm() == B.cut(r1_10yxyyyyyyym(), 4n, B.To{2n}, True{}) : +List<B.Mask>}:
  {==}

def r1_10yxyyyyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 3n}

def r1_10yxyyyyyyyx_ok() -> M.Yes(B.check(r1_10yxyyyyyyyx(), T.foot(), r1_10yxyyyyyyyxm(), Nil{})):
  {==}

def r1_10yxyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10yxyyyyyyyye() -> {r1_10yxyyyyyyyym() == B.cut(r1_10yxyyyyyyym(), 4n, B.To{2n}, False{}) : +List<B.Mask>}:
  {==}

def r1_10yxyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10yxyyyyyyyyxe() -> {r1_10yxyyyyyyyyxm() == B.gap(r1_10yxyyyyyyyym(), 3n, Game.North{}, B.Of{B.Sand{}}, True{}) : +List<B.Mask>}:
  {==}

def r1_10yxyyyyyyyyx() -> B.Tree:
  B.Cut{1n, B.To{3n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Cut{3n, B.Lets{B.Coal{}}, B.Cut{3n, B.Lets{B.Sand{}}, B.Cut{4n, B.Links{}, B.Starve{B.Sil{}, 0n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Hubs{}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Overs{}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.South{}, 1n}]}, B.Cut{4n, B.Belts{}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Trays{}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Passes{B.Coal{}}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.South{}, 1n}]}, B.Cut{4n, B.Passes{B.Sand{}}, B.Leak{B.Sand{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.South{}, 1n}]}, B.Cut{5n, B.Hubs{}, B.Starve{B.Sil{}, 0n}, B.Cut{5n, B.Overs{}, B.Starve{B.Sil{}, 0n}, B.Cut{5n, B.Gates{}, B.Starve{B.Sil{}, 0n}, B.Cut{5n, B.Ends{}, B.Starve{B.Sil{}, 0n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}

def r1_10yxyyyyyyyyx_ok() -> M.Yes(B.check(r1_10yxyyyyyyyyx(), T.foot(), r1_10yxyyyyyyyyxm(), Nil{})):
  {==}

def r1_10yxyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10yxyyyyyyyyye() -> {r1_10yxyyyyyyyyym() == B.gap(r1_10yxyyyyyyyym(), 3n, Game.North{}, B.Of{B.Sand{}}, False{}) : +List<B.Mask>}:
  {==}

def r1_10yxyyyyyyyyy() -> B.Tree:
  B.Cut{3n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Belts{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Trays{}, B.Starve{B.Sand{}, 0n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Cut{1n, B.To{3n}, B.Starve{B.Sand{}, 3n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, B.Cut{3n, B.Unls{}, B.Cut{3n, B.Lets{B.Coal{}}, B.Cut{3n, B.Lets{B.Sand{}}, B.Gap{3n, Game.North{}, B.Outs{}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}]}, B.Cut{4n, B.Links{}, B.Starve{B.Sil{}, 0n}, B.Cut{5n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{5n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{5n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{5n, B.Ends{}, B.Cut{4n, B.Hubs{}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Overs{}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.South{}, 1n}]}, B.Cut{4n, B.Gates{}, B.Starve{B.Sil{}, 0n}, B.Cut{4n, B.Unls{}, B.Starve{B.Sil{}, 0n}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}}}}}, B.Starve{B.Sand{}, 0n}}}}}}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Sand{}, 0n}}}}}, B.Cut{1n, B.To{3n}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Unls{}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Cut{3n, B.Lets{B.Coal{}}, B.Cut{3n, B.Lets{B.Sand{}}, B.Gap{3n, Game.North{}, B.Outs{}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}]}, B.Cut{4n, B.Links{}, B.Starve{B.Sil{}, 0n}, B.Cut{5n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Ends{}, B.Cut{4n, B.Hubs{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Overs{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.South{}, 1n}]}, B.Cut{4n, B.Gates{}, B.Starve{B.Sil{}, 0n}, B.Cut{4n, B.Unls{}, B.Starve{B.Sil{}, 0n}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}}}}}, B.Starve{B.Coal{}, 0n}}}}}}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}, B.Starve{B.Sand{}, 0n}}}}}}}}}

def r1_10yxyyyyyyyyy_ok() -> M.Yes(B.check(r1_10yxyyyyyyyyy(), T.foot(), r1_10yxyyyyyyyyym(), Nil{})):
  {==}

def r1_10yxyyyyyyyy_ok() -> M.Yes(B.check(B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r1_10yxyyyyyyyyx(), r1_10yxyyyyyyyyy()}, T.foot(), r1_10yxyyyyyyyym(), Nil{})):
  C.gap_ok(3n, Game.North{}, B.Of{B.Sand{}}, r1_10yxyyyyyyyyx(), r1_10yxyyyyyyyyy(), T.foot(), r1_10yxyyyyyyyym(), Nil{}, r1_10yxyyyyyyyyxm(), r1_10yxyyyyyyyyym(), r1_10yxyyyyyyyyxe(), r1_10yxyyyyyyyyye(), r1_10yxyyyyyyyyx_ok(), r1_10yxyyyyyyyyy_ok())

def r1_10yxyyyyyyy_ok() -> M.Yes(B.check(B.Cut{4n, B.To{2n}, r1_10yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r1_10yxyyyyyyyyx(), r1_10yxyyyyyyyyy()}}, T.foot(), r1_10yxyyyyyyym(), Nil{})):
  C.cut_ok(4n, B.To{2n}, r1_10yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r1_10yxyyyyyyyyx(), r1_10yxyyyyyyyyy()}, T.foot(), r1_10yxyyyyyyym(), Nil{}, r1_10yxyyyyyyyxm(), r1_10yxyyyyyyyym(), r1_10yxyyyyyyyxe(), r1_10yxyyyyyyyye(), r1_10yxyyyyyyyx_ok(), r1_10yxyyyyyyyy_ok())

def r1_10yxyyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Passes{B.Sand{}}, r1_10yxyyyyyyx(), B.Cut{4n, B.To{2n}, r1_10yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r1_10yxyyyyyyyyx(), r1_10yxyyyyyyyyy()}}}, T.foot(), r1_10yxyyyyyym(), Nil{})):
  C.cut_ok(3n, B.Passes{B.Sand{}}, r1_10yxyyyyyyx(), B.Cut{4n, B.To{2n}, r1_10yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r1_10yxyyyyyyyyx(), r1_10yxyyyyyyyyy()}}, T.foot(), r1_10yxyyyyyym(), Nil{}, r1_10yxyyyyyyxm(), r1_10yxyyyyyyym(), r1_10yxyyyyyyxe(), r1_10yxyyyyyyye(), r1_10yxyyyyyyx_ok(), r1_10yxyyyyyyy_ok())

def r1_10yxyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Passes{B.Coal{}}, r1_10yxyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r1_10yxyyyyyyx(), B.Cut{4n, B.To{2n}, r1_10yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r1_10yxyyyyyyyyx(), r1_10yxyyyyyyyyy()}}}}, T.foot(), r1_10yxyyyyym(), Nil{})):
  C.cut_ok(3n, B.Passes{B.Coal{}}, r1_10yxyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r1_10yxyyyyyyx(), B.Cut{4n, B.To{2n}, r1_10yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r1_10yxyyyyyyyyx(), r1_10yxyyyyyyyyy()}}}, T.foot(), r1_10yxyyyyym(), Nil{}, r1_10yxyyyyyxm(), r1_10yxyyyyyym(), r1_10yxyyyyyxe(), r1_10yxyyyyyye(), r1_10yxyyyyyx_ok(), r1_10yxyyyyyy_ok())

def r1_10yxyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Points{Game.South{}}, r1_10yxyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r1_10yxyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r1_10yxyyyyyyx(), B.Cut{4n, B.To{2n}, r1_10yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r1_10yxyyyyyyyyx(), r1_10yxyyyyyyyyy()}}}}}, T.foot(), r1_10yxyyyym(), Nil{})):
  C.cut_ok(3n, B.Points{Game.South{}}, r1_10yxyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r1_10yxyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r1_10yxyyyyyyx(), B.Cut{4n, B.To{2n}, r1_10yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r1_10yxyyyyyyyyx(), r1_10yxyyyyyyyyy()}}}}, T.foot(), r1_10yxyyyym(), Nil{}, r1_10yxyyyyxm(), r1_10yxyyyyym(), r1_10yxyyyyxe(), r1_10yxyyyyye(), r1_10yxyyyyx_ok(), r1_10yxyyyyy_ok())

def r1_10yxyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Points{Game.North{}}, r1_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r1_10yxyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r1_10yxyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r1_10yxyyyyyyx(), B.Cut{4n, B.To{2n}, r1_10yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r1_10yxyyyyyyyyx(), r1_10yxyyyyyyyyy()}}}}}}, T.foot(), r1_10yxyyym(), Nil{})):
  C.cut_ok(3n, B.Points{Game.North{}}, r1_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r1_10yxyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r1_10yxyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r1_10yxyyyyyyx(), B.Cut{4n, B.To{2n}, r1_10yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r1_10yxyyyyyyyyx(), r1_10yxyyyyyyyyy()}}}}}, T.foot(), r1_10yxyyym(), Nil{}, r1_10yxyyyxm(), r1_10yxyyyym(), r1_10yxyyyxe(), r1_10yxyyyye(), r1_10yxyyyx_ok(), r1_10yxyyyy_ok())

def r1_10yxyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Points{Game.East{}}, r1_10yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r1_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r1_10yxyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r1_10yxyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r1_10yxyyyyyyx(), B.Cut{4n, B.To{2n}, r1_10yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r1_10yxyyyyyyyyx(), r1_10yxyyyyyyyyy()}}}}}}}, T.foot(), r1_10yxyym(), Nil{})):
  C.cut_ok(3n, B.Points{Game.East{}}, r1_10yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r1_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r1_10yxyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r1_10yxyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r1_10yxyyyyyyx(), B.Cut{4n, B.To{2n}, r1_10yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r1_10yxyyyyyyyyx(), r1_10yxyyyyyyyyy()}}}}}}, T.foot(), r1_10yxyym(), Nil{}, r1_10yxyyxm(), r1_10yxyyym(), r1_10yxyyxe(), r1_10yxyyye(), r1_10yxyyx_ok(), r1_10yxyyy_ok())

def r1_10yxy_ok() -> M.Yes(B.check(B.Cut{3n, B.Links{}, r1_10yxyx(), B.Cut{3n, B.Points{Game.East{}}, r1_10yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r1_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r1_10yxyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r1_10yxyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r1_10yxyyyyyyx(), B.Cut{4n, B.To{2n}, r1_10yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r1_10yxyyyyyyyyx(), r1_10yxyyyyyyyyy()}}}}}}}}, T.foot(), r1_10yxym(), Nil{})):
  C.cut_ok(3n, B.Links{}, r1_10yxyx(), B.Cut{3n, B.Points{Game.East{}}, r1_10yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r1_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r1_10yxyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r1_10yxyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r1_10yxyyyyyyx(), B.Cut{4n, B.To{2n}, r1_10yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r1_10yxyyyyyyyyx(), r1_10yxyyyyyyyyy()}}}}}}}, T.foot(), r1_10yxym(), Nil{}, r1_10yxyxm(), r1_10yxyym(), r1_10yxyxe(), r1_10yxyye(), r1_10yxyx_ok(), r1_10yxyy_ok())

def r1_10yx_ok() -> M.Yes(B.check(B.Cut{3n, B.Crosses{}, r1_10yxx(), B.Cut{3n, B.Links{}, r1_10yxyx(), B.Cut{3n, B.Points{Game.East{}}, r1_10yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r1_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r1_10yxyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r1_10yxyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r1_10yxyyyyyyx(), B.Cut{4n, B.To{2n}, r1_10yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r1_10yxyyyyyyyyx(), r1_10yxyyyyyyyyy()}}}}}}}}}, T.foot(), r1_10yxm(), Nil{})):
  C.cut_ok(3n, B.Crosses{}, r1_10yxx(), B.Cut{3n, B.Links{}, r1_10yxyx(), B.Cut{3n, B.Points{Game.East{}}, r1_10yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r1_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r1_10yxyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r1_10yxyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r1_10yxyyyyyyx(), B.Cut{4n, B.To{2n}, r1_10yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r1_10yxyyyyyyyyx(), r1_10yxyyyyyyyyy()}}}}}}}}, T.foot(), r1_10yxm(), Nil{}, r1_10yxxm(), r1_10yxym(), r1_10yxxe(), r1_10yxye(), r1_10yxx_ok(), r1_10yxy_ok())

def r1_10yym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_10yye() -> {r1_10yym() == B.cut(r1_10ym(), 2n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r1_10yy() -> B.Tree:
  B.Full{}

def r1_10yy_ok() -> M.Yes(B.check(r1_10yy(), T.foot(), r1_10yym(), Nil{})):
  {==}

def r1_10y_ok() -> M.Yes(B.check(B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r1_10yxx(), B.Cut{3n, B.Links{}, r1_10yxyx(), B.Cut{3n, B.Points{Game.East{}}, r1_10yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r1_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r1_10yxyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r1_10yxyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r1_10yxyyyyyyx(), B.Cut{4n, B.To{2n}, r1_10yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r1_10yxyyyyyyyyx(), r1_10yxyyyyyyyyy()}}}}}}}}}, r1_10yy()}, T.foot(), r1_10ym(), Nil{})):
  C.cut_ok(2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r1_10yxx(), B.Cut{3n, B.Links{}, r1_10yxyx(), B.Cut{3n, B.Points{Game.East{}}, r1_10yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r1_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r1_10yxyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r1_10yxyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r1_10yxyyyyyyx(), B.Cut{4n, B.To{2n}, r1_10yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r1_10yxyyyyyyyyx(), r1_10yxyyyyyyyyy()}}}}}}}}}, r1_10yy(), T.foot(), r1_10ym(), Nil{}, r1_10yxm(), r1_10yym(), r1_10yxe(), r1_10yye(), r1_10yx_ok(), r1_10yy_ok())

def r1_10_ok() -> M.Yes(B.check(B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r1_10xx(), B.Cut{2n, B.Dead{}, r1_10xyx(), B.Cut{2n, B.Crosses{}, r1_10xyyx(), B.Cut{2n, B.Links{}, r1_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r1_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r1_10xyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r1_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r1_10xyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyx(), B.Cut{4n, B.To{0n}, r1_10xyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r1_10xyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r1_10xyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r1_10xyyyyyyyyyyyyx(), B.Cut{4n, B.Belts{}, r1_10xyyyyyyyyyyyyyx(), B.Cut{4n, B.Trays{}, r1_10xyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r1_10yxx(), B.Cut{3n, B.Links{}, r1_10yxyx(), B.Cut{3n, B.Points{Game.East{}}, r1_10yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r1_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r1_10yxyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r1_10yxyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r1_10yxyyyyyyx(), B.Cut{4n, B.To{2n}, r1_10yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r1_10yxyyyyyyyyx(), r1_10yxyyyyyyyyy()}}}}}}}}}, r1_10yy()}}, T.foot(), r1_10m(), Nil{})):
  C.cut_ok(3n, B.Dead{}, B.Cut{1n, B.To{3n}, r1_10xx(), B.Cut{2n, B.Dead{}, r1_10xyx(), B.Cut{2n, B.Crosses{}, r1_10xyyx(), B.Cut{2n, B.Links{}, r1_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r1_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r1_10xyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r1_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r1_10xyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyx(), B.Cut{4n, B.To{0n}, r1_10xyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r1_10xyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r1_10xyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r1_10xyyyyyyyyyyyyx(), B.Cut{4n, B.Belts{}, r1_10xyyyyyyyyyyyyyx(), B.Cut{4n, B.Trays{}, r1_10xyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r1_10yxx(), B.Cut{3n, B.Links{}, r1_10yxyx(), B.Cut{3n, B.Points{Game.East{}}, r1_10yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r1_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r1_10yxyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r1_10yxyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r1_10yxyyyyyyx(), B.Cut{4n, B.To{2n}, r1_10yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r1_10yxyyyyyyyyx(), r1_10yxyyyyyyyyy()}}}}}}}}}, r1_10yy()}, T.foot(), r1_10m(), Nil{}, r1_10xm(), r1_10ym(), r1_10xe(), r1_10ye(), r1_10x_ok(), r1_10y_ok())

def r1_11m() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r1_11e() -> {r1_11m() == B.meld(T.a1(), T.b11()) : +List<B.Mask>}:
  {==}

def r1_11() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, B.Starve{B.Sil{}, 0n}, B.Cut{4n, B.To{0n}, B.Starve{B.Coal{}, 0n}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{2n, Game.East{}, 0n}]}}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{1n, B.To{3n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, B.Starve{B.Sil{}, 0n}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{3n, Game.East{}, 0n}]}}, B.Starve{B.Coal{}, 0n}}}}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}, B.Starve{B.Sil{}, 0n}}, B.Full{}}}

def r1_11_ok() -> M.Yes(B.check(r1_11(), T.foot(), r1_11m(), Nil{})):
  {==}

def row1() -> +List<B.Tree>:
  [r1_0(), r1_1(), r1_2(), r1_3(), B.Cut{3n, B.Dead{}, r1_4x(), r1_4y()}, r1_5(), B.Cut{3n, B.Dead{}, r1_6x(), r1_6y()}, r1_7(), r1_8(), r1_9(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r1_10xx(), B.Cut{2n, B.Dead{}, r1_10xyx(), B.Cut{2n, B.Crosses{}, r1_10xyyx(), B.Cut{2n, B.Links{}, r1_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r1_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r1_10xyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r1_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r1_10xyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyx(), B.Cut{4n, B.To{0n}, r1_10xyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r1_10xyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r1_10xyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r1_10xyyyyyyyyyyyyx(), B.Cut{4n, B.Belts{}, r1_10xyyyyyyyyyyyyyx(), B.Cut{4n, B.Trays{}, r1_10xyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r1_10yxx(), B.Cut{3n, B.Links{}, r1_10yxyx(), B.Cut{3n, B.Points{Game.East{}}, r1_10yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r1_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r1_10yxyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r1_10yxyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r1_10yxyyyyyyx(), B.Cut{4n, B.To{2n}, r1_10yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r1_10yxyyyyyyyyx(), r1_10yxyyyyyyyyy()}}}}}}}}}, r1_10yy()}}, r1_11()]

def row1_is() -> {[r1_0(), r1_1(), r1_2(), r1_3(), B.Cut{3n, B.Dead{}, r1_4x(), r1_4y()}, r1_5(), B.Cut{3n, B.Dead{}, r1_6x(), r1_6y()}, r1_7(), r1_8(), r1_9(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r1_10xx(), B.Cut{2n, B.Dead{}, r1_10xyx(), B.Cut{2n, B.Crosses{}, r1_10xyyx(), B.Cut{2n, B.Links{}, r1_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r1_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r1_10xyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r1_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r1_10xyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyx(), B.Cut{4n, B.To{0n}, r1_10xyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r1_10xyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r1_10xyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r1_10xyyyyyyyyyyyyx(), B.Cut{4n, B.Belts{}, r1_10xyyyyyyyyyyyyyx(), B.Cut{4n, B.Trays{}, r1_10xyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r1_10yxx(), B.Cut{3n, B.Links{}, r1_10yxyx(), B.Cut{3n, B.Points{Game.East{}}, r1_10yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r1_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r1_10yxyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r1_10yxyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r1_10yxyyyyyyx(), B.Cut{4n, B.To{2n}, r1_10yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r1_10yxyyyyyyyyx(), r1_10yxyyyyyyyyy()}}}}}}}}}, r1_10yy()}}, r1_11()] == row1() : +List<B.Tree>}:
  {==}

def row1_bs() -> {[T.b0(), T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()] == T.bs() : +List<+List<B.Mask>>}:
  {==}

def row1_ok() -> M.Yes(B.row(row1(), T.foot(), T.a1(), T.bs())):
  %row1_is() : M.Yes(B.row(_, T.foot(), T.a1(), T.bs()))
  %row1_bs() : M.Yes(B.row([r1_0(), r1_1(), r1_2(), r1_3(), B.Cut{3n, B.Dead{}, r1_4x(), r1_4y()}, r1_5(), B.Cut{3n, B.Dead{}, r1_6x(), r1_6y()}, r1_7(), r1_8(), r1_9(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r1_10xx(), B.Cut{2n, B.Dead{}, r1_10xyx(), B.Cut{2n, B.Crosses{}, r1_10xyyx(), B.Cut{2n, B.Links{}, r1_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r1_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r1_10xyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r1_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r1_10xyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyx(), B.Cut{4n, B.To{0n}, r1_10xyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r1_10xyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r1_10xyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r1_10xyyyyyyyyyyyyx(), B.Cut{4n, B.Belts{}, r1_10xyyyyyyyyyyyyyx(), B.Cut{4n, B.Trays{}, r1_10xyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r1_10yxx(), B.Cut{3n, B.Links{}, r1_10yxyx(), B.Cut{3n, B.Points{Game.East{}}, r1_10yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r1_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r1_10yxyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r1_10yxyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r1_10yxyyyyyyx(), B.Cut{4n, B.To{2n}, r1_10yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r1_10yxyyyyyyyyx(), r1_10yxyyyyyyyyy()}}}}}}}}}, r1_10yy()}}, r1_11()], T.foot(), T.a1(), _))
  C.row_ok(r1_0(), [r1_1(), r1_2(), r1_3(), B.Cut{3n, B.Dead{}, r1_4x(), r1_4y()}, r1_5(), B.Cut{3n, B.Dead{}, r1_6x(), r1_6y()}, r1_7(), r1_8(), r1_9(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r1_10xx(), B.Cut{2n, B.Dead{}, r1_10xyx(), B.Cut{2n, B.Crosses{}, r1_10xyyx(), B.Cut{2n, B.Links{}, r1_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r1_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r1_10xyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r1_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r1_10xyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyx(), B.Cut{4n, B.To{0n}, r1_10xyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r1_10xyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r1_10xyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r1_10xyyyyyyyyyyyyx(), B.Cut{4n, B.Belts{}, r1_10xyyyyyyyyyyyyyx(), B.Cut{4n, B.Trays{}, r1_10xyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r1_10yxx(), B.Cut{3n, B.Links{}, r1_10yxyx(), B.Cut{3n, B.Points{Game.East{}}, r1_10yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r1_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r1_10yxyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r1_10yxyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r1_10yxyyyyyyx(), B.Cut{4n, B.To{2n}, r1_10yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r1_10yxyyyyyyyyx(), r1_10yxyyyyyyyyy()}}}}}}}}}, r1_10yy()}}, r1_11()], T.foot(), T.a1(), T.b0(), [T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r1_0m(), r1_0e(), r1_0_ok(), C.row_ok(r1_1(), [r1_2(), r1_3(), B.Cut{3n, B.Dead{}, r1_4x(), r1_4y()}, r1_5(), B.Cut{3n, B.Dead{}, r1_6x(), r1_6y()}, r1_7(), r1_8(), r1_9(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r1_10xx(), B.Cut{2n, B.Dead{}, r1_10xyx(), B.Cut{2n, B.Crosses{}, r1_10xyyx(), B.Cut{2n, B.Links{}, r1_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r1_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r1_10xyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r1_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r1_10xyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyx(), B.Cut{4n, B.To{0n}, r1_10xyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r1_10xyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r1_10xyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r1_10xyyyyyyyyyyyyx(), B.Cut{4n, B.Belts{}, r1_10xyyyyyyyyyyyyyx(), B.Cut{4n, B.Trays{}, r1_10xyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r1_10yxx(), B.Cut{3n, B.Links{}, r1_10yxyx(), B.Cut{3n, B.Points{Game.East{}}, r1_10yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r1_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r1_10yxyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r1_10yxyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r1_10yxyyyyyyx(), B.Cut{4n, B.To{2n}, r1_10yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r1_10yxyyyyyyyyx(), r1_10yxyyyyyyyyy()}}}}}}}}}, r1_10yy()}}, r1_11()], T.foot(), T.a1(), T.b1(), [T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r1_1m(), r1_1e(), r1_1_ok(), C.row_ok(r1_2(), [r1_3(), B.Cut{3n, B.Dead{}, r1_4x(), r1_4y()}, r1_5(), B.Cut{3n, B.Dead{}, r1_6x(), r1_6y()}, r1_7(), r1_8(), r1_9(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r1_10xx(), B.Cut{2n, B.Dead{}, r1_10xyx(), B.Cut{2n, B.Crosses{}, r1_10xyyx(), B.Cut{2n, B.Links{}, r1_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r1_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r1_10xyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r1_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r1_10xyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyx(), B.Cut{4n, B.To{0n}, r1_10xyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r1_10xyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r1_10xyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r1_10xyyyyyyyyyyyyx(), B.Cut{4n, B.Belts{}, r1_10xyyyyyyyyyyyyyx(), B.Cut{4n, B.Trays{}, r1_10xyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r1_10yxx(), B.Cut{3n, B.Links{}, r1_10yxyx(), B.Cut{3n, B.Points{Game.East{}}, r1_10yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r1_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r1_10yxyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r1_10yxyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r1_10yxyyyyyyx(), B.Cut{4n, B.To{2n}, r1_10yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r1_10yxyyyyyyyyx(), r1_10yxyyyyyyyyy()}}}}}}}}}, r1_10yy()}}, r1_11()], T.foot(), T.a1(), T.b2(), [T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r1_2m(), r1_2e(), r1_2_ok(), C.row_ok(r1_3(), [B.Cut{3n, B.Dead{}, r1_4x(), r1_4y()}, r1_5(), B.Cut{3n, B.Dead{}, r1_6x(), r1_6y()}, r1_7(), r1_8(), r1_9(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r1_10xx(), B.Cut{2n, B.Dead{}, r1_10xyx(), B.Cut{2n, B.Crosses{}, r1_10xyyx(), B.Cut{2n, B.Links{}, r1_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r1_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r1_10xyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r1_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r1_10xyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyx(), B.Cut{4n, B.To{0n}, r1_10xyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r1_10xyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r1_10xyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r1_10xyyyyyyyyyyyyx(), B.Cut{4n, B.Belts{}, r1_10xyyyyyyyyyyyyyx(), B.Cut{4n, B.Trays{}, r1_10xyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r1_10yxx(), B.Cut{3n, B.Links{}, r1_10yxyx(), B.Cut{3n, B.Points{Game.East{}}, r1_10yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r1_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r1_10yxyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r1_10yxyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r1_10yxyyyyyyx(), B.Cut{4n, B.To{2n}, r1_10yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r1_10yxyyyyyyyyx(), r1_10yxyyyyyyyyy()}}}}}}}}}, r1_10yy()}}, r1_11()], T.foot(), T.a1(), T.b3(), [T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r1_3m(), r1_3e(), r1_3_ok(), C.row_ok(B.Cut{3n, B.Dead{}, r1_4x(), r1_4y()}, [r1_5(), B.Cut{3n, B.Dead{}, r1_6x(), r1_6y()}, r1_7(), r1_8(), r1_9(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r1_10xx(), B.Cut{2n, B.Dead{}, r1_10xyx(), B.Cut{2n, B.Crosses{}, r1_10xyyx(), B.Cut{2n, B.Links{}, r1_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r1_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r1_10xyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r1_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r1_10xyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyx(), B.Cut{4n, B.To{0n}, r1_10xyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r1_10xyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r1_10xyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r1_10xyyyyyyyyyyyyx(), B.Cut{4n, B.Belts{}, r1_10xyyyyyyyyyyyyyx(), B.Cut{4n, B.Trays{}, r1_10xyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r1_10yxx(), B.Cut{3n, B.Links{}, r1_10yxyx(), B.Cut{3n, B.Points{Game.East{}}, r1_10yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r1_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r1_10yxyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r1_10yxyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r1_10yxyyyyyyx(), B.Cut{4n, B.To{2n}, r1_10yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r1_10yxyyyyyyyyx(), r1_10yxyyyyyyyyy()}}}}}}}}}, r1_10yy()}}, r1_11()], T.foot(), T.a1(), T.b4(), [T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r1_4m(), r1_4e(), r1_4_ok(), C.row_ok(r1_5(), [B.Cut{3n, B.Dead{}, r1_6x(), r1_6y()}, r1_7(), r1_8(), r1_9(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r1_10xx(), B.Cut{2n, B.Dead{}, r1_10xyx(), B.Cut{2n, B.Crosses{}, r1_10xyyx(), B.Cut{2n, B.Links{}, r1_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r1_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r1_10xyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r1_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r1_10xyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyx(), B.Cut{4n, B.To{0n}, r1_10xyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r1_10xyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r1_10xyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r1_10xyyyyyyyyyyyyx(), B.Cut{4n, B.Belts{}, r1_10xyyyyyyyyyyyyyx(), B.Cut{4n, B.Trays{}, r1_10xyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r1_10yxx(), B.Cut{3n, B.Links{}, r1_10yxyx(), B.Cut{3n, B.Points{Game.East{}}, r1_10yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r1_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r1_10yxyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r1_10yxyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r1_10yxyyyyyyx(), B.Cut{4n, B.To{2n}, r1_10yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r1_10yxyyyyyyyyx(), r1_10yxyyyyyyyyy()}}}}}}}}}, r1_10yy()}}, r1_11()], T.foot(), T.a1(), T.b5(), [T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r1_5m(), r1_5e(), r1_5_ok(), C.row_ok(B.Cut{3n, B.Dead{}, r1_6x(), r1_6y()}, [r1_7(), r1_8(), r1_9(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r1_10xx(), B.Cut{2n, B.Dead{}, r1_10xyx(), B.Cut{2n, B.Crosses{}, r1_10xyyx(), B.Cut{2n, B.Links{}, r1_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r1_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r1_10xyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r1_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r1_10xyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyx(), B.Cut{4n, B.To{0n}, r1_10xyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r1_10xyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r1_10xyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r1_10xyyyyyyyyyyyyx(), B.Cut{4n, B.Belts{}, r1_10xyyyyyyyyyyyyyx(), B.Cut{4n, B.Trays{}, r1_10xyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r1_10yxx(), B.Cut{3n, B.Links{}, r1_10yxyx(), B.Cut{3n, B.Points{Game.East{}}, r1_10yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r1_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r1_10yxyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r1_10yxyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r1_10yxyyyyyyx(), B.Cut{4n, B.To{2n}, r1_10yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r1_10yxyyyyyyyyx(), r1_10yxyyyyyyyyy()}}}}}}}}}, r1_10yy()}}, r1_11()], T.foot(), T.a1(), T.b6(), [T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r1_6m(), r1_6e(), r1_6_ok(), C.row_ok(r1_7(), [r1_8(), r1_9(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r1_10xx(), B.Cut{2n, B.Dead{}, r1_10xyx(), B.Cut{2n, B.Crosses{}, r1_10xyyx(), B.Cut{2n, B.Links{}, r1_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r1_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r1_10xyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r1_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r1_10xyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyx(), B.Cut{4n, B.To{0n}, r1_10xyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r1_10xyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r1_10xyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r1_10xyyyyyyyyyyyyx(), B.Cut{4n, B.Belts{}, r1_10xyyyyyyyyyyyyyx(), B.Cut{4n, B.Trays{}, r1_10xyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r1_10yxx(), B.Cut{3n, B.Links{}, r1_10yxyx(), B.Cut{3n, B.Points{Game.East{}}, r1_10yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r1_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r1_10yxyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r1_10yxyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r1_10yxyyyyyyx(), B.Cut{4n, B.To{2n}, r1_10yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r1_10yxyyyyyyyyx(), r1_10yxyyyyyyyyy()}}}}}}}}}, r1_10yy()}}, r1_11()], T.foot(), T.a1(), T.b7(), [T.b8(), T.b9(), T.b10(), T.b11()], r1_7m(), r1_7e(), r1_7_ok(), C.row_ok(r1_8(), [r1_9(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r1_10xx(), B.Cut{2n, B.Dead{}, r1_10xyx(), B.Cut{2n, B.Crosses{}, r1_10xyyx(), B.Cut{2n, B.Links{}, r1_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r1_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r1_10xyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r1_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r1_10xyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyx(), B.Cut{4n, B.To{0n}, r1_10xyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r1_10xyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r1_10xyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r1_10xyyyyyyyyyyyyx(), B.Cut{4n, B.Belts{}, r1_10xyyyyyyyyyyyyyx(), B.Cut{4n, B.Trays{}, r1_10xyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r1_10yxx(), B.Cut{3n, B.Links{}, r1_10yxyx(), B.Cut{3n, B.Points{Game.East{}}, r1_10yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r1_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r1_10yxyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r1_10yxyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r1_10yxyyyyyyx(), B.Cut{4n, B.To{2n}, r1_10yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r1_10yxyyyyyyyyx(), r1_10yxyyyyyyyyy()}}}}}}}}}, r1_10yy()}}, r1_11()], T.foot(), T.a1(), T.b8(), [T.b9(), T.b10(), T.b11()], r1_8m(), r1_8e(), r1_8_ok(), C.row_ok(r1_9(), [B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r1_10xx(), B.Cut{2n, B.Dead{}, r1_10xyx(), B.Cut{2n, B.Crosses{}, r1_10xyyx(), B.Cut{2n, B.Links{}, r1_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r1_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r1_10xyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r1_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r1_10xyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyx(), B.Cut{4n, B.To{0n}, r1_10xyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r1_10xyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r1_10xyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r1_10xyyyyyyyyyyyyx(), B.Cut{4n, B.Belts{}, r1_10xyyyyyyyyyyyyyx(), B.Cut{4n, B.Trays{}, r1_10xyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r1_10yxx(), B.Cut{3n, B.Links{}, r1_10yxyx(), B.Cut{3n, B.Points{Game.East{}}, r1_10yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r1_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r1_10yxyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r1_10yxyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r1_10yxyyyyyyx(), B.Cut{4n, B.To{2n}, r1_10yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r1_10yxyyyyyyyyx(), r1_10yxyyyyyyyyy()}}}}}}}}}, r1_10yy()}}, r1_11()], T.foot(), T.a1(), T.b9(), [T.b10(), T.b11()], r1_9m(), r1_9e(), r1_9_ok(), C.row_ok(B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r1_10xx(), B.Cut{2n, B.Dead{}, r1_10xyx(), B.Cut{2n, B.Crosses{}, r1_10xyyx(), B.Cut{2n, B.Links{}, r1_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r1_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r1_10xyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r1_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r1_10xyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyx(), B.Cut{4n, B.To{0n}, r1_10xyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r1_10xyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r1_10xyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r1_10xyyyyyyyyyyyyx(), B.Cut{4n, B.Belts{}, r1_10xyyyyyyyyyyyyyx(), B.Cut{4n, B.Trays{}, r1_10xyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Coal{}}, r1_10xyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Passes{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r1_10xyyyyyyyyyyyyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r1_10xyyyyyyyyyyyyyyyyyyx(), r1_10xyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r1_10yxx(), B.Cut{3n, B.Links{}, r1_10yxyx(), B.Cut{3n, B.Points{Game.East{}}, r1_10yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r1_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r1_10yxyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r1_10yxyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r1_10yxyyyyyyx(), B.Cut{4n, B.To{2n}, r1_10yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r1_10yxyyyyyyyyx(), r1_10yxyyyyyyyyy()}}}}}}}}}, r1_10yy()}}, [r1_11()], T.foot(), T.a1(), T.b10(), [T.b11()], r1_10m(), r1_10e(), r1_10_ok(), C.row_ok(r1_11(), [], T.foot(), T.a1(), T.b11(), [], r1_11m(), r1_11e(), r1_11_ok(), {==}))))))))))))
