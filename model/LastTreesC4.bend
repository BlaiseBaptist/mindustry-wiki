import Base
import ./Game.bend as Game
import ./LastBoard.bend as B
import ./LastCheck.bend as C
import ./Machine.bend as M
import ./LastTreesC.bend as T

# The trees for one drawing of four smelters: a pair of boxes each.
# Printed by explore/columns/emit.py; the kernel checks it.

def r8_0m() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{4n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_0e() -> {r8_0m() == B.meld(T.a8(), T.b0()) : +List<B.Mask>}:
  {==}

def r8_0() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 3n}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 3n}}}}}}}}, B.Full{}}}

def r8_0_ok() -> M.Yes(B.check(r8_0(), T.foot(), r8_0m(), Nil{})):
  {==}

def r8_1m() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_1e() -> {r8_1m() == B.meld(T.a8(), T.b1()) : +List<B.Mask>}:
  {==}

def r8_1() -> B.Tree:
  B.Cut{5n, B.To{1n}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Cut{3n, B.Dead{}, B.Starve{B.Sil{}, 3n}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 2n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 2n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, B.Starve{B.Sil{}, 2n}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{3n, Game.East{}, 0n}]}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}, B.Full{}}}}

def r8_1_ok() -> M.Yes(B.check(r8_1(), T.foot(), r8_1m(), Nil{})):
  {==}

def r8_2m() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_2e() -> {r8_2m() == B.meld(T.a8(), T.b2()) : +List<B.Mask>}:
  {==}

def r8_2xm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_2xe() -> {r8_2xm() == B.cut(r8_2m(), 2n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r8_2x() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Belts{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 2n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 2n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Cut{3n, B.Lets{B.Coal{}}, B.Cut{3n, B.Lets{B.Sand{}}, B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, B.Starve{B.Sil{}, 2n}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}]}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}

def r8_2x_ok() -> M.Yes(B.check(r8_2x(), T.foot(), r8_2xm(), Nil{})):
  {==}

def r8_2ym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_2ye() -> {r8_2ym() == B.cut(r8_2m(), 2n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r8_2y() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Cut{1n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 3n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 2n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 2n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Cut{2n, B.Lets{B.Coal{}}, B.Cut{2n, B.Lets{B.Sand{}}, B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, B.Starve{B.Sil{}, 2n}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}]}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}}, B.Full{}}

def r8_2y_ok() -> M.Yes(B.check(r8_2y(), T.foot(), r8_2ym(), Nil{})):
  {==}

def r8_2_ok() -> M.Yes(B.check(B.Cut{2n, B.Dead{}, r8_2x(), r8_2y()}, T.foot(), r8_2m(), Nil{})):
  C.cut_ok(2n, B.Dead{}, r8_2x(), r8_2y(), T.foot(), r8_2m(), Nil{}, r8_2xm(), r8_2ym(), r8_2xe(), r8_2ye(), r8_2x_ok(), r8_2y_ok())

def r8_3m() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{5n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_3e() -> {r8_3m() == B.meld(T.a8(), T.b3()) : +List<B.Mask>}:
  {==}

def r8_3() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 3n}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 3n}}}}}}}}, B.Full{}}}

def r8_3_ok() -> M.Yes(B.check(r8_3(), T.foot(), r8_3m(), Nil{})):
  {==}

def r8_4m() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4e() -> {r8_4m() == B.meld(T.a8(), T.b4()) : +List<B.Mask>}:
  {==}

def r8_4xm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4xe() -> {r8_4xm() == B.cut(r8_4m(), 3n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r8_4xxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4xxe() -> {r8_4xxm() == B.cut(r8_4xm(), 2n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r8_4xx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r8_4xx_ok() -> M.Yes(B.check(r8_4xx(), T.foot(), r8_4xxm(), Nil{})):
  {==}

def r8_4xym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4xye() -> {r8_4xym() == B.cut(r8_4xm(), 2n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r8_4xyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4xyxe() -> {r8_4xyxm() == B.cut(r8_4xym(), 2n, B.Crosses{}, True{}) : +List<B.Mask>}:
  {==}

def r8_4xyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r8_4xyx_ok() -> M.Yes(B.check(r8_4xyx(), T.foot(), r8_4xyxm(), Nil{})):
  {==}

def r8_4xyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4xyye() -> {r8_4xyym() == B.cut(r8_4xym(), 2n, B.Crosses{}, False{}) : +List<B.Mask>}:
  {==}

def r8_4xyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4xyyxe() -> {r8_4xyyxm() == B.cut(r8_4xyym(), 2n, B.Links{}, True{}) : +List<B.Mask>}:
  {==}

def r8_4xyyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r8_4xyyx_ok() -> M.Yes(B.check(r8_4xyyx(), T.foot(), r8_4xyyxm(), Nil{})):
  {==}

def r8_4xyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4xyyye() -> {r8_4xyyym() == B.cut(r8_4xyym(), 2n, B.Links{}, False{}) : +List<B.Mask>}:
  {==}

def r8_4xyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Belt{Game.East{}}, B.Arm{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4xyyyxe() -> {r8_4xyyyxm() == B.cut(r8_4xyyym(), 2n, B.Points{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r8_4xyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r8_4xyyyx_ok() -> M.Yes(B.check(r8_4xyyyx(), T.foot(), r8_4xyyyxm(), Nil{})):
  {==}

def r8_4xyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4xyyyye() -> {r8_4xyyyym() == B.cut(r8_4xyyym(), 2n, B.Points{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r8_4xyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Belt{Game.North{}}, B.Arm{Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4xyyyyxe() -> {r8_4xyyyyxm() == B.cut(r8_4xyyyym(), 2n, B.Points{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r8_4xyyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r8_4xyyyyx_ok() -> M.Yes(B.check(r8_4xyyyyx(), T.foot(), r8_4xyyyyxm(), Nil{})):
  {==}

def r8_4xyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4xyyyyye() -> {r8_4xyyyyym() == B.cut(r8_4xyyyym(), 2n, B.Points{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r8_4xyyyyy() -> B.Tree:
  B.Cut{2n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Cut{2n, B.Lets{B.Coal{}}, B.Cut{2n, B.Lets{B.Sand{}}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 0n}}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Sand{}, 0n}}}}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}, B.Cut{2n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Unls{}, B.Cut{2n, B.Lets{B.Coal{}}, B.Cut{2n, B.Lets{B.Sand{}}, B.Gap{2n, Game.South{}, B.Outs{}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}]}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 0n}}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Sand{}, 0n}}}}}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Sand{}, 0n}}}}}}}}}

def r8_4xyyyyy_ok() -> M.Yes(B.check(r8_4xyyyyy(), T.foot(), r8_4xyyyyym(), Nil{})):
  {==}

def r8_4xyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Points{Game.North{}}, r8_4xyyyyx(), r8_4xyyyyy()}, T.foot(), r8_4xyyyym(), Nil{})):
  C.cut_ok(2n, B.Points{Game.North{}}, r8_4xyyyyx(), r8_4xyyyyy(), T.foot(), r8_4xyyyym(), Nil{}, r8_4xyyyyxm(), r8_4xyyyyym(), r8_4xyyyyxe(), r8_4xyyyyye(), r8_4xyyyyx_ok(), r8_4xyyyyy_ok())

def r8_4xyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Points{Game.East{}}, r8_4xyyyx(), B.Cut{2n, B.Points{Game.North{}}, r8_4xyyyyx(), r8_4xyyyyy()}}, T.foot(), r8_4xyyym(), Nil{})):
  C.cut_ok(2n, B.Points{Game.East{}}, r8_4xyyyx(), B.Cut{2n, B.Points{Game.North{}}, r8_4xyyyyx(), r8_4xyyyyy()}, T.foot(), r8_4xyyym(), Nil{}, r8_4xyyyxm(), r8_4xyyyym(), r8_4xyyyxe(), r8_4xyyyye(), r8_4xyyyx_ok(), r8_4xyyyy_ok())

def r8_4xyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Links{}, r8_4xyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4xyyyx(), B.Cut{2n, B.Points{Game.North{}}, r8_4xyyyyx(), r8_4xyyyyy()}}}, T.foot(), r8_4xyym(), Nil{})):
  C.cut_ok(2n, B.Links{}, r8_4xyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4xyyyx(), B.Cut{2n, B.Points{Game.North{}}, r8_4xyyyyx(), r8_4xyyyyy()}}, T.foot(), r8_4xyym(), Nil{}, r8_4xyyxm(), r8_4xyyym(), r8_4xyyxe(), r8_4xyyye(), r8_4xyyx_ok(), r8_4xyyy_ok())

def r8_4xy_ok() -> M.Yes(B.check(B.Cut{2n, B.Crosses{}, r8_4xyx(), B.Cut{2n, B.Links{}, r8_4xyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4xyyyx(), B.Cut{2n, B.Points{Game.North{}}, r8_4xyyyyx(), r8_4xyyyyy()}}}}, T.foot(), r8_4xym(), Nil{})):
  C.cut_ok(2n, B.Crosses{}, r8_4xyx(), B.Cut{2n, B.Links{}, r8_4xyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4xyyyx(), B.Cut{2n, B.Points{Game.North{}}, r8_4xyyyyx(), r8_4xyyyyy()}}}, T.foot(), r8_4xym(), Nil{}, r8_4xyxm(), r8_4xyym(), r8_4xyxe(), r8_4xyye(), r8_4xyx_ok(), r8_4xyy_ok())

def r8_4x_ok() -> M.Yes(B.check(B.Cut{2n, B.Dead{}, r8_4xx(), B.Cut{2n, B.Crosses{}, r8_4xyx(), B.Cut{2n, B.Links{}, r8_4xyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4xyyyx(), B.Cut{2n, B.Points{Game.North{}}, r8_4xyyyyx(), r8_4xyyyyy()}}}}}, T.foot(), r8_4xm(), Nil{})):
  C.cut_ok(2n, B.Dead{}, r8_4xx(), B.Cut{2n, B.Crosses{}, r8_4xyx(), B.Cut{2n, B.Links{}, r8_4xyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4xyyyx(), B.Cut{2n, B.Points{Game.North{}}, r8_4xyyyyx(), r8_4xyyyyy()}}}}, T.foot(), r8_4xm(), Nil{}, r8_4xxm(), r8_4xym(), r8_4xxe(), r8_4xye(), r8_4xx_ok(), r8_4xy_ok())

def r8_4ym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4ye() -> {r8_4ym() == B.cut(r8_4m(), 3n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r8_4yxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4yxe() -> {r8_4yxm() == B.cut(r8_4ym(), 2n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r8_4yxxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Cross{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4yxxe() -> {r8_4yxxm() == B.cut(r8_4yxm(), 3n, B.Crosses{}, True{}) : +List<B.Mask>}:
  {==}

def r8_4yxx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r8_4yxx_ok() -> M.Yes(B.check(r8_4yxx(), T.foot(), r8_4yxxm(), Nil{})):
  {==}

def r8_4yxym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4yxye() -> {r8_4yxym() == B.cut(r8_4yxm(), 3n, B.Crosses{}, False{}) : +List<B.Mask>}:
  {==}

def r8_4yxyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4yxyxe() -> {r8_4yxyxm() == B.cut(r8_4yxym(), 3n, B.Links{}, True{}) : +List<B.Mask>}:
  {==}

def r8_4yxyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r8_4yxyx_ok() -> M.Yes(B.check(r8_4yxyx(), T.foot(), r8_4yxyxm(), Nil{})):
  {==}

def r8_4yxyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4yxyye() -> {r8_4yxyym() == B.cut(r8_4yxym(), 3n, B.Links{}, False{}) : +List<B.Mask>}:
  {==}

def r8_4yxyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Belt{Game.East{}}, B.Arm{Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4yxyyxe() -> {r8_4yxyyxm() == B.cut(r8_4yxyym(), 3n, B.Points{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r8_4yxyyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r8_4yxyyx_ok() -> M.Yes(B.check(r8_4yxyyx(), T.foot(), r8_4yxyyxm(), Nil{})):
  {==}

def r8_4yxyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4yxyyye() -> {r8_4yxyyym() == B.cut(r8_4yxyym(), 3n, B.Points{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r8_4yxyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Belt{Game.North{}}, B.Arm{Game.North{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4yxyyyxe() -> {r8_4yxyyyxm() == B.cut(r8_4yxyyym(), 3n, B.Points{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r8_4yxyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r8_4yxyyyx_ok() -> M.Yes(B.check(r8_4yxyyyx(), T.foot(), r8_4yxyyyxm(), Nil{})):
  {==}

def r8_4yxyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4yxyyyye() -> {r8_4yxyyyym() == B.cut(r8_4yxyyym(), 3n, B.Points{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r8_4yxyyyy() -> B.Tree:
  B.Cut{3n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Cut{3n, B.Lets{B.Coal{}}, B.Cut{3n, B.Lets{B.Sand{}}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 0n}}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Sand{}, 0n}}}}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}, B.Cut{3n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Unls{}, B.Cut{3n, B.Lets{B.Coal{}}, B.Cut{3n, B.Lets{B.Sand{}}, B.Gap{3n, Game.North{}, B.Outs{}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}]}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 0n}}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Sand{}, 0n}}}}}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Sand{}, 0n}}}}}}}}}

def r8_4yxyyyy_ok() -> M.Yes(B.check(r8_4yxyyyy(), T.foot(), r8_4yxyyyym(), Nil{})):
  {==}

def r8_4yxyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Points{Game.North{}}, r8_4yxyyyx(), r8_4yxyyyy()}, T.foot(), r8_4yxyyym(), Nil{})):
  C.cut_ok(3n, B.Points{Game.North{}}, r8_4yxyyyx(), r8_4yxyyyy(), T.foot(), r8_4yxyyym(), Nil{}, r8_4yxyyyxm(), r8_4yxyyyym(), r8_4yxyyyxe(), r8_4yxyyyye(), r8_4yxyyyx_ok(), r8_4yxyyyy_ok())

def r8_4yxyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Points{Game.East{}}, r8_4yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r8_4yxyyyx(), r8_4yxyyyy()}}, T.foot(), r8_4yxyym(), Nil{})):
  C.cut_ok(3n, B.Points{Game.East{}}, r8_4yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r8_4yxyyyx(), r8_4yxyyyy()}, T.foot(), r8_4yxyym(), Nil{}, r8_4yxyyxm(), r8_4yxyyym(), r8_4yxyyxe(), r8_4yxyyye(), r8_4yxyyx_ok(), r8_4yxyyy_ok())

