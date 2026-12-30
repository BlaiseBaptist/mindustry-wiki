import Base
import ./Game.bend as Game
import ./LastBoard.bend as B
import ./LastCheck.bend as C
import ./Machine.bend as M
import ./LastTreesC.bend as T

# The trees for one drawing of four smelters: a pair of boxes each.
# Printed by explore/columns/emit.py; the kernel checks it.

def r4_0m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{4n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_0e() -> {r4_0m() == B.meld(T.a4(), T.b0()) : +List<B.Mask>}:
  {==}

def r4_0() -> B.Tree:
  B.Cut{3n, B.To{5n}, B.Cut{2n, B.Dead{}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Starve{B.Coal{}, 2n}}}, B.Full{}}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Ends{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Links{}, B.Cut{2n, B.Aims{Game.East{}}, B.Cut{2n, B.To{2n}, B.Starve{B.Coal{}, 3n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{2n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 2n}, B.Full{}}}}}, B.Starve{B.Coal{}, 3n}}, B.Starve{B.Coal{}, 3n}}}}}}}}}}

def r4_0_ok() -> M.Yes(B.check(r4_0(), T.foot(), r4_0m(), Nil{})):
  {==}

def r4_1m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_1e() -> {r4_1m() == B.meld(T.a4(), T.b1()) : +List<B.Mask>}:
  {==}

def r4_1xm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_1xe() -> {r4_1xm() == B.cut(r4_1m(), 3n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r4_1x() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Points{Game.West{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 2n}, B.Cut{5n, B.To{1n}, B.Gap{1n, Game.North{}, B.Outs{}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, B.Starve{B.Sil{}, 0n}, B.Cut{1n, B.Hubs{}, B.Starve{B.Sil{}, 0n}, B.Cut{1n, B.Overs{}, B.Starve{B.Sil{}, 0n}, B.Cut{1n, B.Gates{}, B.Starve{B.Sil{}, 0n}, B.Cut{1n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}, B.Starve{B.Sil{}, 3n}}}}}}}}}}

def r4_1x_ok() -> M.Yes(B.check(r4_1x(), T.foot(), r4_1xm(), Nil{})):
  {==}

def r4_1ym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_1ye() -> {r4_1ym() == B.cut(r4_1m(), 3n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r4_1y() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Points{Game.West{}}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 2n}, B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, B.Cut{1n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Sand{}, 0n}}}}}}}}}}}}, B.Full{}}

def r4_1y_ok() -> M.Yes(B.check(r4_1y(), T.foot(), r4_1ym(), Nil{})):
  {==}

def r4_1_ok() -> M.Yes(B.check(B.Cut{3n, B.Dead{}, r4_1x(), r4_1y()}, T.foot(), r4_1m(), Nil{})):
  C.cut_ok(3n, B.Dead{}, r4_1x(), r4_1y(), T.foot(), r4_1m(), Nil{}, r4_1xm(), r4_1ym(), r4_1xe(), r4_1ye(), r4_1x_ok(), r4_1y_ok())

def r4_2m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_2e() -> {r4_2m() == B.meld(T.a4(), T.b2()) : +List<B.Mask>}:
  {==}

def r4_2() -> B.Tree:
  B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Ends{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Links{}, B.Cut{2n, B.Aims{Game.East{}}, B.Cut{2n, B.To{2n}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Dead{}, B.Starve{B.Sil{}, 2n}, B.Full{}}}, B.Starve{B.Coal{}, 3n}}, B.Starve{B.Coal{}, 3n}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Overs{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Gates{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Unls{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Ends{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Links{}, B.Cut{2n, B.Aims{Game.East{}}, B.Cut{2n, B.To{2n}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Dead{}, B.Starve{B.Sil{}, 2n}, B.Full{}}}, B.Starve{B.Sand{}, 3n}}, B.Starve{B.Sand{}, 3n}}}}}}}}}}

def r4_2_ok() -> M.Yes(B.check(r4_2(), T.foot(), r4_2m(), Nil{})):
  {==}

def r4_3m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{5n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_3e() -> {r4_3m() == B.meld(T.a4(), T.b3()) : +List<B.Mask>}:
  {==}

def r4_3() -> B.Tree:
  B.Cut{3n, B.To{5n}, B.Cut{2n, B.Dead{}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Starve{B.Coal{}, 2n}}}, B.Full{}}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Ends{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Links{}, B.Cut{2n, B.Aims{Game.East{}}, B.Cut{2n, B.To{2n}, B.Starve{B.Coal{}, 3n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{2n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 2n}, B.Full{}}}}}, B.Starve{B.Coal{}, 3n}}, B.Starve{B.Coal{}, 3n}}}}}}}}}}

def r4_3_ok() -> M.Yes(B.check(r4_3(), T.foot(), r4_3m(), Nil{})):
  {==}

def r4_4m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4e() -> {r4_4m() == B.meld(T.a4(), T.b4()) : +List<B.Mask>}:
  {==}

def r4_4xm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4xe() -> {r4_4xm() == B.cut(r4_4m(), 3n, B.Frees{}, True{}) : +List<B.Mask>}:
  {==}

def r4_4x() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Gap{3n, Game.North{}, B.Outs{}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}]}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 3n}}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 3n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 3n}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 3n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 3n}, B.Cut{5n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 3n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 2n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 3n}}}}}}, B.Starve{B.Sand{}, 3n}}}}}}, B.Full{}}

def r4_4x_ok() -> M.Yes(B.check(r4_4x(), T.foot(), r4_4xm(), Nil{})):
  {==}

def r4_4ym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4ye() -> {r4_4ym() == B.cut(r4_4m(), 3n, B.Frees{}, False{}) : +List<B.Mask>}:
  {==}

def r4_4yxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Unl{False{}, True{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yxe() -> {r4_4yxm() == B.cut(r4_4ym(), 3n, B.Lets{B.Sand{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_4yx() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Gap{3n, Game.North{}, B.Outs{}, B.Leak{B.Sand{}, [B.At{3n, Game.East{}, 0n}]}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 2n}}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 3n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 3n}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 2n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{5n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 2n}}}}}}, B.Starve{B.Sand{}, 3n}}}}}}, B.Full{}}

def r4_4yx_ok() -> M.Yes(B.check(r4_4yx(), T.foot(), r4_4yxm(), Nil{})):
  {==}

def r4_4yym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yye() -> {r4_4yym() == B.cut(r4_4ym(), 3n, B.Lets{B.Sand{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_4yyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Unl{True{}, False{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyxe() -> {r4_4yyxm() == B.cut(r4_4yym(), 3n, B.Lets{B.Coal{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_4yyx() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Gap{3n, Game.North{}, B.Outs{}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}]}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 3n}}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 3n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 3n}, B.Cut{5n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 3n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 2n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 3n}}}}}}, B.Starve{B.Sand{}, 2n}}}}}}, B.Full{}}

def r4_4yyx_ok() -> M.Yes(B.check(r4_4yyx(), T.foot(), r4_4yyxm(), Nil{})):
  {==}

def r4_4yyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{False{}, False{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyye() -> {r4_4yyym() == B.cut(r4_4yym(), 3n, B.Lets{B.Coal{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_4yyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Tray{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyxe() -> {r4_4yyyxm() == B.cut(r4_4yyym(), 3n, B.Trays{}, True{}) : +List<B.Mask>}:
  {==}

def r4_4yyyx() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 3n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 3n}, B.Starve{B.Coal{}, 3n}}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 3n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 3n}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 3n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 3n}, B.Cut{5n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 3n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 3n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 3n}, B.Starve{B.Coal{}, 3n}}}}}}, B.Starve{B.Sand{}, 3n}}}}}, B.Full{}}

def r4_4yyyx_ok() -> M.Yes(B.check(r4_4yyyx(), T.foot(), r4_4yyyxm(), Nil{})):
  {==}

def r4_4yyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{False{}, False{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyye() -> {r4_4yyyym() == B.cut(r4_4yyym(), 3n, B.Trays{}, False{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyxe() -> {r4_4yyyyxm() == B.cut(r4_4yyyym(), 3n, B.Ends{}, True{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyx() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 3n}}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 3n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 3n}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 3n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 3n}, B.Cut{5n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 3n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 2n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 3n}}}}}}, B.Starve{B.Sand{}, 3n}}}}}, B.Full{}}

def r4_4yyyyx_ok() -> M.Yes(B.check(r4_4yyyyx(), T.foot(), r4_4yyyyxm(), Nil{})):
  {==}

def r4_4yyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{False{}, False{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyye() -> {r4_4yyyyym() == B.cut(r4_4yyyym(), 3n, B.Ends{}, False{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyxe() -> {r4_4yyyyyxm() == B.cut(r4_4yyyyym(), 3n, B.Overs{}, True{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyx() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 3n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 3n}, B.Starve{B.Coal{}, 3n}}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 3n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 3n}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 3n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 3n}, B.Cut{5n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 3n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 3n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 3n}, B.Starve{B.Coal{}, 3n}}}}}}, B.Starve{B.Sand{}, 3n}}}}}, B.Full{}}

def r4_4yyyyyx_ok() -> M.Yes(B.check(r4_4yyyyyx(), T.foot(), r4_4yyyyyxm(), Nil{})):
  {==}

def r4_4yyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{False{}, False{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyye() -> {r4_4yyyyyym() == B.cut(r4_4yyyyym(), 3n, B.Overs{}, False{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyxe() -> {r4_4yyyyyyxm() == B.cut(r4_4yyyyyym(), 3n, B.To{5n}, True{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyx() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 2n}}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 2n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{5n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 2n}}}}}}, B.Starve{B.Sand{}, 2n}}}}}, B.Full{}}

def r4_4yyyyyyx_ok() -> M.Yes(B.check(r4_4yyyyyyx(), T.foot(), r4_4yyyyyyxm(), Nil{})):
  {==}

def r4_4yyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{False{}, False{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyye() -> {r4_4yyyyyyym() == B.cut(r4_4yyyyyym(), 3n, B.To{5n}, False{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{2n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyxe() -> {r4_4yyyyyyyxm() == B.cut(r4_4yyyyyyym(), 3n, B.To{2n}, True{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyx() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 2n}}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 2n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{5n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 2n}}}}}}, B.Starve{B.Sand{}, 2n}}}}}, B.Full{}}

def r4_4yyyyyyyx_ok() -> M.Yes(B.check(r4_4yyyyyyyx(), T.foot(), r4_4yyyyyyyxm(), Nil{})):
  {==}

def r4_4yyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{False{}, False{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyye() -> {r4_4yyyyyyyym() == B.cut(r4_4yyyyyyym(), 3n, B.To{2n}, False{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyxe() -> {r4_4yyyyyyyyxm() == B.cut(r4_4yyyyyyyym(), 3n, B.To{1n}, True{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyx() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 3n}, B.Starve{B.Coal{}, 2n}}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 2n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{5n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 3n}, B.Starve{B.Coal{}, 2n}}}}}}, B.Starve{B.Sand{}, 2n}}}}}, B.Full{}}

def r4_4yyyyyyyyx_ok() -> M.Yes(B.check(r4_4yyyyyyyyx(), T.foot(), r4_4yyyyyyyyxm(), Nil{})):
  {==}

def r4_4yyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{False{}, False{}, True{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyye() -> {r4_4yyyyyyyyym() == B.cut(r4_4yyyyyyyym(), 3n, B.To{1n}, False{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyxe() -> {r4_4yyyyyyyyyxm() == B.cut(r4_4yyyyyyyyym(), 3n, B.Aims{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyx() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 2n}}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 2n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{5n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 2n}}}}}}, B.Starve{B.Sand{}, 2n}}}}}, B.Full{}}

def r4_4yyyyyyyyyx_ok() -> M.Yes(B.check(r4_4yyyyyyyyyx(), T.foot(), r4_4yyyyyyyyyxm(), Nil{})):
  {==}

def r4_4yyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{False{}, False{}, True{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyye() -> {r4_4yyyyyyyyyym() == B.cut(r4_4yyyyyyyyym(), 3n, B.Aims{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Arm{Game.South{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyyxe() -> {r4_4yyyyyyyyyyxm() == B.cut(r4_4yyyyyyyyyym(), 3n, B.Armed{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyyx() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 2n}}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 2n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{5n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 2n}}}}}}, B.Starve{B.Sand{}, 2n}}}}}, B.Full{}}

def r4_4yyyyyyyyyyx_ok() -> M.Yes(B.check(r4_4yyyyyyyyyyx(), T.foot(), r4_4yyyyyyyyyyxm(), Nil{})):
  {==}

def r4_4yyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{False{}, False{}, True{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyyye() -> {r4_4yyyyyyyyyyym() == B.cut(r4_4yyyyyyyyyym(), 3n, B.Armed{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyyyxe() -> {r4_4yyyyyyyyyyyxm() == B.cut(r4_4yyyyyyyyyyym(), 3n, B.Aims{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyyyx() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 2n}}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 2n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{5n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 2n}}}}}}, B.Starve{B.Sand{}, 2n}}}}}, B.Full{}}

def r4_4yyyyyyyyyyyx_ok() -> M.Yes(B.check(r4_4yyyyyyyyyyyx(), T.foot(), r4_4yyyyyyyyyyyxm(), Nil{})):
  {==}

def r4_4yyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{False{}, False{}, True{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyyyye() -> {r4_4yyyyyyyyyyyym() == B.cut(r4_4yyyyyyyyyyym(), 3n, B.Aims{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.North{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyyyyxe() -> {r4_4yyyyyyyyyyyyxm() == B.cut(r4_4yyyyyyyyyyyym(), 3n, B.Aims{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyyyyx() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 2n}}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 2n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{5n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 2n}}}}}}, B.Starve{B.Sand{}, 2n}}}}}, B.Full{}}

def r4_4yyyyyyyyyyyyx_ok() -> M.Yes(B.check(r4_4yyyyyyyyyyyyx(), T.foot(), r4_4yyyyyyyyyyyyxm(), Nil{})):
  {==}

def r4_4yyyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{False{}, False{}, True{}}, B.Link{3n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyyyyye() -> {r4_4yyyyyyyyyyyyym() == B.cut(r4_4yyyyyyyyyyyym(), 3n, B.Aims{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Arm{Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyyyyyxe() -> {r4_4yyyyyyyyyyyyyxm() == B.cut(r4_4yyyyyyyyyyyyym(), 3n, B.Armed{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyyyyyx() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 2n}}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 2n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{5n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 2n}}}}}}, B.Starve{B.Sand{}, 2n}}}}}, B.Full{}}

def r4_4yyyyyyyyyyyyyx_ok() -> M.Yes(B.check(r4_4yyyyyyyyyyyyyx(), T.foot(), r4_4yyyyyyyyyyyyyxm(), Nil{})):
  {==}

def r4_4yyyyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Belt{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{False{}, False{}, True{}}, B.Link{3n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyyyyyye() -> {r4_4yyyyyyyyyyyyyym() == B.cut(r4_4yyyyyyyyyyyyym(), 3n, B.Armed{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Arm{Game.North{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyyyyyyxe() -> {r4_4yyyyyyyyyyyyyyxm() == B.cut(r4_4yyyyyyyyyyyyyym(), 3n, B.Armed{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyyyyyyx() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 3n}, B.Starve{B.Coal{}, 2n}}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 2n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{5n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 3n}, B.Starve{B.Coal{}, 2n}}}}}}, B.Starve{B.Sand{}, 2n}}}}}, B.Full{}}

def r4_4yyyyyyyyyyyyyyx_ok() -> M.Yes(B.check(r4_4yyyyyyyyyyyyyyx(), T.foot(), r4_4yyyyyyyyyyyyyyxm(), Nil{})):
  {==}

def r4_4yyyyyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Belt{Game.West{}}, B.Belt{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{False{}, False{}, True{}}, B.Link{3n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyyyyyyye() -> {r4_4yyyyyyyyyyyyyyym() == B.cut(r4_4yyyyyyyyyyyyyym(), 3n, B.Armed{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Arm{Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyyyyyyyxe() -> {r4_4yyyyyyyyyyyyyyyxm() == B.cut(r4_4yyyyyyyyyyyyyyym(), 3n, B.Armed{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyyyyyyyx() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 3n}}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 3n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 3n}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 3n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 3n}, B.Cut{5n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 3n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 2n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 3n}}}}}}, B.Starve{B.Sand{}, 3n}}}}}, B.Full{}}

def r4_4yyyyyyyyyyyyyyyx_ok() -> M.Yes(B.check(r4_4yyyyyyyyyyyyyyyx(), T.foot(), r4_4yyyyyyyyyyyyyyyxm(), Nil{})):
  {==}

def r4_4yyyyyyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Belt{Game.East{}}, B.Belt{Game.North{}}, B.Belt{Game.West{}}, B.Belt{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{False{}, False{}, True{}}, B.Link{3n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyyyyyyyye() -> {r4_4yyyyyyyyyyyyyyyym() == B.cut(r4_4yyyyyyyyyyyyyyym(), 3n, B.Armed{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Belt{Game.South{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyyyyyyyyxe() -> {r4_4yyyyyyyyyyyyyyyyxm() == B.cut(r4_4yyyyyyyyyyyyyyyym(), 3n, B.Points{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyyyyyyyyx() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 2n}}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 2n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{5n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 2n}}}}}}, B.Starve{B.Sand{}, 2n}}}}}, B.Full{}}

def r4_4yyyyyyyyyyyyyyyyx_ok() -> M.Yes(B.check(r4_4yyyyyyyyyyyyyyyyx(), T.foot(), r4_4yyyyyyyyyyyyyyyyxm(), Nil{})):
  {==}

def r4_4yyyyyyyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Belt{Game.East{}}, B.Belt{Game.North{}}, B.Belt{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{False{}, False{}, True{}}, B.Link{3n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyyyyyyyyye() -> {r4_4yyyyyyyyyyyyyyyyym() == B.cut(r4_4yyyyyyyyyyyyyyyym(), 3n, B.Points{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Belt{Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyyyyyyyyyxe() -> {r4_4yyyyyyyyyyyyyyyyyxm() == B.cut(r4_4yyyyyyyyyyyyyyyyym(), 3n, B.Points{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyyyyyyyyyx() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 2n}}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 2n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{5n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 2n}}}}}}, B.Starve{B.Sand{}, 2n}}}}}, B.Full{}}

def r4_4yyyyyyyyyyyyyyyyyx_ok() -> M.Yes(B.check(r4_4yyyyyyyyyyyyyyyyyx(), T.foot(), r4_4yyyyyyyyyyyyyyyyyxm(), Nil{})):
  {==}

def r4_4yyyyyyyyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Belt{Game.East{}}, B.Belt{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{False{}, False{}, True{}}, B.Link{3n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyyyyyyyyyye() -> {r4_4yyyyyyyyyyyyyyyyyym() == B.cut(r4_4yyyyyyyyyyyyyyyyym(), 3n, B.Points{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Belt{Game.North{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyyyyyyyyyyxe() -> {r4_4yyyyyyyyyyyyyyyyyyxm() == B.cut(r4_4yyyyyyyyyyyyyyyyyym(), 3n, B.Points{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyyyyyyyyyyx() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 3n}, B.Starve{B.Coal{}, 2n}}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 2n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{5n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 3n}, B.Starve{B.Coal{}, 2n}}}}}}, B.Starve{B.Sand{}, 2n}}}}}, B.Full{}}

def r4_4yyyyyyyyyyyyyyyyyyx_ok() -> M.Yes(B.check(r4_4yyyyyyyyyyyyyyyyyyx(), T.foot(), r4_4yyyyyyyyyyyyyyyyyyxm(), Nil{})):
  {==}

def r4_4yyyyyyyyyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Belt{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{False{}, False{}, True{}}, B.Link{3n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyyyyyyyyyyye() -> {r4_4yyyyyyyyyyyyyyyyyyym() == B.cut(r4_4yyyyyyyyyyyyyyyyyym(), 3n, B.Points{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Belt{Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyyyyyyyyyyyxe() -> {r4_4yyyyyyyyyyyyyyyyyyyxm() == B.cut(r4_4yyyyyyyyyyyyyyyyyyym(), 3n, B.Belts{}, True{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyyyyyyyyyyyx() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 3n}}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 3n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 3n}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 3n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 3n}, B.Cut{5n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 3n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 2n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 3n}}}}}}, B.Starve{B.Sand{}, 3n}}}}}, B.Full{}}

def r4_4yyyyyyyyyyyyyyyyyyyx_ok() -> M.Yes(B.check(r4_4yyyyyyyyyyyyyyyyyyyx(), T.foot(), r4_4yyyyyyyyyyyyyyyyyyyxm(), Nil{})):
  {==}

def r4_4yyyyyyyyyyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{False{}, False{}, True{}}, B.Link{3n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyyyyyyyyyyyye() -> {r4_4yyyyyyyyyyyyyyyyyyyym() == B.cut(r4_4yyyyyyyyyyyyyyyyyyym(), 3n, B.Belts{}, False{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyyyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyyyyyyyyyyyyxe() -> {r4_4yyyyyyyyyyyyyyyyyyyyxm() == B.cut(r4_4yyyyyyyyyyyyyyyyyyyym(), 3n, B.Links{}, True{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyyyyyyyyyyyyx() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 2n}}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 2n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{5n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 2n}}}}}}, B.Starve{B.Sand{}, 2n}}}}}, B.Full{}}

def r4_4yyyyyyyyyyyyyyyyyyyyx_ok() -> M.Yes(B.check(r4_4yyyyyyyyyyyyyyyyyyyyx(), T.foot(), r4_4yyyyyyyyyyyyyyyyyyyyxm(), Nil{})):
  {==}

def r4_4yyyyyyyyyyyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyyyyyyyyyyyyye() -> {r4_4yyyyyyyyyyyyyyyyyyyyym() == B.cut(r4_4yyyyyyyyyyyyyyyyyyyym(), 3n, B.Links{}, False{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyyyyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyyyyyyyyyyyyyxe() -> {r4_4yyyyyyyyyyyyyyyyyyyyyxm() == B.cut(r4_4yyyyyyyyyyyyyyyyyyyyym(), 3n, B.Unls{}, True{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyyyyyyyyyyyyyx() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 3n}, B.Starve{B.Coal{}, 2n}}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 2n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{5n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 3n}, B.Starve{B.Coal{}, 2n}}}}}}, B.Starve{B.Sand{}, 2n}}}}}, B.Full{}}

def r4_4yyyyyyyyyyyyyyyyyyyyyx_ok() -> M.Yes(B.check(r4_4yyyyyyyyyyyyyyyyyyyyyx(), T.foot(), r4_4yyyyyyyyyyyyyyyyyyyyyxm(), Nil{})):
  {==}

def r4_4yyyyyyyyyyyyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyyyyyyyyyyyyyye() -> {r4_4yyyyyyyyyyyyyyyyyyyyyym() == B.cut(r4_4yyyyyyyyyyyyyyyyyyyyym(), 3n, B.Unls{}, False{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyyyyyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Cross{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyyyyyyyyyyyyyyxe() -> {r4_4yyyyyyyyyyyyyyyyyyyyyyxm() == B.cut(r4_4yyyyyyyyyyyyyyyyyyyyyym(), 3n, B.Crosses{}, True{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyyyyyyyyyyyyyyx() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 2n}}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 2n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{5n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 2n}}}}}}, B.Starve{B.Sand{}, 2n}}}}}, B.Full{}}

def r4_4yyyyyyyyyyyyyyyyyyyyyyx_ok() -> M.Yes(B.check(r4_4yyyyyyyyyyyyyyyyyyyyyyx(), T.foot(), r4_4yyyyyyyyyyyyyyyyyyyyyyxm(), Nil{})):
  {==}

def r4_4yyyyyyyyyyyyyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyyyyyyyyyyyyyyye() -> {r4_4yyyyyyyyyyyyyyyyyyyyyyym() == B.cut(r4_4yyyyyyyyyyyyyyyyyyyyyym(), 3n, B.Crosses{}, False{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyyyyyyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyyyyyyyyyyyyyyyxe() -> {r4_4yyyyyyyyyyyyyyyyyyyyyyyxm() == B.cut(r4_4yyyyyyyyyyyyyyyyyyyyyyym(), 3n, B.Hubs{}, True{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyyyyyyyyyyyyyyyx() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 3n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 3n}, B.Starve{B.Coal{}, 3n}}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 3n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 3n}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 3n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 3n}, B.Cut{5n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 3n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 3n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 3n}, B.Starve{B.Coal{}, 3n}}}}}}, B.Starve{B.Sand{}, 3n}}}}}, B.Full{}}

def r4_4yyyyyyyyyyyyyyyyyyyyyyyx_ok() -> M.Yes(B.check(r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), T.foot(), r4_4yyyyyyyyyyyyyyyyyyyyyyyxm(), Nil{})):
  {==}

def r4_4yyyyyyyyyyyyyyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyyyyyyyyyyyyyyyye() -> {r4_4yyyyyyyyyyyyyyyyyyyyyyyym() == B.cut(r4_4yyyyyyyyyyyyyyyyyyyyyyym(), 3n, B.Hubs{}, False{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyxe() -> {r4_4yyyyyyyyyyyyyyyyyyyyyyyyxm() == B.cut(r4_4yyyyyyyyyyyyyyyyyyyyyyyym(), 3n, B.Passes{B.Sil{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyx() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 3n}}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 3n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 3n}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 3n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 3n}, B.Cut{5n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 3n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 2n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 3n}}}}}}, B.Starve{B.Sand{}, 3n}}}}}, B.Full{}}

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyx_ok() -> M.Yes(B.check(r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), T.foot(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyxm(), Nil{})):
  {==}

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyye() -> {r4_4yyyyyyyyyyyyyyyyyyyyyyyyym() == B.cut(r4_4yyyyyyyyyyyyyyyyyyyyyyyym(), 3n, B.Passes{B.Sil{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyxe() -> {r4_4yyyyyyyyyyyyyyyyyyyyyyyyyxm() == B.cut(r4_4yyyyyyyyyyyyyyyyyyyyyyyyym(), 3n, B.Passes{B.Sand{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 3n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 3n}, B.Starve{B.Coal{}, 3n}}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 3n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 3n}, B.Cut{5n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 3n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 3n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 3n}, B.Starve{B.Coal{}, 3n}}}}}}, B.Starve{B.Sand{}, 2n}}}}}, B.Full{}}

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx_ok() -> M.Yes(B.check(r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), T.foot(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyxm(), Nil{})):
  {==}

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyye() -> {r4_4yyyyyyyyyyyyyyyyyyyyyyyyyym() == B.cut(r4_4yyyyyyyyyyyyyyyyyyyyyyyyym(), 3n, B.Passes{B.Sand{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Sort{True{}, False{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyxe() -> {r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyxm() == B.cut(r4_4yyyyyyyyyyyyyyyyyyyyyyyyyym(), 3n, B.Passes{B.Coal{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 3n}, B.Starve{B.Coal{}, 2n}}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 3n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 3n}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 2n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{5n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 3n}, B.Starve{B.Coal{}, 2n}}}}}}, B.Starve{B.Sand{}, 3n}}}}}, B.Full{}}

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx_ok() -> M.Yes(B.check(r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), T.foot(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyxm(), Nil{})):
  {==}

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyye() -> {r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyym() == B.cut(r4_4yyyyyyyyyyyyyyyyyyyyyyyyyym(), 3n, B.Passes{B.Coal{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxe() -> {r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxm() == B.cut(r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyym(), 3n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxxe() -> {r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxxm() == B.gap(r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxm(), 5n, Game.North{}, B.Of{B.Sand{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx() -> B.Tree:
  B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 3n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 3n}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Ends{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Links{}, B.Cut{2n, B.Aims{Game.East{}}, B.Cut{2n, B.To{2n}, B.Starve{B.Coal{}, 2n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Starve{B.Sil{}, 2n}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}}, B.Starve{B.Coal{}, 2n}}}}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Coal{}, 3n}}}}}}}}}}}

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx_ok() -> M.Yes(B.check(r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), T.foot(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxxm(), Nil{})):
  {==}

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxye() -> {r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxym() == B.gap(r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxm(), 5n, Game.North{}, B.Of{B.Sand{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyxe() -> {r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyxm() == B.gap(r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxym(), 4n, Game.South{}, B.Outs{}, True{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Starve{B.Sand{}, 2n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Sand{}, 2n}, B.Cut{2n, B.Overs{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Gates{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Unls{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Ends{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Links{}, B.Cut{2n, B.Aims{Game.East{}}, B.Cut{2n, B.To{2n}, B.Starve{B.Sand{}, 2n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 2n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{2n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Starve{B.Sand{}, 2n}}}}}, B.Starve{B.Sand{}, 2n}}, B.Starve{B.Sand{}, 3n}}}}}}}}}

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx_ok() -> M.Yes(B.check(r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), T.foot(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyxm(), Nil{})):
  {==}

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyye() -> {r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyym() == B.gap(r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxym(), 4n, Game.South{}, B.Outs{}, False{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyxe() -> {r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyxm() == B.gap(r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyym(), 5n, Game.North{}, B.Shuts{}, True{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx() -> B.Tree:
  B.Starve{B.Sil{}, 3n}

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx_ok() -> M.Yes(B.check(r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), T.foot(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyxm(), Nil{})):
  {==}

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.In{B.Coal{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyye() -> {r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyym() == B.gap(r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyym(), 5n, Game.North{}, B.Shuts{}, False{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyxe() -> {r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyxm() == B.gap(r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyym(), 5n, Game.North{}, B.Of{B.Coal{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 3n}

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx_ok() -> M.Yes(B.check(r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), T.foot(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyxm(), Nil{})):
  {==}

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyye() -> {r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyym() == B.gap(r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyym(), 5n, Game.North{}, B.Of{B.Coal{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyxe() -> {r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyxm() == B.gap(r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyym(), 4n, Game.South{}, B.Of{B.Sand{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Ends{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Links{}, B.Cut{2n, B.Aims{Game.East{}}, B.Cut{2n, B.To{2n}, B.Starve{B.Coal{}, 2n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Cut{5n, B.Hubs{}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Cut{5n, B.Overs{}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{5n, Game.North{}, 1n}]}, B.Cut{5n, B.Belts{}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Cut{5n, B.Trays{}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Cut{5n, B.Passes{B.Coal{}}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{5n, Game.North{}, 1n}]}, B.Cut{5n, B.Passes{B.Sand{}}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{5n, Game.North{}, 1n}]}, B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, B.Cut{1n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Sand{}, 0n}}}}}}}}}}}, B.Starve{B.Coal{}, 2n}}}}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Coal{}, 3n}}}}}}}}}

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx_ok() -> M.Yes(B.check(r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), T.foot(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyxm(), Nil{})):
  {==}

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyye() -> {r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyym() == B.gap(r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyym(), 4n, Game.South{}, B.Of{B.Sand{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Starve{B.Sand{}, 2n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Sand{}, 2n}, B.Cut{2n, B.Overs{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Gates{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Unls{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Ends{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Links{}, B.Cut{2n, B.Aims{Game.East{}}, B.Cut{2n, B.To{2n}, B.Starve{B.Sand{}, 2n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 2n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 2n}, B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Cut{5n, B.Hubs{}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Cut{5n, B.Overs{}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{5n, Game.North{}, 1n}]}, B.Cut{5n, B.Belts{}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Cut{5n, B.Trays{}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Cut{5n, B.Passes{B.Coal{}}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{5n, Game.North{}, 1n}]}, B.Cut{5n, B.Passes{B.Sand{}}, B.Leak{B.Sand{}, [B.At{2n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{5n, Game.North{}, 1n}]}, B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, B.Cut{1n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Sand{}, 0n}}}}}}}}}}}}, B.Starve{B.Sand{}, 2n}}}}}, B.Starve{B.Sand{}, 2n}}, B.Starve{B.Sand{}, 3n}}}}}}}}}

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy_ok() -> M.Yes(B.check(r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy(), T.foot(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyym(), Nil{})):
  {==}

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyy_ok() -> M.Yes(B.check(B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}, T.foot(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyym(), Nil{})):
  C.gap_ok(4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy(), T.foot(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyym(), Nil{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyxm(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyym(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyxe(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyye(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx_ok(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy_ok())

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyy_ok() -> M.Yes(B.check(B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}, T.foot(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyym(), Nil{})):
  C.gap_ok(5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}, T.foot(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyym(), Nil{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyxm(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyym(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyxe(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyye(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx_ok(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyy_ok())

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyy_ok() -> M.Yes(B.check(B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}, T.foot(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyym(), Nil{})):
  C.gap_ok(5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}, T.foot(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyym(), Nil{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyxm(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyym(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyxe(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyye(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx_ok(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyy_ok())

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxy_ok() -> M.Yes(B.check(B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}, T.foot(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxym(), Nil{})):
  C.gap_ok(4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}, T.foot(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxym(), Nil{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyxm(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyym(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyxe(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyye(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx_ok(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyy_ok())

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyx_ok() -> M.Yes(B.check(B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, T.foot(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxm(), Nil{})):
  C.gap_ok(5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}, T.foot(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxm(), Nil{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxxm(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxym(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxxe(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxye(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx_ok(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxy_ok())

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyye() -> {r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyym() == B.cut(r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyym(), 3n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 3n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 3n}, B.Starve{B.Coal{}, 3n}}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 3n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 3n}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 3n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 3n}, B.Cut{5n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 3n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 3n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 3n}, B.Starve{B.Coal{}, 3n}}}}}}, B.Starve{B.Sand{}, 3n}}}}}, B.Full{}}

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy_ok() -> M.Yes(B.check(r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy(), T.foot(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyym(), Nil{})):
  {==}

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}, T.foot(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyym(), Nil{})):
  C.cut_ok(3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy(), T.foot(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyym(), Nil{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxm(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyym(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxe(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyye(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyx_ok(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy_ok())

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}, T.foot(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyym(), Nil{})):
  C.cut_ok(3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}, T.foot(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyym(), Nil{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyxm(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyym(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyxe(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyye(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx_ok(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyy_ok())

def r4_4yyyyyyyyyyyyyyyyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}, T.foot(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyym(), Nil{})):
  C.cut_ok(3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}, T.foot(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyym(), Nil{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyxm(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyym(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyxe(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyye(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx_ok(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyy_ok())

def r4_4yyyyyyyyyyyyyyyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}, T.foot(), r4_4yyyyyyyyyyyyyyyyyyyyyyyym(), Nil{})):
  C.cut_ok(3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}, T.foot(), r4_4yyyyyyyyyyyyyyyyyyyyyyyym(), Nil{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyxm(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyym(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyxe(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyye(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyx_ok(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyy_ok())

def r4_4yyyyyyyyyyyyyyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}, T.foot(), r4_4yyyyyyyyyyyyyyyyyyyyyyym(), Nil{})):
  C.cut_ok(3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}, T.foot(), r4_4yyyyyyyyyyyyyyyyyyyyyyym(), Nil{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyxm(), r4_4yyyyyyyyyyyyyyyyyyyyyyyym(), r4_4yyyyyyyyyyyyyyyyyyyyyyyxe(), r4_4yyyyyyyyyyyyyyyyyyyyyyyye(), r4_4yyyyyyyyyyyyyyyyyyyyyyyx_ok(), r4_4yyyyyyyyyyyyyyyyyyyyyyyy_ok())

def r4_4yyyyyyyyyyyyyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}, T.foot(), r4_4yyyyyyyyyyyyyyyyyyyyyym(), Nil{})):
  C.cut_ok(3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}, T.foot(), r4_4yyyyyyyyyyyyyyyyyyyyyym(), Nil{}, r4_4yyyyyyyyyyyyyyyyyyyyyyxm(), r4_4yyyyyyyyyyyyyyyyyyyyyyym(), r4_4yyyyyyyyyyyyyyyyyyyyyyxe(), r4_4yyyyyyyyyyyyyyyyyyyyyyye(), r4_4yyyyyyyyyyyyyyyyyyyyyyx_ok(), r4_4yyyyyyyyyyyyyyyyyyyyyyy_ok())

def r4_4yyyyyyyyyyyyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}, T.foot(), r4_4yyyyyyyyyyyyyyyyyyyyym(), Nil{})):
  C.cut_ok(3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}, T.foot(), r4_4yyyyyyyyyyyyyyyyyyyyym(), Nil{}, r4_4yyyyyyyyyyyyyyyyyyyyyxm(), r4_4yyyyyyyyyyyyyyyyyyyyyym(), r4_4yyyyyyyyyyyyyyyyyyyyyxe(), r4_4yyyyyyyyyyyyyyyyyyyyyye(), r4_4yyyyyyyyyyyyyyyyyyyyyx_ok(), r4_4yyyyyyyyyyyyyyyyyyyyyy_ok())

def r4_4yyyyyyyyyyyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}, T.foot(), r4_4yyyyyyyyyyyyyyyyyyyym(), Nil{})):
  C.cut_ok(3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}, T.foot(), r4_4yyyyyyyyyyyyyyyyyyyym(), Nil{}, r4_4yyyyyyyyyyyyyyyyyyyyxm(), r4_4yyyyyyyyyyyyyyyyyyyyym(), r4_4yyyyyyyyyyyyyyyyyyyyxe(), r4_4yyyyyyyyyyyyyyyyyyyyye(), r4_4yyyyyyyyyyyyyyyyyyyyx_ok(), r4_4yyyyyyyyyyyyyyyyyyyyy_ok())

def r4_4yyyyyyyyyyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}}, T.foot(), r4_4yyyyyyyyyyyyyyyyyyym(), Nil{})):
  C.cut_ok(3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}, T.foot(), r4_4yyyyyyyyyyyyyyyyyyym(), Nil{}, r4_4yyyyyyyyyyyyyyyyyyyxm(), r4_4yyyyyyyyyyyyyyyyyyyym(), r4_4yyyyyyyyyyyyyyyyyyyxe(), r4_4yyyyyyyyyyyyyyyyyyyye(), r4_4yyyyyyyyyyyyyyyyyyyx_ok(), r4_4yyyyyyyyyyyyyyyyyyyy_ok())

def r4_4yyyyyyyyyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Points{Game.North{}}, r4_4yyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}, T.foot(), r4_4yyyyyyyyyyyyyyyyyym(), Nil{})):
  C.cut_ok(3n, B.Points{Game.North{}}, r4_4yyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}}, T.foot(), r4_4yyyyyyyyyyyyyyyyyym(), Nil{}, r4_4yyyyyyyyyyyyyyyyyyxm(), r4_4yyyyyyyyyyyyyyyyyyym(), r4_4yyyyyyyyyyyyyyyyyyxe(), r4_4yyyyyyyyyyyyyyyyyyye(), r4_4yyyyyyyyyyyyyyyyyyx_ok(), r4_4yyyyyyyyyyyyyyyyyyy_ok())

def r4_4yyyyyyyyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Points{Game.West{}}, r4_4yyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_4yyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}, T.foot(), r4_4yyyyyyyyyyyyyyyyym(), Nil{})):
  C.cut_ok(3n, B.Points{Game.West{}}, r4_4yyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_4yyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}, T.foot(), r4_4yyyyyyyyyyyyyyyyym(), Nil{}, r4_4yyyyyyyyyyyyyyyyyxm(), r4_4yyyyyyyyyyyyyyyyyym(), r4_4yyyyyyyyyyyyyyyyyxe(), r4_4yyyyyyyyyyyyyyyyyye(), r4_4yyyyyyyyyyyyyyyyyx_ok(), r4_4yyyyyyyyyyyyyyyyyy_ok())

def r4_4yyyyyyyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Points{Game.South{}}, r4_4yyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_4yyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_4yyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}, T.foot(), r4_4yyyyyyyyyyyyyyyym(), Nil{})):
  C.cut_ok(3n, B.Points{Game.South{}}, r4_4yyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_4yyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_4yyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}, T.foot(), r4_4yyyyyyyyyyyyyyyym(), Nil{}, r4_4yyyyyyyyyyyyyyyyxm(), r4_4yyyyyyyyyyyyyyyyym(), r4_4yyyyyyyyyyyyyyyyxe(), r4_4yyyyyyyyyyyyyyyyye(), r4_4yyyyyyyyyyyyyyyyx_ok(), r4_4yyyyyyyyyyyyyyyyy_ok())

def r4_4yyyyyyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Armed{Game.East{}}, r4_4yyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_4yyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_4yyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_4yyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}, T.foot(), r4_4yyyyyyyyyyyyyyym(), Nil{})):
  C.cut_ok(3n, B.Armed{Game.East{}}, r4_4yyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_4yyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_4yyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_4yyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}, T.foot(), r4_4yyyyyyyyyyyyyyym(), Nil{}, r4_4yyyyyyyyyyyyyyyxm(), r4_4yyyyyyyyyyyyyyyym(), r4_4yyyyyyyyyyyyyyyxe(), r4_4yyyyyyyyyyyyyyyye(), r4_4yyyyyyyyyyyyyyyx_ok(), r4_4yyyyyyyyyyyyyyyy_ok())

def r4_4yyyyyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Armed{Game.North{}}, r4_4yyyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.East{}}, r4_4yyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_4yyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_4yyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_4yyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}, T.foot(), r4_4yyyyyyyyyyyyyym(), Nil{})):
  C.cut_ok(3n, B.Armed{Game.North{}}, r4_4yyyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.East{}}, r4_4yyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_4yyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_4yyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_4yyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}, T.foot(), r4_4yyyyyyyyyyyyyym(), Nil{}, r4_4yyyyyyyyyyyyyyxm(), r4_4yyyyyyyyyyyyyyym(), r4_4yyyyyyyyyyyyyyxe(), r4_4yyyyyyyyyyyyyyye(), r4_4yyyyyyyyyyyyyyx_ok(), r4_4yyyyyyyyyyyyyyy_ok())

def r4_4yyyyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Armed{Game.West{}}, r4_4yyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.North{}}, r4_4yyyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.East{}}, r4_4yyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_4yyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_4yyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_4yyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, T.foot(), r4_4yyyyyyyyyyyyym(), Nil{})):
  C.cut_ok(3n, B.Armed{Game.West{}}, r4_4yyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.North{}}, r4_4yyyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.East{}}, r4_4yyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_4yyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_4yyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_4yyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}, T.foot(), r4_4yyyyyyyyyyyyym(), Nil{}, r4_4yyyyyyyyyyyyyxm(), r4_4yyyyyyyyyyyyyym(), r4_4yyyyyyyyyyyyyxe(), r4_4yyyyyyyyyyyyyye(), r4_4yyyyyyyyyyyyyx_ok(), r4_4yyyyyyyyyyyyyy_ok())

def r4_4yyyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Aims{Game.North{}}, r4_4yyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.West{}}, r4_4yyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.North{}}, r4_4yyyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.East{}}, r4_4yyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_4yyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_4yyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_4yyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}, T.foot(), r4_4yyyyyyyyyyyym(), Nil{})):
  C.cut_ok(3n, B.Aims{Game.North{}}, r4_4yyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.West{}}, r4_4yyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.North{}}, r4_4yyyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.East{}}, r4_4yyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_4yyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_4yyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_4yyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, T.foot(), r4_4yyyyyyyyyyyym(), Nil{}, r4_4yyyyyyyyyyyyxm(), r4_4yyyyyyyyyyyyym(), r4_4yyyyyyyyyyyyxe(), r4_4yyyyyyyyyyyyye(), r4_4yyyyyyyyyyyyx_ok(), r4_4yyyyyyyyyyyyy_ok())

def r4_4yyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Aims{Game.West{}}, r4_4yyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_4yyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.West{}}, r4_4yyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.North{}}, r4_4yyyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.East{}}, r4_4yyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_4yyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_4yyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_4yyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}, T.foot(), r4_4yyyyyyyyyyym(), Nil{})):
  C.cut_ok(3n, B.Aims{Game.West{}}, r4_4yyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_4yyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.West{}}, r4_4yyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.North{}}, r4_4yyyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.East{}}, r4_4yyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_4yyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_4yyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_4yyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}, T.foot(), r4_4yyyyyyyyyyym(), Nil{}, r4_4yyyyyyyyyyyxm(), r4_4yyyyyyyyyyyym(), r4_4yyyyyyyyyyyxe(), r4_4yyyyyyyyyyyye(), r4_4yyyyyyyyyyyx_ok(), r4_4yyyyyyyyyyyy_ok())

def r4_4yyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Armed{Game.South{}}, r4_4yyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_4yyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_4yyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.West{}}, r4_4yyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.North{}}, r4_4yyyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.East{}}, r4_4yyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_4yyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_4yyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_4yyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}, T.foot(), r4_4yyyyyyyyyym(), Nil{})):
  C.cut_ok(3n, B.Armed{Game.South{}}, r4_4yyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_4yyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_4yyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.West{}}, r4_4yyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.North{}}, r4_4yyyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.East{}}, r4_4yyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_4yyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_4yyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_4yyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}, T.foot(), r4_4yyyyyyyyyym(), Nil{}, r4_4yyyyyyyyyyxm(), r4_4yyyyyyyyyyym(), r4_4yyyyyyyyyyxe(), r4_4yyyyyyyyyyye(), r4_4yyyyyyyyyyx_ok(), r4_4yyyyyyyyyyy_ok())

def r4_4yyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Aims{Game.South{}}, r4_4yyyyyyyyyx(), B.Cut{3n, B.Armed{Game.South{}}, r4_4yyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_4yyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_4yyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.West{}}, r4_4yyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.North{}}, r4_4yyyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.East{}}, r4_4yyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_4yyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_4yyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_4yyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}}, T.foot(), r4_4yyyyyyyyym(), Nil{})):
  C.cut_ok(3n, B.Aims{Game.South{}}, r4_4yyyyyyyyyx(), B.Cut{3n, B.Armed{Game.South{}}, r4_4yyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_4yyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_4yyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.West{}}, r4_4yyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.North{}}, r4_4yyyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.East{}}, r4_4yyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_4yyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_4yyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_4yyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}, T.foot(), r4_4yyyyyyyyym(), Nil{}, r4_4yyyyyyyyyxm(), r4_4yyyyyyyyyym(), r4_4yyyyyyyyyxe(), r4_4yyyyyyyyyye(), r4_4yyyyyyyyyx_ok(), r4_4yyyyyyyyyy_ok())

def r4_4yyyyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.To{1n}, r4_4yyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_4yyyyyyyyyx(), B.Cut{3n, B.Armed{Game.South{}}, r4_4yyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_4yyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_4yyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.West{}}, r4_4yyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.North{}}, r4_4yyyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.East{}}, r4_4yyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_4yyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_4yyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_4yyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}}}, T.foot(), r4_4yyyyyyyym(), Nil{})):
  C.cut_ok(3n, B.To{1n}, r4_4yyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_4yyyyyyyyyx(), B.Cut{3n, B.Armed{Game.South{}}, r4_4yyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_4yyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_4yyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.West{}}, r4_4yyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.North{}}, r4_4yyyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.East{}}, r4_4yyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_4yyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_4yyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_4yyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}}, T.foot(), r4_4yyyyyyyym(), Nil{}, r4_4yyyyyyyyxm(), r4_4yyyyyyyyym(), r4_4yyyyyyyyxe(), r4_4yyyyyyyyye(), r4_4yyyyyyyyx_ok(), r4_4yyyyyyyyy_ok())

def r4_4yyyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.To{2n}, r4_4yyyyyyyx(), B.Cut{3n, B.To{1n}, r4_4yyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_4yyyyyyyyyx(), B.Cut{3n, B.Armed{Game.South{}}, r4_4yyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_4yyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_4yyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.West{}}, r4_4yyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.North{}}, r4_4yyyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.East{}}, r4_4yyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_4yyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_4yyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_4yyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}}}}, T.foot(), r4_4yyyyyyym(), Nil{})):
  C.cut_ok(3n, B.To{2n}, r4_4yyyyyyyx(), B.Cut{3n, B.To{1n}, r4_4yyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_4yyyyyyyyyx(), B.Cut{3n, B.Armed{Game.South{}}, r4_4yyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_4yyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_4yyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.West{}}, r4_4yyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.North{}}, r4_4yyyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.East{}}, r4_4yyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_4yyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_4yyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_4yyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}}}, T.foot(), r4_4yyyyyyym(), Nil{}, r4_4yyyyyyyxm(), r4_4yyyyyyyym(), r4_4yyyyyyyxe(), r4_4yyyyyyyye(), r4_4yyyyyyyx_ok(), r4_4yyyyyyyy_ok())

def r4_4yyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.To{5n}, r4_4yyyyyyx(), B.Cut{3n, B.To{2n}, r4_4yyyyyyyx(), B.Cut{3n, B.To{1n}, r4_4yyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_4yyyyyyyyyx(), B.Cut{3n, B.Armed{Game.South{}}, r4_4yyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_4yyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_4yyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.West{}}, r4_4yyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.North{}}, r4_4yyyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.East{}}, r4_4yyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_4yyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_4yyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_4yyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}}}}}, T.foot(), r4_4yyyyyym(), Nil{})):
  C.cut_ok(3n, B.To{5n}, r4_4yyyyyyx(), B.Cut{3n, B.To{2n}, r4_4yyyyyyyx(), B.Cut{3n, B.To{1n}, r4_4yyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_4yyyyyyyyyx(), B.Cut{3n, B.Armed{Game.South{}}, r4_4yyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_4yyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_4yyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.West{}}, r4_4yyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.North{}}, r4_4yyyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.East{}}, r4_4yyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_4yyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_4yyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_4yyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}}}}, T.foot(), r4_4yyyyyym(), Nil{}, r4_4yyyyyyxm(), r4_4yyyyyyym(), r4_4yyyyyyxe(), r4_4yyyyyyye(), r4_4yyyyyyx_ok(), r4_4yyyyyyy_ok())

def r4_4yyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Overs{}, r4_4yyyyyx(), B.Cut{3n, B.To{5n}, r4_4yyyyyyx(), B.Cut{3n, B.To{2n}, r4_4yyyyyyyx(), B.Cut{3n, B.To{1n}, r4_4yyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_4yyyyyyyyyx(), B.Cut{3n, B.Armed{Game.South{}}, r4_4yyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_4yyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_4yyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.West{}}, r4_4yyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.North{}}, r4_4yyyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.East{}}, r4_4yyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_4yyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_4yyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_4yyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}}}}}}, T.foot(), r4_4yyyyym(), Nil{})):
  C.cut_ok(3n, B.Overs{}, r4_4yyyyyx(), B.Cut{3n, B.To{5n}, r4_4yyyyyyx(), B.Cut{3n, B.To{2n}, r4_4yyyyyyyx(), B.Cut{3n, B.To{1n}, r4_4yyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_4yyyyyyyyyx(), B.Cut{3n, B.Armed{Game.South{}}, r4_4yyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_4yyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_4yyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.West{}}, r4_4yyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.North{}}, r4_4yyyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.East{}}, r4_4yyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_4yyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_4yyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_4yyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}}}}}, T.foot(), r4_4yyyyym(), Nil{}, r4_4yyyyyxm(), r4_4yyyyyym(), r4_4yyyyyxe(), r4_4yyyyyye(), r4_4yyyyyx_ok(), r4_4yyyyyy_ok())

def r4_4yyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Ends{}, r4_4yyyyx(), B.Cut{3n, B.Overs{}, r4_4yyyyyx(), B.Cut{3n, B.To{5n}, r4_4yyyyyyx(), B.Cut{3n, B.To{2n}, r4_4yyyyyyyx(), B.Cut{3n, B.To{1n}, r4_4yyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_4yyyyyyyyyx(), B.Cut{3n, B.Armed{Game.South{}}, r4_4yyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_4yyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_4yyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.West{}}, r4_4yyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.North{}}, r4_4yyyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.East{}}, r4_4yyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_4yyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_4yyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_4yyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}}}}}}}, T.foot(), r4_4yyyym(), Nil{})):
  C.cut_ok(3n, B.Ends{}, r4_4yyyyx(), B.Cut{3n, B.Overs{}, r4_4yyyyyx(), B.Cut{3n, B.To{5n}, r4_4yyyyyyx(), B.Cut{3n, B.To{2n}, r4_4yyyyyyyx(), B.Cut{3n, B.To{1n}, r4_4yyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_4yyyyyyyyyx(), B.Cut{3n, B.Armed{Game.South{}}, r4_4yyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_4yyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_4yyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.West{}}, r4_4yyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.North{}}, r4_4yyyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.East{}}, r4_4yyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_4yyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_4yyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_4yyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}}}}}}, T.foot(), r4_4yyyym(), Nil{}, r4_4yyyyxm(), r4_4yyyyym(), r4_4yyyyxe(), r4_4yyyyye(), r4_4yyyyx_ok(), r4_4yyyyy_ok())

def r4_4yyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Trays{}, r4_4yyyx(), B.Cut{3n, B.Ends{}, r4_4yyyyx(), B.Cut{3n, B.Overs{}, r4_4yyyyyx(), B.Cut{3n, B.To{5n}, r4_4yyyyyyx(), B.Cut{3n, B.To{2n}, r4_4yyyyyyyx(), B.Cut{3n, B.To{1n}, r4_4yyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_4yyyyyyyyyx(), B.Cut{3n, B.Armed{Game.South{}}, r4_4yyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_4yyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_4yyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.West{}}, r4_4yyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.North{}}, r4_4yyyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.East{}}, r4_4yyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_4yyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_4yyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_4yyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}}}}}}}}, T.foot(), r4_4yyym(), Nil{})):
  C.cut_ok(3n, B.Trays{}, r4_4yyyx(), B.Cut{3n, B.Ends{}, r4_4yyyyx(), B.Cut{3n, B.Overs{}, r4_4yyyyyx(), B.Cut{3n, B.To{5n}, r4_4yyyyyyx(), B.Cut{3n, B.To{2n}, r4_4yyyyyyyx(), B.Cut{3n, B.To{1n}, r4_4yyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_4yyyyyyyyyx(), B.Cut{3n, B.Armed{Game.South{}}, r4_4yyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_4yyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_4yyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.West{}}, r4_4yyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.North{}}, r4_4yyyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.East{}}, r4_4yyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_4yyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_4yyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_4yyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}}}}}}}, T.foot(), r4_4yyym(), Nil{}, r4_4yyyxm(), r4_4yyyym(), r4_4yyyxe(), r4_4yyyye(), r4_4yyyx_ok(), r4_4yyyy_ok())

def r4_4yy_ok() -> M.Yes(B.check(B.Cut{3n, B.Lets{B.Coal{}}, r4_4yyx(), B.Cut{3n, B.Trays{}, r4_4yyyx(), B.Cut{3n, B.Ends{}, r4_4yyyyx(), B.Cut{3n, B.Overs{}, r4_4yyyyyx(), B.Cut{3n, B.To{5n}, r4_4yyyyyyx(), B.Cut{3n, B.To{2n}, r4_4yyyyyyyx(), B.Cut{3n, B.To{1n}, r4_4yyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_4yyyyyyyyyx(), B.Cut{3n, B.Armed{Game.South{}}, r4_4yyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_4yyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_4yyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.West{}}, r4_4yyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.North{}}, r4_4yyyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.East{}}, r4_4yyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_4yyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_4yyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_4yyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}}}}}}}}}, T.foot(), r4_4yym(), Nil{})):
  C.cut_ok(3n, B.Lets{B.Coal{}}, r4_4yyx(), B.Cut{3n, B.Trays{}, r4_4yyyx(), B.Cut{3n, B.Ends{}, r4_4yyyyx(), B.Cut{3n, B.Overs{}, r4_4yyyyyx(), B.Cut{3n, B.To{5n}, r4_4yyyyyyx(), B.Cut{3n, B.To{2n}, r4_4yyyyyyyx(), B.Cut{3n, B.To{1n}, r4_4yyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_4yyyyyyyyyx(), B.Cut{3n, B.Armed{Game.South{}}, r4_4yyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_4yyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_4yyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.West{}}, r4_4yyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.North{}}, r4_4yyyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.East{}}, r4_4yyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_4yyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_4yyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_4yyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}}}}}}}}, T.foot(), r4_4yym(), Nil{}, r4_4yyxm(), r4_4yyym(), r4_4yyxe(), r4_4yyye(), r4_4yyx_ok(), r4_4yyy_ok())

def r4_4y_ok() -> M.Yes(B.check(B.Cut{3n, B.Lets{B.Sand{}}, r4_4yx(), B.Cut{3n, B.Lets{B.Coal{}}, r4_4yyx(), B.Cut{3n, B.Trays{}, r4_4yyyx(), B.Cut{3n, B.Ends{}, r4_4yyyyx(), B.Cut{3n, B.Overs{}, r4_4yyyyyx(), B.Cut{3n, B.To{5n}, r4_4yyyyyyx(), B.Cut{3n, B.To{2n}, r4_4yyyyyyyx(), B.Cut{3n, B.To{1n}, r4_4yyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_4yyyyyyyyyx(), B.Cut{3n, B.Armed{Game.South{}}, r4_4yyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_4yyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_4yyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.West{}}, r4_4yyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.North{}}, r4_4yyyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.East{}}, r4_4yyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_4yyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_4yyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_4yyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}}}}}}}}}}, T.foot(), r4_4ym(), Nil{})):
  C.cut_ok(3n, B.Lets{B.Sand{}}, r4_4yx(), B.Cut{3n, B.Lets{B.Coal{}}, r4_4yyx(), B.Cut{3n, B.Trays{}, r4_4yyyx(), B.Cut{3n, B.Ends{}, r4_4yyyyx(), B.Cut{3n, B.Overs{}, r4_4yyyyyx(), B.Cut{3n, B.To{5n}, r4_4yyyyyyx(), B.Cut{3n, B.To{2n}, r4_4yyyyyyyx(), B.Cut{3n, B.To{1n}, r4_4yyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_4yyyyyyyyyx(), B.Cut{3n, B.Armed{Game.South{}}, r4_4yyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_4yyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_4yyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.West{}}, r4_4yyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.North{}}, r4_4yyyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.East{}}, r4_4yyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_4yyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_4yyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_4yyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}}}}}}}}}, T.foot(), r4_4ym(), Nil{}, r4_4yxm(), r4_4yym(), r4_4yxe(), r4_4yye(), r4_4yx_ok(), r4_4yy_ok())

def r4_4_ok() -> M.Yes(B.check(B.Cut{3n, B.Frees{}, r4_4x(), B.Cut{3n, B.Lets{B.Sand{}}, r4_4yx(), B.Cut{3n, B.Lets{B.Coal{}}, r4_4yyx(), B.Cut{3n, B.Trays{}, r4_4yyyx(), B.Cut{3n, B.Ends{}, r4_4yyyyx(), B.Cut{3n, B.Overs{}, r4_4yyyyyx(), B.Cut{3n, B.To{5n}, r4_4yyyyyyx(), B.Cut{3n, B.To{2n}, r4_4yyyyyyyx(), B.Cut{3n, B.To{1n}, r4_4yyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_4yyyyyyyyyx(), B.Cut{3n, B.Armed{Game.South{}}, r4_4yyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_4yyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_4yyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.West{}}, r4_4yyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.North{}}, r4_4yyyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.East{}}, r4_4yyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_4yyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_4yyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_4yyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}}}}}}}}}}}, T.foot(), r4_4m(), Nil{})):
  C.cut_ok(3n, B.Frees{}, r4_4x(), B.Cut{3n, B.Lets{B.Sand{}}, r4_4yx(), B.Cut{3n, B.Lets{B.Coal{}}, r4_4yyx(), B.Cut{3n, B.Trays{}, r4_4yyyx(), B.Cut{3n, B.Ends{}, r4_4yyyyx(), B.Cut{3n, B.Overs{}, r4_4yyyyyx(), B.Cut{3n, B.To{5n}, r4_4yyyyyyx(), B.Cut{3n, B.To{2n}, r4_4yyyyyyyx(), B.Cut{3n, B.To{1n}, r4_4yyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_4yyyyyyyyyx(), B.Cut{3n, B.Armed{Game.South{}}, r4_4yyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_4yyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_4yyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.West{}}, r4_4yyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.North{}}, r4_4yyyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.East{}}, r4_4yyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_4yyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_4yyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_4yyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}}}}}}}}}}, T.foot(), r4_4m(), Nil{}, r4_4xm(), r4_4ym(), r4_4xe(), r4_4ye(), r4_4x_ok(), r4_4y_ok())

