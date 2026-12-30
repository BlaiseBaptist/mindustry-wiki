import Base
import ./Game.bend as Game
import ./LastBoard.bend as B
import ./LastCheck.bend as C
import ./Machine.bend as M
import ./LastTreesA.bend as T

# The trees for one drawing of four smelters: a pair of boxes each.
# Printed by explore/columns/emit.py; the kernel checks it.

def r0_0m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r0_0e() -> {r0_0m() == B.meld(T.a0(), T.b0()) : +List<B.Mask>}:
  {==}

def r0_0() -> B.Tree:
  B.Cut{3n, B.To{1n}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}, B.At{3n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Cut{5n, B.Dead{}, B.Starve{B.Sil{}, 2n}, B.Cut{4n, B.Dead{}, B.Cut{5n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Starve{B.Coal{}, 0n}}}}}}}}, B.Full{}}}}

def r0_0_ok() -> M.Yes(B.check(r0_0(), T.foot(), r0_0m(), Nil{})):
  {==}

def r0_1m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{2n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r0_1e() -> {r0_1m() == B.meld(T.a0(), T.b1()) : +List<B.Mask>}:
  {==}

def r0_1() -> B.Tree:
  B.Cut{5n, B.To{3n}, B.Cut{4n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Full{}}, B.Cut{4n, B.Dead{}, B.Starve{B.Coal{}, 2n}, B.Cut{4n, B.Hubs{}, B.Starve{B.Coal{}, 2n}, B.Cut{4n, B.Crosses{}, B.Starve{B.Coal{}, 2n}, B.Cut{4n, B.Overs{}, B.Starve{B.Coal{}, 2n}, B.Cut{4n, B.Gates{}, B.Starve{B.Coal{}, 2n}, B.Cut{4n, B.Unls{}, B.Starve{B.Coal{}, 2n}, B.Cut{4n, B.Ends{}, B.Starve{B.Coal{}, 2n}, B.Cut{4n, B.Links{}, B.Cut{4n, B.To{0n}, B.Starve{B.Coal{}, 2n}, B.Cut{4n, B.To{2n}, B.Gap{4n, Game.East{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{2n, Game.East{}, 0n}]}, B.Gap{4n, Game.East{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{2n, Game.East{}, 0n}]}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{2n, Game.East{}, 0n}]}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{2n, Game.East{}, 0n}]}, B.Cut{5n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Full{}}}}}}, B.Starve{B.Coal{}, 2n}}}, B.Starve{B.Coal{}, 2n}}}}}}}}}}

def r0_1_ok() -> M.Yes(B.check(r0_1(), T.foot(), r0_1m(), Nil{})):
  {==}

def r0_2m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r0_2e() -> {r0_2m() == B.meld(T.a0(), T.b2()) : +List<B.Mask>}:
  {==}

def r0_2() -> B.Tree:
  B.Cut{5n, B.Dead{}, B.Starve{B.Sil{}, 2n}, B.Cut{4n, B.Dead{}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 2n}, B.Starve{B.Coal{}, 2n}}}, B.Full{}}}

def r0_2_ok() -> M.Yes(B.check(r0_2(), T.foot(), r0_2m(), Nil{})):
  {==}

def r0_3m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r0_3e() -> {r0_3m() == B.meld(T.a0(), T.b3()) : +List<B.Mask>}:
  {==}