def r8_4yxy_ok() -> M.Yes(B.check(B.Cut{3n, B.Links{}, r8_4yxyx(), B.Cut{3n, B.Points{Game.East{}}, r8_4yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r8_4yxyyyx(), r8_4yxyyyy()}}}, T.foot(), r8_4yxym(), Nil{})):
  C.cut_ok(3n, B.Links{}, r8_4yxyx(), B.Cut{3n, B.Points{Game.East{}}, r8_4yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r8_4yxyyyx(), r8_4yxyyyy()}}, T.foot(), r8_4yxym(), Nil{}, r8_4yxyxm(), r8_4yxyym(), r8_4yxyxe(), r8_4yxyye(), r8_4yxyx_ok(), r8_4yxyy_ok())

def r8_4yx_ok() -> M.Yes(B.check(B.Cut{3n, B.Crosses{}, r8_4yxx(), B.Cut{3n, B.Links{}, r8_4yxyx(), B.Cut{3n, B.Points{Game.East{}}, r8_4yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r8_4yxyyyx(), r8_4yxyyyy()}}}}, T.foot(), r8_4yxm(), Nil{})):
  C.cut_ok(3n, B.Crosses{}, r8_4yxx(), B.Cut{3n, B.Links{}, r8_4yxyx(), B.Cut{3n, B.Points{Game.East{}}, r8_4yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r8_4yxyyyx(), r8_4yxyyyy()}}}, T.foot(), r8_4yxm(), Nil{}, r8_4yxxm(), r8_4yxym(), r8_4yxxe(), r8_4yxye(), r8_4yxx_ok(), r8_4yxy_ok())

def r8_4yym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4yye() -> {r8_4yym() == B.cut(r8_4ym(), 2n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r8_4yy() -> B.Tree:
  B.Full{}

def r8_4yy_ok() -> M.Yes(B.check(r8_4yy(), T.foot(), r8_4yym(), Nil{})):
  {==}

def r8_4y_ok() -> M.Yes(B.check(B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r8_4yxx(), B.Cut{3n, B.Links{}, r8_4yxyx(), B.Cut{3n, B.Points{Game.East{}}, r8_4yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r8_4yxyyyx(), r8_4yxyyyy()}}}}, r8_4yy()}, T.foot(), r8_4ym(), Nil{})):
  C.cut_ok(2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r8_4yxx(), B.Cut{3n, B.Links{}, r8_4yxyx(), B.Cut{3n, B.Points{Game.East{}}, r8_4yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r8_4yxyyyx(), r8_4yxyyyy()}}}}, r8_4yy(), T.foot(), r8_4ym(), Nil{}, r8_4yxm(), r8_4yym(), r8_4yxe(), r8_4yye(), r8_4yx_ok(), r8_4yy_ok())

def r8_4_ok() -> M.Yes(B.check(B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r8_4xx(), B.Cut{2n, B.Crosses{}, r8_4xyx(), B.Cut{2n, B.Links{}, r8_4xyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4xyyyx(), B.Cut{2n, B.Points{Game.North{}}, r8_4xyyyyx(), r8_4xyyyyy()}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r8_4yxx(), B.Cut{3n, B.Links{}, r8_4yxyx(), B.Cut{3n, B.Points{Game.East{}}, r8_4yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r8_4yxyyyx(), r8_4yxyyyy()}}}}, r8_4yy()}}, T.foot(), r8_4m(), Nil{})):
  C.cut_ok(3n, B.Dead{}, B.Cut{2n, B.Dead{}, r8_4xx(), B.Cut{2n, B.Crosses{}, r8_4xyx(), B.Cut{2n, B.Links{}, r8_4xyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4xyyyx(), B.Cut{2n, B.Points{Game.North{}}, r8_4xyyyyx(), r8_4xyyyyy()}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r8_4yxx(), B.Cut{3n, B.Links{}, r8_4yxyx(), B.Cut{3n, B.Points{Game.East{}}, r8_4yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r8_4yxyyyx(), r8_4yxyyyy()}}}}, r8_4yy()}, T.foot(), r8_4m(), Nil{}, r8_4xm(), r8_4ym(), r8_4xe(), r8_4ye(), r8_4x_ok(), r8_4y_ok())

def r8_5m() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r8_5e() -> {r8_5m() == B.meld(T.a8(), T.b5()) : +List<B.Mask>}:
  {==}

def r8_5() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}, B.Full{}}}

def r8_5_ok() -> M.Yes(B.check(r8_5(), T.foot(), r8_5m(), Nil{})):
  {==}

def r8_6m() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_6e() -> {r8_6m() == B.meld(T.a8(), T.b6()) : +List<B.Mask>}:
  {==}

def r8_6xm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_6xe() -> {r8_6xm() == B.cut(r8_6m(), 3n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r8_6x() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 2n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 2n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Cut{2n, B.Lets{B.Coal{}}, B.Cut{2n, B.Lets{B.Sand{}}, B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, B.Starve{B.Sil{}, 2n}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}]}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}}

def r8_6x_ok() -> M.Yes(B.check(r8_6x(), T.foot(), r8_6xm(), Nil{})):
  {==}

def r8_6ym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_6ye() -> {r8_6ym() == B.cut(r8_6m(), 3n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r8_6y() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Cut{1n, B.Gates{}, B.Cut{1n, B.Passes{B.Sil{}}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Belts{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 2n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 2n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Cut{3n, B.Lets{B.Coal{}}, B.Cut{3n, B.Lets{B.Sand{}}, B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, B.Starve{B.Sil{}, 2n}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}]}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}, B.Starve{B.Sil{}, 3n}}, B.Starve{B.Sil{}, 3n}}, B.Full{}}

def r8_6y_ok() -> M.Yes(B.check(r8_6y(), T.foot(), r8_6ym(), Nil{})):
  {==}

def r8_6_ok() -> M.Yes(B.check(B.Cut{3n, B.Dead{}, r8_6x(), r8_6y()}, T.foot(), r8_6m(), Nil{})):
  C.cut_ok(3n, B.Dead{}, r8_6x(), r8_6y(), T.foot(), r8_6m(), Nil{}, r8_6xm(), r8_6ym(), r8_6xe(), r8_6ye(), r8_6x_ok(), r8_6y_ok())

def r8_7m() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_7e() -> {r8_7m() == B.meld(T.a8(), T.b7()) : +List<B.Mask>}:
  {==}

def r8_7() -> B.Tree:
  B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 3n}}}}}}}}, B.Full{}}}, B.Cut{3n, B.Dead{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Hubs{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Gates{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Sand{}, 3n}}}}}}}}, B.Full{}}}}

def r8_7_ok() -> M.Yes(B.check(r8_7(), T.foot(), r8_7m(), Nil{})):
  {==}

def r8_8m() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_8e() -> {r8_8m() == B.meld(T.a8(), T.b8()) : +List<B.Mask>}:
  {==}

def r8_8() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}, B.Full{}}}

def r8_8_ok() -> M.Yes(B.check(r8_8(), T.foot(), r8_8m(), Nil{})):
  {==}

def r8_9m() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r8_9e() -> {r8_9m() == B.meld(T.a8(), T.b9()) : +List<B.Mask>}:
  {==}

def r8_9() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}, B.Full{}}}

def r8_9_ok() -> M.Yes(B.check(r8_9(), T.foot(), r8_9m(), Nil{})):
  {==}

def r8_10m() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r8_10e() -> {r8_10m() == B.meld(T.a8(), T.b10()) : +List<B.Mask>}:
  {==}

def r8_10() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Cut{4n, B.To{2n}, B.Starve{B.Sil{}, 3n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 3n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 3n}, B.Starve{B.Coal{}, 3n}}}}}}}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 3n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 3n}, B.Starve{B.Coal{}, 3n}}}}}}}}}}, B.Full{}}}

def r8_10_ok() -> M.Yes(B.check(r8_10(), T.foot(), r8_10m(), Nil{})):
  {==}

def r8_11m() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r8_11e() -> {r8_11m() == B.meld(T.a8(), T.b11()) : +List<B.Mask>}:
  {==}

def r8_11() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Cut{1n, B.Gates{}, B.Cut{1n, B.Passes{B.Sil{}}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}, B.Starve{B.Sil{}, 3n}}, B.Starve{B.Sil{}, 3n}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, B.Cut{1n, B.Gates{}, B.Cut{1n, B.Passes{B.Sil{}}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Cut{4n, B.To{0n}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Sil{}, 2n}}, B.Starve{B.Coal{}, 0n}}}}}, B.Starve{B.Sil{}, 2n}}, B.Starve{B.Sil{}, 2n}}, B.Cut{2n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Ends{}, B.Cut{4n, B.To{0n}, B.Starve{B.Sand{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 2n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{2n, Game.East{}, 0n}]}}}}, B.Starve{B.Sand{}, 0n}}}}}}}}}}}}}, B.Full{}}}

def r8_11_ok() -> M.Yes(B.check(r8_11(), T.foot(), r8_11m(), Nil{})):
  {==}

def row8() -> +List<B.Tree>:
  [r8_0(), r8_1(), B.Cut{2n, B.Dead{}, r8_2x(), r8_2y()}, r8_3(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r8_4xx(), B.Cut{2n, B.Crosses{}, r8_4xyx(), B.Cut{2n, B.Links{}, r8_4xyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4xyyyx(), B.Cut{2n, B.Points{Game.North{}}, r8_4xyyyyx(), r8_4xyyyyy()}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r8_4yxx(), B.Cut{3n, B.Links{}, r8_4yxyx(), B.Cut{3n, B.Points{Game.East{}}, r8_4yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r8_4yxyyyx(), r8_4yxyyyy()}}}}, r8_4yy()}}, r8_5(), B.Cut{3n, B.Dead{}, r8_6x(), r8_6y()}, r8_7(), r8_8(), r8_9(), r8_10(), r8_11()]

def row8_is() -> {[r8_0(), r8_1(), B.Cut{2n, B.Dead{}, r8_2x(), r8_2y()}, r8_3(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r8_4xx(), B.Cut{2n, B.Crosses{}, r8_4xyx(), B.Cut{2n, B.Links{}, r8_4xyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4xyyyx(), B.Cut{2n, B.Points{Game.North{}}, r8_4xyyyyx(), r8_4xyyyyy()}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r8_4yxx(), B.Cut{3n, B.Links{}, r8_4yxyx(), B.Cut{3n, B.Points{Game.East{}}, r8_4yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r8_4yxyyyx(), r8_4yxyyyy()}}}}, r8_4yy()}}, r8_5(), B.Cut{3n, B.Dead{}, r8_6x(), r8_6y()}, r8_7(), r8_8(), r8_9(), r8_10(), r8_11()] == row8() : +List<B.Tree>}:
  {==}

def row8_bs() -> {[T.b0(), T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()] == T.bs() : +List<+List<B.Mask>>}:
  {==}