def r4_5m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_5e() -> {r4_5m() == B.meld(T.a4(), T.b5()) : +List<B.Mask>}:
  {==}

def r4_5xm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_5xe() -> {r4_5xm() == B.cut(r4_5m(), 3n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r4_5xxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_5xxe() -> {r4_5xxm() == B.cut(r4_5xm(), 2n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r4_5xx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r4_5xx_ok() -> M.Yes(B.check(r4_5xx(), T.foot(), r4_5xxm(), Nil{})):
  {==}

def r4_5xym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_5xye() -> {r4_5xym() == B.cut(r4_5xm(), 2n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r4_5xyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_5xyxe() -> {r4_5xyxm() == B.cut(r4_5xym(), 2n, B.Crosses{}, True{}) : +List<B.Mask>}:
  {==}

def r4_5xyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r4_5xyx_ok() -> M.Yes(B.check(r4_5xyx(), T.foot(), r4_5xyxm(), Nil{})):
  {==}

def r4_5xyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_5xyye() -> {r4_5xyym() == B.cut(r4_5xym(), 2n, B.Crosses{}, False{}) : +List<B.Mask>}:
  {==}

def r4_5xyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_5xyyxe() -> {r4_5xyyxm() == B.cut(r4_5xyym(), 2n, B.Links{}, True{}) : +List<B.Mask>}:
  {==}

def r4_5xyyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r4_5xyyx_ok() -> M.Yes(B.check(r4_5xyyx(), T.foot(), r4_5xyyxm(), Nil{})):
  {==}

def r4_5xyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_5xyyye() -> {r4_5xyyym() == B.cut(r4_5xyym(), 2n, B.Links{}, False{}) : +List<B.Mask>}:
  {==}

def r4_5xyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Belt{Game.North{}}, B.Arm{Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_5xyyyxe() -> {r4_5xyyyxm() == B.cut(r4_5xyyym(), 2n, B.Points{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_5xyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r4_5xyyyx_ok() -> M.Yes(B.check(r4_5xyyyx(), T.foot(), r4_5xyyyxm(), Nil{})):
  {==}

def r4_5xyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_5xyyyye() -> {r4_5xyyyym() == B.cut(r4_5xyyym(), 2n, B.Points{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_5xyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Belt{Game.West{}}, B.Arm{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_5xyyyyxe() -> {r4_5xyyyyxm() == B.cut(r4_5xyyyym(), 2n, B.Points{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_5xyyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r4_5xyyyyx_ok() -> M.Yes(B.check(r4_5xyyyyx(), T.foot(), r4_5xyyyyxm(), Nil{})):
  {==}

def r4_5xyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_5xyyyyye() -> {r4_5xyyyyym() == B.cut(r4_5xyyyym(), 2n, B.Points{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_5xyyyyy() -> B.Tree:
  B.Cut{2n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 2n}, B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Unls{}, B.Cut{2n, B.Lets{B.Coal{}}, B.Cut{2n, B.Lets{B.Sand{}}, B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, B.Cut{1n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Sand{}, 0n}}}}}, B.Starve{B.Sand{}, 2n}}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Coal{}, 2n}}}}}, B.Cut{2n, B.Hubs{}, B.Starve{B.Sand{}, 2n}, B.Cut{2n, B.Overs{}, B.Starve{B.Sand{}, 2n}, B.Cut{2n, B.Gates{}, B.Starve{B.Sand{}, 2n}, B.Cut{2n, B.Unls{}, B.Cut{2n, B.Lets{B.Coal{}}, B.Cut{2n, B.Lets{B.Sand{}}, B.Gap{2n, Game.South{}, B.Outs{}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}]}, B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, B.Cut{1n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Sand{}, 0n}}}}}}, B.Starve{B.Sand{}, 2n}}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Sand{}, 2n}}}}}}}}}

def r4_5xyyyyy_ok() -> M.Yes(B.check(r4_5xyyyyy(), T.foot(), r4_5xyyyyym(), Nil{})):
  {==}

def r4_5xyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Points{Game.West{}}, r4_5xyyyyx(), r4_5xyyyyy()}, T.foot(), r4_5xyyyym(), Nil{})):
  C.cut_ok(2n, B.Points{Game.West{}}, r4_5xyyyyx(), r4_5xyyyyy(), T.foot(), r4_5xyyyym(), Nil{}, r4_5xyyyyxm(), r4_5xyyyyym(), r4_5xyyyyxe(), r4_5xyyyyye(), r4_5xyyyyx_ok(), r4_5xyyyyy_ok())

def r4_5xyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Points{Game.North{}}, r4_5xyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_5xyyyyx(), r4_5xyyyyy()}}, T.foot(), r4_5xyyym(), Nil{})):
  C.cut_ok(2n, B.Points{Game.North{}}, r4_5xyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_5xyyyyx(), r4_5xyyyyy()}, T.foot(), r4_5xyyym(), Nil{}, r4_5xyyyxm(), r4_5xyyyym(), r4_5xyyyxe(), r4_5xyyyye(), r4_5xyyyx_ok(), r4_5xyyyy_ok())

def r4_5xyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Links{}, r4_5xyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_5xyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_5xyyyyx(), r4_5xyyyyy()}}}, T.foot(), r4_5xyym(), Nil{})):
  C.cut_ok(2n, B.Links{}, r4_5xyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_5xyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_5xyyyyx(), r4_5xyyyyy()}}, T.foot(), r4_5xyym(), Nil{}, r4_5xyyxm(), r4_5xyyym(), r4_5xyyxe(), r4_5xyyye(), r4_5xyyx_ok(), r4_5xyyy_ok())

def r4_5xy_ok() -> M.Yes(B.check(B.Cut{2n, B.Crosses{}, r4_5xyx(), B.Cut{2n, B.Links{}, r4_5xyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_5xyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_5xyyyyx(), r4_5xyyyyy()}}}}, T.foot(), r4_5xym(), Nil{})):
  C.cut_ok(2n, B.Crosses{}, r4_5xyx(), B.Cut{2n, B.Links{}, r4_5xyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_5xyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_5xyyyyx(), r4_5xyyyyy()}}}, T.foot(), r4_5xym(), Nil{}, r4_5xyxm(), r4_5xyym(), r4_5xyxe(), r4_5xyye(), r4_5xyx_ok(), r4_5xyy_ok())

def r4_5x_ok() -> M.Yes(B.check(B.Cut{2n, B.Dead{}, r4_5xx(), B.Cut{2n, B.Crosses{}, r4_5xyx(), B.Cut{2n, B.Links{}, r4_5xyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_5xyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_5xyyyyx(), r4_5xyyyyy()}}}}}, T.foot(), r4_5xm(), Nil{})):
  C.cut_ok(2n, B.Dead{}, r4_5xx(), B.Cut{2n, B.Crosses{}, r4_5xyx(), B.Cut{2n, B.Links{}, r4_5xyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_5xyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_5xyyyyx(), r4_5xyyyyy()}}}}, T.foot(), r4_5xm(), Nil{}, r4_5xxm(), r4_5xym(), r4_5xxe(), r4_5xye(), r4_5xx_ok(), r4_5xy_ok())

def r4_5ym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_5ye() -> {r4_5ym() == B.cut(r4_5m(), 3n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r4_5yxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_5yxe() -> {r4_5yxm() == B.cut(r4_5ym(), 2n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r4_5yxxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Cross{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_5yxxe() -> {r4_5yxxm() == B.cut(r4_5yxm(), 3n, B.Crosses{}, True{}) : +List<B.Mask>}:
  {==}

def r4_5yxx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r4_5yxx_ok() -> M.Yes(B.check(r4_5yxx(), T.foot(), r4_5yxxm(), Nil{})):
  {==}

def r4_5yxym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_5yxye() -> {r4_5yxym() == B.cut(r4_5yxm(), 3n, B.Crosses{}, False{}) : +List<B.Mask>}:
  {==}

def r4_5yxyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_5yxyxe() -> {r4_5yxyxm() == B.cut(r4_5yxym(), 3n, B.Links{}, True{}) : +List<B.Mask>}:
  {==}

def r4_5yxyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r4_5yxyx_ok() -> M.Yes(B.check(r4_5yxyx(), T.foot(), r4_5yxyxm(), Nil{})):
  {==}

def r4_5yxyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_5yxyye() -> {r4_5yxyym() == B.cut(r4_5yxym(), 3n, B.Links{}, False{}) : +List<B.Mask>}:
  {==}

def r4_5yxyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Belt{Game.North{}}, B.Arm{Game.North{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_5yxyyxe() -> {r4_5yxyyxm() == B.cut(r4_5yxyym(), 3n, B.Points{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_5yxyyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r4_5yxyyx_ok() -> M.Yes(B.check(r4_5yxyyx(), T.foot(), r4_5yxyyxm(), Nil{})):
  {==}

def r4_5yxyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_5yxyyye() -> {r4_5yxyyym() == B.cut(r4_5yxyym(), 3n, B.Points{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_5yxyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Belt{Game.West{}}, B.Arm{Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_5yxyyyxe() -> {r4_5yxyyyxm() == B.cut(r4_5yxyyym(), 3n, B.Points{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_5yxyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r4_5yxyyyx_ok() -> M.Yes(B.check(r4_5yxyyyx(), T.foot(), r4_5yxyyyxm(), Nil{})):
  {==}

def r4_5yxyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_5yxyyyye() -> {r4_5yxyyyym() == B.cut(r4_5yxyyym(), 3n, B.Points{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_5yxyyyy() -> B.Tree:
  B.Cut{3n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 2n}, B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Unls{}, B.Cut{3n, B.Lets{B.Coal{}}, B.Cut{3n, B.Lets{B.Sand{}}, B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, B.Cut{1n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Sand{}, 0n}}}}}, B.Starve{B.Sand{}, 2n}}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Coal{}, 2n}}}}}, B.Cut{3n, B.Hubs{}, B.Starve{B.Sand{}, 2n}, B.Cut{3n, B.Overs{}, B.Starve{B.Sand{}, 2n}, B.Cut{3n, B.Gates{}, B.Starve{B.Sand{}, 2n}, B.Cut{3n, B.Unls{}, B.Cut{3n, B.Lets{B.Coal{}}, B.Cut{3n, B.Lets{B.Sand{}}, B.Gap{3n, Game.North{}, B.Outs{}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}]}, B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, B.Cut{1n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Sand{}, 0n}}}}}}, B.Starve{B.Sand{}, 2n}}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Sand{}, 2n}}}}}}}}}

def r4_5yxyyyy_ok() -> M.Yes(B.check(r4_5yxyyyy(), T.foot(), r4_5yxyyyym(), Nil{})):
  {==}

def r4_5yxyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Points{Game.West{}}, r4_5yxyyyx(), r4_5yxyyyy()}, T.foot(), r4_5yxyyym(), Nil{})):
  C.cut_ok(3n, B.Points{Game.West{}}, r4_5yxyyyx(), r4_5yxyyyy(), T.foot(), r4_5yxyyym(), Nil{}, r4_5yxyyyxm(), r4_5yxyyyym(), r4_5yxyyyxe(), r4_5yxyyyye(), r4_5yxyyyx_ok(), r4_5yxyyyy_ok())

def r4_5yxyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Points{Game.North{}}, r4_5yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_5yxyyyx(), r4_5yxyyyy()}}, T.foot(), r4_5yxyym(), Nil{})):
  C.cut_ok(3n, B.Points{Game.North{}}, r4_5yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_5yxyyyx(), r4_5yxyyyy()}, T.foot(), r4_5yxyym(), Nil{}, r4_5yxyyxm(), r4_5yxyyym(), r4_5yxyyxe(), r4_5yxyyye(), r4_5yxyyx_ok(), r4_5yxyyy_ok())

def r4_5yxy_ok() -> M.Yes(B.check(B.Cut{3n, B.Links{}, r4_5yxyx(), B.Cut{3n, B.Points{Game.North{}}, r4_5yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_5yxyyyx(), r4_5yxyyyy()}}}, T.foot(), r4_5yxym(), Nil{})):
  C.cut_ok(3n, B.Links{}, r4_5yxyx(), B.Cut{3n, B.Points{Game.North{}}, r4_5yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_5yxyyyx(), r4_5yxyyyy()}}, T.foot(), r4_5yxym(), Nil{}, r4_5yxyxm(), r4_5yxyym(), r4_5yxyxe(), r4_5yxyye(), r4_5yxyx_ok(), r4_5yxyy_ok())

def r4_5yx_ok() -> M.Yes(B.check(B.Cut{3n, B.Crosses{}, r4_5yxx(), B.Cut{3n, B.Links{}, r4_5yxyx(), B.Cut{3n, B.Points{Game.North{}}, r4_5yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_5yxyyyx(), r4_5yxyyyy()}}}}, T.foot(), r4_5yxm(), Nil{})):
  C.cut_ok(3n, B.Crosses{}, r4_5yxx(), B.Cut{3n, B.Links{}, r4_5yxyx(), B.Cut{3n, B.Points{Game.North{}}, r4_5yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_5yxyyyx(), r4_5yxyyyy()}}}, T.foot(), r4_5yxm(), Nil{}, r4_5yxxm(), r4_5yxym(), r4_5yxxe(), r4_5yxye(), r4_5yxx_ok(), r4_5yxy_ok())

def r4_5yym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_5yye() -> {r4_5yym() == B.cut(r4_5ym(), 2n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r4_5yy() -> B.Tree:
  B.Full{}

def r4_5yy_ok() -> M.Yes(B.check(r4_5yy(), T.foot(), r4_5yym(), Nil{})):
  {==}

def r4_5y_ok() -> M.Yes(B.check(B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r4_5yxx(), B.Cut{3n, B.Links{}, r4_5yxyx(), B.Cut{3n, B.Points{Game.North{}}, r4_5yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_5yxyyyx(), r4_5yxyyyy()}}}}, r4_5yy()}, T.foot(), r4_5ym(), Nil{})):
  C.cut_ok(2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r4_5yxx(), B.Cut{3n, B.Links{}, r4_5yxyx(), B.Cut{3n, B.Points{Game.North{}}, r4_5yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_5yxyyyx(), r4_5yxyyyy()}}}}, r4_5yy(), T.foot(), r4_5ym(), Nil{}, r4_5yxm(), r4_5yym(), r4_5yxe(), r4_5yye(), r4_5yx_ok(), r4_5yy_ok())

def r4_5_ok() -> M.Yes(B.check(B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r4_5xx(), B.Cut{2n, B.Crosses{}, r4_5xyx(), B.Cut{2n, B.Links{}, r4_5xyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_5xyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_5xyyyyx(), r4_5xyyyyy()}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r4_5yxx(), B.Cut{3n, B.Links{}, r4_5yxyx(), B.Cut{3n, B.Points{Game.North{}}, r4_5yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_5yxyyyx(), r4_5yxyyyy()}}}}, r4_5yy()}}, T.foot(), r4_5m(), Nil{})):
  C.cut_ok(3n, B.Dead{}, B.Cut{2n, B.Dead{}, r4_5xx(), B.Cut{2n, B.Crosses{}, r4_5xyx(), B.Cut{2n, B.Links{}, r4_5xyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_5xyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_5xyyyyx(), r4_5xyyyyy()}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r4_5yxx(), B.Cut{3n, B.Links{}, r4_5yxyx(), B.Cut{3n, B.Points{Game.North{}}, r4_5yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_5yxyyyx(), r4_5yxyyyy()}}}}, r4_5yy()}, T.foot(), r4_5m(), Nil{}, r4_5xm(), r4_5ym(), r4_5xe(), r4_5ye(), r4_5x_ok(), r4_5y_ok())

def r4_6m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_6e() -> {r4_6m() == B.meld(T.a4(), T.b6()) : +List<B.Mask>}:
  {==}

def r4_6() -> B.Tree:
  B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Links{}, B.Cut{3n, B.Aims{Game.East{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Coal{}, 3n}}}}}}}}, B.Full{}}}, B.Cut{3n, B.Dead{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Hubs{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Sand{}, 2n}, B.Cut{3n, B.Overs{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Gates{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Unls{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Links{}, B.Cut{3n, B.Aims{Game.East{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Sand{}, 2n}}, B.Starve{B.Sand{}, 3n}}}}}}}}, B.Full{}}}}

def r4_6_ok() -> M.Yes(B.check(r4_6(), T.foot(), r4_6m(), Nil{})):
  {==}

def r4_7m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_7e() -> {r4_7m() == B.meld(T.a4(), T.b7()) : +List<B.Mask>}:
  {==}

def r4_7() -> B.Tree:
  B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Links{}, B.Cut{3n, B.Aims{Game.East{}}, B.Cut{3n, B.To{3n}, B.Starve{B.Coal{}, 2n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Starve{B.Coal{}, 2n}}}}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Coal{}, 3n}}}}}}}}, B.Full{}}}, B.Cut{3n, B.Dead{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Hubs{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Sand{}, 2n}, B.Cut{3n, B.Overs{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Gates{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Unls{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Links{}, B.Cut{3n, B.Aims{Game.East{}}, B.Cut{3n, B.To{3n}, B.Starve{B.Sand{}, 2n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Sand{}, 2n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{3n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Starve{B.Sand{}, 2n}}}}}, B.Starve{B.Sand{}, 2n}}, B.Starve{B.Sand{}, 3n}}}}}}}}, B.Full{}}}}

def r4_7_ok() -> M.Yes(B.check(r4_7(), T.foot(), r4_7m(), Nil{})):
  {==}

def r4_8m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8e() -> {r4_8m() == B.meld(T.a4(), T.b8()) : +List<B.Mask>}:
  {==}

def r4_8xm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8xe() -> {r4_8xm() == B.cut(r4_8m(), 3n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r4_8xxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8xxe() -> {r4_8xxm() == B.cut(r4_8xm(), 2n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r4_8xx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r4_8xx_ok() -> M.Yes(B.check(r4_8xx(), T.foot(), r4_8xxm(), Nil{})):
  {==}

def r4_8xym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8xye() -> {r4_8xym() == B.cut(r4_8xm(), 2n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r4_8xyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8xyxe() -> {r4_8xyxm() == B.cut(r4_8xym(), 2n, B.Crosses{}, True{}) : +List<B.Mask>}:
  {==}

def r4_8xyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r4_8xyx_ok() -> M.Yes(B.check(r4_8xyx(), T.foot(), r4_8xyxm(), Nil{})):
  {==}

def r4_8xyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8xyye() -> {r4_8xyym() == B.cut(r4_8xym(), 2n, B.Crosses{}, False{}) : +List<B.Mask>}:
  {==}

def r4_8xyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8xyyxe() -> {r4_8xyyxm() == B.cut(r4_8xyym(), 2n, B.Links{}, True{}) : +List<B.Mask>}:
  {==}

def r4_8xyyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r4_8xyyx_ok() -> M.Yes(B.check(r4_8xyyx(), T.foot(), r4_8xyyxm(), Nil{})):
  {==}

def r4_8xyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8xyyye() -> {r4_8xyyym() == B.cut(r4_8xyym(), 2n, B.Links{}, False{}) : +List<B.Mask>}:
  {==}

def r4_8xyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Belt{Game.North{}}, B.Arm{Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8xyyyxe() -> {r4_8xyyyxm() == B.cut(r4_8xyyym(), 2n, B.Points{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_8xyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r4_8xyyyx_ok() -> M.Yes(B.check(r4_8xyyyx(), T.foot(), r4_8xyyyxm(), Nil{})):
  {==}

def r4_8xyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8xyyyye() -> {r4_8xyyyym() == B.cut(r4_8xyyym(), 2n, B.Points{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_8xyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Belt{Game.West{}}, B.Arm{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8xyyyyxe() -> {r4_8xyyyyxm() == B.cut(r4_8xyyyym(), 2n, B.Points{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_8xyyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r4_8xyyyyx_ok() -> M.Yes(B.check(r4_8xyyyyx(), T.foot(), r4_8xyyyyxm(), Nil{})):
  {==}

def r4_8xyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8xyyyyye() -> {r4_8xyyyyym() == B.cut(r4_8xyyyym(), 2n, B.Points{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_8xyyyyy() -> B.Tree:
  B.Cut{2n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 2n}, B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Unls{}, B.Cut{2n, B.Lets{B.Coal{}}, B.Cut{2n, B.Lets{B.Sand{}}, B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, B.Cut{1n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Sand{}, 0n}}}}}, B.Starve{B.Sand{}, 2n}}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Coal{}, 2n}}}}}, B.Cut{2n, B.Hubs{}, B.Starve{B.Sand{}, 2n}, B.Cut{2n, B.Overs{}, B.Starve{B.Sand{}, 2n}, B.Cut{2n, B.Gates{}, B.Starve{B.Sand{}, 2n}, B.Cut{2n, B.Unls{}, B.Cut{2n, B.Lets{B.Coal{}}, B.Cut{2n, B.Lets{B.Sand{}}, B.Gap{2n, Game.South{}, B.Outs{}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}]}, B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, B.Cut{1n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Sand{}, 0n}}}}}}, B.Starve{B.Sand{}, 2n}}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Sand{}, 2n}}}}}}}}}

def r4_8xyyyyy_ok() -> M.Yes(B.check(r4_8xyyyyy(), T.foot(), r4_8xyyyyym(), Nil{})):
  {==}

def r4_8xyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Points{Game.West{}}, r4_8xyyyyx(), r4_8xyyyyy()}, T.foot(), r4_8xyyyym(), Nil{})):
  C.cut_ok(2n, B.Points{Game.West{}}, r4_8xyyyyx(), r4_8xyyyyy(), T.foot(), r4_8xyyyym(), Nil{}, r4_8xyyyyxm(), r4_8xyyyyym(), r4_8xyyyyxe(), r4_8xyyyyye(), r4_8xyyyyx_ok(), r4_8xyyyyy_ok())

def r4_8xyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Points{Game.North{}}, r4_8xyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_8xyyyyx(), r4_8xyyyyy()}}, T.foot(), r4_8xyyym(), Nil{})):
  C.cut_ok(2n, B.Points{Game.North{}}, r4_8xyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_8xyyyyx(), r4_8xyyyyy()}, T.foot(), r4_8xyyym(), Nil{}, r4_8xyyyxm(), r4_8xyyyym(), r4_8xyyyxe(), r4_8xyyyye(), r4_8xyyyx_ok(), r4_8xyyyy_ok())

def r4_8xyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Links{}, r4_8xyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_8xyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_8xyyyyx(), r4_8xyyyyy()}}}, T.foot(), r4_8xyym(), Nil{})):
  C.cut_ok(2n, B.Links{}, r4_8xyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_8xyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_8xyyyyx(), r4_8xyyyyy()}}, T.foot(), r4_8xyym(), Nil{}, r4_8xyyxm(), r4_8xyyym(), r4_8xyyxe(), r4_8xyyye(), r4_8xyyx_ok(), r4_8xyyy_ok())

def r4_8xy_ok() -> M.Yes(B.check(B.Cut{2n, B.Crosses{}, r4_8xyx(), B.Cut{2n, B.Links{}, r4_8xyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_8xyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_8xyyyyx(), r4_8xyyyyy()}}}}, T.foot(), r4_8xym(), Nil{})):
  C.cut_ok(2n, B.Crosses{}, r4_8xyx(), B.Cut{2n, B.Links{}, r4_8xyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_8xyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_8xyyyyx(), r4_8xyyyyy()}}}, T.foot(), r4_8xym(), Nil{}, r4_8xyxm(), r4_8xyym(), r4_8xyxe(), r4_8xyye(), r4_8xyx_ok(), r4_8xyy_ok())

def r4_8x_ok() -> M.Yes(B.check(B.Cut{2n, B.Dead{}, r4_8xx(), B.Cut{2n, B.Crosses{}, r4_8xyx(), B.Cut{2n, B.Links{}, r4_8xyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_8xyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_8xyyyyx(), r4_8xyyyyy()}}}}}, T.foot(), r4_8xm(), Nil{})):
  C.cut_ok(2n, B.Dead{}, r4_8xx(), B.Cut{2n, B.Crosses{}, r4_8xyx(), B.Cut{2n, B.Links{}, r4_8xyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_8xyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_8xyyyyx(), r4_8xyyyyy()}}}}, T.foot(), r4_8xm(), Nil{}, r4_8xxm(), r4_8xym(), r4_8xxe(), r4_8xye(), r4_8xx_ok(), r4_8xy_ok())

def r4_8ym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8ye() -> {r4_8ym() == B.cut(r4_8m(), 3n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r4_8yxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8yxe() -> {r4_8yxm() == B.cut(r4_8ym(), 2n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r4_8yxxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Cross{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8yxxe() -> {r4_8yxxm() == B.cut(r4_8yxm(), 3n, B.Crosses{}, True{}) : +List<B.Mask>}:
  {==}

def r4_8yxx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r4_8yxx_ok() -> M.Yes(B.check(r4_8yxx(), T.foot(), r4_8yxxm(), Nil{})):
  {==}

def r4_8yxym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8yxye() -> {r4_8yxym() == B.cut(r4_8yxm(), 3n, B.Crosses{}, False{}) : +List<B.Mask>}:
  {==}

def r4_8yxyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8yxyxe() -> {r4_8yxyxm() == B.cut(r4_8yxym(), 3n, B.Links{}, True{}) : +List<B.Mask>}:
  {==}

def r4_8yxyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r4_8yxyx_ok() -> M.Yes(B.check(r4_8yxyx(), T.foot(), r4_8yxyxm(), Nil{})):
  {==}

def r4_8yxyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8yxyye() -> {r4_8yxyym() == B.cut(r4_8yxym(), 3n, B.Links{}, False{}) : +List<B.Mask>}:
  {==}

def r4_8yxyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Belt{Game.North{}}, B.Arm{Game.North{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8yxyyxe() -> {r4_8yxyyxm() == B.cut(r4_8yxyym(), 3n, B.Points{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_8yxyyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r4_8yxyyx_ok() -> M.Yes(B.check(r4_8yxyyx(), T.foot(), r4_8yxyyxm(), Nil{})):
  {==}

def r4_8yxyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8yxyyye() -> {r4_8yxyyym() == B.cut(r4_8yxyym(), 3n, B.Points{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_8yxyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Belt{Game.West{}}, B.Arm{Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8yxyyyxe() -> {r4_8yxyyyxm() == B.cut(r4_8yxyyym(), 3n, B.Points{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_8yxyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r4_8yxyyyx_ok() -> M.Yes(B.check(r4_8yxyyyx(), T.foot(), r4_8yxyyyxm(), Nil{})):
  {==}

def r4_8yxyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8yxyyyye() -> {r4_8yxyyyym() == B.cut(r4_8yxyyym(), 3n, B.Points{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_8yxyyyy() -> B.Tree:
  B.Cut{3n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 2n}, B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Unls{}, B.Cut{3n, B.Lets{B.Coal{}}, B.Cut{3n, B.Lets{B.Sand{}}, B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, B.Cut{1n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Sand{}, 0n}}}}}, B.Starve{B.Sand{}, 2n}}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Coal{}, 2n}}}}}, B.Cut{3n, B.Hubs{}, B.Starve{B.Sand{}, 2n}, B.Cut{3n, B.Overs{}, B.Starve{B.Sand{}, 2n}, B.Cut{3n, B.Gates{}, B.Starve{B.Sand{}, 2n}, B.Cut{3n, B.Unls{}, B.Cut{3n, B.Lets{B.Coal{}}, B.Cut{3n, B.Lets{B.Sand{}}, B.Gap{3n, Game.North{}, B.Outs{}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}]}, B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, B.Cut{1n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Sand{}, 0n}}}}}}, B.Starve{B.Sand{}, 2n}}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Sand{}, 2n}}}}}}}}}

def r4_8yxyyyy_ok() -> M.Yes(B.check(r4_8yxyyyy(), T.foot(), r4_8yxyyyym(), Nil{})):
  {==}

def r4_8yxyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Points{Game.West{}}, r4_8yxyyyx(), r4_8yxyyyy()}, T.foot(), r4_8yxyyym(), Nil{})):
  C.cut_ok(3n, B.Points{Game.West{}}, r4_8yxyyyx(), r4_8yxyyyy(), T.foot(), r4_8yxyyym(), Nil{}, r4_8yxyyyxm(), r4_8yxyyyym(), r4_8yxyyyxe(), r4_8yxyyyye(), r4_8yxyyyx_ok(), r4_8yxyyyy_ok())

def r4_8yxyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Points{Game.North{}}, r4_8yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_8yxyyyx(), r4_8yxyyyy()}}, T.foot(), r4_8yxyym(), Nil{})):
  C.cut_ok(3n, B.Points{Game.North{}}, r4_8yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_8yxyyyx(), r4_8yxyyyy()}, T.foot(), r4_8yxyym(), Nil{}, r4_8yxyyxm(), r4_8yxyyym(), r4_8yxyyxe(), r4_8yxyyye(), r4_8yxyyx_ok(), r4_8yxyyy_ok())