def r0_3() -> B.Tree:
  B.Cut{5n, B.To{3n}, B.Cut{4n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Full{}}, B.Cut{4n, B.Dead{}, B.Starve{B.Coal{}, 2n}, B.Cut{4n, B.Hubs{}, B.Starve{B.Coal{}, 2n}, B.Cut{4n, B.Crosses{}, B.Starve{B.Coal{}, 2n}, B.Cut{4n, B.Overs{}, B.Starve{B.Coal{}, 2n}, B.Cut{4n, B.Gates{}, B.Starve{B.Coal{}, 2n}, B.Cut{4n, B.Unls{}, B.Starve{B.Coal{}, 2n}, B.Cut{4n, B.Ends{}, B.Starve{B.Coal{}, 2n}, B.Cut{4n, B.Links{}, B.Cut{4n, B.To{0n}, B.Starve{B.Coal{}, 2n}, B.Cut{4n, B.To{2n}, B.Gap{4n, Game.East{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{2n, Game.East{}, 0n}, B.At{3n, Game.East{}, 0n}]}, B.Gap{4n, Game.East{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{2n, Game.East{}, 0n}, B.At{3n, Game.East{}, 0n}]}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{2n, Game.East{}, 0n}, B.At{3n, Game.East{}, 0n}]}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{2n, Game.East{}, 0n}, B.At{3n, Game.East{}, 0n}]}, B.Cut{5n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Full{}}}}}}, B.Starve{B.Coal{}, 2n}}}, B.Starve{B.Coal{}, 2n}}}}}}}}}}

def r0_3_ok() -> M.Yes(B.check(r0_3(), T.foot(), r0_3m(), Nil{})):
  {==}

def r0_4m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r0_4e() -> {r0_4m() == B.meld(T.a0(), T.b4()) : +List<B.Mask>}:
  {==}

def r0_4() -> B.Tree:
  B.Cut{2n, B.To{0n}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}, B.At{2n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Cut{4n, B.Dead{}, B.Starve{B.Sil{}, 2n}, B.Cut{4n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 2n}, B.Cut{4n, B.To{0n}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}, B.At{2n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Cut{4n, B.To{2n}, B.Starve{B.Sil{}, 2n}, B.Cut{5n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Full{}}}}}}}

def r0_4_ok() -> M.Yes(B.check(r0_4(), T.foot(), r0_4m(), Nil{})):
  {==}

def r0_5m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r0_5e() -> {r0_5m() == B.meld(T.a0(), T.b5()) : +List<B.Mask>}:
  {==}

def r0_5() -> B.Tree:
  B.Cut{5n, B.To{1n}, B.Cut{4n, B.Dead{}, B.Gap{5n, Game.East{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Gap{5n, Game.East{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{5n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Starve{B.Coal{}, 0n}}}}}, B.Full{}}, B.Cut{4n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Links{}, B.Cut{4n, B.To{0n}, B.Gap{4n, Game.East{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Gap{4n, Game.East{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Cut{5n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Full{}}}}}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}

def r0_5_ok() -> M.Yes(B.check(r0_5(), T.foot(), r0_5m(), Nil{})):
  {==}

def r0_6m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r0_6e() -> {r0_6m() == B.meld(T.a0(), T.b6()) : +List<B.Mask>}:
  {==}

def r0_6() -> B.Tree:
  B.Cut{5n, B.To{1n}, B.Cut{4n, B.Dead{}, B.Starve{B.Coal{}, 2n}, B.Full{}}, B.Cut{4n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Links{}, B.Cut{4n, B.To{0n}, B.Gap{4n, Game.East{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Gap{4n, Game.East{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Cut{5n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Full{}}}}}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}

def r0_6_ok() -> M.Yes(B.check(r0_6(), T.foot(), r0_6m(), Nil{})):
  {==}

def r0_7m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r0_7e() -> {r0_7m() == B.meld(T.a0(), T.b7()) : +List<B.Mask>}:
  {==}

def r0_7() -> B.Tree:
  B.Cut{5n, B.To{1n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 2n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 2n}, B.Starve{B.Coal{}, 2n}}}}}}}, B.Cut{4n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Links{}, B.Cut{4n, B.To{0n}, B.Gap{4n, Game.East{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Gap{4n, Game.East{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Cut{5n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Full{}}}}}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}

def r0_7_ok() -> M.Yes(B.check(r0_7(), T.foot(), r0_7m(), Nil{})):
  {==}

def r0_8m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r0_8e() -> {r0_8m() == B.meld(T.a0(), T.b8()) : +List<B.Mask>}:
  {==}

def r0_8() -> B.Tree:
  B.Cut{4n, B.Dead{}, B.Starve{B.Sil{}, 2n}, B.Cut{4n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 2n}, B.Cut{4n, B.To{2n}, B.Starve{B.Sil{}, 2n}, B.Cut{5n, B.Dead{}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 2n}, B.Starve{B.Coal{}, 2n}}}, B.Full{}}}}}