def row8_ok() -> M.Yes(B.row(row8(), T.foot(), T.a8(), T.bs())):
  %row8_is() : M.Yes(B.row(_, T.foot(), T.a8(), T.bs()))
  %row8_bs() : M.Yes(B.row([r8_0(), r8_1(), B.Cut{2n, B.Dead{}, r8_2x(), r8_2y()}, r8_3(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r8_4xx(), B.Cut{2n, B.Crosses{}, r8_4xyx(), B.Cut{2n, B.Links{}, r8_4xyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4xyyyx(), B.Cut{2n, B.Points{Game.North{}}, r8_4xyyyyx(), r8_4xyyyyy()}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r8_4yxx(), B.Cut{3n, B.Links{}, r8_4yxyx(), B.Cut{3n, B.Points{Game.East{}}, r8_4yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r8_4yxyyyx(), r8_4yxyyyy()}}}}, r8_4yy()}}, r8_5(), B.Cut{3n, B.Dead{}, r8_6x(), r8_6y()}, r8_7(), r8_8(), r8_9(), r8_10(), r8_11()], T.foot(), T.a8(), _))
  C.row_ok(r8_0(), [r8_1(), B.Cut{2n, B.Dead{}, r8_2x(), r8_2y()}, r8_3(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r8_4xx(), B.Cut{2n, B.Crosses{}, r8_4xyx(), B.Cut{2n, B.Links{}, r8_4xyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4xyyyx(), B.Cut{2n, B.Points{Game.North{}}, r8_4xyyyyx(), r8_4xyyyyy()}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r8_4yxx(), B.Cut{3n, B.Links{}, r8_4yxyx(), B.Cut{3n, B.Points{Game.East{}}, r8_4yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r8_4yxyyyx(), r8_4yxyyyy()}}}}, r8_4yy()}}, r8_5(), B.Cut{3n, B.Dead{}, r8_6x(), r8_6y()}, r8_7(), r8_8(), r8_9(), r8_10(), r8_11()], T.foot(), T.a8(), T.b0(), [T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r8_0m(), r8_0e(), r8_0_ok(), C.row_ok(r8_1(), [B.Cut{2n, B.Dead{}, r8_2x(), r8_2y()}, r8_3(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r8_4xx(), B.Cut{2n, B.Crosses{}, r8_4xyx(), B.Cut{2n, B.Links{}, r8_4xyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4xyyyx(), B.Cut{2n, B.Points{Game.North{}}, r8_4xyyyyx(), r8_4xyyyyy()}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r8_4yxx(), B.Cut{3n, B.Links{}, r8_4yxyx(), B.Cut{3n, B.Points{Game.East{}}, r8_4yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r8_4yxyyyx(), r8_4yxyyyy()}}}}, r8_4yy()}}, r8_5(), B.Cut{3n, B.Dead{}, r8_6x(), r8_6y()}, r8_7(), r8_8(), r8_9(), r8_10(), r8_11()], T.foot(), T.a8(), T.b1(), [T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r8_1m(), r8_1e(), r8_1_ok(), C.row_ok(B.Cut{2n, B.Dead{}, r8_2x(), r8_2y()}, [r8_3(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r8_4xx(), B.Cut{2n, B.Crosses{}, r8_4xyx(), B.Cut{2n, B.Links{}, r8_4xyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4xyyyx(), B.Cut{2n, B.Points{Game.North{}}, r8_4xyyyyx(), r8_4xyyyyy()}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r8_4yxx(), B.Cut{3n, B.Links{}, r8_4yxyx(), B.Cut{3n, B.Points{Game.East{}}, r8_4yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r8_4yxyyyx(), r8_4yxyyyy()}}}}, r8_4yy()}}, r8_5(), B.Cut{3n, B.Dead{}, r8_6x(), r8_6y()}, r8_7(), r8_8(), r8_9(), r8_10(), r8_11()], T.foot(), T.a8(), T.b2(), [T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r8_2m(), r8_2e(), r8_2_ok(), C.row_ok(r8_3(), [B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r8_4xx(), B.Cut{2n, B.Crosses{}, r8_4xyx(), B.Cut{2n, B.Links{}, r8_4xyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4xyyyx(), B.Cut{2n, B.Points{Game.North{}}, r8_4xyyyyx(), r8_4xyyyyy()}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r8_4yxx(), B.Cut{3n, B.Links{}, r8_4yxyx(), B.Cut{3n, B.Points{Game.East{}}, r8_4yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r8_4yxyyyx(), r8_4yxyyyy()}}}}, r8_4yy()}}, r8_5(), B.Cut{3n, B.Dead{}, r8_6x(), r8_6y()}, r8_7(), r8_8(), r8_9(), r8_10(), r8_11()], T.foot(), T.a8(), T.b3(), [T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r8_3m(), r8_3e(), r8_3_ok(), C.row_ok(B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r8_4xx(), B.Cut{2n, B.Crosses{}, r8_4xyx(), B.Cut{2n, B.Links{}, r8_4xyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4xyyyx(), B.Cut{2n, B.Points{Game.North{}}, r8_4xyyyyx(), r8_4xyyyyy()}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r8_4yxx(), B.Cut{3n, B.Links{}, r8_4yxyx(), B.Cut{3n, B.Points{Game.East{}}, r8_4yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r8_4yxyyyx(), r8_4yxyyyy()}}}}, r8_4yy()}}, [r8_5(), B.Cut{3n, B.Dead{}, r8_6x(), r8_6y()}, r8_7(), r8_8(), r8_9(), r8_10(), r8_11()], T.foot(), T.a8(), T.b4(), [T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r8_4m(), r8_4e(), r8_4_ok(), C.row_ok(r8_5(), [B.Cut{3n, B.Dead{}, r8_6x(), r8_6y()}, r8_7(), r8_8(), r8_9(), r8_10(), r8_11()], T.foot(), T.a8(), T.b5(), [T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r8_5m(), r8_5e(), r8_5_ok(), C.row_ok(B.Cut{3n, B.Dead{}, r8_6x(), r8_6y()}, [r8_7(), r8_8(), r8_9(), r8_10(), r8_11()], T.foot(), T.a8(), T.b6(), [T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r8_6m(), r8_6e(), r8_6_ok(), C.row_ok(r8_7(), [r8_8(), r8_9(), r8_10(), r8_11()], T.foot(), T.a8(), T.b7(), [T.b8(), T.b9(), T.b10(), T.b11()], r8_7m(), r8_7e(), r8_7_ok(), C.row_ok(r8_8(), [r8_9(), r8_10(), r8_11()], T.foot(), T.a8(), T.b8(), [T.b9(), T.b10(), T.b11()], r8_8m(), r8_8e(), r8_8_ok(), C.row_ok(r8_9(), [r8_10(), r8_11()], T.foot(), T.a8(), T.b9(), [T.b10(), T.b11()], r8_9m(), r8_9e(), r8_9_ok(), C.row_ok(r8_10(), [r8_11()], T.foot(), T.a8(), T.b10(), [T.b11()], r8_10m(), r8_10e(), r8_10_ok(), C.row_ok(r8_11(), [], T.foot(), T.a8(), T.b11(), [], r8_11m(), r8_11e(), r8_11_ok(), {==}))))))))))))

def r9_0m() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{4n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_0e() -> {r9_0m() == B.meld(T.a9(), T.b0()) : +List<B.Mask>}:
  {==}

def r9_0() -> B.Tree:
  B.Cut{0n, B.To{4n}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.Links{}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 3n}}}}}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Links{}, B.Cut{0n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{0n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Starve{B.Coal{}, 3n}}}}}}}}, B.Full{}}}}

def r9_0_ok() -> M.Yes(B.check(r9_0(), T.foot(), r9_0m(), Nil{})):
  {==}

def r9_1m() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_1e() -> {r9_1m() == B.meld(T.a9(), T.b1()) : +List<B.Mask>}:
  {==}

def r9_1() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Cut{0n, B.Gates{}, B.Starve{B.Sil{}, 3n}, B.Cut{0n, B.Unls{}, B.Starve{B.Sil{}, 3n}, B.Cut{0n, B.To{2n}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}, B.Starve{B.Sil{}, 0n}}}}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, B.Cut{0n, B.Gates{}, B.Starve{B.Sil{}, 2n}, B.Cut{0n, B.Unls{}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Sil{}, 0n}}}, B.Cut{3n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Ends{}, B.Cut{5n, B.To{1n}, B.Starve{B.Sand{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 2n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{3n, Game.East{}, 0n}]}}}}, B.Starve{B.Sand{}, 0n}}}}}}}}}}}}}}, B.Full{}}}

def r9_1_ok() -> M.Yes(B.check(r9_1(), T.foot(), r9_1m(), Nil{})):
  {==}

def r9_2m() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_2e() -> {r9_2m() == B.meld(T.a9(), T.b2()) : +List<B.Mask>}:
  {==}

def r9_2xm() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_2xe() -> {r9_2xm() == B.cut(r9_2m(), 3n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r9_2x() -> B.Tree:
  B.Cut{0n, B.Gates{}, B.Starve{B.Sil{}, 3n}, B.Cut{0n, B.Unls{}, B.Starve{B.Sil{}, 3n}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 2n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 2n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Cut{2n, B.Lets{B.Coal{}}, B.Cut{2n, B.Lets{B.Sand{}}, B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, B.Starve{B.Sil{}, 2n}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}]}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}}}}

def r9_2x_ok() -> M.Yes(B.check(r9_2x(), T.foot(), r9_2xm(), Nil{})):
  {==}

def r9_2ym() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_2ye() -> {r9_2ym() == B.cut(r9_2m(), 3n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r9_2y() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Belts{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 2n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 2n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Cut{3n, B.Lets{B.Coal{}}, B.Cut{3n, B.Lets{B.Sand{}}, B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, B.Starve{B.Sil{}, 2n}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}]}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}, B.Full{}}

def r9_2y_ok() -> M.Yes(B.check(r9_2y(), T.foot(), r9_2ym(), Nil{})):
  {==}

def r9_2_ok() -> M.Yes(B.check(B.Cut{3n, B.Dead{}, r9_2x(), r9_2y()}, T.foot(), r9_2m(), Nil{})):
  C.cut_ok(3n, B.Dead{}, r9_2x(), r9_2y(), T.foot(), r9_2m(), Nil{}, r9_2xm(), r9_2ym(), r9_2xe(), r9_2ye(), r9_2x_ok(), r9_2y_ok())

def r9_3m() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{5n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_3e() -> {r9_3m() == B.meld(T.a9(), T.b3()) : +List<B.Mask>}:
  {==}

def r9_3() -> B.Tree:
  B.Cut{0n, B.To{4n}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.Links{}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 3n}}}}}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Links{}, B.Cut{0n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{0n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Starve{B.Coal{}, 3n}}}}}}}}, B.Full{}}}}

def r9_3_ok() -> M.Yes(B.check(r9_3(), T.foot(), r9_3m(), Nil{})):
  {==}

def r9_4m() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_4e() -> {r9_4m() == B.meld(T.a9(), T.b4()) : +List<B.Mask>}:
  {==}

def r9_4xm() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_4xe() -> {r9_4xm() == B.cut(r9_4m(), 2n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r9_4xxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_4xxe() -> {r9_4xxm() == B.cut(r9_4xm(), 0n, B.To{2n}, True{}) : +List<B.Mask>}:
  {==}

def r9_4xx() -> B.Tree:
  B.Starve{B.Sil{}, 0n}

def r9_4xx_ok() -> M.Yes(B.check(r9_4xx(), T.foot(), r9_4xxm(), Nil{})):
  {==}

def r9_4xym() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_4xye() -> {r9_4xym() == B.cut(r9_4xm(), 0n, B.To{2n}, False{}) : +List<B.Mask>}:
  {==}

def r9_4xyxm() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_4xyxe() -> {r9_4xyxm() == B.cut(r9_4xym(), 3n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r9_4xyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r9_4xyx_ok() -> M.Yes(B.check(r9_4xyx(), T.foot(), r9_4xyxm(), Nil{})):
  {==}

def r9_4xyym() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_4xyye() -> {r9_4xyym() == B.cut(r9_4xym(), 3n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r9_4xyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Cross{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_4xyyxe() -> {r9_4xyyxm() == B.cut(r9_4xyym(), 3n, B.Crosses{}, True{}) : +List<B.Mask>}:
  {==}

def r9_4xyyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r9_4xyyx_ok() -> M.Yes(B.check(r9_4xyyx(), T.foot(), r9_4xyyxm(), Nil{})):
  {==}

def r9_4xyyym() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_4xyyye() -> {r9_4xyyym() == B.cut(r9_4xyym(), 3n, B.Crosses{}, False{}) : +List<B.Mask>}:
  {==}

def r9_4xyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_4xyyyxe() -> {r9_4xyyyxm() == B.cut(r9_4xyyym(), 3n, B.Links{}, True{}) : +List<B.Mask>}:
  {==}

def r9_4xyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r9_4xyyyx_ok() -> M.Yes(B.check(r9_4xyyyx(), T.foot(), r9_4xyyyxm(), Nil{})):
  {==}

def r9_4xyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_4xyyyye() -> {r9_4xyyyym() == B.cut(r9_4xyyym(), 3n, B.Links{}, False{}) : +List<B.Mask>}:
  {==}

def r9_4xyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Belt{Game.East{}}, B.Arm{Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_4xyyyyxe() -> {r9_4xyyyyxm() == B.cut(r9_4xyyyym(), 3n, B.Points{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r9_4xyyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r9_4xyyyyx_ok() -> M.Yes(B.check(r9_4xyyyyx(), T.foot(), r9_4xyyyyxm(), Nil{})):
  {==}

def r9_4xyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_4xyyyyye() -> {r9_4xyyyyym() == B.cut(r9_4xyyyym(), 3n, B.Points{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r9_4xyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Belt{Game.North{}}, B.Arm{Game.North{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_4xyyyyyxe() -> {r9_4xyyyyyxm() == B.cut(r9_4xyyyyym(), 3n, B.Points{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r9_4xyyyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r9_4xyyyyyx_ok() -> M.Yes(B.check(r9_4xyyyyyx(), T.foot(), r9_4xyyyyyxm(), Nil{})):
  {==}

def r9_4xyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_4xyyyyyye() -> {r9_4xyyyyyym() == B.cut(r9_4xyyyyym(), 3n, B.Points{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r9_4xyyyyyy() -> B.Tree:
  B.Cut{3n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Cut{3n, B.Lets{B.Coal{}}, B.Cut{3n, B.Lets{B.Sand{}}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 0n}}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Sand{}, 0n}}}}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}, B.Cut{3n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Unls{}, B.Cut{3n, B.Lets{B.Coal{}}, B.Cut{3n, B.Lets{B.Sand{}}, B.Gap{3n, Game.North{}, B.Outs{}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}]}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 0n}}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Sand{}, 0n}}}}}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Sand{}, 0n}}}}}}}}}

def r9_4xyyyyyy_ok() -> M.Yes(B.check(r9_4xyyyyyy(), T.foot(), r9_4xyyyyyym(), Nil{})):
  {==}

def r9_4xyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Points{Game.North{}}, r9_4xyyyyyx(), r9_4xyyyyyy()}, T.foot(), r9_4xyyyyym(), Nil{})):
  C.cut_ok(3n, B.Points{Game.North{}}, r9_4xyyyyyx(), r9_4xyyyyyy(), T.foot(), r9_4xyyyyym(), Nil{}, r9_4xyyyyyxm(), r9_4xyyyyyym(), r9_4xyyyyyxe(), r9_4xyyyyyye(), r9_4xyyyyyx_ok(), r9_4xyyyyyy_ok())

def r9_4xyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Points{Game.East{}}, r9_4xyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r9_4xyyyyyx(), r9_4xyyyyyy()}}, T.foot(), r9_4xyyyym(), Nil{})):
  C.cut_ok(3n, B.Points{Game.East{}}, r9_4xyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r9_4xyyyyyx(), r9_4xyyyyyy()}, T.foot(), r9_4xyyyym(), Nil{}, r9_4xyyyyxm(), r9_4xyyyyym(), r9_4xyyyyxe(), r9_4xyyyyye(), r9_4xyyyyx_ok(), r9_4xyyyyy_ok())

def r9_4xyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Links{}, r9_4xyyyx(), B.Cut{3n, B.Points{Game.East{}}, r9_4xyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r9_4xyyyyyx(), r9_4xyyyyyy()}}}, T.foot(), r9_4xyyym(), Nil{})):
  C.cut_ok(3n, B.Links{}, r9_4xyyyx(), B.Cut{3n, B.Points{Game.East{}}, r9_4xyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r9_4xyyyyyx(), r9_4xyyyyyy()}}, T.foot(), r9_4xyyym(), Nil{}, r9_4xyyyxm(), r9_4xyyyym(), r9_4xyyyxe(), r9_4xyyyye(), r9_4xyyyx_ok(), r9_4xyyyy_ok())

def r9_4xyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Crosses{}, r9_4xyyx(), B.Cut{3n, B.Links{}, r9_4xyyyx(), B.Cut{3n, B.Points{Game.East{}}, r9_4xyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r9_4xyyyyyx(), r9_4xyyyyyy()}}}}, T.foot(), r9_4xyym(), Nil{})):
  C.cut_ok(3n, B.Crosses{}, r9_4xyyx(), B.Cut{3n, B.Links{}, r9_4xyyyx(), B.Cut{3n, B.Points{Game.East{}}, r9_4xyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r9_4xyyyyyx(), r9_4xyyyyyy()}}}, T.foot(), r9_4xyym(), Nil{}, r9_4xyyxm(), r9_4xyyym(), r9_4xyyxe(), r9_4xyyye(), r9_4xyyx_ok(), r9_4xyyy_ok())