def r4_8yxy_ok() -> M.Yes(B.check(B.Cut{3n, B.Links{}, r4_8yxyx(), B.Cut{3n, B.Points{Game.North{}}, r4_8yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_8yxyyyx(), r4_8yxyyyy()}}}, T.foot(), r4_8yxym(), Nil{})):
  C.cut_ok(3n, B.Links{}, r4_8yxyx(), B.Cut{3n, B.Points{Game.North{}}, r4_8yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_8yxyyyx(), r4_8yxyyyy()}}, T.foot(), r4_8yxym(), Nil{}, r4_8yxyxm(), r4_8yxyym(), r4_8yxyxe(), r4_8yxyye(), r4_8yxyx_ok(), r4_8yxyy_ok())

def r4_8yx_ok() -> M.Yes(B.check(B.Cut{3n, B.Crosses{}, r4_8yxx(), B.Cut{3n, B.Links{}, r4_8yxyx(), B.Cut{3n, B.Points{Game.North{}}, r4_8yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_8yxyyyx(), r4_8yxyyyy()}}}}, T.foot(), r4_8yxm(), Nil{})):
  C.cut_ok(3n, B.Crosses{}, r4_8yxx(), B.Cut{3n, B.Links{}, r4_8yxyx(), B.Cut{3n, B.Points{Game.North{}}, r4_8yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_8yxyyyx(), r4_8yxyyyy()}}}, T.foot(), r4_8yxm(), Nil{}, r4_8yxxm(), r4_8yxym(), r4_8yxxe(), r4_8yxye(), r4_8yxx_ok(), r4_8yxy_ok())

def r4_8yym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8yye() -> {r4_8yym() == B.cut(r4_8ym(), 2n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r4_8yy() -> B.Tree:
  B.Full{}

def r4_8yy_ok() -> M.Yes(B.check(r4_8yy(), T.foot(), r4_8yym(), Nil{})):
  {==}

def r4_8y_ok() -> M.Yes(B.check(B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r4_8yxx(), B.Cut{3n, B.Links{}, r4_8yxyx(), B.Cut{3n, B.Points{Game.North{}}, r4_8yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_8yxyyyx(), r4_8yxyyyy()}}}}, r4_8yy()}, T.foot(), r4_8ym(), Nil{})):
  C.cut_ok(2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r4_8yxx(), B.Cut{3n, B.Links{}, r4_8yxyx(), B.Cut{3n, B.Points{Game.North{}}, r4_8yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_8yxyyyx(), r4_8yxyyyy()}}}}, r4_8yy(), T.foot(), r4_8ym(), Nil{}, r4_8yxm(), r4_8yym(), r4_8yxe(), r4_8yye(), r4_8yx_ok(), r4_8yy_ok())

def r4_8_ok() -> M.Yes(B.check(B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r4_8xx(), B.Cut{2n, B.Crosses{}, r4_8xyx(), B.Cut{2n, B.Links{}, r4_8xyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_8xyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_8xyyyyx(), r4_8xyyyyy()}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r4_8yxx(), B.Cut{3n, B.Links{}, r4_8yxyx(), B.Cut{3n, B.Points{Game.North{}}, r4_8yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_8yxyyyx(), r4_8yxyyyy()}}}}, r4_8yy()}}, T.foot(), r4_8m(), Nil{})):
  C.cut_ok(3n, B.Dead{}, B.Cut{2n, B.Dead{}, r4_8xx(), B.Cut{2n, B.Crosses{}, r4_8xyx(), B.Cut{2n, B.Links{}, r4_8xyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_8xyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_8xyyyyx(), r4_8xyyyyy()}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r4_8yxx(), B.Cut{3n, B.Links{}, r4_8yxyx(), B.Cut{3n, B.Points{Game.North{}}, r4_8yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_8yxyyyx(), r4_8yxyyyy()}}}}, r4_8yy()}, T.foot(), r4_8m(), Nil{}, r4_8xm(), r4_8ym(), r4_8xe(), r4_8ye(), r4_8x_ok(), r4_8y_ok())

def r4_9m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_9e() -> {r4_9m() == B.meld(T.a4(), T.b9()) : +List<B.Mask>}:
  {==}

def r4_9xm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_9xe() -> {r4_9xm() == B.cut(r4_9m(), 2n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r4_9xxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_9xxe() -> {r4_9xxm() == B.cut(r4_9xm(), 3n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r4_9xx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r4_9xx_ok() -> M.Yes(B.check(r4_9xx(), T.foot(), r4_9xxm(), Nil{})):
  {==}

def r4_9xym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_9xye() -> {r4_9xym() == B.cut(r4_9xm(), 3n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r4_9xyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Cross{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_9xyxe() -> {r4_9xyxm() == B.cut(r4_9xym(), 3n, B.Crosses{}, True{}) : +List<B.Mask>}:
  {==}

def r4_9xyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r4_9xyx_ok() -> M.Yes(B.check(r4_9xyx(), T.foot(), r4_9xyxm(), Nil{})):
  {==}

def r4_9xyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_9xyye() -> {r4_9xyym() == B.cut(r4_9xym(), 3n, B.Crosses{}, False{}) : +List<B.Mask>}:
  {==}

def r4_9xyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_9xyyxe() -> {r4_9xyyxm() == B.cut(r4_9xyym(), 3n, B.Links{}, True{}) : +List<B.Mask>}:
  {==}

def r4_9xyyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r4_9xyyx_ok() -> M.Yes(B.check(r4_9xyyx(), T.foot(), r4_9xyyxm(), Nil{})):
  {==}

def r4_9xyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_9xyyye() -> {r4_9xyyym() == B.cut(r4_9xyym(), 3n, B.Links{}, False{}) : +List<B.Mask>}:
  {==}

def r4_9xyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Belt{Game.North{}}, B.Arm{Game.North{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_9xyyyxe() -> {r4_9xyyyxm() == B.cut(r4_9xyyym(), 3n, B.Points{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_9xyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r4_9xyyyx_ok() -> M.Yes(B.check(r4_9xyyyx(), T.foot(), r4_9xyyyxm(), Nil{})):
  {==}

def r4_9xyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_9xyyyye() -> {r4_9xyyyym() == B.cut(r4_9xyyym(), 3n, B.Points{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_9xyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Belt{Game.West{}}, B.Arm{Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_9xyyyyxe() -> {r4_9xyyyyxm() == B.cut(r4_9xyyyym(), 3n, B.Points{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_9xyyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r4_9xyyyyx_ok() -> M.Yes(B.check(r4_9xyyyyx(), T.foot(), r4_9xyyyyxm(), Nil{})):
  {==}

def r4_9xyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_9xyyyyye() -> {r4_9xyyyyym() == B.cut(r4_9xyyyym(), 3n, B.Points{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_9xyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Belt{Game.South{}}, B.Arm{Game.South{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_9xyyyyyxe() -> {r4_9xyyyyyxm() == B.cut(r4_9xyyyyym(), 3n, B.Points{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_9xyyyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r4_9xyyyyyx_ok() -> M.Yes(B.check(r4_9xyyyyyx(), T.foot(), r4_9xyyyyyxm(), Nil{})):
  {==}

def r4_9xyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_9xyyyyyye() -> {r4_9xyyyyyym() == B.cut(r4_9xyyyyym(), 3n, B.Points{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_9xyyyyyy() -> B.Tree:
  B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 2n}, B.Cut{4n, B.To{2n}, B.Starve{B.Sil{}, 3n}, B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Unls{}, B.Cut{3n, B.Lets{B.Coal{}}, B.Cut{3n, B.Lets{B.Sand{}}, B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, B.Cut{1n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Sand{}, 0n}}}}}, B.Starve{B.Sand{}, 2n}}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Coal{}, 2n}}}}}, B.Cut{3n, B.Hubs{}, B.Starve{B.Sand{}, 2n}, B.Cut{3n, B.Overs{}, B.Starve{B.Sand{}, 2n}, B.Cut{3n, B.Gates{}, B.Starve{B.Sand{}, 2n}, B.Cut{3n, B.Unls{}, B.Cut{3n, B.Lets{B.Coal{}}, B.Cut{3n, B.Lets{B.Sand{}}, B.Gap{3n, Game.North{}, B.Outs{}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}]}, B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, B.Cut{1n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Sand{}, 0n}}}}}}, B.Starve{B.Sand{}, 2n}}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Sand{}, 2n}}}}}}}}}

def r4_9xyyyyyy_ok() -> M.Yes(B.check(r4_9xyyyyyy(), T.foot(), r4_9xyyyyyym(), Nil{})):
  {==}

def r4_9xyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Points{Game.South{}}, r4_9xyyyyyx(), r4_9xyyyyyy()}, T.foot(), r4_9xyyyyym(), Nil{})):
  C.cut_ok(3n, B.Points{Game.South{}}, r4_9xyyyyyx(), r4_9xyyyyyy(), T.foot(), r4_9xyyyyym(), Nil{}, r4_9xyyyyyxm(), r4_9xyyyyyym(), r4_9xyyyyyxe(), r4_9xyyyyyye(), r4_9xyyyyyx_ok(), r4_9xyyyyyy_ok())

def r4_9xyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Points{Game.West{}}, r4_9xyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_9xyyyyyx(), r4_9xyyyyyy()}}, T.foot(), r4_9xyyyym(), Nil{})):
  C.cut_ok(3n, B.Points{Game.West{}}, r4_9xyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_9xyyyyyx(), r4_9xyyyyyy()}, T.foot(), r4_9xyyyym(), Nil{}, r4_9xyyyyxm(), r4_9xyyyyym(), r4_9xyyyyxe(), r4_9xyyyyye(), r4_9xyyyyx_ok(), r4_9xyyyyy_ok())

def r4_9xyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Points{Game.North{}}, r4_9xyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_9xyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_9xyyyyyx(), r4_9xyyyyyy()}}}, T.foot(), r4_9xyyym(), Nil{})):
  C.cut_ok(3n, B.Points{Game.North{}}, r4_9xyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_9xyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_9xyyyyyx(), r4_9xyyyyyy()}}, T.foot(), r4_9xyyym(), Nil{}, r4_9xyyyxm(), r4_9xyyyym(), r4_9xyyyxe(), r4_9xyyyye(), r4_9xyyyx_ok(), r4_9xyyyy_ok())

def r4_9xyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Links{}, r4_9xyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_9xyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_9xyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_9xyyyyyx(), r4_9xyyyyyy()}}}}, T.foot(), r4_9xyym(), Nil{})):
  C.cut_ok(3n, B.Links{}, r4_9xyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_9xyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_9xyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_9xyyyyyx(), r4_9xyyyyyy()}}}, T.foot(), r4_9xyym(), Nil{}, r4_9xyyxm(), r4_9xyyym(), r4_9xyyxe(), r4_9xyyye(), r4_9xyyx_ok(), r4_9xyyy_ok())

def r4_9xy_ok() -> M.Yes(B.check(B.Cut{3n, B.Crosses{}, r4_9xyx(), B.Cut{3n, B.Links{}, r4_9xyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_9xyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_9xyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_9xyyyyyx(), r4_9xyyyyyy()}}}}}, T.foot(), r4_9xym(), Nil{})):
  C.cut_ok(3n, B.Crosses{}, r4_9xyx(), B.Cut{3n, B.Links{}, r4_9xyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_9xyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_9xyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_9xyyyyyx(), r4_9xyyyyyy()}}}}, T.foot(), r4_9xym(), Nil{}, r4_9xyxm(), r4_9xyym(), r4_9xyxe(), r4_9xyye(), r4_9xyx_ok(), r4_9xyy_ok())

def r4_9x_ok() -> M.Yes(B.check(B.Cut{3n, B.Dead{}, r4_9xx(), B.Cut{3n, B.Crosses{}, r4_9xyx(), B.Cut{3n, B.Links{}, r4_9xyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_9xyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_9xyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_9xyyyyyx(), r4_9xyyyyyy()}}}}}}, T.foot(), r4_9xm(), Nil{})):
  C.cut_ok(3n, B.Dead{}, r4_9xx(), B.Cut{3n, B.Crosses{}, r4_9xyx(), B.Cut{3n, B.Links{}, r4_9xyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_9xyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_9xyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_9xyyyyyx(), r4_9xyyyyyy()}}}}}, T.foot(), r4_9xm(), Nil{}, r4_9xxm(), r4_9xym(), r4_9xxe(), r4_9xye(), r4_9xx_ok(), r4_9xy_ok())

def r4_9ym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_9ye() -> {r4_9ym() == B.cut(r4_9m(), 2n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r4_9yxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_9yxe() -> {r4_9yxm() == B.cut(r4_9ym(), 3n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r4_9yxxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_9yxxe() -> {r4_9yxxm() == B.cut(r4_9yxm(), 2n, B.Crosses{}, True{}) : +List<B.Mask>}:
  {==}

def r4_9yxx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r4_9yxx_ok() -> M.Yes(B.check(r4_9yxx(), T.foot(), r4_9yxxm(), Nil{})):
  {==}

def r4_9yxym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_9yxye() -> {r4_9yxym() == B.cut(r4_9yxm(), 2n, B.Crosses{}, False{}) : +List<B.Mask>}:
  {==}

def r4_9yxyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Belt{Game.North{}}, B.Arm{Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_9yxyxe() -> {r4_9yxyxm() == B.cut(r4_9yxym(), 2n, B.Points{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_9yxyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r4_9yxyx_ok() -> M.Yes(B.check(r4_9yxyx(), T.foot(), r4_9yxyxm(), Nil{})):
  {==}

def r4_9yxyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_9yxyye() -> {r4_9yxyym() == B.cut(r4_9yxym(), 2n, B.Points{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_9yxyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Belt{Game.West{}}, B.Arm{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_9yxyyxe() -> {r4_9yxyyxm() == B.cut(r4_9yxyym(), 2n, B.Points{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_9yxyyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r4_9yxyyx_ok() -> M.Yes(B.check(r4_9yxyyx(), T.foot(), r4_9yxyyxm(), Nil{})):
  {==}

def r4_9yxyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_9yxyyye() -> {r4_9yxyyym() == B.cut(r4_9yxyym(), 2n, B.Points{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_9yxyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Belt{Game.South{}}, B.Arm{Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_9yxyyyxe() -> {r4_9yxyyyxm() == B.cut(r4_9yxyyym(), 2n, B.Points{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_9yxyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r4_9yxyyyx_ok() -> M.Yes(B.check(r4_9yxyyyx(), T.foot(), r4_9yxyyyxm(), Nil{})):
  {==}

def r4_9yxyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_9yxyyyye() -> {r4_9yxyyyym() == B.cut(r4_9yxyyym(), 2n, B.Points{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_9yxyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{True{}, False{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{True{}, False{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_9yxyyyyxe() -> {r4_9yxyyyyxm() == B.cut(r4_9yxyyyym(), 2n, B.Passes{B.Coal{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_9yxyyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r4_9yxyyyyx_ok() -> M.Yes(B.check(r4_9yxyyyyx(), T.foot(), r4_9yxyyyyxm(), Nil{})):
  {==}

def r4_9yxyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_9yxyyyyye() -> {r4_9yxyyyyym() == B.cut(r4_9yxyyyym(), 2n, B.Passes{B.Coal{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_9yxyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, True{}, False{}}, B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_9yxyyyyyxe() -> {r4_9yxyyyyyxm() == B.cut(r4_9yxyyyyym(), 2n, B.Passes{B.Sand{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_9yxyyyyyx() -> B.Tree:
  B.Starve{B.Sand{}, 2n}

def r4_9yxyyyyyx_ok() -> M.Yes(B.check(r4_9yxyyyyyx(), T.foot(), r4_9yxyyyyyxm(), Nil{})):
  {==}

def r4_9yxyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_9yxyyyyyye() -> {r4_9yxyyyyyym() == B.cut(r4_9yxyyyyym(), 2n, B.Passes{B.Sand{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_9yxyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{2n, Game.North{}}, B.Link{3n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_9yxyyyyyyxe() -> {r4_9yxyyyyyyxm() == B.cut(r4_9yxyyyyyym(), 2n, B.Aims{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_9yxyyyyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r4_9yxyyyyyyx_ok() -> M.Yes(B.check(r4_9yxyyyyyyx(), T.foot(), r4_9yxyyyyyyxm(), Nil{})):
  {==}

def r4_9yxyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_9yxyyyyyyye() -> {r4_9yxyyyyyyym() == B.cut(r4_9yxyyyyyym(), 2n, B.Aims{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_9yxyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_9yxyyyyyyyxe() -> {r4_9yxyyyyyyyxm() == B.cut(r4_9yxyyyyyyym(), 2n, B.Aims{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_9yxyyyyyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r4_9yxyyyyyyyx_ok() -> M.Yes(B.check(r4_9yxyyyyyyyx(), T.foot(), r4_9yxyyyyyyyxm(), Nil{})):
  {==}

def r4_9yxyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.South{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_9yxyyyyyyyye() -> {r4_9yxyyyyyyyym() == B.cut(r4_9yxyyyyyyym(), 2n, B.Aims{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_9yxyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{2n, Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_9yxyyyyyyyyxe() -> {r4_9yxyyyyyyyyxm() == B.cut(r4_9yxyyyyyyyym(), 2n, B.Aims{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_9yxyyyyyyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r4_9yxyyyyyyyyx_ok() -> M.Yes(B.check(r4_9yxyyyyyyyyx(), T.foot(), r4_9yxyyyyyyyyxm(), Nil{})):
  {==}

def r4_9yxyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_9yxyyyyyyyyye() -> {r4_9yxyyyyyyyyym() == B.cut(r4_9yxyyyyyyyym(), 2n, B.Aims{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_9yxyyyyyyyyy() -> B.Tree:
  B.Cut{2n, B.To{2n}, B.Starve{B.Coal{}, 2n}, B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Unls{}, B.Cut{2n, B.Lets{B.Coal{}}, B.Cut{2n, B.Lets{B.Sand{}}, B.Cut{4n, B.To{2n}, B.Starve{B.Sil{}, 2n}, B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, B.Cut{1n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Sand{}, 0n}}}}}}, B.Starve{B.Sand{}, 2n}}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Coal{}, 2n}}}}}, B.Cut{2n, B.Hubs{}, B.Starve{B.Sand{}, 2n}, B.Cut{2n, B.Overs{}, B.Starve{B.Sand{}, 2n}, B.Cut{2n, B.Gates{}, B.Starve{B.Sand{}, 2n}, B.Cut{2n, B.Unls{}, B.Cut{2n, B.Lets{B.Coal{}}, B.Cut{2n, B.Lets{B.Sand{}}, B.Gap{2n, Game.South{}, B.Outs{}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}]}, B.Cut{4n, B.To{2n}, B.Starve{B.Sil{}, 2n}, B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, B.Cut{1n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Sand{}, 0n}}}}}}}, B.Starve{B.Sand{}, 2n}}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Sand{}, 2n}}}}}}}

def r4_9yxyyyyyyyyy_ok() -> M.Yes(B.check(r4_9yxyyyyyyyyy(), T.foot(), r4_9yxyyyyyyyyym(), Nil{})):
  {==}

def r4_9yxyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Aims{Game.South{}}, r4_9yxyyyyyyyyx(), r4_9yxyyyyyyyyy()}, T.foot(), r4_9yxyyyyyyyym(), Nil{})):
  C.cut_ok(2n, B.Aims{Game.South{}}, r4_9yxyyyyyyyyx(), r4_9yxyyyyyyyyy(), T.foot(), r4_9yxyyyyyyyym(), Nil{}, r4_9yxyyyyyyyyxm(), r4_9yxyyyyyyyyym(), r4_9yxyyyyyyyyxe(), r4_9yxyyyyyyyyye(), r4_9yxyyyyyyyyx_ok(), r4_9yxyyyyyyyyy_ok())

def r4_9yxyyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Aims{Game.West{}}, r4_9yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_9yxyyyyyyyyx(), r4_9yxyyyyyyyyy()}}, T.foot(), r4_9yxyyyyyyym(), Nil{})):
  C.cut_ok(2n, B.Aims{Game.West{}}, r4_9yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_9yxyyyyyyyyx(), r4_9yxyyyyyyyyy()}, T.foot(), r4_9yxyyyyyyym(), Nil{}, r4_9yxyyyyyyyxm(), r4_9yxyyyyyyyym(), r4_9yxyyyyyyyxe(), r4_9yxyyyyyyyye(), r4_9yxyyyyyyyx_ok(), r4_9yxyyyyyyyy_ok())

def r4_9yxyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Aims{Game.North{}}, r4_9yxyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_9yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_9yxyyyyyyyyx(), r4_9yxyyyyyyyyy()}}}, T.foot(), r4_9yxyyyyyym(), Nil{})):
  C.cut_ok(2n, B.Aims{Game.North{}}, r4_9yxyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_9yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_9yxyyyyyyyyx(), r4_9yxyyyyyyyyy()}}, T.foot(), r4_9yxyyyyyym(), Nil{}, r4_9yxyyyyyyxm(), r4_9yxyyyyyyym(), r4_9yxyyyyyyxe(), r4_9yxyyyyyyye(), r4_9yxyyyyyyx_ok(), r4_9yxyyyyyyy_ok())

def r4_9yxyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Passes{B.Sand{}}, r4_9yxyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_9yxyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_9yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_9yxyyyyyyyyx(), r4_9yxyyyyyyyyy()}}}}, T.foot(), r4_9yxyyyyym(), Nil{})):
  C.cut_ok(2n, B.Passes{B.Sand{}}, r4_9yxyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_9yxyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_9yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_9yxyyyyyyyyx(), r4_9yxyyyyyyyyy()}}}, T.foot(), r4_9yxyyyyym(), Nil{}, r4_9yxyyyyyxm(), r4_9yxyyyyyym(), r4_9yxyyyyyxe(), r4_9yxyyyyyye(), r4_9yxyyyyyx_ok(), r4_9yxyyyyyy_ok())

def r4_9yxyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Passes{B.Coal{}}, r4_9yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_9yxyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_9yxyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_9yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_9yxyyyyyyyyx(), r4_9yxyyyyyyyyy()}}}}}, T.foot(), r4_9yxyyyym(), Nil{})):
  C.cut_ok(2n, B.Passes{B.Coal{}}, r4_9yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_9yxyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_9yxyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_9yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_9yxyyyyyyyyx(), r4_9yxyyyyyyyyy()}}}}, T.foot(), r4_9yxyyyym(), Nil{}, r4_9yxyyyyxm(), r4_9yxyyyyym(), r4_9yxyyyyxe(), r4_9yxyyyyye(), r4_9yxyyyyx_ok(), r4_9yxyyyyy_ok())

def r4_9yxyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Points{Game.South{}}, r4_9yxyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_9yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_9yxyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_9yxyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_9yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_9yxyyyyyyyyx(), r4_9yxyyyyyyyyy()}}}}}}, T.foot(), r4_9yxyyym(), Nil{})):
  C.cut_ok(2n, B.Points{Game.South{}}, r4_9yxyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_9yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_9yxyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_9yxyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_9yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_9yxyyyyyyyyx(), r4_9yxyyyyyyyyy()}}}}}, T.foot(), r4_9yxyyym(), Nil{}, r4_9yxyyyxm(), r4_9yxyyyym(), r4_9yxyyyxe(), r4_9yxyyyye(), r4_9yxyyyx_ok(), r4_9yxyyyy_ok())

def r4_9yxyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Points{Game.West{}}, r4_9yxyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_9yxyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_9yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_9yxyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_9yxyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_9yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_9yxyyyyyyyyx(), r4_9yxyyyyyyyyy()}}}}}}}, T.foot(), r4_9yxyym(), Nil{})):
  C.cut_ok(2n, B.Points{Game.West{}}, r4_9yxyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_9yxyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_9yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_9yxyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_9yxyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_9yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_9yxyyyyyyyyx(), r4_9yxyyyyyyyyy()}}}}}}, T.foot(), r4_9yxyym(), Nil{}, r4_9yxyyxm(), r4_9yxyyym(), r4_9yxyyxe(), r4_9yxyyye(), r4_9yxyyx_ok(), r4_9yxyyy_ok())

def r4_9yxy_ok() -> M.Yes(B.check(B.Cut{2n, B.Points{Game.North{}}, r4_9yxyx(), B.Cut{2n, B.Points{Game.West{}}, r4_9yxyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_9yxyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_9yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_9yxyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_9yxyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_9yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_9yxyyyyyyyyx(), r4_9yxyyyyyyyyy()}}}}}}}}, T.foot(), r4_9yxym(), Nil{})):
  C.cut_ok(2n, B.Points{Game.North{}}, r4_9yxyx(), B.Cut{2n, B.Points{Game.West{}}, r4_9yxyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_9yxyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_9yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_9yxyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_9yxyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_9yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_9yxyyyyyyyyx(), r4_9yxyyyyyyyyy()}}}}}}}, T.foot(), r4_9yxym(), Nil{}, r4_9yxyxm(), r4_9yxyym(), r4_9yxyxe(), r4_9yxyye(), r4_9yxyx_ok(), r4_9yxyy_ok())

def r4_9yx_ok() -> M.Yes(B.check(B.Cut{2n, B.Crosses{}, r4_9yxx(), B.Cut{2n, B.Points{Game.North{}}, r4_9yxyx(), B.Cut{2n, B.Points{Game.West{}}, r4_9yxyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_9yxyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_9yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_9yxyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_9yxyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_9yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_9yxyyyyyyyyx(), r4_9yxyyyyyyyyy()}}}}}}}}}, T.foot(), r4_9yxm(), Nil{})):
  C.cut_ok(2n, B.Crosses{}, r4_9yxx(), B.Cut{2n, B.Points{Game.North{}}, r4_9yxyx(), B.Cut{2n, B.Points{Game.West{}}, r4_9yxyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_9yxyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_9yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_9yxyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_9yxyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_9yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_9yxyyyyyyyyx(), r4_9yxyyyyyyyyy()}}}}}}}}, T.foot(), r4_9yxm(), Nil{}, r4_9yxxm(), r4_9yxym(), r4_9yxxe(), r4_9yxye(), r4_9yxx_ok(), r4_9yxy_ok())

def r4_9yym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_9yye() -> {r4_9yym() == B.cut(r4_9ym(), 3n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r4_9yy() -> B.Tree:
  B.Full{}

def r4_9yy_ok() -> M.Yes(B.check(r4_9yy(), T.foot(), r4_9yym(), Nil{})):
  {==}

def r4_9y_ok() -> M.Yes(B.check(B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r4_9yxx(), B.Cut{2n, B.Points{Game.North{}}, r4_9yxyx(), B.Cut{2n, B.Points{Game.West{}}, r4_9yxyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_9yxyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_9yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_9yxyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_9yxyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_9yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_9yxyyyyyyyyx(), r4_9yxyyyyyyyyy()}}}}}}}}}, r4_9yy()}, T.foot(), r4_9ym(), Nil{})):
  C.cut_ok(3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r4_9yxx(), B.Cut{2n, B.Points{Game.North{}}, r4_9yxyx(), B.Cut{2n, B.Points{Game.West{}}, r4_9yxyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_9yxyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_9yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_9yxyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_9yxyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_9yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_9yxyyyyyyyyx(), r4_9yxyyyyyyyyy()}}}}}}}}}, r4_9yy(), T.foot(), r4_9ym(), Nil{}, r4_9yxm(), r4_9yym(), r4_9yxe(), r4_9yye(), r4_9yx_ok(), r4_9yy_ok())

def r4_9_ok() -> M.Yes(B.check(B.Cut{2n, B.Dead{}, B.Cut{3n, B.Dead{}, r4_9xx(), B.Cut{3n, B.Crosses{}, r4_9xyx(), B.Cut{3n, B.Links{}, r4_9xyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_9xyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_9xyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_9xyyyyyx(), r4_9xyyyyyy()}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r4_9yxx(), B.Cut{2n, B.Points{Game.North{}}, r4_9yxyx(), B.Cut{2n, B.Points{Game.West{}}, r4_9yxyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_9yxyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_9yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_9yxyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_9yxyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_9yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_9yxyyyyyyyyx(), r4_9yxyyyyyyyyy()}}}}}}}}}, r4_9yy()}}, T.foot(), r4_9m(), Nil{})):
  C.cut_ok(2n, B.Dead{}, B.Cut{3n, B.Dead{}, r4_9xx(), B.Cut{3n, B.Crosses{}, r4_9xyx(), B.Cut{3n, B.Links{}, r4_9xyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_9xyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_9xyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_9xyyyyyx(), r4_9xyyyyyy()}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r4_9yxx(), B.Cut{2n, B.Points{Game.North{}}, r4_9yxyx(), B.Cut{2n, B.Points{Game.West{}}, r4_9yxyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_9yxyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_9yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_9yxyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_9yxyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_9yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_9yxyyyyyyyyx(), r4_9yxyyyyyyyyy()}}}}}}}}}, r4_9yy()}, T.foot(), r4_9m(), Nil{}, r4_9xm(), r4_9ym(), r4_9xe(), r4_9ye(), r4_9x_ok(), r4_9y_ok())

def r4_10m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_10e() -> {r4_10m() == B.meld(T.a4(), T.b10()) : +List<B.Mask>}:
  {==}

def r4_10xm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_10xe() -> {r4_10xm() == B.cut(r4_10m(), 3n, B.Frees{}, True{}) : +List<B.Mask>}:
  {==}