def r0_8_ok() -> M.Yes(B.check(r0_8(), T.foot(), r0_8m(), Nil{})):
  {==}

def r0_9m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r0_9e() -> {r0_9m() == B.meld(T.a0(), T.b9()) : +List<B.Mask>}:
  {==}

def r0_9() -> B.Tree:
  B.Cut{5n, B.To{1n}, B.Cut{4n, B.Dead{}, B.Starve{B.Coal{}, 2n}, B.Full{}}, B.Cut{4n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Links{}, B.Cut{4n, B.To{0n}, B.Gap{4n, Game.East{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Gap{4n, Game.East{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Cut{5n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Full{}}}}}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}

def r0_9_ok() -> M.Yes(B.check(r0_9(), T.foot(), r0_9m(), Nil{})):
  {==}

def r0_10m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r0_10e() -> {r0_10m() == B.meld(T.a0(), T.b10()) : +List<B.Mask>}:
  {==}

def r0_10() -> B.Tree:
  B.Cut{4n, B.To{0n}, B.Cut{2n, B.Links{}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}, B.At{2n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Gap{4n, Game.East{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Gap{4n, Game.East{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Cut{5n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Full{}}}}}}}, B.Cut{5n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Dead{}, B.Cut{2n, B.Links{}, B.Starve{B.Sil{}, 2n}, B.Cut{5n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Starve{B.Coal{}, 0n}}}}}}}}}, B.Full{}}}}

def r0_10_ok() -> M.Yes(B.check(r0_10(), T.foot(), r0_10m(), Nil{})):
  {==}

def r0_11m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r0_11e() -> {r0_11m() == B.meld(T.a0(), T.b11()) : +List<B.Mask>}:
  {==}

def r0_11() -> B.Tree:
  B.Cut{5n, B.To{1n}, B.Cut{4n, B.Dead{}, B.Cut{2n, B.Links{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Belts{}, B.Starve{B.Coal{}, 3n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 2n}, B.Starve{B.Coal{}, 2n}}}}}, B.Full{}}, B.Cut{4n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Links{}, B.Cut{4n, B.To{0n}, B.Gap{4n, Game.East{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Gap{4n, Game.East{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Cut{5n, B.Dead{}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Cut{3n, B.Sorts{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sil{}, 3n}, B.Cut{3n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Coal{}, 0n}}}}}}, B.Full{}}}}}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}

def r0_11_ok() -> M.Yes(B.check(r0_11(), T.foot(), r0_11m(), Nil{})):
  {==}

def row0() -> +List<B.Tree>:
  [r0_0(), r0_1(), r0_2(), r0_3(), r0_4(), r0_5(), r0_6(), r0_7(), r0_8(), r0_9(), r0_10(), r0_11()]