def r9_4xy_ok() -> M.Yes(B.check(B.Cut{3n, B.Dead{}, r9_4xyx(), B.Cut{3n, B.Crosses{}, r9_4xyyx(), B.Cut{3n, B.Links{}, r9_4xyyyx(), B.Cut{3n, B.Points{Game.East{}}, r9_4xyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r9_4xyyyyyx(), r9_4xyyyyyy()}}}}}, T.foot(), r9_4xym(), Nil{})):
  C.cut_ok(3n, B.Dead{}, r9_4xyx(), B.Cut{3n, B.Crosses{}, r9_4xyyx(), B.Cut{3n, B.Links{}, r9_4xyyyx(), B.Cut{3n, B.Points{Game.East{}}, r9_4xyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r9_4xyyyyyx(), r9_4xyyyyyy()}}}}, T.foot(), r9_4xym(), Nil{}, r9_4xyxm(), r9_4xyym(), r9_4xyxe(), r9_4xyye(), r9_4xyx_ok(), r9_4xyy_ok())

def r9_4x_ok() -> M.Yes(B.check(B.Cut{0n, B.To{2n}, r9_4xx(), B.Cut{3n, B.Dead{}, r9_4xyx(), B.Cut{3n, B.Crosses{}, r9_4xyyx(), B.Cut{3n, B.Links{}, r9_4xyyyx(), B.Cut{3n, B.Points{Game.East{}}, r9_4xyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r9_4xyyyyyx(), r9_4xyyyyyy()}}}}}}, T.foot(), r9_4xm(), Nil{})):
  C.cut_ok(0n, B.To{2n}, r9_4xx(), B.Cut{3n, B.Dead{}, r9_4xyx(), B.Cut{3n, B.Crosses{}, r9_4xyyx(), B.Cut{3n, B.Links{}, r9_4xyyyx(), B.Cut{3n, B.Points{Game.East{}}, r9_4xyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r9_4xyyyyyx(), r9_4xyyyyyy()}}}}}, T.foot(), r9_4xm(), Nil{}, r9_4xxm(), r9_4xym(), r9_4xxe(), r9_4xye(), r9_4xx_ok(), r9_4xy_ok())

def r9_4ym() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_4ye() -> {r9_4ym() == B.cut(r9_4m(), 2n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r9_4yxm() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_4yxe() -> {r9_4yxm() == B.cut(r9_4ym(), 3n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r9_4yxxm() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_4yxxe() -> {r9_4yxxm() == B.cut(r9_4yxm(), 2n, B.Crosses{}, True{}) : +List<B.Mask>}:
  {==}

def r9_4yxx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r9_4yxx_ok() -> M.Yes(B.check(r9_4yxx(), T.foot(), r9_4yxxm(), Nil{})):
  {==}

def r9_4yxym() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_4yxye() -> {r9_4yxym() == B.cut(r9_4yxm(), 2n, B.Crosses{}, False{}) : +List<B.Mask>}:
  {==}

def r9_4yxyxm() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Belt{Game.East{}}, B.Arm{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_4yxyxe() -> {r9_4yxyxm() == B.cut(r9_4yxym(), 2n, B.Points{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r9_4yxyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r9_4yxyx_ok() -> M.Yes(B.check(r9_4yxyx(), T.foot(), r9_4yxyxm(), Nil{})):
  {==}

def r9_4yxyym() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_4yxyye() -> {r9_4yxyym() == B.cut(r9_4yxym(), 2n, B.Points{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r9_4yxyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Belt{Game.North{}}, B.Arm{Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_4yxyyxe() -> {r9_4yxyyxm() == B.cut(r9_4yxyym(), 2n, B.Points{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r9_4yxyyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r9_4yxyyx_ok() -> M.Yes(B.check(r9_4yxyyx(), T.foot(), r9_4yxyyxm(), Nil{})):
  {==}

def r9_4yxyyym() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_4yxyyye() -> {r9_4yxyyym() == B.cut(r9_4yxyym(), 2n, B.Points{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r9_4yxyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Belt{Game.South{}}, B.Arm{Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_4yxyyyxe() -> {r9_4yxyyyxm() == B.cut(r9_4yxyyym(), 2n, B.Points{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r9_4yxyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r9_4yxyyyx_ok() -> M.Yes(B.check(r9_4yxyyyx(), T.foot(), r9_4yxyyyxm(), Nil{})):
  {==}

def r9_4yxyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_4yxyyyye() -> {r9_4yxyyyym() == B.cut(r9_4yxyyym(), 2n, B.Points{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r9_4yxyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{True{}, False{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{True{}, False{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_4yxyyyyxe() -> {r9_4yxyyyyxm() == B.cut(r9_4yxyyyym(), 2n, B.Passes{B.Coal{}}, True{}) : +List<B.Mask>}:
  {==}

def r9_4yxyyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r9_4yxyyyyx_ok() -> M.Yes(B.check(r9_4yxyyyyx(), T.foot(), r9_4yxyyyyxm(), Nil{})):
  {==}

def r9_4yxyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_4yxyyyyye() -> {r9_4yxyyyyym() == B.cut(r9_4yxyyyym(), 2n, B.Passes{B.Coal{}}, False{}) : +List<B.Mask>}:
  {==}

def r9_4yxyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, True{}, False{}}, B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_4yxyyyyyxe() -> {r9_4yxyyyyyxm() == B.cut(r9_4yxyyyyym(), 2n, B.Passes{B.Sand{}}, True{}) : +List<B.Mask>}:
  {==}

def r9_4yxyyyyyx() -> B.Tree:
  B.Starve{B.Sand{}, 0n}

def r9_4yxyyyyyx_ok() -> M.Yes(B.check(r9_4yxyyyyyx(), T.foot(), r9_4yxyyyyyxm(), Nil{})):
  {==}

def r9_4yxyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_4yxyyyyyye() -> {r9_4yxyyyyyym() == B.cut(r9_4yxyyyyym(), 2n, B.Passes{B.Sand{}}, False{}) : +List<B.Mask>}:
  {==}

def r9_4yxyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_4yxyyyyyyxe() -> {r9_4yxyyyyyyxm() == B.cut(r9_4yxyyyyyym(), 2n, B.Aims{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r9_4yxyyyyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r9_4yxyyyyyyx_ok() -> M.Yes(B.check(r9_4yxyyyyyyx(), T.foot(), r9_4yxyyyyyyxm(), Nil{})):
  {==}

def r9_4yxyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_4yxyyyyyyye() -> {r9_4yxyyyyyyym() == B.cut(r9_4yxyyyyyym(), 2n, B.Aims{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r9_4yxyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{2n, Game.North{}}, B.Link{3n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_4yxyyyyyyyxe() -> {r9_4yxyyyyyyyxm() == B.cut(r9_4yxyyyyyyym(), 2n, B.Aims{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r9_4yxyyyyyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r9_4yxyyyyyyyx_ok() -> M.Yes(B.check(r9_4yxyyyyyyyx(), T.foot(), r9_4yxyyyyyyyxm(), Nil{})):
  {==}

def r9_4yxyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_4yxyyyyyyyye() -> {r9_4yxyyyyyyyym() == B.cut(r9_4yxyyyyyyym(), 2n, B.Aims{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r9_4yxyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{2n, Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_4yxyyyyyyyyxe() -> {r9_4yxyyyyyyyyxm() == B.cut(r9_4yxyyyyyyyym(), 2n, B.Aims{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r9_4yxyyyyyyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r9_4yxyyyyyyyyx_ok() -> M.Yes(B.check(r9_4yxyyyyyyyyx(), T.foot(), r9_4yxyyyyyyyyxm(), Nil{})):
  {==}

def r9_4yxyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_4yxyyyyyyyyye() -> {r9_4yxyyyyyyyyym() == B.cut(r9_4yxyyyyyyyym(), 2n, B.Aims{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r9_4yxyyyyyyyyy() -> B.Tree:
  B.Cut{2n, B.To{2n}, B.Starve{B.Coal{}, 0n}, B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Cut{2n, B.Lets{B.Coal{}}, B.Cut{2n, B.Lets{B.Sand{}}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 0n}}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Sand{}, 0n}}}}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}, B.Cut{2n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Unls{}, B.Cut{2n, B.Lets{B.Coal{}}, B.Cut{2n, B.Lets{B.Sand{}}, B.Gap{2n, Game.South{}, B.Outs{}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}]}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 0n}}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Sand{}, 0n}}}}}}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Sand{}, 0n}}}}}}}

def r9_4yxyyyyyyyyy_ok() -> M.Yes(B.check(r9_4yxyyyyyyyyy(), T.foot(), r9_4yxyyyyyyyyym(), Nil{})):
  {==}

def r9_4yxyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Aims{Game.South{}}, r9_4yxyyyyyyyyx(), r9_4yxyyyyyyyyy()}, T.foot(), r9_4yxyyyyyyyym(), Nil{})):
  C.cut_ok(2n, B.Aims{Game.South{}}, r9_4yxyyyyyyyyx(), r9_4yxyyyyyyyyy(), T.foot(), r9_4yxyyyyyyyym(), Nil{}, r9_4yxyyyyyyyyxm(), r9_4yxyyyyyyyyym(), r9_4yxyyyyyyyyxe(), r9_4yxyyyyyyyyye(), r9_4yxyyyyyyyyx_ok(), r9_4yxyyyyyyyyy_ok())

def r9_4yxyyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Aims{Game.North{}}, r9_4yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r9_4yxyyyyyyyyx(), r9_4yxyyyyyyyyy()}}, T.foot(), r9_4yxyyyyyyym(), Nil{})):
  C.cut_ok(2n, B.Aims{Game.North{}}, r9_4yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r9_4yxyyyyyyyyx(), r9_4yxyyyyyyyyy()}, T.foot(), r9_4yxyyyyyyym(), Nil{}, r9_4yxyyyyyyyxm(), r9_4yxyyyyyyyym(), r9_4yxyyyyyyyxe(), r9_4yxyyyyyyyye(), r9_4yxyyyyyyyx_ok(), r9_4yxyyyyyyyy_ok())

def r9_4yxyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Aims{Game.East{}}, r9_4yxyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r9_4yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r9_4yxyyyyyyyyx(), r9_4yxyyyyyyyyy()}}}, T.foot(), r9_4yxyyyyyym(), Nil{})):
  C.cut_ok(2n, B.Aims{Game.East{}}, r9_4yxyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r9_4yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r9_4yxyyyyyyyyx(), r9_4yxyyyyyyyyy()}}, T.foot(), r9_4yxyyyyyym(), Nil{}, r9_4yxyyyyyyxm(), r9_4yxyyyyyyym(), r9_4yxyyyyyyxe(), r9_4yxyyyyyyye(), r9_4yxyyyyyyx_ok(), r9_4yxyyyyyyy_ok())

def r9_4yxyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Passes{B.Sand{}}, r9_4yxyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_4yxyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r9_4yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r9_4yxyyyyyyyyx(), r9_4yxyyyyyyyyy()}}}}, T.foot(), r9_4yxyyyyym(), Nil{})):
  C.cut_ok(2n, B.Passes{B.Sand{}}, r9_4yxyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_4yxyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r9_4yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r9_4yxyyyyyyyyx(), r9_4yxyyyyyyyyy()}}}, T.foot(), r9_4yxyyyyym(), Nil{}, r9_4yxyyyyyxm(), r9_4yxyyyyyym(), r9_4yxyyyyyxe(), r9_4yxyyyyyye(), r9_4yxyyyyyx_ok(), r9_4yxyyyyyy_ok())

def r9_4yxyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Passes{B.Coal{}}, r9_4yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r9_4yxyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_4yxyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r9_4yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r9_4yxyyyyyyyyx(), r9_4yxyyyyyyyyy()}}}}}, T.foot(), r9_4yxyyyym(), Nil{})):
  C.cut_ok(2n, B.Passes{B.Coal{}}, r9_4yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r9_4yxyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_4yxyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r9_4yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r9_4yxyyyyyyyyx(), r9_4yxyyyyyyyyy()}}}}, T.foot(), r9_4yxyyyym(), Nil{}, r9_4yxyyyyxm(), r9_4yxyyyyym(), r9_4yxyyyyxe(), r9_4yxyyyyye(), r9_4yxyyyyx_ok(), r9_4yxyyyyy_ok())

def r9_4yxyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Points{Game.South{}}, r9_4yxyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r9_4yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r9_4yxyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_4yxyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r9_4yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r9_4yxyyyyyyyyx(), r9_4yxyyyyyyyyy()}}}}}}, T.foot(), r9_4yxyyym(), Nil{})):
  C.cut_ok(2n, B.Points{Game.South{}}, r9_4yxyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r9_4yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r9_4yxyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_4yxyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r9_4yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r9_4yxyyyyyyyyx(), r9_4yxyyyyyyyyy()}}}}}, T.foot(), r9_4yxyyym(), Nil{}, r9_4yxyyyxm(), r9_4yxyyyym(), r9_4yxyyyxe(), r9_4yxyyyye(), r9_4yxyyyx_ok(), r9_4yxyyyy_ok())

def r9_4yxyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Points{Game.North{}}, r9_4yxyyx(), B.Cut{2n, B.Points{Game.South{}}, r9_4yxyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r9_4yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r9_4yxyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_4yxyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r9_4yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r9_4yxyyyyyyyyx(), r9_4yxyyyyyyyyy()}}}}}}}, T.foot(), r9_4yxyym(), Nil{})):
  C.cut_ok(2n, B.Points{Game.North{}}, r9_4yxyyx(), B.Cut{2n, B.Points{Game.South{}}, r9_4yxyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r9_4yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r9_4yxyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_4yxyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r9_4yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r9_4yxyyyyyyyyx(), r9_4yxyyyyyyyyy()}}}}}}, T.foot(), r9_4yxyym(), Nil{}, r9_4yxyyxm(), r9_4yxyyym(), r9_4yxyyxe(), r9_4yxyyye(), r9_4yxyyx_ok(), r9_4yxyyy_ok())