def r4_10x() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Gap{3n, Game.North{}, B.Outs{}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}]}, B.Cut{4n, B.To{2n}, B.Starve{B.Sil{}, 2n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 3n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 3n}, B.Starve{B.Coal{}, 3n}}}}}, B.Full{}}

def r4_10x_ok() -> M.Yes(B.check(r4_10x(), T.foot(), r4_10xm(), Nil{})):
  {==}

def r4_10ym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_10ye() -> {r4_10ym() == B.cut(r4_10m(), 3n, B.Frees{}, False{}) : +List<B.Mask>}:
  {==}

def r4_10yxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Unl{False{}, True{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_10yxe() -> {r4_10yxm() == B.cut(r4_10ym(), 3n, B.Lets{B.Sand{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_10yx() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Gap{3n, Game.North{}, B.Outs{}, B.Leak{B.Sand{}, [B.At{3n, Game.East{}, 0n}]}, B.Cut{4n, B.To{2n}, B.Starve{B.Sil{}, 2n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 3n}, B.Starve{B.Coal{}, 2n}}}}}}, B.Full{}}

def r4_10yx_ok() -> M.Yes(B.check(r4_10yx(), T.foot(), r4_10yxm(), Nil{})):
  {==}

def r4_10yym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_10yye() -> {r4_10yym() == B.cut(r4_10ym(), 3n, B.Lets{B.Sand{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_10yyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Unl{True{}, False{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_10yyxe() -> {r4_10yyxm() == B.cut(r4_10yym(), 3n, B.Lets{B.Coal{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_10yyx() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Gap{3n, Game.North{}, B.Outs{}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}]}, B.Cut{4n, B.To{2n}, B.Starve{B.Sil{}, 2n}, B.Cut{5n, B.Belts{}, B.Starve{B.Sand{}, 2n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Sand{}, 2n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 2n}, B.Starve{B.Coal{}, 3n}}}}}}, B.Full{}}

def r4_10yyx_ok() -> M.Yes(B.check(r4_10yyx(), T.foot(), r4_10yyxm(), Nil{})):
  {==}

def r4_10yyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{False{}, False{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_10yyye() -> {r4_10yyym() == B.cut(r4_10yym(), 3n, B.Lets{B.Coal{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_10yyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Tray{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_10yyyxe() -> {r4_10yyyxm() == B.cut(r4_10yyym(), 3n, B.Trays{}, True{}) : +List<B.Mask>}:
  {==}

def r4_10yyyx() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Cut{4n, B.To{2n}, B.Starve{B.Sil{}, 3n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 3n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 3n}, B.Starve{B.Coal{}, 3n}}}}, B.Full{}}

def r4_10yyyx_ok() -> M.Yes(B.check(r4_10yyyx(), T.foot(), r4_10yyyxm(), Nil{})):
  {==}

def r4_10yyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{False{}, False{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_10yyyye() -> {r4_10yyyym() == B.cut(r4_10yyym(), 3n, B.Trays{}, False{}) : +List<B.Mask>}:
  {==}

def r4_10yyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_10yyyyxe() -> {r4_10yyyyxm() == B.cut(r4_10yyyym(), 3n, B.Ends{}, True{}) : +List<B.Mask>}:
  {==}

def r4_10yyyyx() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Cut{4n, B.To{2n}, B.Starve{B.Sil{}, 2n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 3n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 3n}, B.Starve{B.Coal{}, 3n}}}}, B.Full{}}

def r4_10yyyyx_ok() -> M.Yes(B.check(r4_10yyyyx(), T.foot(), r4_10yyyyxm(), Nil{})):
  {==}

def r4_10yyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{False{}, False{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_10yyyyye() -> {r4_10yyyyym() == B.cut(r4_10yyyym(), 3n, B.Ends{}, False{}) : +List<B.Mask>}:
  {==}

def r4_10yyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_10yyyyyxe() -> {r4_10yyyyyxm() == B.cut(r4_10yyyyym(), 3n, B.Overs{}, True{}) : +List<B.Mask>}:
  {==}

def r4_10yyyyyx() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Cut{4n, B.To{2n}, B.Starve{B.Sil{}, 3n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 3n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 3n}, B.Starve{B.Coal{}, 3n}}}}, B.Full{}}

def r4_10yyyyyx_ok() -> M.Yes(B.check(r4_10yyyyyx(), T.foot(), r4_10yyyyyxm(), Nil{})):
  {==}

def r4_10yyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{False{}, False{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_10yyyyyye() -> {r4_10yyyyyym() == B.cut(r4_10yyyyym(), 3n, B.Overs{}, False{}) : +List<B.Mask>}:
  {==}

def r4_10yyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_10yyyyyyxe() -> {r4_10yyyyyyxm() == B.cut(r4_10yyyyyym(), 3n, B.To{5n}, True{}) : +List<B.Mask>}:
  {==}

def r4_10yyyyyyxxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_10yyyyyyxxe() -> {r4_10yyyyyyxxm() == B.cut(r4_10yyyyyyxm(), 2n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r4_10yyyyyyxxxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_10yyyyyyxxxe() -> {r4_10yyyyyyxxxm() == B.cut(r4_10yyyyyyxxm(), 4n, B.To{2n}, True{}) : +List<B.Mask>}:
  {==}

def r4_10yyyyyyxxx() -> B.Tree:
  B.Starve{B.Sil{}, 2n}

def r4_10yyyyyyxxx_ok() -> M.Yes(B.check(r4_10yyyyyyxxx(), T.foot(), r4_10yyyyyyxxxm(), Nil{})):
  {==}

def r4_10yyyyyyxxym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_10yyyyyyxxye() -> {r4_10yyyyyyxxym() == B.cut(r4_10yyyyyyxxm(), 4n, B.To{2n}, False{}) : +List<B.Mask>}:
  {==}

def r4_10yyyyyyxxyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Belt{Game.East{}}, B.Arm{Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_10yyyyyyxxyxe() -> {r4_10yyyyyyxxyxm() == B.cut(r4_10yyyyyyxxym(), 5n, B.Belts{}, True{}) : +List<B.Mask>}:
  {==}

def r4_10yyyyyyxxyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r4_10yyyyyyxxyx_ok() -> M.Yes(B.check(r4_10yyyyyyxxyx(), T.foot(), r4_10yyyyyyxxyxm(), Nil{})):
  {==}

def r4_10yyyyyyxxyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_10yyyyyyxxyye() -> {r4_10yyyyyyxxyym() == B.cut(r4_10yyyyyyxxym(), 5n, B.Belts{}, False{}) : +List<B.Mask>}:
  {==}

def r4_10yyyyyyxxyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_10yyyyyyxxyyxe() -> {r4_10yyyyyyxxyyxm() == B.gap(r4_10yyyyyyxxyym(), 5n, Game.North{}, B.Of{B.Sand{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_10yyyyyyxxyyx() -> B.Tree:
  B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Cut{4n, B.Hubs{}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Overs{}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.South{}, 1n}]}, B.Cut{4n, B.Belts{}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Trays{}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Passes{B.Coal{}}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.South{}, 1n}]}, B.Cut{5n, B.Hubs{}, B.Starve{B.Coal{}, 2n}, B.Cut{5n, B.Overs{}, B.Starve{B.Coal{}, 2n}, B.Cut{5n, B.Gates{}, B.Starve{B.Coal{}, 2n}, B.Cut{4n, B.Passes{B.Sand{}}, B.Leak{B.Sand{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.South{}, 1n}]}, B.Cut{5n, B.Ends{}, B.Cut{4n, B.Links{}, B.Starve{B.Sil{}, 2n}, B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, B.Cut{1n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Sand{}, 0n}}}}}}, B.Starve{B.Coal{}, 2n}}}}}}}}}}}, B.Starve{B.Coal{}, 2n}}}

def r4_10yyyyyyxxyyx_ok() -> M.Yes(B.check(r4_10yyyyyyxxyyx(), T.foot(), r4_10yyyyyyxxyyxm(), Nil{})):
  {==}

def r4_10yyyyyyxxyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r4_10yyyyyyxxyyye() -> {r4_10yyyyyyxxyyym() == B.gap(r4_10yyyyyyxxyym(), 5n, Game.North{}, B.Of{B.Sand{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_10yyyyyyxxyyy() -> B.Tree:
  B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Sand{}, 2n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 2n}, B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, B.Cut{4n, B.Hubs{}, B.Leak{B.Sand{}, [B.At{3n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Overs{}, B.Leak{B.Sand{}, [B.At{3n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.South{}, 1n}]}, B.Cut{4n, B.Belts{}, B.Leak{B.Sand{}, [B.At{3n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Trays{}, B.Leak{B.Sand{}, [B.At{3n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Passes{B.Sand{}}, B.Leak{B.Sand{}, [B.At{3n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.South{}, 1n}]}, B.Cut{5n, B.Hubs{}, B.Starve{B.Sand{}, 2n}, B.Cut{5n, B.Overs{}, B.Starve{B.Sand{}, 2n}, B.Cut{5n, B.Gates{}, B.Starve{B.Sand{}, 2n}, B.Cut{5n, B.Ends{}, B.Cut{4n, B.Links{}, B.Starve{B.Sil{}, 2n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Cut{4n, B.Passes{B.Coal{}}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.South{}, 1n}]}, B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, B.Cut{1n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Sand{}, 0n}}}}}}}}, B.Starve{B.Sand{}, 2n}}}}}}}}}}, B.Starve{B.Sand{}, 2n}}}}

def r4_10yyyyyyxxyyy_ok() -> M.Yes(B.check(r4_10yyyyyyxxyyy(), T.foot(), r4_10yyyyyyxxyyym(), Nil{})):
  {==}

def r4_10yyyyyyxxyy_ok() -> M.Yes(B.check(B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_10yyyyyyxxyyx(), r4_10yyyyyyxxyyy()}, T.foot(), r4_10yyyyyyxxyym(), Nil{})):
  C.gap_ok(5n, Game.North{}, B.Of{B.Sand{}}, r4_10yyyyyyxxyyx(), r4_10yyyyyyxxyyy(), T.foot(), r4_10yyyyyyxxyym(), Nil{}, r4_10yyyyyyxxyyxm(), r4_10yyyyyyxxyyym(), r4_10yyyyyyxxyyxe(), r4_10yyyyyyxxyyye(), r4_10yyyyyyxxyyx_ok(), r4_10yyyyyyxxyyy_ok())

def r4_10yyyyyyxxy_ok() -> M.Yes(B.check(B.Cut{5n, B.Belts{}, r4_10yyyyyyxxyx(), B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_10yyyyyyxxyyx(), r4_10yyyyyyxxyyy()}}, T.foot(), r4_10yyyyyyxxym(), Nil{})):
  C.cut_ok(5n, B.Belts{}, r4_10yyyyyyxxyx(), B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_10yyyyyyxxyyx(), r4_10yyyyyyxxyyy()}, T.foot(), r4_10yyyyyyxxym(), Nil{}, r4_10yyyyyyxxyxm(), r4_10yyyyyyxxyym(), r4_10yyyyyyxxyxe(), r4_10yyyyyyxxyye(), r4_10yyyyyyxxyx_ok(), r4_10yyyyyyxxyy_ok())

def r4_10yyyyyyxx_ok() -> M.Yes(B.check(B.Cut{4n, B.To{2n}, r4_10yyyyyyxxx(), B.Cut{5n, B.Belts{}, r4_10yyyyyyxxyx(), B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_10yyyyyyxxyyx(), r4_10yyyyyyxxyyy()}}}, T.foot(), r4_10yyyyyyxxm(), Nil{})):
  C.cut_ok(4n, B.To{2n}, r4_10yyyyyyxxx(), B.Cut{5n, B.Belts{}, r4_10yyyyyyxxyx(), B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_10yyyyyyxxyyx(), r4_10yyyyyyxxyyy()}}, T.foot(), r4_10yyyyyyxxm(), Nil{}, r4_10yyyyyyxxxm(), r4_10yyyyyyxxym(), r4_10yyyyyyxxxe(), r4_10yyyyyyxxye(), r4_10yyyyyyxxx_ok(), r4_10yyyyyyxxy_ok())

def r4_10yyyyyyxym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_10yyyyyyxye() -> {r4_10yyyyyyxym() == B.cut(r4_10yyyyyyxm(), 2n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r4_10yyyyyyxy() -> B.Tree:
  B.Full{}

def r4_10yyyyyyxy_ok() -> M.Yes(B.check(r4_10yyyyyyxy(), T.foot(), r4_10yyyyyyxym(), Nil{})):
  {==}

def r4_10yyyyyyx_ok() -> M.Yes(B.check(B.Cut{2n, B.Dead{}, B.Cut{4n, B.To{2n}, r4_10yyyyyyxxx(), B.Cut{5n, B.Belts{}, r4_10yyyyyyxxyx(), B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_10yyyyyyxxyyx(), r4_10yyyyyyxxyyy()}}}, r4_10yyyyyyxy()}, T.foot(), r4_10yyyyyyxm(), Nil{})):
  C.cut_ok(2n, B.Dead{}, B.Cut{4n, B.To{2n}, r4_10yyyyyyxxx(), B.Cut{5n, B.Belts{}, r4_10yyyyyyxxyx(), B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_10yyyyyyxxyyx(), r4_10yyyyyyxxyyy()}}}, r4_10yyyyyyxy(), T.foot(), r4_10yyyyyyxm(), Nil{}, r4_10yyyyyyxxm(), r4_10yyyyyyxym(), r4_10yyyyyyxxe(), r4_10yyyyyyxye(), r4_10yyyyyyxx_ok(), r4_10yyyyyyxy_ok())

def r4_10yyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{False{}, False{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_10yyyyyyye() -> {r4_10yyyyyyym() == B.cut(r4_10yyyyyym(), 3n, B.To{5n}, False{}) : +List<B.Mask>}:
  {==}

def r4_10yyyyyyy() -> B.Tree:
  B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Ends{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Links{}, B.Cut{2n, B.Aims{Game.East{}}, B.Cut{2n, B.To{2n}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Dead{}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Cut{4n, B.Hubs{}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Overs{}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Gates{}, B.Starve{B.Coal{}, 2n}, B.Cut{4n, B.Unls{}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}}}}}}, B.Starve{B.Coal{}, 2n}}}, B.Full{}}}, B.Starve{B.Coal{}, 3n}}, B.Starve{B.Coal{}, 3n}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Overs{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Gates{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Unls{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Ends{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Links{}, B.Cut{2n, B.Aims{Game.East{}}, B.Cut{2n, B.To{2n}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Dead{}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 2n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 2n}, B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, B.Cut{4n, B.Hubs{}, B.Leak{B.Sand{}, [B.At{2n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Overs{}, B.Leak{B.Sand{}, [B.At{2n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Gates{}, B.Starve{B.Sand{}, 2n}, B.Cut{4n, B.Unls{}, B.Leak{B.Sand{}, [B.At{2n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Links{}, B.Starve{B.Sand{}, 2n}, B.Leak{B.Sand{}, [B.At{2n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}}}}}}, B.Starve{B.Sand{}, 2n}}}}, B.Full{}}}, B.Starve{B.Sand{}, 3n}}, B.Starve{B.Sand{}, 3n}}}}}}}}}}

def r4_10yyyyyyy_ok() -> M.Yes(B.check(r4_10yyyyyyy(), T.foot(), r4_10yyyyyyym(), Nil{})):
  {==}

def r4_10yyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.To{5n}, B.Cut{2n, B.Dead{}, B.Cut{4n, B.To{2n}, r4_10yyyyyyxxx(), B.Cut{5n, B.Belts{}, r4_10yyyyyyxxyx(), B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_10yyyyyyxxyyx(), r4_10yyyyyyxxyyy()}}}, r4_10yyyyyyxy()}, r4_10yyyyyyy()}, T.foot(), r4_10yyyyyym(), Nil{})):
  C.cut_ok(3n, B.To{5n}, B.Cut{2n, B.Dead{}, B.Cut{4n, B.To{2n}, r4_10yyyyyyxxx(), B.Cut{5n, B.Belts{}, r4_10yyyyyyxxyx(), B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_10yyyyyyxxyyx(), r4_10yyyyyyxxyyy()}}}, r4_10yyyyyyxy()}, r4_10yyyyyyy(), T.foot(), r4_10yyyyyym(), Nil{}, r4_10yyyyyyxm(), r4_10yyyyyyym(), r4_10yyyyyyxe(), r4_10yyyyyyye(), r4_10yyyyyyx_ok(), r4_10yyyyyyy_ok())

def r4_10yyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Overs{}, r4_10yyyyyx(), B.Cut{3n, B.To{5n}, B.Cut{2n, B.Dead{}, B.Cut{4n, B.To{2n}, r4_10yyyyyyxxx(), B.Cut{5n, B.Belts{}, r4_10yyyyyyxxyx(), B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_10yyyyyyxxyyx(), r4_10yyyyyyxxyyy()}}}, r4_10yyyyyyxy()}, r4_10yyyyyyy()}}, T.foot(), r4_10yyyyym(), Nil{})):
  C.cut_ok(3n, B.Overs{}, r4_10yyyyyx(), B.Cut{3n, B.To{5n}, B.Cut{2n, B.Dead{}, B.Cut{4n, B.To{2n}, r4_10yyyyyyxxx(), B.Cut{5n, B.Belts{}, r4_10yyyyyyxxyx(), B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_10yyyyyyxxyyx(), r4_10yyyyyyxxyyy()}}}, r4_10yyyyyyxy()}, r4_10yyyyyyy()}, T.foot(), r4_10yyyyym(), Nil{}, r4_10yyyyyxm(), r4_10yyyyyym(), r4_10yyyyyxe(), r4_10yyyyyye(), r4_10yyyyyx_ok(), r4_10yyyyyy_ok())

def r4_10yyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Ends{}, r4_10yyyyx(), B.Cut{3n, B.Overs{}, r4_10yyyyyx(), B.Cut{3n, B.To{5n}, B.Cut{2n, B.Dead{}, B.Cut{4n, B.To{2n}, r4_10yyyyyyxxx(), B.Cut{5n, B.Belts{}, r4_10yyyyyyxxyx(), B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_10yyyyyyxxyyx(), r4_10yyyyyyxxyyy()}}}, r4_10yyyyyyxy()}, r4_10yyyyyyy()}}}, T.foot(), r4_10yyyym(), Nil{})):
  C.cut_ok(3n, B.Ends{}, r4_10yyyyx(), B.Cut{3n, B.Overs{}, r4_10yyyyyx(), B.Cut{3n, B.To{5n}, B.Cut{2n, B.Dead{}, B.Cut{4n, B.To{2n}, r4_10yyyyyyxxx(), B.Cut{5n, B.Belts{}, r4_10yyyyyyxxyx(), B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_10yyyyyyxxyyx(), r4_10yyyyyyxxyyy()}}}, r4_10yyyyyyxy()}, r4_10yyyyyyy()}}, T.foot(), r4_10yyyym(), Nil{}, r4_10yyyyxm(), r4_10yyyyym(), r4_10yyyyxe(), r4_10yyyyye(), r4_10yyyyx_ok(), r4_10yyyyy_ok())

def r4_10yyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Trays{}, r4_10yyyx(), B.Cut{3n, B.Ends{}, r4_10yyyyx(), B.Cut{3n, B.Overs{}, r4_10yyyyyx(), B.Cut{3n, B.To{5n}, B.Cut{2n, B.Dead{}, B.Cut{4n, B.To{2n}, r4_10yyyyyyxxx(), B.Cut{5n, B.Belts{}, r4_10yyyyyyxxyx(), B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_10yyyyyyxxyyx(), r4_10yyyyyyxxyyy()}}}, r4_10yyyyyyxy()}, r4_10yyyyyyy()}}}}, T.foot(), r4_10yyym(), Nil{})):
  C.cut_ok(3n, B.Trays{}, r4_10yyyx(), B.Cut{3n, B.Ends{}, r4_10yyyyx(), B.Cut{3n, B.Overs{}, r4_10yyyyyx(), B.Cut{3n, B.To{5n}, B.Cut{2n, B.Dead{}, B.Cut{4n, B.To{2n}, r4_10yyyyyyxxx(), B.Cut{5n, B.Belts{}, r4_10yyyyyyxxyx(), B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_10yyyyyyxxyyx(), r4_10yyyyyyxxyyy()}}}, r4_10yyyyyyxy()}, r4_10yyyyyyy()}}}, T.foot(), r4_10yyym(), Nil{}, r4_10yyyxm(), r4_10yyyym(), r4_10yyyxe(), r4_10yyyye(), r4_10yyyx_ok(), r4_10yyyy_ok())

def r4_10yy_ok() -> M.Yes(B.check(B.Cut{3n, B.Lets{B.Coal{}}, r4_10yyx(), B.Cut{3n, B.Trays{}, r4_10yyyx(), B.Cut{3n, B.Ends{}, r4_10yyyyx(), B.Cut{3n, B.Overs{}, r4_10yyyyyx(), B.Cut{3n, B.To{5n}, B.Cut{2n, B.Dead{}, B.Cut{4n, B.To{2n}, r4_10yyyyyyxxx(), B.Cut{5n, B.Belts{}, r4_10yyyyyyxxyx(), B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_10yyyyyyxxyyx(), r4_10yyyyyyxxyyy()}}}, r4_10yyyyyyxy()}, r4_10yyyyyyy()}}}}}, T.foot(), r4_10yym(), Nil{})):
  C.cut_ok(3n, B.Lets{B.Coal{}}, r4_10yyx(), B.Cut{3n, B.Trays{}, r4_10yyyx(), B.Cut{3n, B.Ends{}, r4_10yyyyx(), B.Cut{3n, B.Overs{}, r4_10yyyyyx(), B.Cut{3n, B.To{5n}, B.Cut{2n, B.Dead{}, B.Cut{4n, B.To{2n}, r4_10yyyyyyxxx(), B.Cut{5n, B.Belts{}, r4_10yyyyyyxxyx(), B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_10yyyyyyxxyyx(), r4_10yyyyyyxxyyy()}}}, r4_10yyyyyyxy()}, r4_10yyyyyyy()}}}}, T.foot(), r4_10yym(), Nil{}, r4_10yyxm(), r4_10yyym(), r4_10yyxe(), r4_10yyye(), r4_10yyx_ok(), r4_10yyy_ok())

def r4_10y_ok() -> M.Yes(B.check(B.Cut{3n, B.Lets{B.Sand{}}, r4_10yx(), B.Cut{3n, B.Lets{B.Coal{}}, r4_10yyx(), B.Cut{3n, B.Trays{}, r4_10yyyx(), B.Cut{3n, B.Ends{}, r4_10yyyyx(), B.Cut{3n, B.Overs{}, r4_10yyyyyx(), B.Cut{3n, B.To{5n}, B.Cut{2n, B.Dead{}, B.Cut{4n, B.To{2n}, r4_10yyyyyyxxx(), B.Cut{5n, B.Belts{}, r4_10yyyyyyxxyx(), B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_10yyyyyyxxyyx(), r4_10yyyyyyxxyyy()}}}, r4_10yyyyyyxy()}, r4_10yyyyyyy()}}}}}}, T.foot(), r4_10ym(), Nil{})):
  C.cut_ok(3n, B.Lets{B.Sand{}}, r4_10yx(), B.Cut{3n, B.Lets{B.Coal{}}, r4_10yyx(), B.Cut{3n, B.Trays{}, r4_10yyyx(), B.Cut{3n, B.Ends{}, r4_10yyyyx(), B.Cut{3n, B.Overs{}, r4_10yyyyyx(), B.Cut{3n, B.To{5n}, B.Cut{2n, B.Dead{}, B.Cut{4n, B.To{2n}, r4_10yyyyyyxxx(), B.Cut{5n, B.Belts{}, r4_10yyyyyyxxyx(), B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_10yyyyyyxxyyx(), r4_10yyyyyyxxyyy()}}}, r4_10yyyyyyxy()}, r4_10yyyyyyy()}}}}}, T.foot(), r4_10ym(), Nil{}, r4_10yxm(), r4_10yym(), r4_10yxe(), r4_10yye(), r4_10yx_ok(), r4_10yy_ok())

def r4_10_ok() -> M.Yes(B.check(B.Cut{3n, B.Frees{}, r4_10x(), B.Cut{3n, B.Lets{B.Sand{}}, r4_10yx(), B.Cut{3n, B.Lets{B.Coal{}}, r4_10yyx(), B.Cut{3n, B.Trays{}, r4_10yyyx(), B.Cut{3n, B.Ends{}, r4_10yyyyx(), B.Cut{3n, B.Overs{}, r4_10yyyyyx(), B.Cut{3n, B.To{5n}, B.Cut{2n, B.Dead{}, B.Cut{4n, B.To{2n}, r4_10yyyyyyxxx(), B.Cut{5n, B.Belts{}, r4_10yyyyyyxxyx(), B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_10yyyyyyxxyyx(), r4_10yyyyyyxxyyy()}}}, r4_10yyyyyyxy()}, r4_10yyyyyyy()}}}}}}}, T.foot(), r4_10m(), Nil{})):
  C.cut_ok(3n, B.Frees{}, r4_10x(), B.Cut{3n, B.Lets{B.Sand{}}, r4_10yx(), B.Cut{3n, B.Lets{B.Coal{}}, r4_10yyx(), B.Cut{3n, B.Trays{}, r4_10yyyx(), B.Cut{3n, B.Ends{}, r4_10yyyyx(), B.Cut{3n, B.Overs{}, r4_10yyyyyx(), B.Cut{3n, B.To{5n}, B.Cut{2n, B.Dead{}, B.Cut{4n, B.To{2n}, r4_10yyyyyyxxx(), B.Cut{5n, B.Belts{}, r4_10yyyyyyxxyx(), B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_10yyyyyyxxyyx(), r4_10yyyyyyxxyyy()}}}, r4_10yyyyyyxy()}, r4_10yyyyyyy()}}}}}}, T.foot(), r4_10m(), Nil{}, r4_10xm(), r4_10ym(), r4_10xe(), r4_10ye(), r4_10x_ok(), r4_10y_ok())

def r4_11m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_11e() -> {r4_11m() == B.meld(T.a4(), T.b11()) : +List<B.Mask>}:
  {==}

def r4_11xm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_11xe() -> {r4_11xm() == B.cut(r4_11m(), 2n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r4_11x() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Points{Game.West{}}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 2n}, B.Cut{4n, B.To{0n}, B.Gap{0n, Game.South{}, B.Outs{}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Cut{1n, B.Sorts{}, B.Starve{B.Sil{}, 3n}, B.Cut{1n, B.Unls{}, B.Starve{B.Sil{}, 3n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, B.Starve{B.Sil{}, 0n}, B.Cut{1n, B.Hubs{}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Cut{1n, B.Overs{}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.North{}, 1n}]}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}}}}}}}}}, B.Starve{B.Sil{}, 3n}}}}}}}}}}

def r4_11x_ok() -> M.Yes(B.check(r4_11x(), T.foot(), r4_11xm(), Nil{})):
  {==}