def row0_ok() -> M.Yes(B.row([r0_0(), r0_1(), r0_2(), r0_3(), r0_4(), r0_5(), r0_6(), r0_7(), r0_8(), r0_9(), r0_10(), r0_11()], T.foot(), T.a0(), [T.b0(), T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()])):
  C.row_ok(r0_0(), [r0_1(), r0_2(), r0_3(), r0_4(), r0_5(), r0_6(), r0_7(), r0_8(), r0_9(), r0_10(), r0_11()], T.foot(), T.a0(), T.b0(), [T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r0_0m(), r0_0e(), r0_0_ok(), C.row_ok(r0_1(), [r0_2(), r0_3(), r0_4(), r0_5(), r0_6(), r0_7(), r0_8(), r0_9(), r0_10(), r0_11()], T.foot(), T.a0(), T.b1(), [T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r0_1m(), r0_1e(), r0_1_ok(), C.row_ok(r0_2(), [r0_3(), r0_4(), r0_5(), r0_6(), r0_7(), r0_8(), r0_9(), r0_10(), r0_11()], T.foot(), T.a0(), T.b2(), [T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r0_2m(), r0_2e(), r0_2_ok(), C.row_ok(r0_3(), [r0_4(), r0_5(), r0_6(), r0_7(), r0_8(), r0_9(), r0_10(), r0_11()], T.foot(), T.a0(), T.b3(), [T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r0_3m(), r0_3e(), r0_3_ok(), C.row_ok(r0_4(), [r0_5(), r0_6(), r0_7(), r0_8(), r0_9(), r0_10(), r0_11()], T.foot(), T.a0(), T.b4(), [T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r0_4m(), r0_4e(), r0_4_ok(), C.row_ok(r0_5(), [r0_6(), r0_7(), r0_8(), r0_9(), r0_10(), r0_11()], T.foot(), T.a0(), T.b5(), [T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r0_5m(), r0_5e(), r0_5_ok(), C.row_ok(r0_6(), [r0_7(), r0_8(), r0_9(), r0_10(), r0_11()], T.foot(), T.a0(), T.b6(), [T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r0_6m(), r0_6e(), r0_6_ok(), C.row_ok(r0_7(), [r0_8(), r0_9(), r0_10(), r0_11()], T.foot(), T.a0(), T.b7(), [T.b8(), T.b9(), T.b10(), T.b11()], r0_7m(), r0_7e(), r0_7_ok(), C.row_ok(r0_8(), [r0_9(), r0_10(), r0_11()], T.foot(), T.a0(), T.b8(), [T.b9(), T.b10(), T.b11()], r0_8m(), r0_8e(), r0_8_ok(), C.row_ok(r0_9(), [r0_10(), r0_11()], T.foot(), T.a0(), T.b9(), [T.b10(), T.b11()], r0_9m(), r0_9e(), r0_9_ok(), C.row_ok(r0_10(), [r0_11()], T.foot(), T.a0(), T.b10(), [T.b11()], r0_10m(), r0_10e(), r0_10_ok(), C.row_ok(r0_11(), [], T.foot(), T.a0(), T.b11(), [], r0_11m(), r0_11e(), r0_11_ok(), {==}))))))))))))

def r1_0m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r1_0e() -> {r1_0m() == B.meld(T.a1(), T.b0()) : +List<B.Mask>}:
  {==}

def r1_0() -> B.Tree:
  B.Cut{3n, B.To{1n}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}, B.At{3n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Cut{5n, B.Dead{}, B.Starve{B.Sil{}, 2n}, B.Cut{4n, B.Dead{}, B.Cut{5n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Starve{B.Coal{}, 0n}}}}}}}}, B.Full{}}}}

def r1_0_ok() -> M.Yes(B.check(r1_0(), T.foot(), r1_0m(), Nil{})):
  {==}

def r1_1m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{2n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r1_1e() -> {r1_1m() == B.meld(T.a1(), T.b1()) : +List<B.Mask>}:
  {==}

def r1_1() -> B.Tree:
  B.Cut{5n, B.To{3n}, B.Cut{4n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Full{}}, B.Cut{4n, B.Dead{}, B.Starve{B.Coal{}, 2n}, B.Cut{4n, B.Hubs{}, B.Starve{B.Coal{}, 2n}, B.Cut{4n, B.Crosses{}, B.Starve{B.Coal{}, 2n}, B.Cut{4n, B.Overs{}, B.Starve{B.Coal{}, 2n}, B.Cut{4n, B.Gates{}, B.Starve{B.Coal{}, 2n}, B.Cut{4n, B.Unls{}, B.Starve{B.Coal{}, 2n}, B.Cut{4n, B.Ends{}, B.Starve{B.Coal{}, 2n}, B.Cut{4n, B.Links{}, B.Cut{4n, B.To{0n}, B.Starve{B.Coal{}, 2n}, B.Cut{4n, B.To{2n}, B.Gap{4n, Game.East{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{2n, Game.East{}, 0n}]}, B.Gap{4n, Game.East{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{2n, Game.East{}, 0n}]}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{2n, Game.East{}, 0n}]}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{2n, Game.East{}, 0n}]}, B.Cut{5n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Full{}}}}}}, B.Starve{B.Coal{}, 2n}}}, B.Starve{B.Coal{}, 2n}}}}}}}}}}