def r9_4yxy_ok() -> M.Yes(B.check(B.Cut{2n, B.Points{Game.East{}}, r9_4yxyx(), B.Cut{2n, B.Points{Game.North{}}, r9_4yxyyx(), B.Cut{2n, B.Points{Game.South{}}, r9_4yxyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r9_4yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r9_4yxyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_4yxyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r9_4yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r9_4yxyyyyyyyyx(), r9_4yxyyyyyyyyy()}}}}}}}}, T.foot(), r9_4yxym(), Nil{})):
  C.cut_ok(2n, B.Points{Game.East{}}, r9_4yxyx(), B.Cut{2n, B.Points{Game.North{}}, r9_4yxyyx(), B.Cut{2n, B.Points{Game.South{}}, r9_4yxyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r9_4yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r9_4yxyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_4yxyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r9_4yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r9_4yxyyyyyyyyx(), r9_4yxyyyyyyyyy()}}}}}}}, T.foot(), r9_4yxym(), Nil{}, r9_4yxyxm(), r9_4yxyym(), r9_4yxyxe(), r9_4yxyye(), r9_4yxyx_ok(), r9_4yxyy_ok())

def r9_4yx_ok() -> M.Yes(B.check(B.Cut{2n, B.Crosses{}, r9_4yxx(), B.Cut{2n, B.Points{Game.East{}}, r9_4yxyx(), B.Cut{2n, B.Points{Game.North{}}, r9_4yxyyx(), B.Cut{2n, B.Points{Game.South{}}, r9_4yxyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r9_4yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r9_4yxyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_4yxyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r9_4yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r9_4yxyyyyyyyyx(), r9_4yxyyyyyyyyy()}}}}}}}}}, T.foot(), r9_4yxm(), Nil{})):
  C.cut_ok(2n, B.Crosses{}, r9_4yxx(), B.Cut{2n, B.Points{Game.East{}}, r9_4yxyx(), B.Cut{2n, B.Points{Game.North{}}, r9_4yxyyx(), B.Cut{2n, B.Points{Game.South{}}, r9_4yxyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r9_4yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r9_4yxyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_4yxyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r9_4yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r9_4yxyyyyyyyyx(), r9_4yxyyyyyyyyy()}}}}}}}}, T.foot(), r9_4yxm(), Nil{}, r9_4yxxm(), r9_4yxym(), r9_4yxxe(), r9_4yxye(), r9_4yxx_ok(), r9_4yxy_ok())

def r9_4yym() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_4yye() -> {r9_4yym() == B.cut(r9_4ym(), 3n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r9_4yy() -> B.Tree:
  B.Full{}

def r9_4yy_ok() -> M.Yes(B.check(r9_4yy(), T.foot(), r9_4yym(), Nil{})):
  {==}

def r9_4y_ok() -> M.Yes(B.check(B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r9_4yxx(), B.Cut{2n, B.Points{Game.East{}}, r9_4yxyx(), B.Cut{2n, B.Points{Game.North{}}, r9_4yxyyx(), B.Cut{2n, B.Points{Game.South{}}, r9_4yxyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r9_4yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r9_4yxyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_4yxyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r9_4yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r9_4yxyyyyyyyyx(), r9_4yxyyyyyyyyy()}}}}}}}}}, r9_4yy()}, T.foot(), r9_4ym(), Nil{})):
  C.cut_ok(3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r9_4yxx(), B.Cut{2n, B.Points{Game.East{}}, r9_4yxyx(), B.Cut{2n, B.Points{Game.North{}}, r9_4yxyyx(), B.Cut{2n, B.Points{Game.South{}}, r9_4yxyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r9_4yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r9_4yxyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_4yxyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r9_4yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r9_4yxyyyyyyyyx(), r9_4yxyyyyyyyyy()}}}}}}}}}, r9_4yy(), T.foot(), r9_4ym(), Nil{}, r9_4yxm(), r9_4yym(), r9_4yxe(), r9_4yye(), r9_4yx_ok(), r9_4yy_ok())

def r9_4_ok() -> M.Yes(B.check(B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r9_4xx(), B.Cut{3n, B.Dead{}, r9_4xyx(), B.Cut{3n, B.Crosses{}, r9_4xyyx(), B.Cut{3n, B.Links{}, r9_4xyyyx(), B.Cut{3n, B.Points{Game.East{}}, r9_4xyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r9_4xyyyyyx(), r9_4xyyyyyy()}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r9_4yxx(), B.Cut{2n, B.Points{Game.East{}}, r9_4yxyx(), B.Cut{2n, B.Points{Game.North{}}, r9_4yxyyx(), B.Cut{2n, B.Points{Game.South{}}, r9_4yxyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r9_4yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r9_4yxyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_4yxyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r9_4yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r9_4yxyyyyyyyyx(), r9_4yxyyyyyyyyy()}}}}}}}}}, r9_4yy()}}, T.foot(), r9_4m(), Nil{})):
  C.cut_ok(2n, B.Dead{}, B.Cut{0n, B.To{2n}, r9_4xx(), B.Cut{3n, B.Dead{}, r9_4xyx(), B.Cut{3n, B.Crosses{}, r9_4xyyx(), B.Cut{3n, B.Links{}, r9_4xyyyx(), B.Cut{3n, B.Points{Game.East{}}, r9_4xyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r9_4xyyyyyx(), r9_4xyyyyyy()}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r9_4yxx(), B.Cut{2n, B.Points{Game.East{}}, r9_4yxyx(), B.Cut{2n, B.Points{Game.North{}}, r9_4yxyyx(), B.Cut{2n, B.Points{Game.South{}}, r9_4yxyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r9_4yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r9_4yxyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_4yxyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r9_4yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r9_4yxyyyyyyyyx(), r9_4yxyyyyyyyyy()}}}}}}}}}, r9_4yy()}, T.foot(), r9_4m(), Nil{}, r9_4xm(), r9_4ym(), r9_4xe(), r9_4ye(), r9_4x_ok(), r9_4y_ok())

def r9_5m() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r9_5e() -> {r9_5m() == B.meld(T.a9(), T.b5()) : +List<B.Mask>}:
  {==}

def r9_5() -> B.Tree:
  B.Cut{0n, B.To{4n}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.Links{}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}, B.Full{}}}}

def r9_5_ok() -> M.Yes(B.check(r9_5(), T.foot(), r9_5m(), Nil{})):
  {==}

def r9_6m() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_6e() -> {r9_6m() == B.meld(T.a9(), T.b6()) : +List<B.Mask>}:
  {==}

def r9_6() -> B.Tree:
  B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.Links{}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 3n}}}}}}}}}, B.Full{}}}, B.Cut{3n, B.Dead{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.Links{}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Gates{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Sand{}, 3n}}}}}}}}}, B.Full{}}}}

def r9_6_ok() -> M.Yes(B.check(r9_6(), T.foot(), r9_6m(), Nil{})):
  {==}

def r9_7m() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_7e() -> {r9_7m() == B.meld(T.a9(), T.b7()) : +List<B.Mask>}:
  {==}

def r9_7() -> B.Tree:
  B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 3n}}}}}}}}}, B.Full{}}}, B.Cut{3n, B.Dead{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Gates{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Sand{}, 3n}}}}}}}}}, B.Full{}}}}

def r9_7_ok() -> M.Yes(B.check(r9_7(), T.foot(), r9_7m(), Nil{})):
  {==}

def r9_8m() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_8e() -> {r9_8m() == B.meld(T.a9(), T.b8()) : +List<B.Mask>}:
  {==}

def r9_8() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}, B.Full{}}}

def r9_8_ok() -> M.Yes(B.check(r9_8(), T.foot(), r9_8m(), Nil{})):
  {==}

def r9_9m() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r9_9e() -> {r9_9m() == B.meld(T.a9(), T.b9()) : +List<B.Mask>}:
  {==}