def r4_11ym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_11ye() -> {r4_11ym() == B.cut(r4_11m(), 2n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_11yxe() -> {r4_11yxm() == B.cut(r4_11ym(), 3n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r4_11yxxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_11yxxe() -> {r4_11yxxm() == B.cut(r4_11yxm(), 2n, B.Crosses{}, True{}) : +List<B.Mask>}:
  {==}

def r4_11yxx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r4_11yxx_ok() -> M.Yes(B.check(r4_11yxx(), T.foot(), r4_11yxxm(), Nil{})):
  {==}

def r4_11yxym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_11yxye() -> {r4_11yxym() == B.cut(r4_11yxm(), 2n, B.Crosses{}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yxyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_11yxyxe() -> {r4_11yxyxm() == B.cut(r4_11yxym(), 2n, B.Links{}, True{}) : +List<B.Mask>}:
  {==}

def r4_11yxyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r4_11yxyx_ok() -> M.Yes(B.check(r4_11yxyx(), T.foot(), r4_11yxyxm(), Nil{})):
  {==}

def r4_11yxyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_11yxyye() -> {r4_11yxyym() == B.cut(r4_11yxym(), 2n, B.Links{}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yxyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Belt{Game.North{}}, B.Arm{Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_11yxyyxe() -> {r4_11yxyyxm() == B.cut(r4_11yxyym(), 2n, B.Points{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_11yxyyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r4_11yxyyx_ok() -> M.Yes(B.check(r4_11yxyyx(), T.foot(), r4_11yxyyxm(), Nil{})):
  {==}

def r4_11yxyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_11yxyyye() -> {r4_11yxyyym() == B.cut(r4_11yxyym(), 2n, B.Points{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yxyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Belt{Game.West{}}, B.Arm{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_11yxyyyxe() -> {r4_11yxyyyxm() == B.cut(r4_11yxyyym(), 2n, B.Points{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_11yxyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r4_11yxyyyx_ok() -> M.Yes(B.check(r4_11yxyyyx(), T.foot(), r4_11yxyyyxm(), Nil{})):
  {==}

def r4_11yxyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_11yxyyyye() -> {r4_11yxyyyym() == B.cut(r4_11yxyyym(), 2n, B.Points{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yxyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Belt{Game.South{}}, B.Arm{Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_11yxyyyyxe() -> {r4_11yxyyyyxm() == B.cut(r4_11yxyyyym(), 2n, B.Points{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_11yxyyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r4_11yxyyyyx_ok() -> M.Yes(B.check(r4_11yxyyyyx(), T.foot(), r4_11yxyyyyxm(), Nil{})):
  {==}

def r4_11yxyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_11yxyyyyye() -> {r4_11yxyyyyym() == B.cut(r4_11yxyyyym(), 2n, B.Points{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yxyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{True{}, False{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{True{}, False{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_11yxyyyyyxe() -> {r4_11yxyyyyyxm() == B.cut(r4_11yxyyyyym(), 2n, B.Passes{B.Coal{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_11yxyyyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r4_11yxyyyyyx_ok() -> M.Yes(B.check(r4_11yxyyyyyx(), T.foot(), r4_11yxyyyyyxm(), Nil{})):
  {==}

def r4_11yxyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_11yxyyyyyye() -> {r4_11yxyyyyyym() == B.cut(r4_11yxyyyyym(), 2n, B.Passes{B.Coal{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yxyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, True{}, False{}}, B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_11yxyyyyyyxe() -> {r4_11yxyyyyyyxm() == B.cut(r4_11yxyyyyyym(), 2n, B.Passes{B.Sand{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_11yxyyyyyyx() -> B.Tree:
  B.Starve{B.Sand{}, 2n}

def r4_11yxyyyyyyx_ok() -> M.Yes(B.check(r4_11yxyyyyyyx(), T.foot(), r4_11yxyyyyyyxm(), Nil{})):
  {==}

def r4_11yxyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_11yxyyyyyyye() -> {r4_11yxyyyyyyym() == B.cut(r4_11yxyyyyyym(), 2n, B.Passes{B.Sand{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yxyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_11yxyyyyyyyxe() -> {r4_11yxyyyyyyyxm() == B.gap(r4_11yxyyyyyyym(), 2n, Game.South{}, B.Of{B.Sand{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_11yxyyyyyyyx() -> B.Tree:
  B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Trays{}, B.Starve{B.Coal{}, 2n}, B.Cut{4n, B.To{0n}, B.Gap{0n, Game.South{}, B.Outs{}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Cut{1n, B.Sorts{}, B.Starve{B.Sil{}, 2n}, B.Cut{1n, B.Unls{}, B.Starve{B.Sil{}, 2n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, B.Starve{B.Sil{}, 0n}, B.Cut{1n, B.Hubs{}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Cut{1n, B.Overs{}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.North{}, 1n}]}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}}}}}}}}}, B.Starve{B.Sil{}, 2n}}}}}}}

def r4_11yxyyyyyyyx_ok() -> M.Yes(B.check(r4_11yxyyyyyyyx(), T.foot(), r4_11yxyyyyyyyxm(), Nil{})):
  {==}

def r4_11yxyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_11yxyyyyyyyye() -> {r4_11yxyyyyyyyym() == B.gap(r4_11yxyyyyyyym(), 2n, Game.South{}, B.Of{B.Sand{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yxyyyyyyyy() -> B.Tree:
  B.Cut{2n, B.Hubs{}, B.Starve{B.Sand{}, 2n}, B.Cut{2n, B.Overs{}, B.Starve{B.Sand{}, 2n}, B.Cut{2n, B.Gates{}, B.Starve{B.Sand{}, 2n}, B.Cut{2n, B.Belts{}, B.Starve{B.Sand{}, 2n}, B.Cut{2n, B.Trays{}, B.Starve{B.Sand{}, 2n}, B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, B.Starve{B.Sil{}, 0n}, B.Cut{1n, B.Hubs{}, B.Starve{B.Sil{}, 0n}, B.Cut{1n, B.Overs{}, B.Starve{B.Sil{}, 0n}, B.Cut{1n, B.Gates{}, B.Starve{B.Sil{}, 0n}, B.Cut{1n, B.Unls{}, B.Starve{B.Sil{}, 0n}, B.Cut{1n, B.Belts{}, B.Starve{B.Sil{}, 0n}, B.Cut{4n, B.To{0n}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Starve{B.Coal{}, 0n}}}}}}}}}}, B.Gap{1n, Game.North{}, B.Ins{}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, B.Starve{B.Sil{}, 0n}, B.Cut{1n, B.Hubs{}, B.Starve{B.Sil{}, 0n}, B.Cut{1n, B.Overs{}, B.Starve{B.Sil{}, 0n}, B.Cut{1n, B.Gates{}, B.Starve{B.Sil{}, 0n}, B.Cut{1n, B.Unls{}, B.Starve{B.Sil{}, 0n}, B.Cut{1n, B.Belts{}, B.Starve{B.Sil{}, 0n}, B.Cut{4n, B.To{0n}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Starve{B.Sand{}, 0n}}}}}}}}}}, B.Cut{4n, B.To{0n}, B.Gap{0n, Game.South{}, B.Outs{}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Cut{1n, B.Sorts{}, B.Starve{B.Sil{}, 3n}, B.Cut{1n, B.Unls{}, B.Starve{B.Sil{}, 3n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Cut{1n, B.Hubs{}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Cut{1n, B.Overs{}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.North{}, 1n}]}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}}}}}}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}

def r4_11yxyyyyyyyy_ok() -> M.Yes(B.check(r4_11yxyyyyyyyy(), T.foot(), r4_11yxyyyyyyyym(), Nil{})):
  {==}

def r4_11yxyyyyyyy_ok() -> M.Yes(B.check(B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r4_11yxyyyyyyyx(), r4_11yxyyyyyyyy()}, T.foot(), r4_11yxyyyyyyym(), Nil{})):
  C.gap_ok(2n, Game.South{}, B.Of{B.Sand{}}, r4_11yxyyyyyyyx(), r4_11yxyyyyyyyy(), T.foot(), r4_11yxyyyyyyym(), Nil{}, r4_11yxyyyyyyyxm(), r4_11yxyyyyyyyym(), r4_11yxyyyyyyyxe(), r4_11yxyyyyyyyye(), r4_11yxyyyyyyyx_ok(), r4_11yxyyyyyyyy_ok())

def r4_11yxyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Passes{B.Sand{}}, r4_11yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r4_11yxyyyyyyyx(), r4_11yxyyyyyyyy()}}, T.foot(), r4_11yxyyyyyym(), Nil{})):
  C.cut_ok(2n, B.Passes{B.Sand{}}, r4_11yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r4_11yxyyyyyyyx(), r4_11yxyyyyyyyy()}, T.foot(), r4_11yxyyyyyym(), Nil{}, r4_11yxyyyyyyxm(), r4_11yxyyyyyyym(), r4_11yxyyyyyyxe(), r4_11yxyyyyyyye(), r4_11yxyyyyyyx_ok(), r4_11yxyyyyyyy_ok())

def r4_11yxyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Passes{B.Coal{}}, r4_11yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_11yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r4_11yxyyyyyyyx(), r4_11yxyyyyyyyy()}}}, T.foot(), r4_11yxyyyyym(), Nil{})):
  C.cut_ok(2n, B.Passes{B.Coal{}}, r4_11yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_11yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r4_11yxyyyyyyyx(), r4_11yxyyyyyyyy()}}, T.foot(), r4_11yxyyyyym(), Nil{}, r4_11yxyyyyyxm(), r4_11yxyyyyyym(), r4_11yxyyyyyxe(), r4_11yxyyyyyye(), r4_11yxyyyyyx_ok(), r4_11yxyyyyyy_ok())

def r4_11yxyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Points{Game.South{}}, r4_11yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_11yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_11yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r4_11yxyyyyyyyx(), r4_11yxyyyyyyyy()}}}}, T.foot(), r4_11yxyyyym(), Nil{})):
  C.cut_ok(2n, B.Points{Game.South{}}, r4_11yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_11yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_11yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r4_11yxyyyyyyyx(), r4_11yxyyyyyyyy()}}}, T.foot(), r4_11yxyyyym(), Nil{}, r4_11yxyyyyxm(), r4_11yxyyyyym(), r4_11yxyyyyxe(), r4_11yxyyyyye(), r4_11yxyyyyx_ok(), r4_11yxyyyyy_ok())

def r4_11yxyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Points{Game.West{}}, r4_11yxyyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_11yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_11yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_11yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r4_11yxyyyyyyyx(), r4_11yxyyyyyyyy()}}}}}, T.foot(), r4_11yxyyym(), Nil{})):
  C.cut_ok(2n, B.Points{Game.West{}}, r4_11yxyyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_11yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_11yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_11yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r4_11yxyyyyyyyx(), r4_11yxyyyyyyyy()}}}}, T.foot(), r4_11yxyyym(), Nil{}, r4_11yxyyyxm(), r4_11yxyyyym(), r4_11yxyyyxe(), r4_11yxyyyye(), r4_11yxyyyx_ok(), r4_11yxyyyy_ok())

def r4_11yxyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Points{Game.North{}}, r4_11yxyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yxyyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_11yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_11yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_11yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r4_11yxyyyyyyyx(), r4_11yxyyyyyyyy()}}}}}}, T.foot(), r4_11yxyym(), Nil{})):
  C.cut_ok(2n, B.Points{Game.North{}}, r4_11yxyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yxyyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_11yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_11yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_11yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r4_11yxyyyyyyyx(), r4_11yxyyyyyyyy()}}}}}, T.foot(), r4_11yxyym(), Nil{}, r4_11yxyyxm(), r4_11yxyyym(), r4_11yxyyxe(), r4_11yxyyye(), r4_11yxyyx_ok(), r4_11yxyyy_ok())

def r4_11yxy_ok() -> M.Yes(B.check(B.Cut{2n, B.Links{}, r4_11yxyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yxyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yxyyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_11yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_11yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_11yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r4_11yxyyyyyyyx(), r4_11yxyyyyyyyy()}}}}}}}, T.foot(), r4_11yxym(), Nil{})):
  C.cut_ok(2n, B.Links{}, r4_11yxyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yxyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yxyyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_11yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_11yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_11yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r4_11yxyyyyyyyx(), r4_11yxyyyyyyyy()}}}}}}, T.foot(), r4_11yxym(), Nil{}, r4_11yxyxm(), r4_11yxyym(), r4_11yxyxe(), r4_11yxyye(), r4_11yxyx_ok(), r4_11yxyy_ok())

def r4_11yx_ok() -> M.Yes(B.check(B.Cut{2n, B.Crosses{}, r4_11yxx(), B.Cut{2n, B.Links{}, r4_11yxyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yxyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yxyyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_11yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_11yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_11yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r4_11yxyyyyyyyx(), r4_11yxyyyyyyyy()}}}}}}}}, T.foot(), r4_11yxm(), Nil{})):
  C.cut_ok(2n, B.Crosses{}, r4_11yxx(), B.Cut{2n, B.Links{}, r4_11yxyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yxyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yxyyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_11yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_11yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_11yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r4_11yxyyyyyyyx(), r4_11yxyyyyyyyy()}}}}}}}, T.foot(), r4_11yxm(), Nil{}, r4_11yxxm(), r4_11yxym(), r4_11yxxe(), r4_11yxye(), r4_11yxx_ok(), r4_11yxy_ok())

def r4_11yym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_11yye() -> {r4_11yym() == B.cut(r4_11ym(), 3n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yy() -> B.Tree:
  B.Full{}

def r4_11yy_ok() -> M.Yes(B.check(r4_11yy(), T.foot(), r4_11yym(), Nil{})):
  {==}

def r4_11y_ok() -> M.Yes(B.check(B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r4_11yxx(), B.Cut{2n, B.Links{}, r4_11yxyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yxyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yxyyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_11yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_11yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_11yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r4_11yxyyyyyyyx(), r4_11yxyyyyyyyy()}}}}}}}}, r4_11yy()}, T.foot(), r4_11ym(), Nil{})):
  C.cut_ok(3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r4_11yxx(), B.Cut{2n, B.Links{}, r4_11yxyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yxyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yxyyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_11yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_11yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_11yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r4_11yxyyyyyyyx(), r4_11yxyyyyyyyy()}}}}}}}}, r4_11yy(), T.foot(), r4_11ym(), Nil{}, r4_11yxm(), r4_11yym(), r4_11yxe(), r4_11yye(), r4_11yx_ok(), r4_11yy_ok())

def r4_11_ok() -> M.Yes(B.check(B.Cut{2n, B.Dead{}, r4_11x(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r4_11yxx(), B.Cut{2n, B.Links{}, r4_11yxyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yxyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yxyyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_11yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_11yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_11yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r4_11yxyyyyyyyx(), r4_11yxyyyyyyyy()}}}}}}}}, r4_11yy()}}, T.foot(), r4_11m(), Nil{})):
  C.cut_ok(2n, B.Dead{}, r4_11x(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r4_11yxx(), B.Cut{2n, B.Links{}, r4_11yxyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yxyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yxyyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_11yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_11yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_11yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r4_11yxyyyyyyyx(), r4_11yxyyyyyyyy()}}}}}}}}, r4_11yy()}, T.foot(), r4_11m(), Nil{}, r4_11xm(), r4_11ym(), r4_11xe(), r4_11ye(), r4_11x_ok(), r4_11y_ok())

def row4() -> +List<B.Tree>:
  [r4_0(), B.Cut{3n, B.Dead{}, r4_1x(), r4_1y()}, r4_2(), r4_3(), B.Cut{3n, B.Frees{}, r4_4x(), B.Cut{3n, B.Lets{B.Sand{}}, r4_4yx(), B.Cut{3n, B.Lets{B.Coal{}}, r4_4yyx(), B.Cut{3n, B.Trays{}, r4_4yyyx(), B.Cut{3n, B.Ends{}, r4_4yyyyx(), B.Cut{3n, B.Overs{}, r4_4yyyyyx(), B.Cut{3n, B.To{5n}, r4_4yyyyyyx(), B.Cut{3n, B.To{2n}, r4_4yyyyyyyx(), B.Cut{3n, B.To{1n}, r4_4yyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_4yyyyyyyyyx(), B.Cut{3n, B.Armed{Game.South{}}, r4_4yyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_4yyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_4yyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.West{}}, r4_4yyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.North{}}, r4_4yyyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.East{}}, r4_4yyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_4yyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_4yyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_4yyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}}}}}}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r4_5xx(), B.Cut{2n, B.Crosses{}, r4_5xyx(), B.Cut{2n, B.Links{}, r4_5xyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_5xyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_5xyyyyx(), r4_5xyyyyy()}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r4_5yxx(), B.Cut{3n, B.Links{}, r4_5yxyx(), B.Cut{3n, B.Points{Game.North{}}, r4_5yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_5yxyyyx(), r4_5yxyyyy()}}}}, r4_5yy()}}, r4_6(), r4_7(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r4_8xx(), B.Cut{2n, B.Crosses{}, r4_8xyx(), B.Cut{2n, B.Links{}, r4_8xyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_8xyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_8xyyyyx(), r4_8xyyyyy()}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r4_8yxx(), B.Cut{3n, B.Links{}, r4_8yxyx(), B.Cut{3n, B.Points{Game.North{}}, r4_8yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_8yxyyyx(), r4_8yxyyyy()}}}}, r4_8yy()}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Dead{}, r4_9xx(), B.Cut{3n, B.Crosses{}, r4_9xyx(), B.Cut{3n, B.Links{}, r4_9xyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_9xyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_9xyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_9xyyyyyx(), r4_9xyyyyyy()}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r4_9yxx(), B.Cut{2n, B.Points{Game.North{}}, r4_9yxyx(), B.Cut{2n, B.Points{Game.West{}}, r4_9yxyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_9yxyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_9yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_9yxyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_9yxyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_9yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_9yxyyyyyyyyx(), r4_9yxyyyyyyyyy()}}}}}}}}}, r4_9yy()}}, B.Cut{3n, B.Frees{}, r4_10x(), B.Cut{3n, B.Lets{B.Sand{}}, r4_10yx(), B.Cut{3n, B.Lets{B.Coal{}}, r4_10yyx(), B.Cut{3n, B.Trays{}, r4_10yyyx(), B.Cut{3n, B.Ends{}, r4_10yyyyx(), B.Cut{3n, B.Overs{}, r4_10yyyyyx(), B.Cut{3n, B.To{5n}, B.Cut{2n, B.Dead{}, B.Cut{4n, B.To{2n}, r4_10yyyyyyxxx(), B.Cut{5n, B.Belts{}, r4_10yyyyyyxxyx(), B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_10yyyyyyxxyyx(), r4_10yyyyyyxxyyy()}}}, r4_10yyyyyyxy()}, r4_10yyyyyyy()}}}}}}}, B.Cut{2n, B.Dead{}, r4_11x(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r4_11yxx(), B.Cut{2n, B.Links{}, r4_11yxyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yxyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yxyyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_11yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_11yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_11yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r4_11yxyyyyyyyx(), r4_11yxyyyyyyyy()}}}}}}}}, r4_11yy()}}]

def row4_is() -> {[r4_0(), B.Cut{3n, B.Dead{}, r4_1x(), r4_1y()}, r4_2(), r4_3(), B.Cut{3n, B.Frees{}, r4_4x(), B.Cut{3n, B.Lets{B.Sand{}}, r4_4yx(), B.Cut{3n, B.Lets{B.Coal{}}, r4_4yyx(), B.Cut{3n, B.Trays{}, r4_4yyyx(), B.Cut{3n, B.Ends{}, r4_4yyyyx(), B.Cut{3n, B.Overs{}, r4_4yyyyyx(), B.Cut{3n, B.To{5n}, r4_4yyyyyyx(), B.Cut{3n, B.To{2n}, r4_4yyyyyyyx(), B.Cut{3n, B.To{1n}, r4_4yyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_4yyyyyyyyyx(), B.Cut{3n, B.Armed{Game.South{}}, r4_4yyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_4yyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_4yyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.West{}}, r4_4yyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.North{}}, r4_4yyyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.East{}}, r4_4yyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_4yyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_4yyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_4yyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}}}}}}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r4_5xx(), B.Cut{2n, B.Crosses{}, r4_5xyx(), B.Cut{2n, B.Links{}, r4_5xyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_5xyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_5xyyyyx(), r4_5xyyyyy()}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r4_5yxx(), B.Cut{3n, B.Links{}, r4_5yxyx(), B.Cut{3n, B.Points{Game.North{}}, r4_5yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_5yxyyyx(), r4_5yxyyyy()}}}}, r4_5yy()}}, r4_6(), r4_7(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r4_8xx(), B.Cut{2n, B.Crosses{}, r4_8xyx(), B.Cut{2n, B.Links{}, r4_8xyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_8xyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_8xyyyyx(), r4_8xyyyyy()}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r4_8yxx(), B.Cut{3n, B.Links{}, r4_8yxyx(), B.Cut{3n, B.Points{Game.North{}}, r4_8yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_8yxyyyx(), r4_8yxyyyy()}}}}, r4_8yy()}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Dead{}, r4_9xx(), B.Cut{3n, B.Crosses{}, r4_9xyx(), B.Cut{3n, B.Links{}, r4_9xyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_9xyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_9xyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_9xyyyyyx(), r4_9xyyyyyy()}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r4_9yxx(), B.Cut{2n, B.Points{Game.North{}}, r4_9yxyx(), B.Cut{2n, B.Points{Game.West{}}, r4_9yxyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_9yxyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_9yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_9yxyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_9yxyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_9yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_9yxyyyyyyyyx(), r4_9yxyyyyyyyyy()}}}}}}}}}, r4_9yy()}}, B.Cut{3n, B.Frees{}, r4_10x(), B.Cut{3n, B.Lets{B.Sand{}}, r4_10yx(), B.Cut{3n, B.Lets{B.Coal{}}, r4_10yyx(), B.Cut{3n, B.Trays{}, r4_10yyyx(), B.Cut{3n, B.Ends{}, r4_10yyyyx(), B.Cut{3n, B.Overs{}, r4_10yyyyyx(), B.Cut{3n, B.To{5n}, B.Cut{2n, B.Dead{}, B.Cut{4n, B.To{2n}, r4_10yyyyyyxxx(), B.Cut{5n, B.Belts{}, r4_10yyyyyyxxyx(), B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_10yyyyyyxxyyx(), r4_10yyyyyyxxyyy()}}}, r4_10yyyyyyxy()}, r4_10yyyyyyy()}}}}}}}, B.Cut{2n, B.Dead{}, r4_11x(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r4_11yxx(), B.Cut{2n, B.Links{}, r4_11yxyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yxyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yxyyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_11yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_11yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_11yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r4_11yxyyyyyyyx(), r4_11yxyyyyyyyy()}}}}}}}}, r4_11yy()}}] == row4() : +List<B.Tree>}:
  {==}

def row4_bs() -> {[T.b0(), T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()] == T.bs() : +List<+List<B.Mask>>}:
  {==}