def r1_1_ok() -> M.Yes(B.check(r1_1(), T.foot(), r1_1m(), Nil{})):
  {==}

def r1_2m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r1_2e() -> {r1_2m() == B.meld(T.a1(), T.b2()) : +List<B.Mask>}:
  {==}

def r1_2() -> B.Tree:
  B.Cut{5n, B.Dead{}, B.Starve{B.Sil{}, 2n}, B.Cut{4n, B.Dead{}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 2n}, B.Starve{B.Coal{}, 2n}}}, B.Full{}}}

def r1_2_ok() -> M.Yes(B.check(r1_2(), T.foot(), r1_2m(), Nil{})):
  {==}

def r1_3m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r1_3e() -> {r1_3m() == B.meld(T.a1(), T.b3()) : +List<B.Mask>}:
  {==}

def r1_3() -> B.Tree:
  B.Cut{5n, B.To{3n}, B.Cut{4n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Full{}}, B.Cut{4n, B.Dead{}, B.Starve{B.Coal{}, 2n}, B.Cut{4n, B.Hubs{}, B.Starve{B.Coal{}, 2n}, B.Cut{4n, B.Crosses{}, B.Starve{B.Coal{}, 2n}, B.Cut{4n, B.Overs{}, B.Starve{B.Coal{}, 2n}, B.Cut{4n, B.Gates{}, B.Starve{B.Coal{}, 2n}, B.Cut{4n, B.Unls{}, B.Starve{B.Coal{}, 2n}, B.Cut{4n, B.Ends{}, B.Starve{B.Coal{}, 2n}, B.Cut{4n, B.Links{}, B.Cut{4n, B.To{0n}, B.Starve{B.Coal{}, 2n}, B.Cut{4n, B.To{2n}, B.Gap{4n, Game.East{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{2n, Game.East{}, 0n}, B.At{3n, Game.East{}, 0n}]}, B.Gap{4n, Game.East{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{2n, Game.East{}, 0n}, B.At{3n, Game.East{}, 0n}]}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{2n, Game.East{}, 0n}, B.At{3n, Game.East{}, 0n}]}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{2n, Game.East{}, 0n}, B.At{3n, Game.East{}, 0n}]}, B.Cut{5n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Full{}}}}}}, B.Starve{B.Coal{}, 2n}}}, B.Starve{B.Coal{}, 2n}}}}}}}}}}

def r1_3_ok() -> M.Yes(B.check(r1_3(), T.foot(), r1_3m(), Nil{})):
  {==}

def r1_4m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r1_4e() -> {r1_4m() == B.meld(T.a1(), T.b4()) : +List<B.Mask>}:
  {==}

def r1_4() -> B.Tree:
  B.Cut{2n, B.To{0n}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}, B.At{2n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Cut{4n, B.Dead{}, B.Starve{B.Sil{}, 2n}, B.Cut{4n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 2n}, B.Cut{4n, B.To{0n}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}, B.At{2n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Cut{4n, B.To{2n}, B.Starve{B.Sil{}, 2n}, B.Cut{5n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Full{}}}}}}}

def r1_4_ok() -> M.Yes(B.check(r1_4(), T.foot(), r1_4m(), Nil{})):
  {==}

def r1_5m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r1_5e() -> {r1_5m() == B.meld(T.a1(), T.b5()) : +List<B.Mask>}:
  {==}