def r9_9() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Aims{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Aims{Game.South{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.To{2n}, B.Starve{B.Coal{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}, B.Full{}}}

def r9_9_ok() -> M.Yes(B.check(r9_9(), T.foot(), r9_9m(), Nil{})):
  {==}

def r9_10m() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r9_10e() -> {r9_10m() == B.meld(T.a9(), T.b10()) : +List<B.Mask>}:
  {==}

def r9_10xm() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{2n, Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r9_10xe() -> {r9_10xm() == B.cut(r9_10m(), 2n, B.Aims{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r9_10x() -> B.Tree:
  B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Cut{0n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{0n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Full{}}}

def r9_10x_ok() -> M.Yes(B.check(r9_10x(), T.foot(), r9_10xm(), Nil{})):
  {==}

def r9_10ym() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r9_10ye() -> {r9_10ym() == B.cut(r9_10m(), 2n, B.Aims{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r9_10yxm() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Arm{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r9_10yxe() -> {r9_10yxm() == B.cut(r9_10ym(), 2n, B.Armed{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r9_10yx() -> B.Tree:
  B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Cut{4n, B.To{2n}, B.Starve{B.Sil{}, 2n}, B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, B.Cut{0n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{0n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Cut{0n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{0n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Sand{}, 0n}}}}}, B.Full{}}}

def r9_10yx_ok() -> M.Yes(B.check(r9_10yx(), T.foot(), r9_10yxm(), Nil{})):
  {==}

def r9_10yym() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r9_10yye() -> {r9_10yym() == B.cut(r9_10ym(), 2n, B.Armed{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r9_10yyxm() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Arm{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r9_10yyxe() -> {r9_10yyxm() == B.cut(r9_10yym(), 2n, B.Armed{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r9_10yyx() -> B.Tree:
  B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Cut{0n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{0n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Full{}}}

def r9_10yyx_ok() -> M.Yes(B.check(r9_10yyx(), T.foot(), r9_10yyxm(), Nil{})):
  {==}

def r9_10yyym() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r9_10yyye() -> {r9_10yyym() == B.cut(r9_10yym(), 2n, B.Armed{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r9_10yyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Belt{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r9_10yyyxe() -> {r9_10yyyxm() == B.cut(r9_10yyym(), 2n, B.Points{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r9_10yyyx() -> B.Tree:
  B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Cut{4n, B.To{2n}, B.Starve{B.Sil{}, 2n}, B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, B.Cut{0n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{0n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Cut{0n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{0n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Sand{}, 0n}}}}}, B.Full{}}}

def r9_10yyyx_ok() -> M.Yes(B.check(r9_10yyyx(), T.foot(), r9_10yyyxm(), Nil{})):
  {==}

def r9_10yyyym() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r9_10yyyye() -> {r9_10yyyym() == B.cut(r9_10yyym(), 2n, B.Points{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r9_10yyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Belt{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r9_10yyyyxe() -> {r9_10yyyyxm() == B.cut(r9_10yyyym(), 2n, B.Points{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r9_10yyyyx() -> B.Tree:
  B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Cut{0n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{0n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Full{}}}

def r9_10yyyyx_ok() -> M.Yes(B.check(r9_10yyyyx(), T.foot(), r9_10yyyyxm(), Nil{})):
  {==}

def r9_10yyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r9_10yyyyye() -> {r9_10yyyyym() == B.cut(r9_10yyyym(), 2n, B.Points{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r9_10yyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r9_10yyyyyxe() -> {r9_10yyyyyxm() == B.cut(r9_10yyyyym(), 2n, B.Crosses{}, True{}) : +List<B.Mask>}:
  {==}

def r9_10yyyyyx() -> B.Tree:
  B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Cut{0n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{0n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Full{}}}

def r9_10yyyyyx_ok() -> M.Yes(B.check(r9_10yyyyyx(), T.foot(), r9_10yyyyyxm(), Nil{})):
  {==}

def r9_10yyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r9_10yyyyyye() -> {r9_10yyyyyym() == B.cut(r9_10yyyyym(), 2n, B.Crosses{}, False{}) : +List<B.Mask>}:
  {==}

def r9_10yyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r9_10yyyyyyxe() -> {r9_10yyyyyyxm() == B.cut(r9_10yyyyyym(), 2n, B.Passes{B.Sil{}}, True{}) : +List<B.Mask>}:
  {==}

def r9_10yyyyyyx() -> B.Tree:
  B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Cut{4n, B.To{2n}, B.Starve{B.Sil{}, 2n}, B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, B.Cut{0n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{0n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Cut{0n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{0n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Sand{}, 0n}}}}}, B.Full{}}}

def r9_10yyyyyyx_ok() -> M.Yes(B.check(r9_10yyyyyyx(), T.foot(), r9_10yyyyyyxm(), Nil{})):
  {==}

def r9_10yyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r9_10yyyyyyye() -> {r9_10yyyyyyym() == B.cut(r9_10yyyyyym(), 2n, B.Passes{B.Sil{}}, False{}) : +List<B.Mask>}:
  {==}

def r9_10yyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r9_10yyyyyyyxe() -> {r9_10yyyyyyyxm() == B.cut(r9_10yyyyyyym(), 2n, B.Frees{}, True{}) : +List<B.Mask>}:
  {==}

def r9_10yyyyyyyx() -> B.Tree:
  B.Gap{2n, Game.South{}, B.Outs{}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}]}, B.Cut{3n, B.Dead{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{4n, B.To{2n}, B.Starve{B.Sil{}, 2n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Full{}}}

def r9_10yyyyyyyx_ok() -> M.Yes(B.check(r9_10yyyyyyyx(), T.foot(), r9_10yyyyyyyxm(), Nil{})):
  {==}

def r9_10yyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r9_10yyyyyyyye() -> {r9_10yyyyyyyym() == B.cut(r9_10yyyyyyym(), 2n, B.Frees{}, False{}) : +List<B.Mask>}:
  {==}

def r9_10yyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r9_10yyyyyyyyxe() -> {r9_10yyyyyyyyxm() == B.cut(r9_10yyyyyyyym(), 2n, B.To{4n}, True{}) : +List<B.Mask>}:
  {==}

def r9_10yyyyyyyyx() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Cut{0n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{0n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Full{}}

def r9_10yyyyyyyyx_ok() -> M.Yes(B.check(r9_10yyyyyyyyx(), T.foot(), r9_10yyyyyyyyxm(), Nil{})):
  {==}

def r9_10yyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{3n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r9_10yyyyyyyyye() -> {r9_10yyyyyyyyym() == B.cut(r9_10yyyyyyyym(), 2n, B.To{4n}, False{}) : +List<B.Mask>}:
  {==}

def r9_10yyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{2n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r9_10yyyyyyyyyxe() -> {r9_10yyyyyyyyyxm() == B.cut(r9_10yyyyyyyyym(), 2n, B.Aims{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r9_10yyyyyyyyyx() -> B.Tree:
  B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Cut{0n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{0n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Full{}}}

def r9_10yyyyyyyyyx_ok() -> M.Yes(B.check(r9_10yyyyyyyyyx(), T.foot(), r9_10yyyyyyyyyxm(), Nil{})):
  {==}

def r9_10yyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{3n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r9_10yyyyyyyyyye() -> {r9_10yyyyyyyyyym() == B.cut(r9_10yyyyyyyyym(), 2n, B.Aims{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r9_10yyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r9_10yyyyyyyyyyxe() -> {r9_10yyyyyyyyyyxm() == B.cut(r9_10yyyyyyyyyym(), 2n, B.To{2n}, True{}) : +List<B.Mask>}:
  {==}

def r9_10yyyyyyyyyyx() -> B.Tree:
  B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Cut{0n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{0n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Full{}}}

def r9_10yyyyyyyyyyx_ok() -> M.Yes(B.check(r9_10yyyyyyyyyyx(), T.foot(), r9_10yyyyyyyyyyxm(), Nil{})):
  {==}

def r9_10yyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{3n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r9_10yyyyyyyyyyye() -> {r9_10yyyyyyyyyyym() == B.cut(r9_10yyyyyyyyyym(), 2n, B.To{2n}, False{}) : +List<B.Mask>}:
  {==}

def r9_10yyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r9_10yyyyyyyyyyyxe() -> {r9_10yyyyyyyyyyyxm() == B.cut(r9_10yyyyyyyyyyym(), 2n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r9_10yyyyyyyyyyyx() -> B.Tree:
  B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{4n, B.To{2n}, B.Starve{B.Sil{}, 3n}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Aims{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Aims{Game.West{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Aims{Game.South{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.To{3n}, B.Starve{B.Coal{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Cut{0n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{0n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Sand{}, 0n}}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}, B.Cut{3n, B.Dead{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Points{Game.North{}}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Points{Game.South{}}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Aims{Game.North{}}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Aims{Game.West{}}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Aims{Game.South{}}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.To{3n}, B.Starve{B.Sand{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Cut{0n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{0n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}}}

def r9_10yyyyyyyyyyyx_ok() -> M.Yes(B.check(r9_10yyyyyyyyyyyx(), T.foot(), r9_10yyyyyyyyyyyxm(), Nil{})):
  {==}

def r9_10yyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{3n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r9_10yyyyyyyyyyyye() -> {r9_10yyyyyyyyyyyym() == B.cut(r9_10yyyyyyyyyyym(), 2n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r9_10yyyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{3n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r9_10yyyyyyyyyyyyxe() -> {r9_10yyyyyyyyyyyyxm() == B.cut(r9_10yyyyyyyyyyyym(), 3n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r9_10yyyyyyyyyyyyxxm() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{3n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r9_10yyyyyyyyyyyyxxe() -> {r9_10yyyyyyyyyyyyxxm() == B.gap(r9_10yyyyyyyyyyyyxm(), 5n, Game.North{}, B.Of{B.Sand{}}, True{}) : +List<B.Mask>}:
  {==}

def r9_10yyyyyyyyyyyyxx() -> B.Tree:
  B.Cut{0n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{0n, B.Unls{}, B.Starve{B.Coal{}, 3n}, B.Cut{0n, B.To{2n}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Cut{2n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Ends{}, B.Cut{4n, B.Hubs{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Overs{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{4n, B.Unls{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Links{}, B.Starve{B.Sil{}, 0n}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}}}}}}, B.Starve{B.Sand{}, 0n}}}}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}

def r9_10yyyyyyyyyyyyxx_ok() -> M.Yes(B.check(r9_10yyyyyyyyyyyyxx(), T.foot(), r9_10yyyyyyyyyyyyxxm(), Nil{})):
  {==}

def r9_10yyyyyyyyyyyyxym() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{3n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r9_10yyyyyyyyyyyyxye() -> {r9_10yyyyyyyyyyyyxym() == B.gap(r9_10yyyyyyyyyyyyxm(), 5n, Game.North{}, B.Of{B.Sand{}}, False{}) : +List<B.Mask>}:
  {==}

def r9_10yyyyyyyyyyyyxy() -> B.Tree:
  B.Cut{0n, B.Gates{}, B.Starve{B.Sand{}, 3n}, B.Cut{0n, B.Unls{}, B.Starve{B.Sand{}, 3n}, B.Cut{0n, B.To{2n}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, B.Cut{4n, B.Hubs{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Overs{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Unls{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Links{}, B.Starve{B.Sil{}, 0n}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}}}}}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}

def r9_10yyyyyyyyyyyyxy_ok() -> M.Yes(B.check(r9_10yyyyyyyyyyyyxy(), T.foot(), r9_10yyyyyyyyyyyyxym(), Nil{})):
  {==}

def r9_10yyyyyyyyyyyyx_ok() -> M.Yes(B.check(B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r9_10yyyyyyyyyyyyxx(), r9_10yyyyyyyyyyyyxy()}, T.foot(), r9_10yyyyyyyyyyyyxm(), Nil{})):
  C.gap_ok(5n, Game.North{}, B.Of{B.Sand{}}, r9_10yyyyyyyyyyyyxx(), r9_10yyyyyyyyyyyyxy(), T.foot(), r9_10yyyyyyyyyyyyxm(), Nil{}, r9_10yyyyyyyyyyyyxxm(), r9_10yyyyyyyyyyyyxym(), r9_10yyyyyyyyyyyyxxe(), r9_10yyyyyyyyyyyyxye(), r9_10yyyyyyyyyyyyxx_ok(), r9_10yyyyyyyyyyyyxy_ok())

def r9_10yyyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{3n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r9_10yyyyyyyyyyyyye() -> {r9_10yyyyyyyyyyyyym() == B.cut(r9_10yyyyyyyyyyyym(), 3n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r9_10yyyyyyyyyyyyy() -> B.Tree:
  B.Full{}

def r9_10yyyyyyyyyyyyy_ok() -> M.Yes(B.check(r9_10yyyyyyyyyyyyy(), T.foot(), r9_10yyyyyyyyyyyyym(), Nil{})):
  {==}

def r9_10yyyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r9_10yyyyyyyyyyyyxx(), r9_10yyyyyyyyyyyyxy()}, r9_10yyyyyyyyyyyyy()}, T.foot(), r9_10yyyyyyyyyyyym(), Nil{})):
  C.cut_ok(3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r9_10yyyyyyyyyyyyxx(), r9_10yyyyyyyyyyyyxy()}, r9_10yyyyyyyyyyyyy(), T.foot(), r9_10yyyyyyyyyyyym(), Nil{}, r9_10yyyyyyyyyyyyxm(), r9_10yyyyyyyyyyyyym(), r9_10yyyyyyyyyyyyxe(), r9_10yyyyyyyyyyyyye(), r9_10yyyyyyyyyyyyx_ok(), r9_10yyyyyyyyyyyyy_ok())

def r9_10yyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Dead{}, r9_10yyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r9_10yyyyyyyyyyyyxx(), r9_10yyyyyyyyyyyyxy()}, r9_10yyyyyyyyyyyyy()}}, T.foot(), r9_10yyyyyyyyyyym(), Nil{})):
  C.cut_ok(2n, B.Dead{}, r9_10yyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r9_10yyyyyyyyyyyyxx(), r9_10yyyyyyyyyyyyxy()}, r9_10yyyyyyyyyyyyy()}, T.foot(), r9_10yyyyyyyyyyym(), Nil{}, r9_10yyyyyyyyyyyxm(), r9_10yyyyyyyyyyyym(), r9_10yyyyyyyyyyyxe(), r9_10yyyyyyyyyyyye(), r9_10yyyyyyyyyyyx_ok(), r9_10yyyyyyyyyyyy_ok())

def r9_10yyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.To{2n}, r9_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, r9_10yyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r9_10yyyyyyyyyyyyxx(), r9_10yyyyyyyyyyyyxy()}, r9_10yyyyyyyyyyyyy()}}}, T.foot(), r9_10yyyyyyyyyym(), Nil{})):
  C.cut_ok(2n, B.To{2n}, r9_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, r9_10yyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r9_10yyyyyyyyyyyyxx(), r9_10yyyyyyyyyyyyxy()}, r9_10yyyyyyyyyyyyy()}}, T.foot(), r9_10yyyyyyyyyym(), Nil{}, r9_10yyyyyyyyyyxm(), r9_10yyyyyyyyyyym(), r9_10yyyyyyyyyyxe(), r9_10yyyyyyyyyyye(), r9_10yyyyyyyyyyx_ok(), r9_10yyyyyyyyyyy_ok())

def r9_10yyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Aims{Game.East{}}, r9_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r9_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, r9_10yyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r9_10yyyyyyyyyyyyxx(), r9_10yyyyyyyyyyyyxy()}, r9_10yyyyyyyyyyyyy()}}}}, T.foot(), r9_10yyyyyyyyym(), Nil{})):
  C.cut_ok(2n, B.Aims{Game.East{}}, r9_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r9_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, r9_10yyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r9_10yyyyyyyyyyyyxx(), r9_10yyyyyyyyyyyyxy()}, r9_10yyyyyyyyyyyyy()}}}, T.foot(), r9_10yyyyyyyyym(), Nil{}, r9_10yyyyyyyyyxm(), r9_10yyyyyyyyyym(), r9_10yyyyyyyyyxe(), r9_10yyyyyyyyyye(), r9_10yyyyyyyyyx_ok(), r9_10yyyyyyyyyy_ok())

def r9_10yyyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.To{4n}, r9_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r9_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, r9_10yyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r9_10yyyyyyyyyyyyxx(), r9_10yyyyyyyyyyyyxy()}, r9_10yyyyyyyyyyyyy()}}}}}, T.foot(), r9_10yyyyyyyym(), Nil{})):
  C.cut_ok(2n, B.To{4n}, r9_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r9_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, r9_10yyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r9_10yyyyyyyyyyyyxx(), r9_10yyyyyyyyyyyyxy()}, r9_10yyyyyyyyyyyyy()}}}}, T.foot(), r9_10yyyyyyyym(), Nil{}, r9_10yyyyyyyyxm(), r9_10yyyyyyyyym(), r9_10yyyyyyyyxe(), r9_10yyyyyyyyye(), r9_10yyyyyyyyx_ok(), r9_10yyyyyyyyy_ok())

def r9_10yyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Frees{}, r9_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r9_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r9_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, r9_10yyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r9_10yyyyyyyyyyyyxx(), r9_10yyyyyyyyyyyyxy()}, r9_10yyyyyyyyyyyyy()}}}}}}, T.foot(), r9_10yyyyyyym(), Nil{})):
  C.cut_ok(2n, B.Frees{}, r9_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r9_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r9_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, r9_10yyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r9_10yyyyyyyyyyyyxx(), r9_10yyyyyyyyyyyyxy()}, r9_10yyyyyyyyyyyyy()}}}}}, T.foot(), r9_10yyyyyyym(), Nil{}, r9_10yyyyyyyxm(), r9_10yyyyyyyym(), r9_10yyyyyyyxe(), r9_10yyyyyyyye(), r9_10yyyyyyyx_ok(), r9_10yyyyyyyy_ok())

def r9_10yyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Passes{B.Sil{}}, r9_10yyyyyyx(), B.Cut{2n, B.Frees{}, r9_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r9_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r9_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, r9_10yyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r9_10yyyyyyyyyyyyxx(), r9_10yyyyyyyyyyyyxy()}, r9_10yyyyyyyyyyyyy()}}}}}}}, T.foot(), r9_10yyyyyym(), Nil{})):
  C.cut_ok(2n, B.Passes{B.Sil{}}, r9_10yyyyyyx(), B.Cut{2n, B.Frees{}, r9_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r9_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r9_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, r9_10yyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r9_10yyyyyyyyyyyyxx(), r9_10yyyyyyyyyyyyxy()}, r9_10yyyyyyyyyyyyy()}}}}}}, T.foot(), r9_10yyyyyym(), Nil{}, r9_10yyyyyyxm(), r9_10yyyyyyym(), r9_10yyyyyyxe(), r9_10yyyyyyye(), r9_10yyyyyyx_ok(), r9_10yyyyyyy_ok())

def r9_10yyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Crosses{}, r9_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r9_10yyyyyyx(), B.Cut{2n, B.Frees{}, r9_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r9_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r9_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, r9_10yyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r9_10yyyyyyyyyyyyxx(), r9_10yyyyyyyyyyyyxy()}, r9_10yyyyyyyyyyyyy()}}}}}}}}, T.foot(), r9_10yyyyym(), Nil{})):
  C.cut_ok(2n, B.Crosses{}, r9_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r9_10yyyyyyx(), B.Cut{2n, B.Frees{}, r9_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r9_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r9_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, r9_10yyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r9_10yyyyyyyyyyyyxx(), r9_10yyyyyyyyyyyyxy()}, r9_10yyyyyyyyyyyyy()}}}}}}}, T.foot(), r9_10yyyyym(), Nil{}, r9_10yyyyyxm(), r9_10yyyyyym(), r9_10yyyyyxe(), r9_10yyyyyye(), r9_10yyyyyx_ok(), r9_10yyyyyy_ok())

def r9_10yyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Points{Game.East{}}, r9_10yyyyx(), B.Cut{2n, B.Crosses{}, r9_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r9_10yyyyyyx(), B.Cut{2n, B.Frees{}, r9_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r9_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r9_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, r9_10yyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r9_10yyyyyyyyyyyyxx(), r9_10yyyyyyyyyyyyxy()}, r9_10yyyyyyyyyyyyy()}}}}}}}}}, T.foot(), r9_10yyyym(), Nil{})):
  C.cut_ok(2n, B.Points{Game.East{}}, r9_10yyyyx(), B.Cut{2n, B.Crosses{}, r9_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r9_10yyyyyyx(), B.Cut{2n, B.Frees{}, r9_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r9_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r9_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, r9_10yyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r9_10yyyyyyyyyyyyxx(), r9_10yyyyyyyyyyyyxy()}, r9_10yyyyyyyyyyyyy()}}}}}}}}, T.foot(), r9_10yyyym(), Nil{}, r9_10yyyyxm(), r9_10yyyyym(), r9_10yyyyxe(), r9_10yyyyye(), r9_10yyyyx_ok(), r9_10yyyyy_ok())