def row4_ok() -> M.Yes(B.row(row4(), T.foot(), T.a4(), T.bs())):
  %row4_is() : M.Yes(B.row(_, T.foot(), T.a4(), T.bs()))
  %row4_bs() : M.Yes(B.row([r4_0(), B.Cut{3n, B.Dead{}, r4_1x(), r4_1y()}, r4_2(), r4_3(), B.Cut{3n, B.Frees{}, r4_4x(), B.Cut{3n, B.Lets{B.Sand{}}, r4_4yx(), B.Cut{3n, B.Lets{B.Coal{}}, r4_4yyx(), B.Cut{3n, B.Trays{}, r4_4yyyx(), B.Cut{3n, B.Ends{}, r4_4yyyyx(), B.Cut{3n, B.Overs{}, r4_4yyyyyx(), B.Cut{3n, B.To{5n}, r4_4yyyyyyx(), B.Cut{3n, B.To{2n}, r4_4yyyyyyyx(), B.Cut{3n, B.To{1n}, r4_4yyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_4yyyyyyyyyx(), B.Cut{3n, B.Armed{Game.South{}}, r4_4yyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_4yyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_4yyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.West{}}, r4_4yyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.North{}}, r4_4yyyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.East{}}, r4_4yyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_4yyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_4yyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_4yyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}}}}}}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r4_5xx(), B.Cut{2n, B.Crosses{}, r4_5xyx(), B.Cut{2n, B.Links{}, r4_5xyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_5xyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_5xyyyyx(), r4_5xyyyyy()}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r4_5yxx(), B.Cut{3n, B.Links{}, r4_5yxyx(), B.Cut{3n, B.Points{Game.North{}}, r4_5yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_5yxyyyx(), r4_5yxyyyy()}}}}, r4_5yy()}}, r4_6(), r4_7(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r4_8xx(), B.Cut{2n, B.Crosses{}, r4_8xyx(), B.Cut{2n, B.Links{}, r4_8xyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_8xyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_8xyyyyx(), r4_8xyyyyy()}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r4_8yxx(), B.Cut{3n, B.Links{}, r4_8yxyx(), B.Cut{3n, B.Points{Game.North{}}, r4_8yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_8yxyyyx(), r4_8yxyyyy()}}}}, r4_8yy()}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Dead{}, r4_9xx(), B.Cut{3n, B.Crosses{}, r4_9xyx(), B.Cut{3n, B.Links{}, r4_9xyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_9xyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_9xyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_9xyyyyyx(), r4_9xyyyyyy()}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r4_9yxx(), B.Cut{2n, B.Points{Game.North{}}, r4_9yxyx(), B.Cut{2n, B.Points{Game.West{}}, r4_9yxyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_9yxyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_9yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_9yxyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_9yxyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_9yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_9yxyyyyyyyyx(), r4_9yxyyyyyyyyy()}}}}}}}}}, r4_9yy()}}, B.Cut{3n, B.Frees{}, r4_10x(), B.Cut{3n, B.Lets{B.Sand{}}, r4_10yx(), B.Cut{3n, B.Lets{B.Coal{}}, r4_10yyx(), B.Cut{3n, B.Trays{}, r4_10yyyx(), B.Cut{3n, B.Ends{}, r4_10yyyyx(), B.Cut{3n, B.Overs{}, r4_10yyyyyx(), B.Cut{3n, B.To{5n}, B.Cut{2n, B.Dead{}, B.Cut{4n, B.To{2n}, r4_10yyyyyyxxx(), B.Cut{5n, B.Belts{}, r4_10yyyyyyxxyx(), B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_10yyyyyyxxyyx(), r4_10yyyyyyxxyyy()}}}, r4_10yyyyyyxy()}, r4_10yyyyyyy()}}}}}}}, B.Cut{2n, B.Dead{}, r4_11x(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r4_11yxx(), B.Cut{2n, B.Links{}, r4_11yxyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yxyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yxyyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_11yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_11yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_11yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r4_11yxyyyyyyyx(), r4_11yxyyyyyyyy()}}}}}}}}, r4_11yy()}}], T.foot(), T.a4(), _))
  C.row_ok(r4_0(), [B.Cut{3n, B.Dead{}, r4_1x(), r4_1y()}, r4_2(), r4_3(), B.Cut{3n, B.Frees{}, r4_4x(), B.Cut{3n, B.Lets{B.Sand{}}, r4_4yx(), B.Cut{3n, B.Lets{B.Coal{}}, r4_4yyx(), B.Cut{3n, B.Trays{}, r4_4yyyx(), B.Cut{3n, B.Ends{}, r4_4yyyyx(), B.Cut{3n, B.Overs{}, r4_4yyyyyx(), B.Cut{3n, B.To{5n}, r4_4yyyyyyx(), B.Cut{3n, B.To{2n}, r4_4yyyyyyyx(), B.Cut{3n, B.To{1n}, r4_4yyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_4yyyyyyyyyx(), B.Cut{3n, B.Armed{Game.South{}}, r4_4yyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_4yyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_4yyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.West{}}, r4_4yyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.North{}}, r4_4yyyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.East{}}, r4_4yyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_4yyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_4yyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_4yyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}}}}}}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r4_5xx(), B.Cut{2n, B.Crosses{}, r4_5xyx(), B.Cut{2n, B.Links{}, r4_5xyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_5xyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_5xyyyyx(), r4_5xyyyyy()}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r4_5yxx(), B.Cut{3n, B.Links{}, r4_5yxyx(), B.Cut{3n, B.Points{Game.North{}}, r4_5yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_5yxyyyx(), r4_5yxyyyy()}}}}, r4_5yy()}}, r4_6(), r4_7(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r4_8xx(), B.Cut{2n, B.Crosses{}, r4_8xyx(), B.Cut{2n, B.Links{}, r4_8xyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_8xyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_8xyyyyx(), r4_8xyyyyy()}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r4_8yxx(), B.Cut{3n, B.Links{}, r4_8yxyx(), B.Cut{3n, B.Points{Game.North{}}, r4_8yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_8yxyyyx(), r4_8yxyyyy()}}}}, r4_8yy()}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Dead{}, r4_9xx(), B.Cut{3n, B.Crosses{}, r4_9xyx(), B.Cut{3n, B.Links{}, r4_9xyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_9xyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_9xyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_9xyyyyyx(), r4_9xyyyyyy()}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r4_9yxx(), B.Cut{2n, B.Points{Game.North{}}, r4_9yxyx(), B.Cut{2n, B.Points{Game.West{}}, r4_9yxyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_9yxyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_9yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_9yxyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_9yxyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_9yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_9yxyyyyyyyyx(), r4_9yxyyyyyyyyy()}}}}}}}}}, r4_9yy()}}, B.Cut{3n, B.Frees{}, r4_10x(), B.Cut{3n, B.Lets{B.Sand{}}, r4_10yx(), B.Cut{3n, B.Lets{B.Coal{}}, r4_10yyx(), B.Cut{3n, B.Trays{}, r4_10yyyx(), B.Cut{3n, B.Ends{}, r4_10yyyyx(), B.Cut{3n, B.Overs{}, r4_10yyyyyx(), B.Cut{3n, B.To{5n}, B.Cut{2n, B.Dead{}, B.Cut{4n, B.To{2n}, r4_10yyyyyyxxx(), B.Cut{5n, B.Belts{}, r4_10yyyyyyxxyx(), B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_10yyyyyyxxyyx(), r4_10yyyyyyxxyyy()}}}, r4_10yyyyyyxy()}, r4_10yyyyyyy()}}}}}}}, B.Cut{2n, B.Dead{}, r4_11x(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r4_11yxx(), B.Cut{2n, B.Links{}, r4_11yxyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yxyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yxyyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_11yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_11yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_11yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r4_11yxyyyyyyyx(), r4_11yxyyyyyyyy()}}}}}}}}, r4_11yy()}}], T.foot(), T.a4(), T.b0(), [T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r4_0m(), r4_0e(), r4_0_ok(), C.row_ok(B.Cut{3n, B.Dead{}, r4_1x(), r4_1y()}, [r4_2(), r4_3(), B.Cut{3n, B.Frees{}, r4_4x(), B.Cut{3n, B.Lets{B.Sand{}}, r4_4yx(), B.Cut{3n, B.Lets{B.Coal{}}, r4_4yyx(), B.Cut{3n, B.Trays{}, r4_4yyyx(), B.Cut{3n, B.Ends{}, r4_4yyyyx(), B.Cut{3n, B.Overs{}, r4_4yyyyyx(), B.Cut{3n, B.To{5n}, r4_4yyyyyyx(), B.Cut{3n, B.To{2n}, r4_4yyyyyyyx(), B.Cut{3n, B.To{1n}, r4_4yyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_4yyyyyyyyyx(), B.Cut{3n, B.Armed{Game.South{}}, r4_4yyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_4yyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_4yyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.West{}}, r4_4yyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.North{}}, r4_4yyyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.East{}}, r4_4yyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_4yyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_4yyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_4yyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}}}}}}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r4_5xx(), B.Cut{2n, B.Crosses{}, r4_5xyx(), B.Cut{2n, B.Links{}, r4_5xyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_5xyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_5xyyyyx(), r4_5xyyyyy()}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r4_5yxx(), B.Cut{3n, B.Links{}, r4_5yxyx(), B.Cut{3n, B.Points{Game.North{}}, r4_5yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_5yxyyyx(), r4_5yxyyyy()}}}}, r4_5yy()}}, r4_6(), r4_7(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r4_8xx(), B.Cut{2n, B.Crosses{}, r4_8xyx(), B.Cut{2n, B.Links{}, r4_8xyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_8xyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_8xyyyyx(), r4_8xyyyyy()}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r4_8yxx(), B.Cut{3n, B.Links{}, r4_8yxyx(), B.Cut{3n, B.Points{Game.North{}}, r4_8yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_8yxyyyx(), r4_8yxyyyy()}}}}, r4_8yy()}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Dead{}, r4_9xx(), B.Cut{3n, B.Crosses{}, r4_9xyx(), B.Cut{3n, B.Links{}, r4_9xyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_9xyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_9xyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_9xyyyyyx(), r4_9xyyyyyy()}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r4_9yxx(), B.Cut{2n, B.Points{Game.North{}}, r4_9yxyx(), B.Cut{2n, B.Points{Game.West{}}, r4_9yxyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_9yxyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_9yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_9yxyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_9yxyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_9yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_9yxyyyyyyyyx(), r4_9yxyyyyyyyyy()}}}}}}}}}, r4_9yy()}}, B.Cut{3n, B.Frees{}, r4_10x(), B.Cut{3n, B.Lets{B.Sand{}}, r4_10yx(), B.Cut{3n, B.Lets{B.Coal{}}, r4_10yyx(), B.Cut{3n, B.Trays{}, r4_10yyyx(), B.Cut{3n, B.Ends{}, r4_10yyyyx(), B.Cut{3n, B.Overs{}, r4_10yyyyyx(), B.Cut{3n, B.To{5n}, B.Cut{2n, B.Dead{}, B.Cut{4n, B.To{2n}, r4_10yyyyyyxxx(), B.Cut{5n, B.Belts{}, r4_10yyyyyyxxyx(), B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_10yyyyyyxxyyx(), r4_10yyyyyyxxyyy()}}}, r4_10yyyyyyxy()}, r4_10yyyyyyy()}}}}}}}, B.Cut{2n, B.Dead{}, r4_11x(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r4_11yxx(), B.Cut{2n, B.Links{}, r4_11yxyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yxyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yxyyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_11yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_11yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_11yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r4_11yxyyyyyyyx(), r4_11yxyyyyyyyy()}}}}}}}}, r4_11yy()}}], T.foot(), T.a4(), T.b1(), [T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r4_1m(), r4_1e(), r4_1_ok(), C.row_ok(r4_2(), [r4_3(), B.Cut{3n, B.Frees{}, r4_4x(), B.Cut{3n, B.Lets{B.Sand{}}, r4_4yx(), B.Cut{3n, B.Lets{B.Coal{}}, r4_4yyx(), B.Cut{3n, B.Trays{}, r4_4yyyx(), B.Cut{3n, B.Ends{}, r4_4yyyyx(), B.Cut{3n, B.Overs{}, r4_4yyyyyx(), B.Cut{3n, B.To{5n}, r4_4yyyyyyx(), B.Cut{3n, B.To{2n}, r4_4yyyyyyyx(), B.Cut{3n, B.To{1n}, r4_4yyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_4yyyyyyyyyx(), B.Cut{3n, B.Armed{Game.South{}}, r4_4yyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_4yyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_4yyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.West{}}, r4_4yyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.North{}}, r4_4yyyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.East{}}, r4_4yyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_4yyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_4yyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_4yyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}}}}}}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r4_5xx(), B.Cut{2n, B.Crosses{}, r4_5xyx(), B.Cut{2n, B.Links{}, r4_5xyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_5xyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_5xyyyyx(), r4_5xyyyyy()}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r4_5yxx(), B.Cut{3n, B.Links{}, r4_5yxyx(), B.Cut{3n, B.Points{Game.North{}}, r4_5yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_5yxyyyx(), r4_5yxyyyy()}}}}, r4_5yy()}}, r4_6(), r4_7(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r4_8xx(), B.Cut{2n, B.Crosses{}, r4_8xyx(), B.Cut{2n, B.Links{}, r4_8xyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_8xyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_8xyyyyx(), r4_8xyyyyy()}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r4_8yxx(), B.Cut{3n, B.Links{}, r4_8yxyx(), B.Cut{3n, B.Points{Game.North{}}, r4_8yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_8yxyyyx(), r4_8yxyyyy()}}}}, r4_8yy()}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Dead{}, r4_9xx(), B.Cut{3n, B.Crosses{}, r4_9xyx(), B.Cut{3n, B.Links{}, r4_9xyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_9xyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_9xyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_9xyyyyyx(), r4_9xyyyyyy()}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r4_9yxx(), B.Cut{2n, B.Points{Game.North{}}, r4_9yxyx(), B.Cut{2n, B.Points{Game.West{}}, r4_9yxyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_9yxyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_9yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_9yxyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_9yxyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_9yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_9yxyyyyyyyyx(), r4_9yxyyyyyyyyy()}}}}}}}}}, r4_9yy()}}, B.Cut{3n, B.Frees{}, r4_10x(), B.Cut{3n, B.Lets{B.Sand{}}, r4_10yx(), B.Cut{3n, B.Lets{B.Coal{}}, r4_10yyx(), B.Cut{3n, B.Trays{}, r4_10yyyx(), B.Cut{3n, B.Ends{}, r4_10yyyyx(), B.Cut{3n, B.Overs{}, r4_10yyyyyx(), B.Cut{3n, B.To{5n}, B.Cut{2n, B.Dead{}, B.Cut{4n, B.To{2n}, r4_10yyyyyyxxx(), B.Cut{5n, B.Belts{}, r4_10yyyyyyxxyx(), B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_10yyyyyyxxyyx(), r4_10yyyyyyxxyyy()}}}, r4_10yyyyyyxy()}, r4_10yyyyyyy()}}}}}}}, B.Cut{2n, B.Dead{}, r4_11x(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r4_11yxx(), B.Cut{2n, B.Links{}, r4_11yxyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yxyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yxyyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_11yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_11yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_11yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r4_11yxyyyyyyyx(), r4_11yxyyyyyyyy()}}}}}}}}, r4_11yy()}}], T.foot(), T.a4(), T.b2(), [T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r4_2m(), r4_2e(), r4_2_ok(), C.row_ok(r4_3(), [B.Cut{3n, B.Frees{}, r4_4x(), B.Cut{3n, B.Lets{B.Sand{}}, r4_4yx(), B.Cut{3n, B.Lets{B.Coal{}}, r4_4yyx(), B.Cut{3n, B.Trays{}, r4_4yyyx(), B.Cut{3n, B.Ends{}, r4_4yyyyx(), B.Cut{3n, B.Overs{}, r4_4yyyyyx(), B.Cut{3n, B.To{5n}, r4_4yyyyyyx(), B.Cut{3n, B.To{2n}, r4_4yyyyyyyx(), B.Cut{3n, B.To{1n}, r4_4yyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_4yyyyyyyyyx(), B.Cut{3n, B.Armed{Game.South{}}, r4_4yyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_4yyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_4yyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.West{}}, r4_4yyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.North{}}, r4_4yyyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.East{}}, r4_4yyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_4yyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_4yyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_4yyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}}}}}}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r4_5xx(), B.Cut{2n, B.Crosses{}, r4_5xyx(), B.Cut{2n, B.Links{}, r4_5xyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_5xyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_5xyyyyx(), r4_5xyyyyy()}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r4_5yxx(), B.Cut{3n, B.Links{}, r4_5yxyx(), B.Cut{3n, B.Points{Game.North{}}, r4_5yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_5yxyyyx(), r4_5yxyyyy()}}}}, r4_5yy()}}, r4_6(), r4_7(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r4_8xx(), B.Cut{2n, B.Crosses{}, r4_8xyx(), B.Cut{2n, B.Links{}, r4_8xyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_8xyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_8xyyyyx(), r4_8xyyyyy()}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r4_8yxx(), B.Cut{3n, B.Links{}, r4_8yxyx(), B.Cut{3n, B.Points{Game.North{}}, r4_8yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_8yxyyyx(), r4_8yxyyyy()}}}}, r4_8yy()}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Dead{}, r4_9xx(), B.Cut{3n, B.Crosses{}, r4_9xyx(), B.Cut{3n, B.Links{}, r4_9xyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_9xyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_9xyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_9xyyyyyx(), r4_9xyyyyyy()}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r4_9yxx(), B.Cut{2n, B.Points{Game.North{}}, r4_9yxyx(), B.Cut{2n, B.Points{Game.West{}}, r4_9yxyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_9yxyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_9yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_9yxyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_9yxyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_9yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_9yxyyyyyyyyx(), r4_9yxyyyyyyyyy()}}}}}}}}}, r4_9yy()}}, B.Cut{3n, B.Frees{}, r4_10x(), B.Cut{3n, B.Lets{B.Sand{}}, r4_10yx(), B.Cut{3n, B.Lets{B.Coal{}}, r4_10yyx(), B.Cut{3n, B.Trays{}, r4_10yyyx(), B.Cut{3n, B.Ends{}, r4_10yyyyx(), B.Cut{3n, B.Overs{}, r4_10yyyyyx(), B.Cut{3n, B.To{5n}, B.Cut{2n, B.Dead{}, B.Cut{4n, B.To{2n}, r4_10yyyyyyxxx(), B.Cut{5n, B.Belts{}, r4_10yyyyyyxxyx(), B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_10yyyyyyxxyyx(), r4_10yyyyyyxxyyy()}}}, r4_10yyyyyyxy()}, r4_10yyyyyyy()}}}}}}}, B.Cut{2n, B.Dead{}, r4_11x(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r4_11yxx(), B.Cut{2n, B.Links{}, r4_11yxyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yxyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yxyyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_11yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_11yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_11yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r4_11yxyyyyyyyx(), r4_11yxyyyyyyyy()}}}}}}}}, r4_11yy()}}], T.foot(), T.a4(), T.b3(), [T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r4_3m(), r4_3e(), r4_3_ok(), C.row_ok(B.Cut{3n, B.Frees{}, r4_4x(), B.Cut{3n, B.Lets{B.Sand{}}, r4_4yx(), B.Cut{3n, B.Lets{B.Coal{}}, r4_4yyx(), B.Cut{3n, B.Trays{}, r4_4yyyx(), B.Cut{3n, B.Ends{}, r4_4yyyyx(), B.Cut{3n, B.Overs{}, r4_4yyyyyx(), B.Cut{3n, B.To{5n}, r4_4yyyyyyx(), B.Cut{3n, B.To{2n}, r4_4yyyyyyyx(), B.Cut{3n, B.To{1n}, r4_4yyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_4yyyyyyyyyx(), B.Cut{3n, B.Armed{Game.South{}}, r4_4yyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_4yyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_4yyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.West{}}, r4_4yyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.North{}}, r4_4yyyyyyyyyyyyyyx(), B.Cut{3n, B.Armed{Game.East{}}, r4_4yyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_4yyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_4yyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_4yyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Belts{}, r4_4yyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Links{}, r4_4yyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Unls{}, r4_4yyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Crosses{}, r4_4yyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Hubs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyx(), B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxx(), B.Gap{4n, Game.South{}, B.Outs{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyx(), B.Gap{5n, Game.North{}, B.Shuts{}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyx(), B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyx(), r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyxyyyyy()}}}}}, r4_4yyyyyyyyyyyyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}}}}}}}}}}}}, [B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r4_5xx(), B.Cut{2n, B.Crosses{}, r4_5xyx(), B.Cut{2n, B.Links{}, r4_5xyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_5xyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_5xyyyyx(), r4_5xyyyyy()}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r4_5yxx(), B.Cut{3n, B.Links{}, r4_5yxyx(), B.Cut{3n, B.Points{Game.North{}}, r4_5yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_5yxyyyx(), r4_5yxyyyy()}}}}, r4_5yy()}}, r4_6(), r4_7(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r4_8xx(), B.Cut{2n, B.Crosses{}, r4_8xyx(), B.Cut{2n, B.Links{}, r4_8xyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_8xyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_8xyyyyx(), r4_8xyyyyy()}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r4_8yxx(), B.Cut{3n, B.Links{}, r4_8yxyx(), B.Cut{3n, B.Points{Game.North{}}, r4_8yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_8yxyyyx(), r4_8yxyyyy()}}}}, r4_8yy()}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Dead{}, r4_9xx(), B.Cut{3n, B.Crosses{}, r4_9xyx(), B.Cut{3n, B.Links{}, r4_9xyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_9xyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_9xyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_9xyyyyyx(), r4_9xyyyyyy()}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r4_9yxx(), B.Cut{2n, B.Points{Game.North{}}, r4_9yxyx(), B.Cut{2n, B.Points{Game.West{}}, r4_9yxyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_9yxyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_9yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_9yxyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_9yxyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_9yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_9yxyyyyyyyyx(), r4_9yxyyyyyyyyy()}}}}}}}}}, r4_9yy()}}, B.Cut{3n, B.Frees{}, r4_10x(), B.Cut{3n, B.Lets{B.Sand{}}, r4_10yx(), B.Cut{3n, B.Lets{B.Coal{}}, r4_10yyx(), B.Cut{3n, B.Trays{}, r4_10yyyx(), B.Cut{3n, B.Ends{}, r4_10yyyyx(), B.Cut{3n, B.Overs{}, r4_10yyyyyx(), B.Cut{3n, B.To{5n}, B.Cut{2n, B.Dead{}, B.Cut{4n, B.To{2n}, r4_10yyyyyyxxx(), B.Cut{5n, B.Belts{}, r4_10yyyyyyxxyx(), B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_10yyyyyyxxyyx(), r4_10yyyyyyxxyyy()}}}, r4_10yyyyyyxy()}, r4_10yyyyyyy()}}}}}}}, B.Cut{2n, B.Dead{}, r4_11x(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r4_11yxx(), B.Cut{2n, B.Links{}, r4_11yxyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yxyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yxyyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_11yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_11yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_11yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r4_11yxyyyyyyyx(), r4_11yxyyyyyyyy()}}}}}}}}, r4_11yy()}}], T.foot(), T.a4(), T.b4(), [T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r4_4m(), r4_4e(), r4_4_ok(), C.row_ok(B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r4_5xx(), B.Cut{2n, B.Crosses{}, r4_5xyx(), B.Cut{2n, B.Links{}, r4_5xyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_5xyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_5xyyyyx(), r4_5xyyyyy()}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r4_5yxx(), B.Cut{3n, B.Links{}, r4_5yxyx(), B.Cut{3n, B.Points{Game.North{}}, r4_5yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_5yxyyyx(), r4_5yxyyyy()}}}}, r4_5yy()}}, [r4_6(), r4_7(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r4_8xx(), B.Cut{2n, B.Crosses{}, r4_8xyx(), B.Cut{2n, B.Links{}, r4_8xyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_8xyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_8xyyyyx(), r4_8xyyyyy()}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r4_8yxx(), B.Cut{3n, B.Links{}, r4_8yxyx(), B.Cut{3n, B.Points{Game.North{}}, r4_8yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_8yxyyyx(), r4_8yxyyyy()}}}}, r4_8yy()}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Dead{}, r4_9xx(), B.Cut{3n, B.Crosses{}, r4_9xyx(), B.Cut{3n, B.Links{}, r4_9xyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_9xyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_9xyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_9xyyyyyx(), r4_9xyyyyyy()}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r4_9yxx(), B.Cut{2n, B.Points{Game.North{}}, r4_9yxyx(), B.Cut{2n, B.Points{Game.West{}}, r4_9yxyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_9yxyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_9yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_9yxyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_9yxyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_9yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_9yxyyyyyyyyx(), r4_9yxyyyyyyyyy()}}}}}}}}}, r4_9yy()}}, B.Cut{3n, B.Frees{}, r4_10x(), B.Cut{3n, B.Lets{B.Sand{}}, r4_10yx(), B.Cut{3n, B.Lets{B.Coal{}}, r4_10yyx(), B.Cut{3n, B.Trays{}, r4_10yyyx(), B.Cut{3n, B.Ends{}, r4_10yyyyx(), B.Cut{3n, B.Overs{}, r4_10yyyyyx(), B.Cut{3n, B.To{5n}, B.Cut{2n, B.Dead{}, B.Cut{4n, B.To{2n}, r4_10yyyyyyxxx(), B.Cut{5n, B.Belts{}, r4_10yyyyyyxxyx(), B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_10yyyyyyxxyyx(), r4_10yyyyyyxxyyy()}}}, r4_10yyyyyyxy()}, r4_10yyyyyyy()}}}}}}}, B.Cut{2n, B.Dead{}, r4_11x(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r4_11yxx(), B.Cut{2n, B.Links{}, r4_11yxyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yxyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yxyyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_11yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_11yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_11yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r4_11yxyyyyyyyx(), r4_11yxyyyyyyyy()}}}}}}}}, r4_11yy()}}], T.foot(), T.a4(), T.b5(), [T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r4_5m(), r4_5e(), r4_5_ok(), C.row_ok(r4_6(), [r4_7(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r4_8xx(), B.Cut{2n, B.Crosses{}, r4_8xyx(), B.Cut{2n, B.Links{}, r4_8xyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_8xyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_8xyyyyx(), r4_8xyyyyy()}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r4_8yxx(), B.Cut{3n, B.Links{}, r4_8yxyx(), B.Cut{3n, B.Points{Game.North{}}, r4_8yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_8yxyyyx(), r4_8yxyyyy()}}}}, r4_8yy()}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Dead{}, r4_9xx(), B.Cut{3n, B.Crosses{}, r4_9xyx(), B.Cut{3n, B.Links{}, r4_9xyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_9xyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_9xyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_9xyyyyyx(), r4_9xyyyyyy()}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r4_9yxx(), B.Cut{2n, B.Points{Game.North{}}, r4_9yxyx(), B.Cut{2n, B.Points{Game.West{}}, r4_9yxyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_9yxyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_9yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_9yxyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_9yxyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_9yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_9yxyyyyyyyyx(), r4_9yxyyyyyyyyy()}}}}}}}}}, r4_9yy()}}, B.Cut{3n, B.Frees{}, r4_10x(), B.Cut{3n, B.Lets{B.Sand{}}, r4_10yx(), B.Cut{3n, B.Lets{B.Coal{}}, r4_10yyx(), B.Cut{3n, B.Trays{}, r4_10yyyx(), B.Cut{3n, B.Ends{}, r4_10yyyyx(), B.Cut{3n, B.Overs{}, r4_10yyyyyx(), B.Cut{3n, B.To{5n}, B.Cut{2n, B.Dead{}, B.Cut{4n, B.To{2n}, r4_10yyyyyyxxx(), B.Cut{5n, B.Belts{}, r4_10yyyyyyxxyx(), B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_10yyyyyyxxyyx(), r4_10yyyyyyxxyyy()}}}, r4_10yyyyyyxy()}, r4_10yyyyyyy()}}}}}}}, B.Cut{2n, B.Dead{}, r4_11x(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r4_11yxx(), B.Cut{2n, B.Links{}, r4_11yxyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yxyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yxyyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_11yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_11yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_11yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r4_11yxyyyyyyyx(), r4_11yxyyyyyyyy()}}}}}}}}, r4_11yy()}}], T.foot(), T.a4(), T.b6(), [T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r4_6m(), r4_6e(), r4_6_ok(), C.row_ok(r4_7(), [B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r4_8xx(), B.Cut{2n, B.Crosses{}, r4_8xyx(), B.Cut{2n, B.Links{}, r4_8xyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_8xyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_8xyyyyx(), r4_8xyyyyy()}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r4_8yxx(), B.Cut{3n, B.Links{}, r4_8yxyx(), B.Cut{3n, B.Points{Game.North{}}, r4_8yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_8yxyyyx(), r4_8yxyyyy()}}}}, r4_8yy()}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Dead{}, r4_9xx(), B.Cut{3n, B.Crosses{}, r4_9xyx(), B.Cut{3n, B.Links{}, r4_9xyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_9xyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_9xyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_9xyyyyyx(), r4_9xyyyyyy()}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r4_9yxx(), B.Cut{2n, B.Points{Game.North{}}, r4_9yxyx(), B.Cut{2n, B.Points{Game.West{}}, r4_9yxyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_9yxyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_9yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_9yxyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_9yxyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_9yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_9yxyyyyyyyyx(), r4_9yxyyyyyyyyy()}}}}}}}}}, r4_9yy()}}, B.Cut{3n, B.Frees{}, r4_10x(), B.Cut{3n, B.Lets{B.Sand{}}, r4_10yx(), B.Cut{3n, B.Lets{B.Coal{}}, r4_10yyx(), B.Cut{3n, B.Trays{}, r4_10yyyx(), B.Cut{3n, B.Ends{}, r4_10yyyyx(), B.Cut{3n, B.Overs{}, r4_10yyyyyx(), B.Cut{3n, B.To{5n}, B.Cut{2n, B.Dead{}, B.Cut{4n, B.To{2n}, r4_10yyyyyyxxx(), B.Cut{5n, B.Belts{}, r4_10yyyyyyxxyx(), B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_10yyyyyyxxyyx(), r4_10yyyyyyxxyyy()}}}, r4_10yyyyyyxy()}, r4_10yyyyyyy()}}}}}}}, B.Cut{2n, B.Dead{}, r4_11x(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r4_11yxx(), B.Cut{2n, B.Links{}, r4_11yxyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yxyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yxyyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_11yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_11yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_11yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r4_11yxyyyyyyyx(), r4_11yxyyyyyyyy()}}}}}}}}, r4_11yy()}}], T.foot(), T.a4(), T.b7(), [T.b8(), T.b9(), T.b10(), T.b11()], r4_7m(), r4_7e(), r4_7_ok(), C.row_ok(B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r4_8xx(), B.Cut{2n, B.Crosses{}, r4_8xyx(), B.Cut{2n, B.Links{}, r4_8xyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_8xyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_8xyyyyx(), r4_8xyyyyy()}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r4_8yxx(), B.Cut{3n, B.Links{}, r4_8yxyx(), B.Cut{3n, B.Points{Game.North{}}, r4_8yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_8yxyyyx(), r4_8yxyyyy()}}}}, r4_8yy()}}, [B.Cut{2n, B.Dead{}, B.Cut{3n, B.Dead{}, r4_9xx(), B.Cut{3n, B.Crosses{}, r4_9xyx(), B.Cut{3n, B.Links{}, r4_9xyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_9xyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_9xyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_9xyyyyyx(), r4_9xyyyyyy()}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r4_9yxx(), B.Cut{2n, B.Points{Game.North{}}, r4_9yxyx(), B.Cut{2n, B.Points{Game.West{}}, r4_9yxyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_9yxyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_9yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_9yxyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_9yxyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_9yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_9yxyyyyyyyyx(), r4_9yxyyyyyyyyy()}}}}}}}}}, r4_9yy()}}, B.Cut{3n, B.Frees{}, r4_10x(), B.Cut{3n, B.Lets{B.Sand{}}, r4_10yx(), B.Cut{3n, B.Lets{B.Coal{}}, r4_10yyx(), B.Cut{3n, B.Trays{}, r4_10yyyx(), B.Cut{3n, B.Ends{}, r4_10yyyyx(), B.Cut{3n, B.Overs{}, r4_10yyyyyx(), B.Cut{3n, B.To{5n}, B.Cut{2n, B.Dead{}, B.Cut{4n, B.To{2n}, r4_10yyyyyyxxx(), B.Cut{5n, B.Belts{}, r4_10yyyyyyxxyx(), B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_10yyyyyyxxyyx(), r4_10yyyyyyxxyyy()}}}, r4_10yyyyyyxy()}, r4_10yyyyyyy()}}}}}}}, B.Cut{2n, B.Dead{}, r4_11x(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r4_11yxx(), B.Cut{2n, B.Links{}, r4_11yxyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yxyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yxyyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_11yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_11yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_11yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r4_11yxyyyyyyyx(), r4_11yxyyyyyyyy()}}}}}}}}, r4_11yy()}}], T.foot(), T.a4(), T.b8(), [T.b9(), T.b10(), T.b11()], r4_8m(), r4_8e(), r4_8_ok(), C.row_ok(B.Cut{2n, B.Dead{}, B.Cut{3n, B.Dead{}, r4_9xx(), B.Cut{3n, B.Crosses{}, r4_9xyx(), B.Cut{3n, B.Links{}, r4_9xyyx(), B.Cut{3n, B.Points{Game.North{}}, r4_9xyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_9xyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_9xyyyyyx(), r4_9xyyyyyy()}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r4_9yxx(), B.Cut{2n, B.Points{Game.North{}}, r4_9yxyx(), B.Cut{2n, B.Points{Game.West{}}, r4_9yxyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_9yxyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_9yxyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_9yxyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_9yxyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_9yxyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_9yxyyyyyyyyx(), r4_9yxyyyyyyyyy()}}}}}}}}}, r4_9yy()}}, [B.Cut{3n, B.Frees{}, r4_10x(), B.Cut{3n, B.Lets{B.Sand{}}, r4_10yx(), B.Cut{3n, B.Lets{B.Coal{}}, r4_10yyx(), B.Cut{3n, B.Trays{}, r4_10yyyx(), B.Cut{3n, B.Ends{}, r4_10yyyyx(), B.Cut{3n, B.Overs{}, r4_10yyyyyx(), B.Cut{3n, B.To{5n}, B.Cut{2n, B.Dead{}, B.Cut{4n, B.To{2n}, r4_10yyyyyyxxx(), B.Cut{5n, B.Belts{}, r4_10yyyyyyxxyx(), B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_10yyyyyyxxyyx(), r4_10yyyyyyxxyyy()}}}, r4_10yyyyyyxy()}, r4_10yyyyyyy()}}}}}}}, B.Cut{2n, B.Dead{}, r4_11x(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r4_11yxx(), B.Cut{2n, B.Links{}, r4_11yxyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yxyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yxyyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_11yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_11yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_11yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r4_11yxyyyyyyyx(), r4_11yxyyyyyyyy()}}}}}}}}, r4_11yy()}}], T.foot(), T.a4(), T.b9(), [T.b10(), T.b11()], r4_9m(), r4_9e(), r4_9_ok(), C.row_ok(B.Cut{3n, B.Frees{}, r4_10x(), B.Cut{3n, B.Lets{B.Sand{}}, r4_10yx(), B.Cut{3n, B.Lets{B.Coal{}}, r4_10yyx(), B.Cut{3n, B.Trays{}, r4_10yyyx(), B.Cut{3n, B.Ends{}, r4_10yyyyx(), B.Cut{3n, B.Overs{}, r4_10yyyyyx(), B.Cut{3n, B.To{5n}, B.Cut{2n, B.Dead{}, B.Cut{4n, B.To{2n}, r4_10yyyyyyxxx(), B.Cut{5n, B.Belts{}, r4_10yyyyyyxxyx(), B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, r4_10yyyyyyxxyyx(), r4_10yyyyyyxxyyy()}}}, r4_10yyyyyyxy()}, r4_10yyyyyyy()}}}}}}}, [B.Cut{2n, B.Dead{}, r4_11x(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r4_11yxx(), B.Cut{2n, B.Links{}, r4_11yxyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yxyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yxyyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_11yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_11yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_11yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r4_11yxyyyyyyyx(), r4_11yxyyyyyyyy()}}}}}}}}, r4_11yy()}}], T.foot(), T.a4(), T.b10(), [T.b11()], r4_10m(), r4_10e(), r4_10_ok(), C.row_ok(B.Cut{2n, B.Dead{}, r4_11x(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r4_11yxx(), B.Cut{2n, B.Links{}, r4_11yxyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yxyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yxyyyx(), B.Cut{2n, B.Points{Game.South{}}, r4_11yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r4_11yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r4_11yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r4_11yxyyyyyyyx(), r4_11yxyyyyyyyy()}}}}}}}}, r4_11yy()}}, [], T.foot(), T.a4(), T.b11(), [], r4_11m(), r4_11e(), r4_11_ok(), {==}))))))))))))

def r5_0m() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{4n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_0e() -> {r5_0m() == B.meld(T.a5(), T.b0()) : +List<B.Mask>}:
  {==}

def r5_0() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 3n}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 3n}}}}}}}}, B.Full{}}}

def r5_0_ok() -> M.Yes(B.check(r5_0(), T.foot(), r5_0m(), Nil{})):
  {==}

def r5_1m() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_1e() -> {r5_1m() == B.meld(T.a5(), T.b1()) : +List<B.Mask>}:
  {==}

def r5_1() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Cut{5n, B.To{1n}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Sil{}, 2n}}, B.Starve{B.Coal{}, 0n}}}}}, B.Cut{3n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Ends{}, B.Cut{5n, B.To{1n}, B.Starve{B.Sand{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 2n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{3n, Game.East{}, 0n}]}}}}, B.Starve{B.Sand{}, 0n}}}}}}}}}}}}}, B.Full{}}}

def r5_1_ok() -> M.Yes(B.check(r5_1(), T.foot(), r5_1m(), Nil{})):
  {==}

def r5_2m() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_2e() -> {r5_2m() == B.meld(T.a5(), T.b2()) : +List<B.Mask>}:
  {==}

def r5_2xm() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_2xe() -> {r5_2xm() == B.cut(r5_2m(), 2n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r5_2x() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Belts{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 2n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 2n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Cut{3n, B.Lets{B.Coal{}}, B.Cut{3n, B.Lets{B.Sand{}}, B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, B.Starve{B.Sil{}, 2n}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}]}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}

def r5_2x_ok() -> M.Yes(B.check(r5_2x(), T.foot(), r5_2xm(), Nil{})):
  {==}

def r5_2ym() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_2ye() -> {r5_2ym() == B.cut(r5_2m(), 2n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r5_2y() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 2n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 2n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Cut{2n, B.Lets{B.Coal{}}, B.Cut{2n, B.Lets{B.Sand{}}, B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, B.Starve{B.Sil{}, 2n}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}]}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}, B.Full{}}

def r5_2y_ok() -> M.Yes(B.check(r5_2y(), T.foot(), r5_2ym(), Nil{})):
  {==}