def r1_5() -> B.Tree:
  B.Cut{5n, B.To{1n}, B.Cut{4n, B.Dead{}, B.Gap{5n, Game.East{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Gap{5n, Game.East{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{5n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Starve{B.Coal{}, 0n}}}}}, B.Full{}}, B.Cut{4n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Links{}, B.Cut{4n, B.To{0n}, B.Gap{4n, Game.East{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Gap{4n, Game.East{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Cut{5n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Full{}}}}}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}

def r1_5_ok() -> M.Yes(B.check(r1_5(), T.foot(), r1_5m(), Nil{})):
  {==}

def r1_6m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r1_6e() -> {r1_6m() == B.meld(T.a1(), T.b6()) : +List<B.Mask>}:
  {==}

def r1_6() -> B.Tree:
  B.Cut{5n, B.To{1n}, B.Cut{4n, B.Dead{}, B.Starve{B.Coal{}, 2n}, B.Full{}}, B.Cut{4n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Links{}, B.Cut{4n, B.To{0n}, B.Gap{4n, Game.East{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Gap{4n, Game.East{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Cut{5n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Full{}}}}}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}

def r1_6_ok() -> M.Yes(B.check(r1_6(), T.foot(), r1_6m(), Nil{})):
  {==}

def r1_7m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r1_7e() -> {r1_7m() == B.meld(T.a1(), T.b7()) : +List<B.Mask>}:
  {==}

def r1_7() -> B.Tree:
  B.Cut{5n, B.To{1n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 2n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 2n}, B.Starve{B.Coal{}, 2n}}}}}}}, B.Cut{4n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Links{}, B.Cut{4n, B.To{0n}, B.Gap{4n, Game.East{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Gap{4n, Game.East{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Cut{5n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Full{}}}}}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}

def r1_7_ok() -> M.Yes(B.check(r1_7(), T.foot(), r1_7m(), Nil{})):
  {==}

def r1_8m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r1_8e() -> {r1_8m() == B.meld(T.a1(), T.b8()) : +List<B.Mask>}:
  {==}

def r1_8() -> B.Tree:
  B.Cut{4n, B.Dead{}, B.Starve{B.Sil{}, 2n}, B.Cut{4n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 2n}, B.Cut{4n, B.To{2n}, B.Starve{B.Sil{}, 2n}, B.Cut{5n, B.Dead{}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 2n}, B.Starve{B.Coal{}, 2n}}}, B.Full{}}}}}

def r1_8_ok() -> M.Yes(B.check(r1_8(), T.foot(), r1_8m(), Nil{})):
  {==}

def r1_9m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r1_9e() -> {r1_9m() == B.meld(T.a1(), T.b9()) : +List<B.Mask>}:
  {==}

def r1_9() -> B.Tree:
  B.Cut{5n, B.To{1n}, B.Cut{4n, B.Dead{}, B.Starve{B.Coal{}, 2n}, B.Full{}}, B.Cut{4n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Links{}, B.Cut{4n, B.To{0n}, B.Gap{4n, Game.East{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Gap{4n, Game.East{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Cut{5n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Full{}}}}}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}

def r1_9_ok() -> M.Yes(B.check(r1_9(), T.foot(), r1_9m(), Nil{})):
  {==}

def r1_10m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r1_10e() -> {r1_10m() == B.meld(T.a1(), T.b10()) : +List<B.Mask>}:
  {==}

def r1_10() -> B.Tree:
  B.Cut{4n, B.To{0n}, B.Cut{2n, B.Links{}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}, B.At{2n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Gap{4n, Game.East{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Gap{4n, Game.East{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Cut{5n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Full{}}}}}}}, B.Cut{5n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Dead{}, B.Cut{2n, B.Links{}, B.Starve{B.Sil{}, 2n}, B.Cut{5n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Starve{B.Coal{}, 0n}}}}}}}}}, B.Full{}}}}

def r1_10_ok() -> M.Yes(B.check(r1_10(), T.foot(), r1_10m(), Nil{})):
  {==}

def r1_11m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r1_11e() -> {r1_11m() == B.meld(T.a1(), T.b11()) : +List<B.Mask>}:
  {==}