def r9_10yyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Points{Game.West{}}, r9_10yyyx(), B.Cut{2n, B.Points{Game.East{}}, r9_10yyyyx(), B.Cut{2n, B.Crosses{}, r9_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r9_10yyyyyyx(), B.Cut{2n, B.Frees{}, r9_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r9_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r9_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, r9_10yyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r9_10yyyyyyyyyyyyxx(), r9_10yyyyyyyyyyyyxy()}, r9_10yyyyyyyyyyyyy()}}}}}}}}}}, T.foot(), r9_10yyym(), Nil{})):
  C.cut_ok(2n, B.Points{Game.West{}}, r9_10yyyx(), B.Cut{2n, B.Points{Game.East{}}, r9_10yyyyx(), B.Cut{2n, B.Crosses{}, r9_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r9_10yyyyyyx(), B.Cut{2n, B.Frees{}, r9_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r9_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r9_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, r9_10yyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r9_10yyyyyyyyyyyyxx(), r9_10yyyyyyyyyyyyxy()}, r9_10yyyyyyyyyyyyy()}}}}}}}}}, T.foot(), r9_10yyym(), Nil{}, r9_10yyyxm(), r9_10yyyym(), r9_10yyyxe(), r9_10yyyye(), r9_10yyyx_ok(), r9_10yyyy_ok())

def r9_10yy_ok() -> M.Yes(B.check(B.Cut{2n, B.Armed{Game.East{}}, r9_10yyx(), B.Cut{2n, B.Points{Game.West{}}, r9_10yyyx(), B.Cut{2n, B.Points{Game.East{}}, r9_10yyyyx(), B.Cut{2n, B.Crosses{}, r9_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r9_10yyyyyyx(), B.Cut{2n, B.Frees{}, r9_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r9_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r9_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, r9_10yyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r9_10yyyyyyyyyyyyxx(), r9_10yyyyyyyyyyyyxy()}, r9_10yyyyyyyyyyyyy()}}}}}}}}}}}, T.foot(), r9_10yym(), Nil{})):
  C.cut_ok(2n, B.Armed{Game.East{}}, r9_10yyx(), B.Cut{2n, B.Points{Game.West{}}, r9_10yyyx(), B.Cut{2n, B.Points{Game.East{}}, r9_10yyyyx(), B.Cut{2n, B.Crosses{}, r9_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r9_10yyyyyyx(), B.Cut{2n, B.Frees{}, r9_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r9_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r9_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, r9_10yyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r9_10yyyyyyyyyyyyxx(), r9_10yyyyyyyyyyyyxy()}, r9_10yyyyyyyyyyyyy()}}}}}}}}}}, T.foot(), r9_10yym(), Nil{}, r9_10yyxm(), r9_10yyym(), r9_10yyxe(), r9_10yyye(), r9_10yyx_ok(), r9_10yyy_ok())

def r9_10y_ok() -> M.Yes(B.check(B.Cut{2n, B.Armed{Game.West{}}, r9_10yx(), B.Cut{2n, B.Armed{Game.East{}}, r9_10yyx(), B.Cut{2n, B.Points{Game.West{}}, r9_10yyyx(), B.Cut{2n, B.Points{Game.East{}}, r9_10yyyyx(), B.Cut{2n, B.Crosses{}, r9_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r9_10yyyyyyx(), B.Cut{2n, B.Frees{}, r9_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r9_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r9_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, r9_10yyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r9_10yyyyyyyyyyyyxx(), r9_10yyyyyyyyyyyyxy()}, r9_10yyyyyyyyyyyyy()}}}}}}}}}}}}, T.foot(), r9_10ym(), Nil{})):
  C.cut_ok(2n, B.Armed{Game.West{}}, r9_10yx(), B.Cut{2n, B.Armed{Game.East{}}, r9_10yyx(), B.Cut{2n, B.Points{Game.West{}}, r9_10yyyx(), B.Cut{2n, B.Points{Game.East{}}, r9_10yyyyx(), B.Cut{2n, B.Crosses{}, r9_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r9_10yyyyyyx(), B.Cut{2n, B.Frees{}, r9_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r9_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r9_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, r9_10yyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r9_10yyyyyyyyyyyyxx(), r9_10yyyyyyyyyyyyxy()}, r9_10yyyyyyyyyyyyy()}}}}}}}}}}}, T.foot(), r9_10ym(), Nil{}, r9_10yxm(), r9_10yym(), r9_10yxe(), r9_10yye(), r9_10yx_ok(), r9_10yy_ok())

def r9_10_ok() -> M.Yes(B.check(B.Cut{2n, B.Aims{Game.South{}}, r9_10x(), B.Cut{2n, B.Armed{Game.West{}}, r9_10yx(), B.Cut{2n, B.Armed{Game.East{}}, r9_10yyx(), B.Cut{2n, B.Points{Game.West{}}, r9_10yyyx(), B.Cut{2n, B.Points{Game.East{}}, r9_10yyyyx(), B.Cut{2n, B.Crosses{}, r9_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r9_10yyyyyyx(), B.Cut{2n, B.Frees{}, r9_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r9_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r9_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, r9_10yyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r9_10yyyyyyyyyyyyxx(), r9_10yyyyyyyyyyyyxy()}, r9_10yyyyyyyyyyyyy()}}}}}}}}}}}}}, T.foot(), r9_10m(), Nil{})):
  C.cut_ok(2n, B.Aims{Game.South{}}, r9_10x(), B.Cut{2n, B.Armed{Game.West{}}, r9_10yx(), B.Cut{2n, B.Armed{Game.East{}}, r9_10yyx(), B.Cut{2n, B.Points{Game.West{}}, r9_10yyyx(), B.Cut{2n, B.Points{Game.East{}}, r9_10yyyyx(), B.Cut{2n, B.Crosses{}, r9_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r9_10yyyyyyx(), B.Cut{2n, B.Frees{}, r9_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r9_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r9_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, r9_10yyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r9_10yyyyyyyyyyyyxx(), r9_10yyyyyyyyyyyyxy()}, r9_10yyyyyyyyyyyyy()}}}}}}}}}}}}, T.foot(), r9_10m(), Nil{}, r9_10xm(), r9_10ym(), r9_10xe(), r9_10ye(), r9_10x_ok(), r9_10y_ok())

def r9_11m() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r9_11e() -> {r9_11m() == B.meld(T.a9(), T.b11()) : +List<B.Mask>}:
  {==}