def r5_2_ok() -> M.Yes(B.check(B.Cut{2n, B.Dead{}, r5_2x(), r5_2y()}, T.foot(), r5_2m(), Nil{})):
  C.cut_ok(2n, B.Dead{}, r5_2x(), r5_2y(), T.foot(), r5_2m(), Nil{}, r5_2xm(), r5_2ym(), r5_2xe(), r5_2ye(), r5_2x_ok(), r5_2y_ok())

def r5_3m() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{5n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_3e() -> {r5_3m() == B.meld(T.a5(), T.b3()) : +List<B.Mask>}:
  {==}

def r5_3() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 3n}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 3n}}}}}}}}, B.Full{}}}

def r5_3_ok() -> M.Yes(B.check(r5_3(), T.foot(), r5_3m(), Nil{})):
  {==}

def r5_4m() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_4e() -> {r5_4m() == B.meld(T.a5(), T.b4()) : +List<B.Mask>}:
  {==}

def r5_4xm() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_4xe() -> {r5_4xm() == B.cut(r5_4m(), 3n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r5_4xxm() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_4xxe() -> {r5_4xxm() == B.cut(r5_4xm(), 2n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r5_4xx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r5_4xx_ok() -> M.Yes(B.check(r5_4xx(), T.foot(), r5_4xxm(), Nil{})):
  {==}

def r5_4xym() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_4xye() -> {r5_4xym() == B.cut(r5_4xm(), 2n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r5_4xyxm() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_4xyxe() -> {r5_4xyxm() == B.cut(r5_4xym(), 2n, B.Crosses{}, True{}) : +List<B.Mask>}:
  {==}

def r5_4xyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r5_4xyx_ok() -> M.Yes(B.check(r5_4xyx(), T.foot(), r5_4xyxm(), Nil{})):
  {==}

def r5_4xyym() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_4xyye() -> {r5_4xyym() == B.cut(r5_4xym(), 2n, B.Crosses{}, False{}) : +List<B.Mask>}:
  {==}

def r5_4xyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_4xyyxe() -> {r5_4xyyxm() == B.cut(r5_4xyym(), 2n, B.Links{}, True{}) : +List<B.Mask>}:
  {==}

def r5_4xyyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r5_4xyyx_ok() -> M.Yes(B.check(r5_4xyyx(), T.foot(), r5_4xyyxm(), Nil{})):
  {==}

def r5_4xyyym() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_4xyyye() -> {r5_4xyyym() == B.cut(r5_4xyym(), 2n, B.Links{}, False{}) : +List<B.Mask>}:
  {==}

def r5_4xyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Belt{Game.East{}}, B.Arm{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_4xyyyxe() -> {r5_4xyyyxm() == B.cut(r5_4xyyym(), 2n, B.Points{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_4xyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r5_4xyyyx_ok() -> M.Yes(B.check(r5_4xyyyx(), T.foot(), r5_4xyyyxm(), Nil{})):
  {==}

def r5_4xyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_4xyyyye() -> {r5_4xyyyym() == B.cut(r5_4xyyym(), 2n, B.Points{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_4xyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Belt{Game.North{}}, B.Arm{Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_4xyyyyxe() -> {r5_4xyyyyxm() == B.cut(r5_4xyyyym(), 2n, B.Points{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_4xyyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r5_4xyyyyx_ok() -> M.Yes(B.check(r5_4xyyyyx(), T.foot(), r5_4xyyyyxm(), Nil{})):
  {==}

def r5_4xyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_4xyyyyye() -> {r5_4xyyyyym() == B.cut(r5_4xyyyym(), 2n, B.Points{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_4xyyyyy() -> B.Tree:
  B.Cut{2n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Cut{2n, B.Lets{B.Coal{}}, B.Cut{2n, B.Lets{B.Sand{}}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 0n}}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Sand{}, 0n}}}}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}, B.Cut{2n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Unls{}, B.Cut{2n, B.Lets{B.Coal{}}, B.Cut{2n, B.Lets{B.Sand{}}, B.Gap{2n, Game.South{}, B.Outs{}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}]}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 0n}}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Sand{}, 0n}}}}}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Sand{}, 0n}}}}}}}}}

def r5_4xyyyyy_ok() -> M.Yes(B.check(r5_4xyyyyy(), T.foot(), r5_4xyyyyym(), Nil{})):
  {==}

def r5_4xyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Points{Game.North{}}, r5_4xyyyyx(), r5_4xyyyyy()}, T.foot(), r5_4xyyyym(), Nil{})):
  C.cut_ok(2n, B.Points{Game.North{}}, r5_4xyyyyx(), r5_4xyyyyy(), T.foot(), r5_4xyyyym(), Nil{}, r5_4xyyyyxm(), r5_4xyyyyym(), r5_4xyyyyxe(), r5_4xyyyyye(), r5_4xyyyyx_ok(), r5_4xyyyyy_ok())

def r5_4xyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Points{Game.East{}}, r5_4xyyyx(), B.Cut{2n, B.Points{Game.North{}}, r5_4xyyyyx(), r5_4xyyyyy()}}, T.foot(), r5_4xyyym(), Nil{})):
  C.cut_ok(2n, B.Points{Game.East{}}, r5_4xyyyx(), B.Cut{2n, B.Points{Game.North{}}, r5_4xyyyyx(), r5_4xyyyyy()}, T.foot(), r5_4xyyym(), Nil{}, r5_4xyyyxm(), r5_4xyyyym(), r5_4xyyyxe(), r5_4xyyyye(), r5_4xyyyx_ok(), r5_4xyyyy_ok())

def r5_4xyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Links{}, r5_4xyyx(), B.Cut{2n, B.Points{Game.East{}}, r5_4xyyyx(), B.Cut{2n, B.Points{Game.North{}}, r5_4xyyyyx(), r5_4xyyyyy()}}}, T.foot(), r5_4xyym(), Nil{})):
  C.cut_ok(2n, B.Links{}, r5_4xyyx(), B.Cut{2n, B.Points{Game.East{}}, r5_4xyyyx(), B.Cut{2n, B.Points{Game.North{}}, r5_4xyyyyx(), r5_4xyyyyy()}}, T.foot(), r5_4xyym(), Nil{}, r5_4xyyxm(), r5_4xyyym(), r5_4xyyxe(), r5_4xyyye(), r5_4xyyx_ok(), r5_4xyyy_ok())

def r5_4xy_ok() -> M.Yes(B.check(B.Cut{2n, B.Crosses{}, r5_4xyx(), B.Cut{2n, B.Links{}, r5_4xyyx(), B.Cut{2n, B.Points{Game.East{}}, r5_4xyyyx(), B.Cut{2n, B.Points{Game.North{}}, r5_4xyyyyx(), r5_4xyyyyy()}}}}, T.foot(), r5_4xym(), Nil{})):
  C.cut_ok(2n, B.Crosses{}, r5_4xyx(), B.Cut{2n, B.Links{}, r5_4xyyx(), B.Cut{2n, B.Points{Game.East{}}, r5_4xyyyx(), B.Cut{2n, B.Points{Game.North{}}, r5_4xyyyyx(), r5_4xyyyyy()}}}, T.foot(), r5_4xym(), Nil{}, r5_4xyxm(), r5_4xyym(), r5_4xyxe(), r5_4xyye(), r5_4xyx_ok(), r5_4xyy_ok())

def r5_4x_ok() -> M.Yes(B.check(B.Cut{2n, B.Dead{}, r5_4xx(), B.Cut{2n, B.Crosses{}, r5_4xyx(), B.Cut{2n, B.Links{}, r5_4xyyx(), B.Cut{2n, B.Points{Game.East{}}, r5_4xyyyx(), B.Cut{2n, B.Points{Game.North{}}, r5_4xyyyyx(), r5_4xyyyyy()}}}}}, T.foot(), r5_4xm(), Nil{})):
  C.cut_ok(2n, B.Dead{}, r5_4xx(), B.Cut{2n, B.Crosses{}, r5_4xyx(), B.Cut{2n, B.Links{}, r5_4xyyx(), B.Cut{2n, B.Points{Game.East{}}, r5_4xyyyx(), B.Cut{2n, B.Points{Game.North{}}, r5_4xyyyyx(), r5_4xyyyyy()}}}}, T.foot(), r5_4xm(), Nil{}, r5_4xxm(), r5_4xym(), r5_4xxe(), r5_4xye(), r5_4xx_ok(), r5_4xy_ok())

def r5_4ym() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_4ye() -> {r5_4ym() == B.cut(r5_4m(), 3n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r5_4yxm() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_4yxe() -> {r5_4yxm() == B.cut(r5_4ym(), 2n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r5_4yxxm() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Cross{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_4yxxe() -> {r5_4yxxm() == B.cut(r5_4yxm(), 3n, B.Crosses{}, True{}) : +List<B.Mask>}:
  {==}

def r5_4yxx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r5_4yxx_ok() -> M.Yes(B.check(r5_4yxx(), T.foot(), r5_4yxxm(), Nil{})):
  {==}

def r5_4yxym() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_4yxye() -> {r5_4yxym() == B.cut(r5_4yxm(), 3n, B.Crosses{}, False{}) : +List<B.Mask>}:
  {==}

def r5_4yxyxm() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_4yxyxe() -> {r5_4yxyxm() == B.cut(r5_4yxym(), 3n, B.Links{}, True{}) : +List<B.Mask>}:
  {==}

def r5_4yxyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r5_4yxyx_ok() -> M.Yes(B.check(r5_4yxyx(), T.foot(), r5_4yxyxm(), Nil{})):
  {==}

def r5_4yxyym() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_4yxyye() -> {r5_4yxyym() == B.cut(r5_4yxym(), 3n, B.Links{}, False{}) : +List<B.Mask>}:
  {==}

def r5_4yxyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Belt{Game.East{}}, B.Arm{Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_4yxyyxe() -> {r5_4yxyyxm() == B.cut(r5_4yxyym(), 3n, B.Points{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_4yxyyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r5_4yxyyx_ok() -> M.Yes(B.check(r5_4yxyyx(), T.foot(), r5_4yxyyxm(), Nil{})):
  {==}

def r5_4yxyyym() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_4yxyyye() -> {r5_4yxyyym() == B.cut(r5_4yxyym(), 3n, B.Points{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_4yxyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Belt{Game.North{}}, B.Arm{Game.North{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_4yxyyyxe() -> {r5_4yxyyyxm() == B.cut(r5_4yxyyym(), 3n, B.Points{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_4yxyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r5_4yxyyyx_ok() -> M.Yes(B.check(r5_4yxyyyx(), T.foot(), r5_4yxyyyxm(), Nil{})):
  {==}

def r5_4yxyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_4yxyyyye() -> {r5_4yxyyyym() == B.cut(r5_4yxyyym(), 3n, B.Points{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_4yxyyyy() -> B.Tree:
  B.Cut{3n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Cut{3n, B.Lets{B.Coal{}}, B.Cut{3n, B.Lets{B.Sand{}}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 0n}}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Sand{}, 0n}}}}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}, B.Cut{3n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Unls{}, B.Cut{3n, B.Lets{B.Coal{}}, B.Cut{3n, B.Lets{B.Sand{}}, B.Gap{3n, Game.North{}, B.Outs{}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}]}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 0n}}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Sand{}, 0n}}}}}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Sand{}, 0n}}}}}}}}}

def r5_4yxyyyy_ok() -> M.Yes(B.check(r5_4yxyyyy(), T.foot(), r5_4yxyyyym(), Nil{})):
  {==}

def r5_4yxyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Points{Game.North{}}, r5_4yxyyyx(), r5_4yxyyyy()}, T.foot(), r5_4yxyyym(), Nil{})):
  C.cut_ok(3n, B.Points{Game.North{}}, r5_4yxyyyx(), r5_4yxyyyy(), T.foot(), r5_4yxyyym(), Nil{}, r5_4yxyyyxm(), r5_4yxyyyym(), r5_4yxyyyxe(), r5_4yxyyyye(), r5_4yxyyyx_ok(), r5_4yxyyyy_ok())

def r5_4yxyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Points{Game.East{}}, r5_4yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r5_4yxyyyx(), r5_4yxyyyy()}}, T.foot(), r5_4yxyym(), Nil{})):
  C.cut_ok(3n, B.Points{Game.East{}}, r5_4yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r5_4yxyyyx(), r5_4yxyyyy()}, T.foot(), r5_4yxyym(), Nil{}, r5_4yxyyxm(), r5_4yxyyym(), r5_4yxyyxe(), r5_4yxyyye(), r5_4yxyyx_ok(), r5_4yxyyy_ok())

def r5_4yxy_ok() -> M.Yes(B.check(B.Cut{3n, B.Links{}, r5_4yxyx(), B.Cut{3n, B.Points{Game.East{}}, r5_4yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r5_4yxyyyx(), r5_4yxyyyy()}}}, T.foot(), r5_4yxym(), Nil{})):
  C.cut_ok(3n, B.Links{}, r5_4yxyx(), B.Cut{3n, B.Points{Game.East{}}, r5_4yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r5_4yxyyyx(), r5_4yxyyyy()}}, T.foot(), r5_4yxym(), Nil{}, r5_4yxyxm(), r5_4yxyym(), r5_4yxyxe(), r5_4yxyye(), r5_4yxyx_ok(), r5_4yxyy_ok())

def r5_4yx_ok() -> M.Yes(B.check(B.Cut{3n, B.Crosses{}, r5_4yxx(), B.Cut{3n, B.Links{}, r5_4yxyx(), B.Cut{3n, B.Points{Game.East{}}, r5_4yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r5_4yxyyyx(), r5_4yxyyyy()}}}}, T.foot(), r5_4yxm(), Nil{})):
  C.cut_ok(3n, B.Crosses{}, r5_4yxx(), B.Cut{3n, B.Links{}, r5_4yxyx(), B.Cut{3n, B.Points{Game.East{}}, r5_4yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r5_4yxyyyx(), r5_4yxyyyy()}}}, T.foot(), r5_4yxm(), Nil{}, r5_4yxxm(), r5_4yxym(), r5_4yxxe(), r5_4yxye(), r5_4yxx_ok(), r5_4yxy_ok())

def r5_4yym() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_4yye() -> {r5_4yym() == B.cut(r5_4ym(), 2n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r5_4yy() -> B.Tree:
  B.Full{}

def r5_4yy_ok() -> M.Yes(B.check(r5_4yy(), T.foot(), r5_4yym(), Nil{})):
  {==}

def r5_4y_ok() -> M.Yes(B.check(B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r5_4yxx(), B.Cut{3n, B.Links{}, r5_4yxyx(), B.Cut{3n, B.Points{Game.East{}}, r5_4yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r5_4yxyyyx(), r5_4yxyyyy()}}}}, r5_4yy()}, T.foot(), r5_4ym(), Nil{})):
  C.cut_ok(2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r5_4yxx(), B.Cut{3n, B.Links{}, r5_4yxyx(), B.Cut{3n, B.Points{Game.East{}}, r5_4yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r5_4yxyyyx(), r5_4yxyyyy()}}}}, r5_4yy(), T.foot(), r5_4ym(), Nil{}, r5_4yxm(), r5_4yym(), r5_4yxe(), r5_4yye(), r5_4yx_ok(), r5_4yy_ok())

def r5_4_ok() -> M.Yes(B.check(B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r5_4xx(), B.Cut{2n, B.Crosses{}, r5_4xyx(), B.Cut{2n, B.Links{}, r5_4xyyx(), B.Cut{2n, B.Points{Game.East{}}, r5_4xyyyx(), B.Cut{2n, B.Points{Game.North{}}, r5_4xyyyyx(), r5_4xyyyyy()}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r5_4yxx(), B.Cut{3n, B.Links{}, r5_4yxyx(), B.Cut{3n, B.Points{Game.East{}}, r5_4yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r5_4yxyyyx(), r5_4yxyyyy()}}}}, r5_4yy()}}, T.foot(), r5_4m(), Nil{})):
  C.cut_ok(3n, B.Dead{}, B.Cut{2n, B.Dead{}, r5_4xx(), B.Cut{2n, B.Crosses{}, r5_4xyx(), B.Cut{2n, B.Links{}, r5_4xyyx(), B.Cut{2n, B.Points{Game.East{}}, r5_4xyyyx(), B.Cut{2n, B.Points{Game.North{}}, r5_4xyyyyx(), r5_4xyyyyy()}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r5_4yxx(), B.Cut{3n, B.Links{}, r5_4yxyx(), B.Cut{3n, B.Points{Game.East{}}, r5_4yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r5_4yxyyyx(), r5_4yxyyyy()}}}}, r5_4yy()}, T.foot(), r5_4m(), Nil{}, r5_4xm(), r5_4ym(), r5_4xe(), r5_4ye(), r5_4x_ok(), r5_4y_ok())

def r5_5m() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r5_5e() -> {r5_5m() == B.meld(T.a5(), T.b5()) : +List<B.Mask>}:
  {==}

def r5_5() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}, B.Full{}}}

def r5_5_ok() -> M.Yes(B.check(r5_5(), T.foot(), r5_5m(), Nil{})):
  {==}

def r5_6m() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_6e() -> {r5_6m() == B.meld(T.a5(), T.b6()) : +List<B.Mask>}:
  {==}

def r5_6() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Starve{B.Sil{}, 3n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Sil{}, 3n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Sil{}, 3n}, B.Cut{2n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 3n}, B.Cut{2n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 3n}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Sil{}, 3n}, B.Cut{2n, B.Aims{Game.West{}}, B.Starve{B.Sil{}, 3n}, B.Cut{2n, B.Aims{Game.South{}}, B.Starve{B.Sil{}, 3n}, B.Cut{2n, B.To{2n}, B.Starve{B.Sil{}, 3n}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Ends{}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 2n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Cut{2n, B.Lets{B.Coal{}}, B.Cut{2n, B.Lets{B.Sand{}}, B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, B.Starve{B.Sil{}, 2n}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}]}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}, B.Full{}}}}}}}}}}}

def r5_6_ok() -> M.Yes(B.check(r5_6(), T.foot(), r5_6m(), Nil{})):
  {==}

def r5_7m() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_7e() -> {r5_7m() == B.meld(T.a5(), T.b7()) : +List<B.Mask>}:
  {==}

def r5_7() -> B.Tree:
  B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 3n}}}}}}}}, B.Full{}}}, B.Cut{3n, B.Dead{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Hubs{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Gates{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Sand{}, 3n}}}}}}}}, B.Full{}}}}

def r5_7_ok() -> M.Yes(B.check(r5_7(), T.foot(), r5_7m(), Nil{})):
  {==}

def r5_8m() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_8e() -> {r5_8m() == B.meld(T.a5(), T.b8()) : +List<B.Mask>}:
  {==}

def r5_8() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}, B.Full{}}}

def r5_8_ok() -> M.Yes(B.check(r5_8(), T.foot(), r5_8m(), Nil{})):
  {==}

def r5_9m() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r5_9e() -> {r5_9m() == B.meld(T.a5(), T.b9()) : +List<B.Mask>}:
  {==}

def r5_9() -> B.Tree:
  B.Cut{4n, B.To{0n}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}, B.Full{}}}}

def r5_9_ok() -> M.Yes(B.check(r5_9(), T.foot(), r5_9m(), Nil{})):
  {==}

def r5_10m() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r5_10e() -> {r5_10m() == B.meld(T.a5(), T.b10()) : +List<B.Mask>}:
  {==}

def r5_10() -> B.Tree:
  B.Cut{4n, B.To{0n}, B.Starve{B.Sil{}, 3n}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Cut{4n, B.Links{}, B.Starve{B.Sil{}, 3n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 3n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 3n}, B.Starve{B.Coal{}, 3n}}}}}}}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 3n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 3n}, B.Starve{B.Coal{}, 3n}}}}}}}}}}, B.Full{}}}}

def r5_10_ok() -> M.Yes(B.check(r5_10(), T.foot(), r5_10m(), Nil{})):
  {==}

def r5_11m() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r5_11e() -> {r5_11m() == B.meld(T.a5(), T.b11()) : +List<B.Mask>}:
  {==}

def r5_11() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Starve{B.Sil{}, 3n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Sil{}, 3n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Sil{}, 3n}, B.Cut{2n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 3n}, B.Cut{2n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 3n}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Sil{}, 3n}, B.Cut{2n, B.Aims{Game.West{}}, B.Starve{B.Sil{}, 3n}, B.Cut{2n, B.Aims{Game.South{}}, B.Starve{B.Sil{}, 3n}, B.Cut{2n, B.To{2n}, B.Starve{B.Sil{}, 3n}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 2n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, B.Starve{B.Sil{}, 2n}, B.Cut{4n, B.To{0n}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{2n, Game.East{}, 0n}]}}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}, B.Full{}}}}}}}}}}}

def r5_11_ok() -> M.Yes(B.check(r5_11(), T.foot(), r5_11m(), Nil{})):
  {==}

def row5() -> +List<B.Tree>:
  [r5_0(), r5_1(), B.Cut{2n, B.Dead{}, r5_2x(), r5_2y()}, r5_3(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r5_4xx(), B.Cut{2n, B.Crosses{}, r5_4xyx(), B.Cut{2n, B.Links{}, r5_4xyyx(), B.Cut{2n, B.Points{Game.East{}}, r5_4xyyyx(), B.Cut{2n, B.Points{Game.North{}}, r5_4xyyyyx(), r5_4xyyyyy()}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r5_4yxx(), B.Cut{3n, B.Links{}, r5_4yxyx(), B.Cut{3n, B.Points{Game.East{}}, r5_4yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r5_4yxyyyx(), r5_4yxyyyy()}}}}, r5_4yy()}}, r5_5(), r5_6(), r5_7(), r5_8(), r5_9(), r5_10(), r5_11()]

def row5_is() -> {[r5_0(), r5_1(), B.Cut{2n, B.Dead{}, r5_2x(), r5_2y()}, r5_3(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r5_4xx(), B.Cut{2n, B.Crosses{}, r5_4xyx(), B.Cut{2n, B.Links{}, r5_4xyyx(), B.Cut{2n, B.Points{Game.East{}}, r5_4xyyyx(), B.Cut{2n, B.Points{Game.North{}}, r5_4xyyyyx(), r5_4xyyyyy()}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r5_4yxx(), B.Cut{3n, B.Links{}, r5_4yxyx(), B.Cut{3n, B.Points{Game.East{}}, r5_4yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r5_4yxyyyx(), r5_4yxyyyy()}}}}, r5_4yy()}}, r5_5(), r5_6(), r5_7(), r5_8(), r5_9(), r5_10(), r5_11()] == row5() : +List<B.Tree>}:
  {==}

def row5_bs() -> {[T.b0(), T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()] == T.bs() : +List<+List<B.Mask>>}:
  {==}

def row5_ok() -> M.Yes(B.row(row5(), T.foot(), T.a5(), T.bs())):
  %row5_is() : M.Yes(B.row(_, T.foot(), T.a5(), T.bs()))
  %row5_bs() : M.Yes(B.row([r5_0(), r5_1(), B.Cut{2n, B.Dead{}, r5_2x(), r5_2y()}, r5_3(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r5_4xx(), B.Cut{2n, B.Crosses{}, r5_4xyx(), B.Cut{2n, B.Links{}, r5_4xyyx(), B.Cut{2n, B.Points{Game.East{}}, r5_4xyyyx(), B.Cut{2n, B.Points{Game.North{}}, r5_4xyyyyx(), r5_4xyyyyy()}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r5_4yxx(), B.Cut{3n, B.Links{}, r5_4yxyx(), B.Cut{3n, B.Points{Game.East{}}, r5_4yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r5_4yxyyyx(), r5_4yxyyyy()}}}}, r5_4yy()}}, r5_5(), r5_6(), r5_7(), r5_8(), r5_9(), r5_10(), r5_11()], T.foot(), T.a5(), _))
  C.row_ok(r5_0(), [r5_1(), B.Cut{2n, B.Dead{}, r5_2x(), r5_2y()}, r5_3(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r5_4xx(), B.Cut{2n, B.Crosses{}, r5_4xyx(), B.Cut{2n, B.Links{}, r5_4xyyx(), B.Cut{2n, B.Points{Game.East{}}, r5_4xyyyx(), B.Cut{2n, B.Points{Game.North{}}, r5_4xyyyyx(), r5_4xyyyyy()}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r5_4yxx(), B.Cut{3n, B.Links{}, r5_4yxyx(), B.Cut{3n, B.Points{Game.East{}}, r5_4yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r5_4yxyyyx(), r5_4yxyyyy()}}}}, r5_4yy()}}, r5_5(), r5_6(), r5_7(), r5_8(), r5_9(), r5_10(), r5_11()], T.foot(), T.a5(), T.b0(), [T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r5_0m(), r5_0e(), r5_0_ok(), C.row_ok(r5_1(), [B.Cut{2n, B.Dead{}, r5_2x(), r5_2y()}, r5_3(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r5_4xx(), B.Cut{2n, B.Crosses{}, r5_4xyx(), B.Cut{2n, B.Links{}, r5_4xyyx(), B.Cut{2n, B.Points{Game.East{}}, r5_4xyyyx(), B.Cut{2n, B.Points{Game.North{}}, r5_4xyyyyx(), r5_4xyyyyy()}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r5_4yxx(), B.Cut{3n, B.Links{}, r5_4yxyx(), B.Cut{3n, B.Points{Game.East{}}, r5_4yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r5_4yxyyyx(), r5_4yxyyyy()}}}}, r5_4yy()}}, r5_5(), r5_6(), r5_7(), r5_8(), r5_9(), r5_10(), r5_11()], T.foot(), T.a5(), T.b1(), [T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r5_1m(), r5_1e(), r5_1_ok(), C.row_ok(B.Cut{2n, B.Dead{}, r5_2x(), r5_2y()}, [r5_3(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r5_4xx(), B.Cut{2n, B.Crosses{}, r5_4xyx(), B.Cut{2n, B.Links{}, r5_4xyyx(), B.Cut{2n, B.Points{Game.East{}}, r5_4xyyyx(), B.Cut{2n, B.Points{Game.North{}}, r5_4xyyyyx(), r5_4xyyyyy()}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r5_4yxx(), B.Cut{3n, B.Links{}, r5_4yxyx(), B.Cut{3n, B.Points{Game.East{}}, r5_4yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r5_4yxyyyx(), r5_4yxyyyy()}}}}, r5_4yy()}}, r5_5(), r5_6(), r5_7(), r5_8(), r5_9(), r5_10(), r5_11()], T.foot(), T.a5(), T.b2(), [T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r5_2m(), r5_2e(), r5_2_ok(), C.row_ok(r5_3(), [B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r5_4xx(), B.Cut{2n, B.Crosses{}, r5_4xyx(), B.Cut{2n, B.Links{}, r5_4xyyx(), B.Cut{2n, B.Points{Game.East{}}, r5_4xyyyx(), B.Cut{2n, B.Points{Game.North{}}, r5_4xyyyyx(), r5_4xyyyyy()}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r5_4yxx(), B.Cut{3n, B.Links{}, r5_4yxyx(), B.Cut{3n, B.Points{Game.East{}}, r5_4yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r5_4yxyyyx(), r5_4yxyyyy()}}}}, r5_4yy()}}, r5_5(), r5_6(), r5_7(), r5_8(), r5_9(), r5_10(), r5_11()], T.foot(), T.a5(), T.b3(), [T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r5_3m(), r5_3e(), r5_3_ok(), C.row_ok(B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r5_4xx(), B.Cut{2n, B.Crosses{}, r5_4xyx(), B.Cut{2n, B.Links{}, r5_4xyyx(), B.Cut{2n, B.Points{Game.East{}}, r5_4xyyyx(), B.Cut{2n, B.Points{Game.North{}}, r5_4xyyyyx(), r5_4xyyyyy()}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r5_4yxx(), B.Cut{3n, B.Links{}, r5_4yxyx(), B.Cut{3n, B.Points{Game.East{}}, r5_4yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r5_4yxyyyx(), r5_4yxyyyy()}}}}, r5_4yy()}}, [r5_5(), r5_6(), r5_7(), r5_8(), r5_9(), r5_10(), r5_11()], T.foot(), T.a5(), T.b4(), [T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r5_4m(), r5_4e(), r5_4_ok(), C.row_ok(r5_5(), [r5_6(), r5_7(), r5_8(), r5_9(), r5_10(), r5_11()], T.foot(), T.a5(), T.b5(), [T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r5_5m(), r5_5e(), r5_5_ok(), C.row_ok(r5_6(), [r5_7(), r5_8(), r5_9(), r5_10(), r5_11()], T.foot(), T.a5(), T.b6(), [T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r5_6m(), r5_6e(), r5_6_ok(), C.row_ok(r5_7(), [r5_8(), r5_9(), r5_10(), r5_11()], T.foot(), T.a5(), T.b7(), [T.b8(), T.b9(), T.b10(), T.b11()], r5_7m(), r5_7e(), r5_7_ok(), C.row_ok(r5_8(), [r5_9(), r5_10(), r5_11()], T.foot(), T.a5(), T.b8(), [T.b9(), T.b10(), T.b11()], r5_8m(), r5_8e(), r5_8_ok(), C.row_ok(r5_9(), [r5_10(), r5_11()], T.foot(), T.a5(), T.b9(), [T.b10(), T.b11()], r5_9m(), r5_9e(), r5_9_ok(), C.row_ok(r5_10(), [r5_11()], T.foot(), T.a5(), T.b10(), [T.b11()], r5_10m(), r5_10e(), r5_10_ok(), C.row_ok(r5_11(), [], T.foot(), T.a5(), T.b11(), [], r5_11m(), r5_11e(), r5_11_ok(), {==}))))))))))))