def r1_11() -> B.Tree:
  B.Cut{5n, B.To{1n}, B.Cut{4n, B.Dead{}, B.Cut{2n, B.Links{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Belts{}, B.Starve{B.Coal{}, 3n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 2n}, B.Starve{B.Coal{}, 2n}}}}}, B.Full{}}, B.Cut{4n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Links{}, B.Cut{4n, B.To{0n}, B.Gap{4n, Game.East{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Gap{4n, Game.East{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Cut{5n, B.Dead{}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Cut{3n, B.Sorts{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sil{}, 3n}, B.Cut{3n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Coal{}, 0n}}}}}}, B.Full{}}}}}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}

def r1_11_ok() -> M.Yes(B.check(r1_11(), T.foot(), r1_11m(), Nil{})):
  {==}

def row1() -> +List<B.Tree>:
  [r1_0(), r1_1(), r1_2(), r1_3(), r1_4(), r1_5(), r1_6(), r1_7(), r1_8(), r1_9(), r1_10(), r1_11()]

def row1_ok() -> M.Yes(B.row([r1_0(), r1_1(), r1_2(), r1_3(), r1_4(), r1_5(), r1_6(), r1_7(), r1_8(), r1_9(), r1_10(), r1_11()], T.foot(), T.a1(), [T.b0(), T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()])):
  C.row_ok(r1_0(), [r1_1(), r1_2(), r1_3(), r1_4(), r1_5(), r1_6(), r1_7(), r1_8(), r1_9(), r1_10(), r1_11()], T.foot(), T.a1(), T.b0(), [T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r1_0m(), r1_0e(), r1_0_ok(), C.row_ok(r1_1(), [r1_2(), r1_3(), r1_4(), r1_5(), r1_6(), r1_7(), r1_8(), r1_9(), r1_10(), r1_11()], T.foot(), T.a1(), T.b1(), [T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r1_1m(), r1_1e(), r1_1_ok(), C.row_ok(r1_2(), [r1_3(), r1_4(), r1_5(), r1_6(), r1_7(), r1_8(), r1_9(), r1_10(), r1_11()], T.foot(), T.a1(), T.b2(), [T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r1_2m(), r1_2e(), r1_2_ok(), C.row_ok(r1_3(), [r1_4(), r1_5(), r1_6(), r1_7(), r1_8(), r1_9(), r1_10(), r1_11()], T.foot(), T.a1(), T.b3(), [T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r1_3m(), r1_3e(), r1_3_ok(), C.row_ok(r1_4(), [r1_5(), r1_6(), r1_7(), r1_8(), r1_9(), r1_10(), r1_11()], T.foot(), T.a1(), T.b4(), [T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r1_4m(), r1_4e(), r1_4_ok(), C.row_ok(r1_5(), [r1_6(), r1_7(), r1_8(), r1_9(), r1_10(), r1_11()], T.foot(), T.a1(), T.b5(), [T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r1_5m(), r1_5e(), r1_5_ok(), C.row_ok(r1_6(), [r1_7(), r1_8(), r1_9(), r1_10(), r1_11()], T.foot(), T.a1(), T.b6(), [T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r1_6m(), r1_6e(), r1_6_ok(), C.row_ok(r1_7(), [r1_8(), r1_9(), r1_10(), r1_11()], T.foot(), T.a1(), T.b7(), [T.b8(), T.b9(), T.b10(), T.b11()], r1_7m(), r1_7e(), r1_7_ok(), C.row_ok(r1_8(), [r1_9(), r1_10(), r1_11()], T.foot(), T.a1(), T.b8(), [T.b9(), T.b10(), T.b11()], r1_8m(), r1_8e(), r1_8_ok(), C.row_ok(r1_9(), [r1_10(), r1_11()], T.foot(), T.a1(), T.b9(), [T.b10(), T.b11()], r1_9m(), r1_9e(), r1_9_ok(), C.row_ok(r1_10(), [r1_11()], T.foot(), T.a1(), T.b10(), [T.b11()], r1_10m(), r1_10e(), r1_10_ok(), C.row_ok(r1_11(), [], T.foot(), T.a1(), T.b11(), [], r1_11m(), r1_11e(), r1_11_ok(), {==}))))))))))))