def r9_11xm() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r9_11xe() -> {r9_11xm() == B.cut(r9_11m(), 2n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r9_11x() -> B.Tree:
  B.Cut{0n, B.Links{}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}

def r9_11x_ok() -> M.Yes(B.check(r9_11x(), T.foot(), r9_11xm(), Nil{})):
  {==}

def r9_11ym() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r9_11ye() -> {r9_11ym() == B.cut(r9_11m(), 2n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r9_11y() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Points{Game.West{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 2n}, B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, B.Cut{0n, B.Links{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Cut{4n, B.To{0n}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Starve{B.Sil{}, 2n}}, B.Starve{B.Coal{}, 0n}}}}}}}, B.Cut{2n, B.Hubs{}, B.Starve{B.Sand{}, 2n}, B.Cut{2n, B.Overs{}, B.Starve{B.Sand{}, 2n}, B.Cut{2n, B.Gates{}, B.Starve{B.Sand{}, 2n}, B.Cut{2n, B.Belts{}, B.Starve{B.Sand{}, 2n}, B.Cut{2n, B.Trays{}, B.Starve{B.Sand{}, 2n}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Cut{0n, B.Links{}, B.Starve{B.Sil{}, 0n}, B.Cut{4n, B.To{0n}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Starve{B.Sil{}, 2n}}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}}}, B.Full{}}

def r9_11y_ok() -> M.Yes(B.check(r9_11y(), T.foot(), r9_11ym(), Nil{})):
  {==}

def r9_11_ok() -> M.Yes(B.check(B.Cut{2n, B.Dead{}, r9_11x(), r9_11y()}, T.foot(), r9_11m(), Nil{})):
  C.cut_ok(2n, B.Dead{}, r9_11x(), r9_11y(), T.foot(), r9_11m(), Nil{}, r9_11xm(), r9_11ym(), r9_11xe(), r9_11ye(), r9_11x_ok(), r9_11y_ok())

def row9() -> +List<B.Tree>:
  [r9_0(), r9_1(), B.Cut{3n, B.Dead{}, r9_2x(), r9_2y()}, r9_3(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r9_4xx(), B.Cut{3n, B.Dead{}, r9_4xyx(), B.Cut{3n, B.Crosses{}, r9_4xyyx(), B.Cut{3n, B.Links{}, r9_4xyyyx(), B.Cut{3n, B.Points{Game.East{}}, r9_4xyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r9_4xyyyyyx(), r9_4xyyyyyy()}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r9_4yxx(), B.Cut{2n, B.Points{Game.East{}}, r9_4yxyx(), B.Cut{2n, B.Points{Game.North{}}, r9_4yxyyx(), B.Cut{2n, B.Points{Game.South{}}, r9_4yxyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r9_4yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r9_4yxyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_4yxyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r9_4yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r9_4yxyyyyyyyyx(), r9_4yxyyyyyyyyy()}}}}}}}}}, r9_4yy()}}, r9_5(), r9_6(), r9_7(), r9_8(), r9_9(), B.Cut{2n, B.Aims{Game.South{}}, r9_10x(), B.Cut{2n, B.Armed{Game.West{}}, r9_10yx(), B.Cut{2n, B.Armed{Game.East{}}, r9_10yyx(), B.Cut{2n, B.Points{Game.West{}}, r9_10yyyx(), B.Cut{2n, B.Points{Game.East{}}, r9_10yyyyx(), B.Cut{2n, B.Crosses{}, r9_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r9_10yyyyyyx(), B.Cut{2n, B.Frees{}, r9_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r9_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r9_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, r9_10yyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r9_10yyyyyyyyyyyyxx(), r9_10yyyyyyyyyyyyxy()}, r9_10yyyyyyyyyyyyy()}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, r9_11x(), r9_11y()}]

def row9_is() -> {[r9_0(), r9_1(), B.Cut{3n, B.Dead{}, r9_2x(), r9_2y()}, r9_3(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r9_4xx(), B.Cut{3n, B.Dead{}, r9_4xyx(), B.Cut{3n, B.Crosses{}, r9_4xyyx(), B.Cut{3n, B.Links{}, r9_4xyyyx(), B.Cut{3n, B.Points{Game.East{}}, r9_4xyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r9_4xyyyyyx(), r9_4xyyyyyy()}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r9_4yxx(), B.Cut{2n, B.Points{Game.East{}}, r9_4yxyx(), B.Cut{2n, B.Points{Game.North{}}, r9_4yxyyx(), B.Cut{2n, B.Points{Game.South{}}, r9_4yxyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r9_4yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r9_4yxyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_4yxyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r9_4yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r9_4yxyyyyyyyyx(), r9_4yxyyyyyyyyy()}}}}}}}}}, r9_4yy()}}, r9_5(), r9_6(), r9_7(), r9_8(), r9_9(), B.Cut{2n, B.Aims{Game.South{}}, r9_10x(), B.Cut{2n, B.Armed{Game.West{}}, r9_10yx(), B.Cut{2n, B.Armed{Game.East{}}, r9_10yyx(), B.Cut{2n, B.Points{Game.West{}}, r9_10yyyx(), B.Cut{2n, B.Points{Game.East{}}, r9_10yyyyx(), B.Cut{2n, B.Crosses{}, r9_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r9_10yyyyyyx(), B.Cut{2n, B.Frees{}, r9_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r9_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r9_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, r9_10yyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r9_10yyyyyyyyyyyyxx(), r9_10yyyyyyyyyyyyxy()}, r9_10yyyyyyyyyyyyy()}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, r9_11x(), r9_11y()}] == row9() : +List<B.Tree>}:
  {==}

def row9_bs() -> {[T.b0(), T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()] == T.bs() : +List<+List<B.Mask>>}:
  {==}

def row9_ok() -> M.Yes(B.row(row9(), T.foot(), T.a9(), T.bs())):
  %row9_is() : M.Yes(B.row(_, T.foot(), T.a9(), T.bs()))
  %row9_bs() : M.Yes(B.row([r9_0(), r9_1(), B.Cut{3n, B.Dead{}, r9_2x(), r9_2y()}, r9_3(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r9_4xx(), B.Cut{3n, B.Dead{}, r9_4xyx(), B.Cut{3n, B.Crosses{}, r9_4xyyx(), B.Cut{3n, B.Links{}, r9_4xyyyx(), B.Cut{3n, B.Points{Game.East{}}, r9_4xyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r9_4xyyyyyx(), r9_4xyyyyyy()}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r9_4yxx(), B.Cut{2n, B.Points{Game.East{}}, r9_4yxyx(), B.Cut{2n, B.Points{Game.North{}}, r9_4yxyyx(), B.Cut{2n, B.Points{Game.South{}}, r9_4yxyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r9_4yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r9_4yxyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_4yxyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r9_4yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r9_4yxyyyyyyyyx(), r9_4yxyyyyyyyyy()}}}}}}}}}, r9_4yy()}}, r9_5(), r9_6(), r9_7(), r9_8(), r9_9(), B.Cut{2n, B.Aims{Game.South{}}, r9_10x(), B.Cut{2n, B.Armed{Game.West{}}, r9_10yx(), B.Cut{2n, B.Armed{Game.East{}}, r9_10yyx(), B.Cut{2n, B.Points{Game.West{}}, r9_10yyyx(), B.Cut{2n, B.Points{Game.East{}}, r9_10yyyyx(), B.Cut{2n, B.Crosses{}, r9_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r9_10yyyyyyx(), B.Cut{2n, B.Frees{}, r9_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r9_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r9_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, r9_10yyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r9_10yyyyyyyyyyyyxx(), r9_10yyyyyyyyyyyyxy()}, r9_10yyyyyyyyyyyyy()}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, r9_11x(), r9_11y()}], T.foot(), T.a9(), _))
  C.row_ok(r9_0(), [r9_1(), B.Cut{3n, B.Dead{}, r9_2x(), r9_2y()}, r9_3(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r9_4xx(), B.Cut{3n, B.Dead{}, r9_4xyx(), B.Cut{3n, B.Crosses{}, r9_4xyyx(), B.Cut{3n, B.Links{}, r9_4xyyyx(), B.Cut{3n, B.Points{Game.East{}}, r9_4xyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r9_4xyyyyyx(), r9_4xyyyyyy()}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r9_4yxx(), B.Cut{2n, B.Points{Game.East{}}, r9_4yxyx(), B.Cut{2n, B.Points{Game.North{}}, r9_4yxyyx(), B.Cut{2n, B.Points{Game.South{}}, r9_4yxyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r9_4yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r9_4yxyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_4yxyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r9_4yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r9_4yxyyyyyyyyx(), r9_4yxyyyyyyyyy()}}}}}}}}}, r9_4yy()}}, r9_5(), r9_6(), r9_7(), r9_8(), r9_9(), B.Cut{2n, B.Aims{Game.South{}}, r9_10x(), B.Cut{2n, B.Armed{Game.West{}}, r9_10yx(), B.Cut{2n, B.Armed{Game.East{}}, r9_10yyx(), B.Cut{2n, B.Points{Game.West{}}, r9_10yyyx(), B.Cut{2n, B.Points{Game.East{}}, r9_10yyyyx(), B.Cut{2n, B.Crosses{}, r9_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r9_10yyyyyyx(), B.Cut{2n, B.Frees{}, r9_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r9_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r9_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, r9_10yyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r9_10yyyyyyyyyyyyxx(), r9_10yyyyyyyyyyyyxy()}, r9_10yyyyyyyyyyyyy()}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, r9_11x(), r9_11y()}], T.foot(), T.a9(), T.b0(), [T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r9_0m(), r9_0e(), r9_0_ok(), C.row_ok(r9_1(), [B.Cut{3n, B.Dead{}, r9_2x(), r9_2y()}, r9_3(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r9_4xx(), B.Cut{3n, B.Dead{}, r9_4xyx(), B.Cut{3n, B.Crosses{}, r9_4xyyx(), B.Cut{3n, B.Links{}, r9_4xyyyx(), B.Cut{3n, B.Points{Game.East{}}, r9_4xyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r9_4xyyyyyx(), r9_4xyyyyyy()}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r9_4yxx(), B.Cut{2n, B.Points{Game.East{}}, r9_4yxyx(), B.Cut{2n, B.Points{Game.North{}}, r9_4yxyyx(), B.Cut{2n, B.Points{Game.South{}}, r9_4yxyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r9_4yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r9_4yxyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_4yxyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r9_4yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r9_4yxyyyyyyyyx(), r9_4yxyyyyyyyyy()}}}}}}}}}, r9_4yy()}}, r9_5(), r9_6(), r9_7(), r9_8(), r9_9(), B.Cut{2n, B.Aims{Game.South{}}, r9_10x(), B.Cut{2n, B.Armed{Game.West{}}, r9_10yx(), B.Cut{2n, B.Armed{Game.East{}}, r9_10yyx(), B.Cut{2n, B.Points{Game.West{}}, r9_10yyyx(), B.Cut{2n, B.Points{Game.East{}}, r9_10yyyyx(), B.Cut{2n, B.Crosses{}, r9_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r9_10yyyyyyx(), B.Cut{2n, B.Frees{}, r9_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r9_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r9_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, r9_10yyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r9_10yyyyyyyyyyyyxx(), r9_10yyyyyyyyyyyyxy()}, r9_10yyyyyyyyyyyyy()}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, r9_11x(), r9_11y()}], T.foot(), T.a9(), T.b1(), [T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r9_1m(), r9_1e(), r9_1_ok(), C.row_ok(B.Cut{3n, B.Dead{}, r9_2x(), r9_2y()}, [r9_3(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r9_4xx(), B.Cut{3n, B.Dead{}, r9_4xyx(), B.Cut{3n, B.Crosses{}, r9_4xyyx(), B.Cut{3n, B.Links{}, r9_4xyyyx(), B.Cut{3n, B.Points{Game.East{}}, r9_4xyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r9_4xyyyyyx(), r9_4xyyyyyy()}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r9_4yxx(), B.Cut{2n, B.Points{Game.East{}}, r9_4yxyx(), B.Cut{2n, B.Points{Game.North{}}, r9_4yxyyx(), B.Cut{2n, B.Points{Game.South{}}, r9_4yxyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r9_4yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r9_4yxyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_4yxyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r9_4yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r9_4yxyyyyyyyyx(), r9_4yxyyyyyyyyy()}}}}}}}}}, r9_4yy()}}, r9_5(), r9_6(), r9_7(), r9_8(), r9_9(), B.Cut{2n, B.Aims{Game.South{}}, r9_10x(), B.Cut{2n, B.Armed{Game.West{}}, r9_10yx(), B.Cut{2n, B.Armed{Game.East{}}, r9_10yyx(), B.Cut{2n, B.Points{Game.West{}}, r9_10yyyx(), B.Cut{2n, B.Points{Game.East{}}, r9_10yyyyx(), B.Cut{2n, B.Crosses{}, r9_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r9_10yyyyyyx(), B.Cut{2n, B.Frees{}, r9_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r9_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r9_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, r9_10yyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r9_10yyyyyyyyyyyyxx(), r9_10yyyyyyyyyyyyxy()}, r9_10yyyyyyyyyyyyy()}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, r9_11x(), r9_11y()}], T.foot(), T.a9(), T.b2(), [T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r9_2m(), r9_2e(), r9_2_ok(), C.row_ok(r9_3(), [B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r9_4xx(), B.Cut{3n, B.Dead{}, r9_4xyx(), B.Cut{3n, B.Crosses{}, r9_4xyyx(), B.Cut{3n, B.Links{}, r9_4xyyyx(), B.Cut{3n, B.Points{Game.East{}}, r9_4xyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r9_4xyyyyyx(), r9_4xyyyyyy()}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r9_4yxx(), B.Cut{2n, B.Points{Game.East{}}, r9_4yxyx(), B.Cut{2n, B.Points{Game.North{}}, r9_4yxyyx(), B.Cut{2n, B.Points{Game.South{}}, r9_4yxyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r9_4yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r9_4yxyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_4yxyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r9_4yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r9_4yxyyyyyyyyx(), r9_4yxyyyyyyyyy()}}}}}}}}}, r9_4yy()}}, r9_5(), r9_6(), r9_7(), r9_8(), r9_9(), B.Cut{2n, B.Aims{Game.South{}}, r9_10x(), B.Cut{2n, B.Armed{Game.West{}}, r9_10yx(), B.Cut{2n, B.Armed{Game.East{}}, r9_10yyx(), B.Cut{2n, B.Points{Game.West{}}, r9_10yyyx(), B.Cut{2n, B.Points{Game.East{}}, r9_10yyyyx(), B.Cut{2n, B.Crosses{}, r9_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r9_10yyyyyyx(), B.Cut{2n, B.Frees{}, r9_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r9_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r9_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, r9_10yyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r9_10yyyyyyyyyyyyxx(), r9_10yyyyyyyyyyyyxy()}, r9_10yyyyyyyyyyyyy()}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, r9_11x(), r9_11y()}], T.foot(), T.a9(), T.b3(), [T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r9_3m(), r9_3e(), r9_3_ok(), C.row_ok(B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r9_4xx(), B.Cut{3n, B.Dead{}, r9_4xyx(), B.Cut{3n, B.Crosses{}, r9_4xyyx(), B.Cut{3n, B.Links{}, r9_4xyyyx(), B.Cut{3n, B.Points{Game.East{}}, r9_4xyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r9_4xyyyyyx(), r9_4xyyyyyy()}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r9_4yxx(), B.Cut{2n, B.Points{Game.East{}}, r9_4yxyx(), B.Cut{2n, B.Points{Game.North{}}, r9_4yxyyx(), B.Cut{2n, B.Points{Game.South{}}, r9_4yxyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r9_4yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r9_4yxyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_4yxyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r9_4yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r9_4yxyyyyyyyyx(), r9_4yxyyyyyyyyy()}}}}}}}}}, r9_4yy()}}, [r9_5(), r9_6(), r9_7(), r9_8(), r9_9(), B.Cut{2n, B.Aims{Game.South{}}, r9_10x(), B.Cut{2n, B.Armed{Game.West{}}, r9_10yx(), B.Cut{2n, B.Armed{Game.East{}}, r9_10yyx(), B.Cut{2n, B.Points{Game.West{}}, r9_10yyyx(), B.Cut{2n, B.Points{Game.East{}}, r9_10yyyyx(), B.Cut{2n, B.Crosses{}, r9_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r9_10yyyyyyx(), B.Cut{2n, B.Frees{}, r9_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r9_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r9_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, r9_10yyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r9_10yyyyyyyyyyyyxx(), r9_10yyyyyyyyyyyyxy()}, r9_10yyyyyyyyyyyyy()}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, r9_11x(), r9_11y()}], T.foot(), T.a9(), T.b4(), [T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r9_4m(), r9_4e(), r9_4_ok(), C.row_ok(r9_5(), [r9_6(), r9_7(), r9_8(), r9_9(), B.Cut{2n, B.Aims{Game.South{}}, r9_10x(), B.Cut{2n, B.Armed{Game.West{}}, r9_10yx(), B.Cut{2n, B.Armed{Game.East{}}, r9_10yyx(), B.Cut{2n, B.Points{Game.West{}}, r9_10yyyx(), B.Cut{2n, B.Points{Game.East{}}, r9_10yyyyx(), B.Cut{2n, B.Crosses{}, r9_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r9_10yyyyyyx(), B.Cut{2n, B.Frees{}, r9_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r9_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r9_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, r9_10yyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r9_10yyyyyyyyyyyyxx(), r9_10yyyyyyyyyyyyxy()}, r9_10yyyyyyyyyyyyy()}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, r9_11x(), r9_11y()}], T.foot(), T.a9(), T.b5(), [T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r9_5m(), r9_5e(), r9_5_ok(), C.row_ok(r9_6(), [r9_7(), r9_8(), r9_9(), B.Cut{2n, B.Aims{Game.South{}}, r9_10x(), B.Cut{2n, B.Armed{Game.West{}}, r9_10yx(), B.Cut{2n, B.Armed{Game.East{}}, r9_10yyx(), B.Cut{2n, B.Points{Game.West{}}, r9_10yyyx(), B.Cut{2n, B.Points{Game.East{}}, r9_10yyyyx(), B.Cut{2n, B.Crosses{}, r9_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r9_10yyyyyyx(), B.Cut{2n, B.Frees{}, r9_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r9_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r9_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, r9_10yyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r9_10yyyyyyyyyyyyxx(), r9_10yyyyyyyyyyyyxy()}, r9_10yyyyyyyyyyyyy()}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, r9_11x(), r9_11y()}], T.foot(), T.a9(), T.b6(), [T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r9_6m(), r9_6e(), r9_6_ok(), C.row_ok(r9_7(), [r9_8(), r9_9(), B.Cut{2n, B.Aims{Game.South{}}, r9_10x(), B.Cut{2n, B.Armed{Game.West{}}, r9_10yx(), B.Cut{2n, B.Armed{Game.East{}}, r9_10yyx(), B.Cut{2n, B.Points{Game.West{}}, r9_10yyyx(), B.Cut{2n, B.Points{Game.East{}}, r9_10yyyyx(), B.Cut{2n, B.Crosses{}, r9_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r9_10yyyyyyx(), B.Cut{2n, B.Frees{}, r9_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r9_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r9_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, r9_10yyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r9_10yyyyyyyyyyyyxx(), r9_10yyyyyyyyyyyyxy()}, r9_10yyyyyyyyyyyyy()}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, r9_11x(), r9_11y()}], T.foot(), T.a9(), T.b7(), [T.b8(), T.b9(), T.b10(), T.b11()], r9_7m(), r9_7e(), r9_7_ok(), C.row_ok(r9_8(), [r9_9(), B.Cut{2n, B.Aims{Game.South{}}, r9_10x(), B.Cut{2n, B.Armed{Game.West{}}, r9_10yx(), B.Cut{2n, B.Armed{Game.East{}}, r9_10yyx(), B.Cut{2n, B.Points{Game.West{}}, r9_10yyyx(), B.Cut{2n, B.Points{Game.East{}}, r9_10yyyyx(), B.Cut{2n, B.Crosses{}, r9_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r9_10yyyyyyx(), B.Cut{2n, B.Frees{}, r9_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r9_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r9_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, r9_10yyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r9_10yyyyyyyyyyyyxx(), r9_10yyyyyyyyyyyyxy()}, r9_10yyyyyyyyyyyyy()}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, r9_11x(), r9_11y()}], T.foot(), T.a9(), T.b8(), [T.b9(), T.b10(), T.b11()], r9_8m(), r9_8e(), r9_8_ok(), C.row_ok(r9_9(), [B.Cut{2n, B.Aims{Game.South{}}, r9_10x(), B.Cut{2n, B.Armed{Game.West{}}, r9_10yx(), B.Cut{2n, B.Armed{Game.East{}}, r9_10yyx(), B.Cut{2n, B.Points{Game.West{}}, r9_10yyyx(), B.Cut{2n, B.Points{Game.East{}}, r9_10yyyyx(), B.Cut{2n, B.Crosses{}, r9_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r9_10yyyyyyx(), B.Cut{2n, B.Frees{}, r9_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r9_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r9_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, r9_10yyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r9_10yyyyyyyyyyyyxx(), r9_10yyyyyyyyyyyyxy()}, r9_10yyyyyyyyyyyyy()}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, r9_11x(), r9_11y()}], T.foot(), T.a9(), T.b9(), [T.b10(), T.b11()], r9_9m(), r9_9e(), r9_9_ok(), C.row_ok(B.Cut{2n, B.Aims{Game.South{}}, r9_10x(), B.Cut{2n, B.Armed{Game.West{}}, r9_10yx(), B.Cut{2n, B.Armed{Game.East{}}, r9_10yyx(), B.Cut{2n, B.Points{Game.West{}}, r9_10yyyx(), B.Cut{2n, B.Points{Game.East{}}, r9_10yyyyx(), B.Cut{2n, B.Crosses{}, r9_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r9_10yyyyyyx(), B.Cut{2n, B.Frees{}, r9_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r9_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r9_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r9_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, r9_10yyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r9_10yyyyyyyyyyyyxx(), r9_10yyyyyyyyyyyyxy()}, r9_10yyyyyyyyyyyyy()}}}}}}}}}}}}}, [B.Cut{2n, B.Dead{}, r9_11x(), r9_11y()}], T.foot(), T.a9(), T.b10(), [T.b11()], r9_10m(), r9_10e(), r9_10_ok(), C.row_ok(B.Cut{2n, B.Dead{}, r9_11x(), r9_11y()}, [], T.foot(), T.a9(), T.b11(), [], r9_11m(), r9_11e(), r9_11_ok(), {==}))))))))))))
