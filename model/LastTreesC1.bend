import Base
import ./Game.bend as Game
import ./LastBoard.bend as B
import ./LastCheck.bend as C
import ./Machine.bend as M
import ./LastTreesC.bend as T

# The trees for one drawing of four smelters: a pair of boxes each.
# Printed by explore/columns/emit.py; the kernel checks it.

def r2_0m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{4n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_0e() -> {r2_0m() == B.meld(T.a2(), T.b0()) : +List<B.Mask>}:
  {==}

def r2_0() -> B.Tree:
  B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, B.Cut{1n, B.To{3n}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Aims{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Aims{Game.West{}}, B.Cut{2n, B.To{0n}, B.Cut{3n, B.Dead{}, B.Starve{B.Sil{}, 0n}, B.Full{}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}, B.Starve{B.Coal{}, 0n}}}}}}}}}, B.Leak{B.Sand{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}}, B.Cut{2n, B.Dead{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Links{}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Aims{Game.North{}}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Aims{Game.West{}}, B.Cut{2n, B.To{0n}, B.Cut{3n, B.Dead{}, B.Starve{B.Sil{}, 1n}, B.Full{}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Sand{}, 0n}}}}, B.Starve{B.Sand{}, 0n}}}}}}}}}}

def r2_0_ok() -> M.Yes(B.check(r2_0(), T.foot(), r2_0m(), Nil{})):
  {==}

def r2_1m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_1e() -> {r2_1m() == B.meld(T.a2(), T.b1()) : +List<B.Mask>}:
  {==}

def r2_1() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Dead{}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Full{}}}

def r2_1_ok() -> M.Yes(B.check(r2_1(), T.foot(), r2_1m(), Nil{})):
  {==}

def r2_2m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_2e() -> {r2_2m() == B.meld(T.a2(), T.b2()) : +List<B.Mask>}:
  {==}

def r2_2() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Dead{}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Full{}}}

def r2_2_ok() -> M.Yes(B.check(r2_2(), T.foot(), r2_2m(), Nil{})):
  {==}

def r2_3m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{5n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_3e() -> {r2_3m() == B.meld(T.a2(), T.b3()) : +List<B.Mask>}:
  {==}

def r2_3() -> B.Tree:
  B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, B.Cut{1n, B.To{3n}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Aims{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Aims{Game.West{}}, B.Cut{2n, B.To{0n}, B.Cut{3n, B.Dead{}, B.Starve{B.Sil{}, 0n}, B.Full{}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}, B.Starve{B.Coal{}, 0n}}}}}}}}}, B.Leak{B.Sand{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}}, B.Cut{2n, B.Dead{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Links{}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Aims{Game.North{}}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Aims{Game.West{}}, B.Cut{2n, B.To{0n}, B.Cut{3n, B.Dead{}, B.Starve{B.Sil{}, 1n}, B.Full{}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Sand{}, 0n}}}}, B.Starve{B.Sand{}, 0n}}}}}}}}}}

def r2_3_ok() -> M.Yes(B.check(r2_3(), T.foot(), r2_3m(), Nil{})):
  {==}

def r2_4m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_4e() -> {r2_4m() == B.meld(T.a2(), T.b4()) : +List<B.Mask>}:
  {==}

def r2_4() -> B.Tree:
  B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Aims{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Aims{Game.West{}}, B.Cut{2n, B.To{0n}, B.Cut{3n, B.Dead{}, B.Starve{B.Sil{}, 1n}, B.Full{}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}, B.Starve{B.Coal{}, 0n}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Links{}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Aims{Game.North{}}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Aims{Game.West{}}, B.Cut{2n, B.To{0n}, B.Cut{3n, B.Dead{}, B.Starve{B.Sil{}, 1n}, B.Full{}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Sand{}, 0n}}}}, B.Starve{B.Sand{}, 0n}}}}}}}}}}

def r2_4_ok() -> M.Yes(B.check(r2_4(), T.foot(), r2_4m(), Nil{})):
  {==}

def r2_5m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_5e() -> {r2_5m() == B.meld(T.a2(), T.b5()) : +List<B.Mask>}:
  {==}

def r2_5() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}, B.Full{}}}

def r2_5_ok() -> M.Yes(B.check(r2_5(), T.foot(), r2_5m(), Nil{})):
  {==}

def r2_6m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_6e() -> {r2_6m() == B.meld(T.a2(), T.b6()) : +List<B.Mask>}:
  {==}

def r2_6xm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_6xe() -> {r2_6xm() == B.cut(r2_6m(), 3n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r2_6x() -> B.Tree:
  B.Cut{1n, B.To{3n}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Dead{}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Points{Game.North{}}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Aims{Game.North{}}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Aims{Game.West{}}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Links{}, B.Starve{B.Sil{}, 1n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 1n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 1n}, B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Lets{B.Coal{}}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}]}, B.Cut{2n, B.Lets{B.Sand{}}, B.Leak{B.Sand{}, [B.At{2n, Game.East{}, 0n}]}, B.Cut{4n, B.To{0n}, B.Gap{5n, Game.North{}, B.Outs{}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Starve{B.Coal{}, 0n}}}}}}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, B.Starve{B.Sil{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Leak{B.Sand{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}}}}}}}}}}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}}}}}

def r2_6x_ok() -> M.Yes(B.check(r2_6x(), T.foot(), r2_6xm(), Nil{})):
  {==}

def r2_6ym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_6ye() -> {r2_6ym() == B.cut(r2_6m(), 3n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r2_6y() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Points{Game.South{}}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Aims{Game.East{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Aims{Game.North{}}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Aims{Game.West{}}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Links{}, B.Starve{B.Sil{}, 1n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 1n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 1n}, B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Lets{B.Coal{}}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}]}, B.Cut{3n, B.Lets{B.Sand{}}, B.Leak{B.Sand{}, [B.At{3n, Game.East{}, 0n}]}, B.Cut{4n, B.To{0n}, B.Cut{1n, B.To{3n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 2n}, B.Starve{B.Coal{}, 2n}}}, B.Gap{5n, Game.North{}, B.Outs{}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Starve{B.Coal{}, 0n}}}}}}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, B.Starve{B.Sil{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Leak{B.Sand{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}}}}}}}}}}}}, B.Starve{B.Sil{}, 3n}}}}}}}}}}}}}}}}}, B.Full{}}

def r2_6y_ok() -> M.Yes(B.check(r2_6y(), T.foot(), r2_6ym(), Nil{})):
  {==}

def r2_6_ok() -> M.Yes(B.check(B.Cut{3n, B.Dead{}, r2_6x(), r2_6y()}, T.foot(), r2_6m(), Nil{})):
  C.cut_ok(3n, B.Dead{}, r2_6x(), r2_6y(), T.foot(), r2_6m(), Nil{}, r2_6xm(), r2_6ym(), r2_6xe(), r2_6ye(), r2_6x_ok(), r2_6y_ok())

def r2_7m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_7e() -> {r2_7m() == B.meld(T.a2(), T.b7()) : +List<B.Mask>}:
  {==}

def r2_7() -> B.Tree:
  B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, B.Cut{1n, B.To{3n}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Aims{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Aims{Game.West{}}, B.Cut{2n, B.To{0n}, B.Cut{3n, B.Dead{}, B.Starve{B.Sil{}, 0n}, B.Full{}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}, B.Starve{B.Coal{}, 0n}}}}}}}}}, B.Leak{B.Sand{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}}, B.Cut{2n, B.Dead{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Links{}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Aims{Game.North{}}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Aims{Game.West{}}, B.Cut{2n, B.To{0n}, B.Cut{3n, B.Dead{}, B.Starve{B.Sil{}, 1n}, B.Full{}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Sand{}, 0n}}}}, B.Starve{B.Sand{}, 0n}}}}}}}}}}

def r2_7_ok() -> M.Yes(B.check(r2_7(), T.foot(), r2_7m(), Nil{})):
  {==}

def r2_8m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_8e() -> {r2_8m() == B.meld(T.a2(), T.b8()) : +List<B.Mask>}:
  {==}

def r2_8() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, B.Starve{B.Sil{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}, B.Full{}}}

def r2_8_ok() -> M.Yes(B.check(r2_8(), T.foot(), r2_8m(), Nil{})):
  {==}

def r2_9m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_9e() -> {r2_9m() == B.meld(T.a2(), T.b9()) : +List<B.Mask>}:
  {==}

def r2_9xm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_9xe() -> {r2_9xm() == B.cut(r2_9m(), 3n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r2_9x() -> B.Tree:
  B.Cut{1n, B.To{3n}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Dead{}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 2n}, B.Cut{2n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Aims{Game.North{}}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Aims{Game.West{}}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Aims{Game.South{}}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.To{2n}, B.Starve{B.Sil{}, 1n}, B.Cut{4n, B.Gates{}, B.Starve{B.Sil{}, 0n}, B.Cut{4n, B.Unls{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 1n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 1n}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 2n}}}}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}}}}}

def r2_9x_ok() -> M.Yes(B.check(r2_9x(), T.foot(), r2_9xm(), Nil{})):
  {==}

def r2_9ym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_9ye() -> {r2_9ym() == B.cut(r2_9m(), 3n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r2_9y() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 2n}, B.Cut{3n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 1n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 1n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 1n}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 2n}}}}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}, B.Full{}}

def r2_9y_ok() -> M.Yes(B.check(r2_9y(), T.foot(), r2_9ym(), Nil{})):
  {==}

def r2_9_ok() -> M.Yes(B.check(B.Cut{3n, B.Dead{}, r2_9x(), r2_9y()}, T.foot(), r2_9m(), Nil{})):
  C.cut_ok(3n, B.Dead{}, r2_9x(), r2_9y(), T.foot(), r2_9m(), Nil{}, r2_9xm(), r2_9ym(), r2_9xe(), r2_9ye(), r2_9x_ok(), r2_9y_ok())

def r2_10m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10e() -> {r2_10m() == B.meld(T.a2(), T.b10()) : +List<B.Mask>}:
  {==}

def r2_10xm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10xe() -> {r2_10xm() == B.cut(r2_10m(), 3n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r2_10xxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10xxe() -> {r2_10xxm() == B.cut(r2_10xm(), 1n, B.To{3n}, True{}) : +List<B.Mask>}:
  {==}

def r2_10xx() -> B.Tree:
  B.Starve{B.Sil{}, 0n}

def r2_10xx_ok() -> M.Yes(B.check(r2_10xx(), T.foot(), r2_10xxm(), Nil{})):
  {==}

def r2_10xym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10xye() -> {r2_10xym() == B.cut(r2_10xm(), 1n, B.To{3n}, False{}) : +List<B.Mask>}:
  {==}

def r2_10xyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10xyxe() -> {r2_10xyxm() == B.cut(r2_10xym(), 2n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r2_10xyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r2_10xyx_ok() -> M.Yes(B.check(r2_10xyx(), T.foot(), r2_10xyxm(), Nil{})):
  {==}

def r2_10xyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10xyye() -> {r2_10xyym() == B.cut(r2_10xym(), 2n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r2_10xyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10xyyxe() -> {r2_10xyyxm() == B.cut(r2_10xyym(), 2n, B.Crosses{}, True{}) : +List<B.Mask>}:
  {==}

def r2_10xyyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r2_10xyyx_ok() -> M.Yes(B.check(r2_10xyyx(), T.foot(), r2_10xyyxm(), Nil{})):
  {==}

def r2_10xyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10xyyye() -> {r2_10xyyym() == B.cut(r2_10xyym(), 2n, B.Crosses{}, False{}) : +List<B.Mask>}:
  {==}

def r2_10xyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10xyyyxe() -> {r2_10xyyyxm() == B.cut(r2_10xyyym(), 2n, B.Ends{}, True{}) : +List<B.Mask>}:
  {==}

def r2_10xyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r2_10xyyyx_ok() -> M.Yes(B.check(r2_10xyyyx(), T.foot(), r2_10xyyyxm(), Nil{})):
  {==}

def r2_10xyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10xyyyye() -> {r2_10xyyyym() == B.cut(r2_10xyyym(), 2n, B.Ends{}, False{}) : +List<B.Mask>}:
  {==}

def r2_10xyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Belt{Game.East{}}, B.Arm{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10xyyyyxe() -> {r2_10xyyyyxm() == B.cut(r2_10xyyyym(), 2n, B.Points{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r2_10xyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r2_10xyyyyx_ok() -> M.Yes(B.check(r2_10xyyyyx(), T.foot(), r2_10xyyyyxm(), Nil{})):
  {==}

def r2_10xyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10xyyyyye() -> {r2_10xyyyyym() == B.cut(r2_10xyyyym(), 2n, B.Points{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r2_10xyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Belt{Game.North{}}, B.Arm{Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10xyyyyyxe() -> {r2_10xyyyyyxm() == B.cut(r2_10xyyyyym(), 2n, B.Points{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r2_10xyyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r2_10xyyyyyx_ok() -> M.Yes(B.check(r2_10xyyyyyx(), T.foot(), r2_10xyyyyyxm(), Nil{})):
  {==}

def r2_10xyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10xyyyyyye() -> {r2_10xyyyyyym() == B.cut(r2_10xyyyyym(), 2n, B.Points{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r2_10xyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Belt{Game.West{}}, B.Arm{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10xyyyyyyxe() -> {r2_10xyyyyyyxm() == B.cut(r2_10xyyyyyym(), 2n, B.Points{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r2_10xyyyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r2_10xyyyyyyx_ok() -> M.Yes(B.check(r2_10xyyyyyyx(), T.foot(), r2_10xyyyyyyxm(), Nil{})):
  {==}

def r2_10xyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10xyyyyyyye() -> {r2_10xyyyyyyym() == B.cut(r2_10xyyyyyym(), 2n, B.Points{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r2_10xyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10xyyyyyyyxe() -> {r2_10xyyyyyyyxm() == B.cut(r2_10xyyyyyyym(), 2n, B.Passes{B.Sil{}}, True{}) : +List<B.Mask>}:
  {==}

def r2_10xyyyyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r2_10xyyyyyyyx_ok() -> M.Yes(B.check(r2_10xyyyyyyyx(), T.foot(), r2_10xyyyyyyyxm(), Nil{})):
  {==}

def r2_10xyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10xyyyyyyyye() -> {r2_10xyyyyyyyym() == B.cut(r2_10xyyyyyyym(), 2n, B.Passes{B.Sil{}}, False{}) : +List<B.Mask>}:
  {==}

def r2_10xyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{2n, Game.North{}}, B.Link{3n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10xyyyyyyyyxe() -> {r2_10xyyyyyyyyxm() == B.cut(r2_10xyyyyyyyym(), 2n, B.Aims{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r2_10xyyyyyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r2_10xyyyyyyyyx_ok() -> M.Yes(B.check(r2_10xyyyyyyyyx(), T.foot(), r2_10xyyyyyyyyxm(), Nil{})):
  {==}

def r2_10xyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10xyyyyyyyyye() -> {r2_10xyyyyyyyyym() == B.cut(r2_10xyyyyyyyym(), 2n, B.Aims{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r2_10xyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10xyyyyyyyyyxe() -> {r2_10xyyyyyyyyyxm() == B.cut(r2_10xyyyyyyyyym(), 2n, B.Aims{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r2_10xyyyyyyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r2_10xyyyyyyyyyx_ok() -> M.Yes(B.check(r2_10xyyyyyyyyyx(), T.foot(), r2_10xyyyyyyyyyxm(), Nil{})):
  {==}

def r2_10xyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.South{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10xyyyyyyyyyye() -> {r2_10xyyyyyyyyyym() == B.cut(r2_10xyyyyyyyyym(), 2n, B.Aims{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r2_10xyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{2n, Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10xyyyyyyyyyyxe() -> {r2_10xyyyyyyyyyyxm() == B.cut(r2_10xyyyyyyyyyym(), 2n, B.Aims{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r2_10xyyyyyyyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r2_10xyyyyyyyyyyx_ok() -> M.Yes(B.check(r2_10xyyyyyyyyyyx(), T.foot(), r2_10xyyyyyyyyyyxm(), Nil{})):
  {==}

def r2_10xyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10xyyyyyyyyyyye() -> {r2_10xyyyyyyyyyyym() == B.cut(r2_10xyyyyyyyyyym(), 2n, B.Aims{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r2_10xyyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{2n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10xyyyyyyyyyyyxe() -> {r2_10xyyyyyyyyyyyxm() == B.cut(r2_10xyyyyyyyyyyym(), 2n, B.To{2n}, True{}) : +List<B.Mask>}:
  {==}

def r2_10xyyyyyyyyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r2_10xyyyyyyyyyyyx_ok() -> M.Yes(B.check(r2_10xyyyyyyyyyyyx(), T.foot(), r2_10xyyyyyyyyyyyxm(), Nil{})):
  {==}

def r2_10xyyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10xyyyyyyyyyyyye() -> {r2_10xyyyyyyyyyyyym() == B.cut(r2_10xyyyyyyyyyyym(), 2n, B.To{2n}, False{}) : +List<B.Mask>}:
  {==}

def r2_10xyyyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Belt{Game.East{}}, B.Arm{Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10xyyyyyyyyyyyyxe() -> {r2_10xyyyyyyyyyyyyxm() == B.cut(r2_10xyyyyyyyyyyyym(), 5n, B.Belts{}, True{}) : +List<B.Mask>}:
  {==}

def r2_10xyyyyyyyyyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 0n}

def r2_10xyyyyyyyyyyyyx_ok() -> M.Yes(B.check(r2_10xyyyyyyyyyyyyx(), T.foot(), r2_10xyyyyyyyyyyyyxm(), Nil{})):
  {==}

def r2_10xyyyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10xyyyyyyyyyyyyye() -> {r2_10xyyyyyyyyyyyyym() == B.cut(r2_10xyyyyyyyyyyyym(), 5n, B.Belts{}, False{}) : +List<B.Mask>}:
  {==}

def r2_10xyyyyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10xyyyyyyyyyyyyyxe() -> {r2_10xyyyyyyyyyyyyyxm() == B.cut(r2_10xyyyyyyyyyyyyym(), 5n, B.Passes{B.Sil{}}, True{}) : +List<B.Mask>}:
  {==}

def r2_10xyyyyyyyyyyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 0n}

def r2_10xyyyyyyyyyyyyyx_ok() -> M.Yes(B.check(r2_10xyyyyyyyyyyyyyx(), T.foot(), r2_10xyyyyyyyyyyyyyxm(), Nil{})):
  {==}

def r2_10xyyyyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10xyyyyyyyyyyyyyye() -> {r2_10xyyyyyyyyyyyyyym() == B.cut(r2_10xyyyyyyyyyyyyym(), 5n, B.Passes{B.Sil{}}, False{}) : +List<B.Mask>}:
  {==}

def r2_10xyyyyyyyyyyyyyy() -> B.Tree:
  B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, B.Cut{4n, B.Hubs{}, B.Leak{B.Sand{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Overs{}, B.Leak{B.Sand{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.South{}, 1n}]}, B.Cut{4n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Links{}, B.Cut{2n, B.Links{}, B.Starve{B.Sil{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Lets{B.Coal{}}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}]}, B.Cut{2n, B.Lets{B.Sand{}}, B.Leak{B.Sand{}, [B.At{2n, Game.East{}, 0n}]}, B.Cut{4n, B.To{0n}, B.Starve{B.Sil{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}, B.Leak{B.Sand{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}}}}}}, B.Cut{4n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{4n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{4n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{4n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Cut{4n, B.Links{}, B.Cut{4n, B.To{0n}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Starve{B.Coal{}, 0n}}}, B.Starve{B.Coal{}, 0n}}}}}}, B.Cut{2n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Links{}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{2n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Starve{B.Sand{}, 0n}}}}, B.Starve{B.Sand{}, 0n}}}}}}}}}}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Sand{}, 0n}}}}}}}

def r2_10xyyyyyyyyyyyyyy_ok() -> M.Yes(B.check(r2_10xyyyyyyyyyyyyyy(), T.foot(), r2_10xyyyyyyyyyyyyyym(), Nil{})):
  {==}

def r2_10xyyyyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{5n, B.Passes{B.Sil{}}, r2_10xyyyyyyyyyyyyyx(), r2_10xyyyyyyyyyyyyyy()}, T.foot(), r2_10xyyyyyyyyyyyyym(), Nil{})):
  C.cut_ok(5n, B.Passes{B.Sil{}}, r2_10xyyyyyyyyyyyyyx(), r2_10xyyyyyyyyyyyyyy(), T.foot(), r2_10xyyyyyyyyyyyyym(), Nil{}, r2_10xyyyyyyyyyyyyyxm(), r2_10xyyyyyyyyyyyyyym(), r2_10xyyyyyyyyyyyyyxe(), r2_10xyyyyyyyyyyyyyye(), r2_10xyyyyyyyyyyyyyx_ok(), r2_10xyyyyyyyyyyyyyy_ok())

def r2_10xyyyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{5n, B.Belts{}, r2_10xyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r2_10xyyyyyyyyyyyyyx(), r2_10xyyyyyyyyyyyyyy()}}, T.foot(), r2_10xyyyyyyyyyyyym(), Nil{})):
  C.cut_ok(5n, B.Belts{}, r2_10xyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r2_10xyyyyyyyyyyyyyx(), r2_10xyyyyyyyyyyyyyy()}, T.foot(), r2_10xyyyyyyyyyyyym(), Nil{}, r2_10xyyyyyyyyyyyyxm(), r2_10xyyyyyyyyyyyyym(), r2_10xyyyyyyyyyyyyxe(), r2_10xyyyyyyyyyyyyye(), r2_10xyyyyyyyyyyyyx_ok(), r2_10xyyyyyyyyyyyyy_ok())

def r2_10xyyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.To{2n}, r2_10xyyyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r2_10xyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r2_10xyyyyyyyyyyyyyx(), r2_10xyyyyyyyyyyyyyy()}}}, T.foot(), r2_10xyyyyyyyyyyym(), Nil{})):
  C.cut_ok(2n, B.To{2n}, r2_10xyyyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r2_10xyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r2_10xyyyyyyyyyyyyyx(), r2_10xyyyyyyyyyyyyyy()}}, T.foot(), r2_10xyyyyyyyyyyym(), Nil{}, r2_10xyyyyyyyyyyyxm(), r2_10xyyyyyyyyyyyym(), r2_10xyyyyyyyyyyyxe(), r2_10xyyyyyyyyyyyye(), r2_10xyyyyyyyyyyyx_ok(), r2_10xyyyyyyyyyyyy_ok())

def r2_10xyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Aims{Game.South{}}, r2_10xyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r2_10xyyyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r2_10xyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r2_10xyyyyyyyyyyyyyx(), r2_10xyyyyyyyyyyyyyy()}}}}, T.foot(), r2_10xyyyyyyyyyym(), Nil{})):
  C.cut_ok(2n, B.Aims{Game.South{}}, r2_10xyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r2_10xyyyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r2_10xyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r2_10xyyyyyyyyyyyyyx(), r2_10xyyyyyyyyyyyyyy()}}}, T.foot(), r2_10xyyyyyyyyyym(), Nil{}, r2_10xyyyyyyyyyyxm(), r2_10xyyyyyyyyyyym(), r2_10xyyyyyyyyyyxe(), r2_10xyyyyyyyyyyye(), r2_10xyyyyyyyyyyx_ok(), r2_10xyyyyyyyyyyy_ok())

def r2_10xyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Aims{Game.West{}}, r2_10xyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r2_10xyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r2_10xyyyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r2_10xyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r2_10xyyyyyyyyyyyyyx(), r2_10xyyyyyyyyyyyyyy()}}}}}, T.foot(), r2_10xyyyyyyyyym(), Nil{})):
  C.cut_ok(2n, B.Aims{Game.West{}}, r2_10xyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r2_10xyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r2_10xyyyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r2_10xyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r2_10xyyyyyyyyyyyyyx(), r2_10xyyyyyyyyyyyyyy()}}}}, T.foot(), r2_10xyyyyyyyyym(), Nil{}, r2_10xyyyyyyyyyxm(), r2_10xyyyyyyyyyym(), r2_10xyyyyyyyyyxe(), r2_10xyyyyyyyyyye(), r2_10xyyyyyyyyyx_ok(), r2_10xyyyyyyyyyy_ok())

def r2_10xyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Aims{Game.North{}}, r2_10xyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r2_10xyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r2_10xyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r2_10xyyyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r2_10xyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r2_10xyyyyyyyyyyyyyx(), r2_10xyyyyyyyyyyyyyy()}}}}}}, T.foot(), r2_10xyyyyyyyym(), Nil{})):
  C.cut_ok(2n, B.Aims{Game.North{}}, r2_10xyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r2_10xyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r2_10xyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r2_10xyyyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r2_10xyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r2_10xyyyyyyyyyyyyyx(), r2_10xyyyyyyyyyyyyyy()}}}}}, T.foot(), r2_10xyyyyyyyym(), Nil{}, r2_10xyyyyyyyyxm(), r2_10xyyyyyyyyym(), r2_10xyyyyyyyyxe(), r2_10xyyyyyyyyye(), r2_10xyyyyyyyyx_ok(), r2_10xyyyyyyyyy_ok())

def r2_10xyyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Passes{B.Sil{}}, r2_10xyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r2_10xyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r2_10xyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r2_10xyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r2_10xyyyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r2_10xyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r2_10xyyyyyyyyyyyyyx(), r2_10xyyyyyyyyyyyyyy()}}}}}}}, T.foot(), r2_10xyyyyyyym(), Nil{})):
  C.cut_ok(2n, B.Passes{B.Sil{}}, r2_10xyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r2_10xyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r2_10xyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r2_10xyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r2_10xyyyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r2_10xyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r2_10xyyyyyyyyyyyyyx(), r2_10xyyyyyyyyyyyyyy()}}}}}}, T.foot(), r2_10xyyyyyyym(), Nil{}, r2_10xyyyyyyyxm(), r2_10xyyyyyyyym(), r2_10xyyyyyyyxe(), r2_10xyyyyyyyye(), r2_10xyyyyyyyx_ok(), r2_10xyyyyyyyy_ok())

def r2_10xyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Points{Game.West{}}, r2_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r2_10xyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r2_10xyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r2_10xyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r2_10xyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r2_10xyyyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r2_10xyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r2_10xyyyyyyyyyyyyyx(), r2_10xyyyyyyyyyyyyyy()}}}}}}}}, T.foot(), r2_10xyyyyyym(), Nil{})):
  C.cut_ok(2n, B.Points{Game.West{}}, r2_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r2_10xyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r2_10xyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r2_10xyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r2_10xyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r2_10xyyyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r2_10xyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r2_10xyyyyyyyyyyyyyx(), r2_10xyyyyyyyyyyyyyy()}}}}}}}, T.foot(), r2_10xyyyyyym(), Nil{}, r2_10xyyyyyyxm(), r2_10xyyyyyyym(), r2_10xyyyyyyxe(), r2_10xyyyyyyye(), r2_10xyyyyyyx_ok(), r2_10xyyyyyyy_ok())

def r2_10xyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Points{Game.North{}}, r2_10xyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r2_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r2_10xyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r2_10xyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r2_10xyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r2_10xyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r2_10xyyyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r2_10xyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r2_10xyyyyyyyyyyyyyx(), r2_10xyyyyyyyyyyyyyy()}}}}}}}}}, T.foot(), r2_10xyyyyym(), Nil{})):
  C.cut_ok(2n, B.Points{Game.North{}}, r2_10xyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r2_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r2_10xyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r2_10xyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r2_10xyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r2_10xyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r2_10xyyyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r2_10xyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r2_10xyyyyyyyyyyyyyx(), r2_10xyyyyyyyyyyyyyy()}}}}}}}}, T.foot(), r2_10xyyyyym(), Nil{}, r2_10xyyyyyxm(), r2_10xyyyyyym(), r2_10xyyyyyxe(), r2_10xyyyyyye(), r2_10xyyyyyx_ok(), r2_10xyyyyyy_ok())

def r2_10xyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Points{Game.East{}}, r2_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r2_10xyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r2_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r2_10xyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r2_10xyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r2_10xyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r2_10xyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r2_10xyyyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r2_10xyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r2_10xyyyyyyyyyyyyyx(), r2_10xyyyyyyyyyyyyyy()}}}}}}}}}}, T.foot(), r2_10xyyyym(), Nil{})):
  C.cut_ok(2n, B.Points{Game.East{}}, r2_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r2_10xyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r2_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r2_10xyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r2_10xyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r2_10xyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r2_10xyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r2_10xyyyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r2_10xyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r2_10xyyyyyyyyyyyyyx(), r2_10xyyyyyyyyyyyyyy()}}}}}}}}}, T.foot(), r2_10xyyyym(), Nil{}, r2_10xyyyyxm(), r2_10xyyyyym(), r2_10xyyyyxe(), r2_10xyyyyye(), r2_10xyyyyx_ok(), r2_10xyyyyy_ok())

def r2_10xyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Ends{}, r2_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r2_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r2_10xyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r2_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r2_10xyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r2_10xyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r2_10xyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r2_10xyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r2_10xyyyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r2_10xyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r2_10xyyyyyyyyyyyyyx(), r2_10xyyyyyyyyyyyyyy()}}}}}}}}}}}, T.foot(), r2_10xyyym(), Nil{})):
  C.cut_ok(2n, B.Ends{}, r2_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r2_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r2_10xyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r2_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r2_10xyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r2_10xyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r2_10xyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r2_10xyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r2_10xyyyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r2_10xyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r2_10xyyyyyyyyyyyyyx(), r2_10xyyyyyyyyyyyyyy()}}}}}}}}}}, T.foot(), r2_10xyyym(), Nil{}, r2_10xyyyxm(), r2_10xyyyym(), r2_10xyyyxe(), r2_10xyyyye(), r2_10xyyyx_ok(), r2_10xyyyy_ok())

def r2_10xyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Crosses{}, r2_10xyyx(), B.Cut{2n, B.Ends{}, r2_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r2_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r2_10xyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r2_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r2_10xyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r2_10xyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r2_10xyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r2_10xyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r2_10xyyyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r2_10xyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r2_10xyyyyyyyyyyyyyx(), r2_10xyyyyyyyyyyyyyy()}}}}}}}}}}}}, T.foot(), r2_10xyym(), Nil{})):
  C.cut_ok(2n, B.Crosses{}, r2_10xyyx(), B.Cut{2n, B.Ends{}, r2_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r2_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r2_10xyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r2_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r2_10xyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r2_10xyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r2_10xyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r2_10xyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r2_10xyyyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r2_10xyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r2_10xyyyyyyyyyyyyyx(), r2_10xyyyyyyyyyyyyyy()}}}}}}}}}}}, T.foot(), r2_10xyym(), Nil{}, r2_10xyyxm(), r2_10xyyym(), r2_10xyyxe(), r2_10xyyye(), r2_10xyyx_ok(), r2_10xyyy_ok())

def r2_10xy_ok() -> M.Yes(B.check(B.Cut{2n, B.Dead{}, r2_10xyx(), B.Cut{2n, B.Crosses{}, r2_10xyyx(), B.Cut{2n, B.Ends{}, r2_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r2_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r2_10xyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r2_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r2_10xyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r2_10xyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r2_10xyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r2_10xyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r2_10xyyyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r2_10xyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r2_10xyyyyyyyyyyyyyx(), r2_10xyyyyyyyyyyyyyy()}}}}}}}}}}}}}, T.foot(), r2_10xym(), Nil{})):
  C.cut_ok(2n, B.Dead{}, r2_10xyx(), B.Cut{2n, B.Crosses{}, r2_10xyyx(), B.Cut{2n, B.Ends{}, r2_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r2_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r2_10xyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r2_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r2_10xyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r2_10xyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r2_10xyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r2_10xyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r2_10xyyyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r2_10xyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r2_10xyyyyyyyyyyyyyx(), r2_10xyyyyyyyyyyyyyy()}}}}}}}}}}}}, T.foot(), r2_10xym(), Nil{}, r2_10xyxm(), r2_10xyym(), r2_10xyxe(), r2_10xyye(), r2_10xyx_ok(), r2_10xyy_ok())

def r2_10x_ok() -> M.Yes(B.check(B.Cut{1n, B.To{3n}, r2_10xx(), B.Cut{2n, B.Dead{}, r2_10xyx(), B.Cut{2n, B.Crosses{}, r2_10xyyx(), B.Cut{2n, B.Ends{}, r2_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r2_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r2_10xyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r2_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r2_10xyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r2_10xyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r2_10xyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r2_10xyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r2_10xyyyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r2_10xyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r2_10xyyyyyyyyyyyyyx(), r2_10xyyyyyyyyyyyyyy()}}}}}}}}}}}}}}, T.foot(), r2_10xm(), Nil{})):
  C.cut_ok(1n, B.To{3n}, r2_10xx(), B.Cut{2n, B.Dead{}, r2_10xyx(), B.Cut{2n, B.Crosses{}, r2_10xyyx(), B.Cut{2n, B.Ends{}, r2_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r2_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r2_10xyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r2_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r2_10xyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r2_10xyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r2_10xyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r2_10xyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r2_10xyyyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r2_10xyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r2_10xyyyyyyyyyyyyyx(), r2_10xyyyyyyyyyyyyyy()}}}}}}}}}}}}}, T.foot(), r2_10xm(), Nil{}, r2_10xxm(), r2_10xym(), r2_10xxe(), r2_10xye(), r2_10xx_ok(), r2_10xy_ok())

def r2_10ym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10ye() -> {r2_10ym() == B.cut(r2_10m(), 3n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r2_10yxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10yxe() -> {r2_10yxm() == B.cut(r2_10ym(), 2n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r2_10yxxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Cross{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10yxxe() -> {r2_10yxxm() == B.cut(r2_10yxm(), 3n, B.Crosses{}, True{}) : +List<B.Mask>}:
  {==}

def r2_10yxx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r2_10yxx_ok() -> M.Yes(B.check(r2_10yxx(), T.foot(), r2_10yxxm(), Nil{})):
  {==}

def r2_10yxym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10yxye() -> {r2_10yxym() == B.cut(r2_10yxm(), 3n, B.Crosses{}, False{}) : +List<B.Mask>}:
  {==}

def r2_10yxyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10yxyxe() -> {r2_10yxyxm() == B.cut(r2_10yxym(), 3n, B.Ends{}, True{}) : +List<B.Mask>}:
  {==}

def r2_10yxyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r2_10yxyx_ok() -> M.Yes(B.check(r2_10yxyx(), T.foot(), r2_10yxyxm(), Nil{})):
  {==}

def r2_10yxyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10yxyye() -> {r2_10yxyym() == B.cut(r2_10yxym(), 3n, B.Ends{}, False{}) : +List<B.Mask>}:
  {==}

def r2_10yxyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Belt{Game.East{}}, B.Arm{Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10yxyyxe() -> {r2_10yxyyxm() == B.cut(r2_10yxyym(), 3n, B.Points{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r2_10yxyyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r2_10yxyyx_ok() -> M.Yes(B.check(r2_10yxyyx(), T.foot(), r2_10yxyyxm(), Nil{})):
  {==}

def r2_10yxyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10yxyyye() -> {r2_10yxyyym() == B.cut(r2_10yxyym(), 3n, B.Points{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r2_10yxyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Belt{Game.West{}}, B.Arm{Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10yxyyyxe() -> {r2_10yxyyyxm() == B.cut(r2_10yxyyym(), 3n, B.Points{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r2_10yxyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r2_10yxyyyx_ok() -> M.Yes(B.check(r2_10yxyyyx(), T.foot(), r2_10yxyyyxm(), Nil{})):
  {==}

def r2_10yxyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10yxyyyye() -> {r2_10yxyyyym() == B.cut(r2_10yxyyym(), 3n, B.Points{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r2_10yxyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Belt{Game.South{}}, B.Arm{Game.South{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10yxyyyyxe() -> {r2_10yxyyyyxm() == B.cut(r2_10yxyyyym(), 3n, B.Points{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r2_10yxyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r2_10yxyyyyx_ok() -> M.Yes(B.check(r2_10yxyyyyx(), T.foot(), r2_10yxyyyyxm(), Nil{})):
  {==}

def r2_10yxyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10yxyyyyye() -> {r2_10yxyyyyym() == B.cut(r2_10yxyyyym(), 3n, B.Points{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r2_10yxyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10yxyyyyyxe() -> {r2_10yxyyyyyxm() == B.cut(r2_10yxyyyyym(), 3n, B.Passes{B.Sil{}}, True{}) : +List<B.Mask>}:
  {==}

def r2_10yxyyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r2_10yxyyyyyx_ok() -> M.Yes(B.check(r2_10yxyyyyyx(), T.foot(), r2_10yxyyyyyxm(), Nil{})):
  {==}

def r2_10yxyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10yxyyyyyye() -> {r2_10yxyyyyyym() == B.cut(r2_10yxyyyyym(), 3n, B.Passes{B.Sil{}}, False{}) : +List<B.Mask>}:
  {==}

def r2_10yxyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.North{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10yxyyyyyyxe() -> {r2_10yxyyyyyyxm() == B.cut(r2_10yxyyyyyym(), 3n, B.Aims{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r2_10yxyyyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r2_10yxyyyyyyx_ok() -> M.Yes(B.check(r2_10yxyyyyyyx(), T.foot(), r2_10yxyyyyyyxm(), Nil{})):
  {==}

def r2_10yxyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10yxyyyyyyye() -> {r2_10yxyyyyyyym() == B.cut(r2_10yxyyyyyym(), 3n, B.Aims{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r2_10yxyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10yxyyyyyyyxe() -> {r2_10yxyyyyyyyxm() == B.cut(r2_10yxyyyyyyym(), 3n, B.Aims{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r2_10yxyyyyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r2_10yxyyyyyyyx_ok() -> M.Yes(B.check(r2_10yxyyyyyyyx(), T.foot(), r2_10yxyyyyyyyxm(), Nil{})):
  {==}

def r2_10yxyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10yxyyyyyyyye() -> {r2_10yxyyyyyyyym() == B.cut(r2_10yxyyyyyyym(), 3n, B.Aims{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r2_10yxyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{2n, Game.South{}}, B.Link{3n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10yxyyyyyyyyxe() -> {r2_10yxyyyyyyyyxm() == B.cut(r2_10yxyyyyyyyym(), 3n, B.Aims{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r2_10yxyyyyyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r2_10yxyyyyyyyyx_ok() -> M.Yes(B.check(r2_10yxyyyyyyyyx(), T.foot(), r2_10yxyyyyyyyyxm(), Nil{})):
  {==}

def r2_10yxyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10yxyyyyyyyyye() -> {r2_10yxyyyyyyyyym() == B.cut(r2_10yxyyyyyyyym(), 3n, B.Aims{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r2_10yxyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10yxyyyyyyyyyxe() -> {r2_10yxyyyyyyyyyxm() == B.cut(r2_10yxyyyyyyyyym(), 3n, B.To{3n}, True{}) : +List<B.Mask>}:
  {==}

def r2_10yxyyyyyyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r2_10yxyyyyyyyyyx_ok() -> M.Yes(B.check(r2_10yxyyyyyyyyyx(), T.foot(), r2_10yxyyyyyyyyyxm(), Nil{})):
  {==}

def r2_10yxyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10yxyyyyyyyyyye() -> {r2_10yxyyyyyyyyyym() == B.cut(r2_10yxyyyyyyyyym(), 3n, B.To{3n}, False{}) : +List<B.Mask>}:
  {==}

def r2_10yxyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10yxyyyyyyyyyyxe() -> {r2_10yxyyyyyyyyyyxm() == B.cut(r2_10yxyyyyyyyyyym(), 4n, B.To{2n}, True{}) : +List<B.Mask>}:
  {==}

def r2_10yxyyyyyyyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 3n}

def r2_10yxyyyyyyyyyyx_ok() -> M.Yes(B.check(r2_10yxyyyyyyyyyyx(), T.foot(), r2_10yxyyyyyyyyyyxm(), Nil{})):
  {==}

def r2_10yxyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10yxyyyyyyyyyyye() -> {r2_10yxyyyyyyyyyyym() == B.cut(r2_10yxyyyyyyyyyym(), 4n, B.To{2n}, False{}) : +List<B.Mask>}:
  {==}

def r2_10yxyyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10yxyyyyyyyyyyyxe() -> {r2_10yxyyyyyyyyyyyxm() == B.gap(r2_10yxyyyyyyyyyyym(), 0n, Game.South{}, B.Of{B.Sand{}}, True{}) : +List<B.Mask>}:
  {==}

def r2_10yxyyyyyyyyyyyx() -> B.Tree:
  B.Cut{4n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Links{}, B.Cut{1n, B.To{3n}, B.Cut{3n, B.Links{}, B.Starve{B.Sil{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Hubs{}, B.Leak{B.Sand{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{3n, Game.East{}, 0n}]}, B.Cut{3n, B.Overs{}, B.Leak{B.Sand{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{3n, Game.East{}, 0n}]}, B.Cut{3n, B.Gates{}, B.Cut{3n, B.Passes{B.Sand{}}, B.Cut{5n, B.Sorts{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 2n}, B.Starve{B.Coal{}, 0n}}}}}, B.Leak{B.Sand{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{3n, Game.East{}, 0n}]}}, B.Leak{B.Sand{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{3n, Game.East{}, 0n}]}}}}}}}}, B.Starve{B.Sil{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}

def r2_10yxyyyyyyyyyyyx_ok() -> M.Yes(B.check(r2_10yxyyyyyyyyyyyx(), T.foot(), r2_10yxyyyyyyyyyyyxm(), Nil{})):
  {==}

def r2_10yxyyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10yxyyyyyyyyyyyye() -> {r2_10yxyyyyyyyyyyyym() == B.gap(r2_10yxyyyyyyyyyyym(), 0n, Game.South{}, B.Of{B.Sand{}}, False{}) : +List<B.Mask>}:
  {==}

def r2_10yxyyyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10yxyyyyyyyyyyyyxe() -> {r2_10yxyyyyyyyyyyyyxm() == B.cut(r2_10yxyyyyyyyyyyyym(), 4n, B.Hubs{}, True{}) : +List<B.Mask>}:
  {==}

def r2_10yxyyyyyyyyyyyyx() -> B.Tree:
  B.Starve{B.Sand{}, 0n}

def r2_10yxyyyyyyyyyyyyx_ok() -> M.Yes(B.check(r2_10yxyyyyyyyyyyyyx(), T.foot(), r2_10yxyyyyyyyyyyyyxm(), Nil{})):
  {==}

def r2_10yxyyyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10yxyyyyyyyyyyyyye() -> {r2_10yxyyyyyyyyyyyyym() == B.cut(r2_10yxyyyyyyyyyyyym(), 4n, B.Hubs{}, False{}) : +List<B.Mask>}:
  {==}

def r2_10yxyyyyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10yxyyyyyyyyyyyyyxe() -> {r2_10yxyyyyyyyyyyyyyxm() == B.cut(r2_10yxyyyyyyyyyyyyym(), 4n, B.Overs{}, True{}) : +List<B.Mask>}:
  {==}

def r2_10yxyyyyyyyyyyyyyx() -> B.Tree:
  B.Starve{B.Sand{}, 0n}

def r2_10yxyyyyyyyyyyyyyx_ok() -> M.Yes(B.check(r2_10yxyyyyyyyyyyyyyx(), T.foot(), r2_10yxyyyyyyyyyyyyyxm(), Nil{})):
  {==}

def r2_10yxyyyyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10yxyyyyyyyyyyyyyye() -> {r2_10yxyyyyyyyyyyyyyym() == B.cut(r2_10yxyyyyyyyyyyyyym(), 4n, B.Overs{}, False{}) : +List<B.Mask>}:
  {==}

def r2_10yxyyyyyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10yxyyyyyyyyyyyyyyxe() -> {r2_10yxyyyyyyyyyyyyyyxm() == B.cut(r2_10yxyyyyyyyyyyyyyym(), 4n, B.Gates{}, True{}) : +List<B.Mask>}:
  {==}

def r2_10yxyyyyyyyyyyyyyyx() -> B.Tree:
  B.Starve{B.Sand{}, 0n}

def r2_10yxyyyyyyyyyyyyyyx_ok() -> M.Yes(B.check(r2_10yxyyyyyyyyyyyyyyx(), T.foot(), r2_10yxyyyyyyyyyyyyyyxm(), Nil{})):
  {==}

def r2_10yxyyyyyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10yxyyyyyyyyyyyyyyye() -> {r2_10yxyyyyyyyyyyyyyyym() == B.cut(r2_10yxyyyyyyyyyyyyyym(), 4n, B.Gates{}, False{}) : +List<B.Mask>}:
  {==}

def r2_10yxyyyyyyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10yxyyyyyyyyyyyyyyyxe() -> {r2_10yxyyyyyyyyyyyyyyyxm() == B.cut(r2_10yxyyyyyyyyyyyyyyym(), 4n, B.Unls{}, True{}) : +List<B.Mask>}:
  {==}

def r2_10yxyyyyyyyyyyyyyyyx() -> B.Tree:
  B.Starve{B.Sand{}, 0n}

def r2_10yxyyyyyyyyyyyyyyyx_ok() -> M.Yes(B.check(r2_10yxyyyyyyyyyyyyyyyx(), T.foot(), r2_10yxyyyyyyyyyyyyyyyxm(), Nil{})):
  {==}

def r2_10yxyyyyyyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10yxyyyyyyyyyyyyyyyye() -> {r2_10yxyyyyyyyyyyyyyyyym() == B.cut(r2_10yxyyyyyyyyyyyyyyym(), 4n, B.Unls{}, False{}) : +List<B.Mask>}:
  {==}

def r2_10yxyyyyyyyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10yxyyyyyyyyyyyyyyyyxe() -> {r2_10yxyyyyyyyyyyyyyyyyxm() == B.cut(r2_10yxyyyyyyyyyyyyyyyym(), 4n, B.Links{}, True{}) : +List<B.Mask>}:
  {==}

def r2_10yxyyyyyyyyyyyyyyyyx() -> B.Tree:
  B.Cut{5n, B.Sorts{}, B.Starve{B.Sand{}, 0n}, B.Cut{5n, B.Belts{}, B.Starve{B.Sand{}, 0n}, B.Gap{3n, Game.North{}, B.Outs{}, B.Cut{3n, B.Lets{B.Coal{}}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}]}, B.Cut{3n, B.Lets{B.Sand{}}, B.Leak{B.Sand{}, [B.At{3n, Game.East{}, 0n}]}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, B.Cut{5n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{5n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Gap{0n, Game.South{}, B.Outs{}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Cut{1n, B.To{3n}, B.Cut{3n, B.Hubs{}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{3n, Game.East{}, 0n}]}, B.Cut{3n, B.Overs{}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{3n, Game.East{}, 0n}]}, B.Cut{3n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Unls{}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{3n, Game.East{}, 0n}]}, B.Cut{3n, B.Links{}, B.Starve{B.Sil{}, 0n}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{3n, Game.East{}, 0n}]}}}}}}, B.Starve{B.Sil{}, 0n}}}}}, B.Starve{B.Sand{}, 0n}}}}, B.Cut{5n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{5n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{5n, B.Ends{}, B.Cut{3n, B.Links{}, B.Starve{B.Sil{}, 2n}, B.Cut{1n, B.To{3n}, B.Starve{B.Coal{}, 2n}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Starve{B.Coal{}, 0n}}}}}}}, B.Starve{B.Coal{}, 3n}}}}}}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Overs{}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Gates{}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Unls{}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Links{}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Cut{5n, B.Ends{}, B.Starve{B.Sil{}, 2n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}, B.Leak{B.Sand{}, [B.At{3n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}}}, B.Starve{B.Sil{}, 1n}}}}}}}}}}}

def r2_10yxyyyyyyyyyyyyyyyyx_ok() -> M.Yes(B.check(r2_10yxyyyyyyyyyyyyyyyyx(), T.foot(), r2_10yxyyyyyyyyyyyyyyyyxm(), Nil{})):
  {==}

def r2_10yxyyyyyyyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10yxyyyyyyyyyyyyyyyyye() -> {r2_10yxyyyyyyyyyyyyyyyyym() == B.cut(r2_10yxyyyyyyyyyyyyyyyym(), 4n, B.Links{}, False{}) : +List<B.Mask>}:
  {==}

def r2_10yxyyyyyyyyyyyyyyyyy() -> B.Tree:
  B.Starve{B.Sand{}, 0n}

def r2_10yxyyyyyyyyyyyyyyyyy_ok() -> M.Yes(B.check(r2_10yxyyyyyyyyyyyyyyyyy(), T.foot(), r2_10yxyyyyyyyyyyyyyyyyym(), Nil{})):
  {==}

def r2_10yxyyyyyyyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}, T.foot(), r2_10yxyyyyyyyyyyyyyyyym(), Nil{})):
  C.cut_ok(4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy(), T.foot(), r2_10yxyyyyyyyyyyyyyyyym(), Nil{}, r2_10yxyyyyyyyyyyyyyyyyxm(), r2_10yxyyyyyyyyyyyyyyyyym(), r2_10yxyyyyyyyyyyyyyyyyxe(), r2_10yxyyyyyyyyyyyyyyyyye(), r2_10yxyyyyyyyyyyyyyyyyx_ok(), r2_10yxyyyyyyyyyyyyyyyyy_ok())

def r2_10yxyyyyyyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}, T.foot(), r2_10yxyyyyyyyyyyyyyyym(), Nil{})):
  C.cut_ok(4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}, T.foot(), r2_10yxyyyyyyyyyyyyyyym(), Nil{}, r2_10yxyyyyyyyyyyyyyyyxm(), r2_10yxyyyyyyyyyyyyyyyym(), r2_10yxyyyyyyyyyyyyyyyxe(), r2_10yxyyyyyyyyyyyyyyyye(), r2_10yxyyyyyyyyyyyyyyyx_ok(), r2_10yxyyyyyyyyyyyyyyyy_ok())

def r2_10yxyyyyyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}}, T.foot(), r2_10yxyyyyyyyyyyyyyym(), Nil{})):
  C.cut_ok(4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}, T.foot(), r2_10yxyyyyyyyyyyyyyym(), Nil{}, r2_10yxyyyyyyyyyyyyyyxm(), r2_10yxyyyyyyyyyyyyyyym(), r2_10yxyyyyyyyyyyyyyyxe(), r2_10yxyyyyyyyyyyyyyyye(), r2_10yxyyyyyyyyyyyyyyx_ok(), r2_10yxyyyyyyyyyyyyyyy_ok())

def r2_10yxyyyyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{4n, B.Overs{}, r2_10yxyyyyyyyyyyyyyx(), B.Cut{4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}}}, T.foot(), r2_10yxyyyyyyyyyyyyym(), Nil{})):
  C.cut_ok(4n, B.Overs{}, r2_10yxyyyyyyyyyyyyyx(), B.Cut{4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}}, T.foot(), r2_10yxyyyyyyyyyyyyym(), Nil{}, r2_10yxyyyyyyyyyyyyyxm(), r2_10yxyyyyyyyyyyyyyym(), r2_10yxyyyyyyyyyyyyyxe(), r2_10yxyyyyyyyyyyyyyye(), r2_10yxyyyyyyyyyyyyyx_ok(), r2_10yxyyyyyyyyyyyyyy_ok())

def r2_10yxyyyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{4n, B.Hubs{}, r2_10yxyyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r2_10yxyyyyyyyyyyyyyx(), B.Cut{4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}}}}, T.foot(), r2_10yxyyyyyyyyyyyym(), Nil{})):
  C.cut_ok(4n, B.Hubs{}, r2_10yxyyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r2_10yxyyyyyyyyyyyyyx(), B.Cut{4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}}}, T.foot(), r2_10yxyyyyyyyyyyyym(), Nil{}, r2_10yxyyyyyyyyyyyyxm(), r2_10yxyyyyyyyyyyyyym(), r2_10yxyyyyyyyyyyyyxe(), r2_10yxyyyyyyyyyyyyye(), r2_10yxyyyyyyyyyyyyx_ok(), r2_10yxyyyyyyyyyyyyy_ok())

def r2_10yxyyyyyyyyyyy_ok() -> M.Yes(B.check(B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, r2_10yxyyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r2_10yxyyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r2_10yxyyyyyyyyyyyyyx(), B.Cut{4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}}}}}, T.foot(), r2_10yxyyyyyyyyyyym(), Nil{})):
  C.gap_ok(0n, Game.South{}, B.Of{B.Sand{}}, r2_10yxyyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r2_10yxyyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r2_10yxyyyyyyyyyyyyyx(), B.Cut{4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}}}}, T.foot(), r2_10yxyyyyyyyyyyym(), Nil{}, r2_10yxyyyyyyyyyyyxm(), r2_10yxyyyyyyyyyyyym(), r2_10yxyyyyyyyyyyyxe(), r2_10yxyyyyyyyyyyyye(), r2_10yxyyyyyyyyyyyx_ok(), r2_10yxyyyyyyyyyyyy_ok())

def r2_10yxyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{4n, B.To{2n}, r2_10yxyyyyyyyyyyx(), B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, r2_10yxyyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r2_10yxyyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r2_10yxyyyyyyyyyyyyyx(), B.Cut{4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}}}}}}, T.foot(), r2_10yxyyyyyyyyyym(), Nil{})):
  C.cut_ok(4n, B.To{2n}, r2_10yxyyyyyyyyyyx(), B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, r2_10yxyyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r2_10yxyyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r2_10yxyyyyyyyyyyyyyx(), B.Cut{4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}}}}}, T.foot(), r2_10yxyyyyyyyyyym(), Nil{}, r2_10yxyyyyyyyyyyxm(), r2_10yxyyyyyyyyyyym(), r2_10yxyyyyyyyyyyxe(), r2_10yxyyyyyyyyyyye(), r2_10yxyyyyyyyyyyx_ok(), r2_10yxyyyyyyyyyyy_ok())

def r2_10yxyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.To{3n}, r2_10yxyyyyyyyyyx(), B.Cut{4n, B.To{2n}, r2_10yxyyyyyyyyyyx(), B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, r2_10yxyyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r2_10yxyyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r2_10yxyyyyyyyyyyyyyx(), B.Cut{4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}}}}}}}, T.foot(), r2_10yxyyyyyyyyym(), Nil{})):
  C.cut_ok(3n, B.To{3n}, r2_10yxyyyyyyyyyx(), B.Cut{4n, B.To{2n}, r2_10yxyyyyyyyyyyx(), B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, r2_10yxyyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r2_10yxyyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r2_10yxyyyyyyyyyyyyyx(), B.Cut{4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}}}}}}, T.foot(), r2_10yxyyyyyyyyym(), Nil{}, r2_10yxyyyyyyyyyxm(), r2_10yxyyyyyyyyyym(), r2_10yxyyyyyyyyyxe(), r2_10yxyyyyyyyyyye(), r2_10yxyyyyyyyyyx_ok(), r2_10yxyyyyyyyyyy_ok())

def r2_10yxyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Aims{Game.South{}}, r2_10yxyyyyyyyyx(), B.Cut{3n, B.To{3n}, r2_10yxyyyyyyyyyx(), B.Cut{4n, B.To{2n}, r2_10yxyyyyyyyyyyx(), B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, r2_10yxyyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r2_10yxyyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r2_10yxyyyyyyyyyyyyyx(), B.Cut{4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}}}}}}}}, T.foot(), r2_10yxyyyyyyyym(), Nil{})):
  C.cut_ok(3n, B.Aims{Game.South{}}, r2_10yxyyyyyyyyx(), B.Cut{3n, B.To{3n}, r2_10yxyyyyyyyyyx(), B.Cut{4n, B.To{2n}, r2_10yxyyyyyyyyyyx(), B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, r2_10yxyyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r2_10yxyyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r2_10yxyyyyyyyyyyyyyx(), B.Cut{4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}}}}}}}, T.foot(), r2_10yxyyyyyyyym(), Nil{}, r2_10yxyyyyyyyyxm(), r2_10yxyyyyyyyyym(), r2_10yxyyyyyyyyxe(), r2_10yxyyyyyyyyye(), r2_10yxyyyyyyyyx_ok(), r2_10yxyyyyyyyyy_ok())

def r2_10yxyyyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Aims{Game.West{}}, r2_10yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r2_10yxyyyyyyyyx(), B.Cut{3n, B.To{3n}, r2_10yxyyyyyyyyyx(), B.Cut{4n, B.To{2n}, r2_10yxyyyyyyyyyyx(), B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, r2_10yxyyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r2_10yxyyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r2_10yxyyyyyyyyyyyyyx(), B.Cut{4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}}}}}}}}}, T.foot(), r2_10yxyyyyyyym(), Nil{})):
  C.cut_ok(3n, B.Aims{Game.West{}}, r2_10yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r2_10yxyyyyyyyyx(), B.Cut{3n, B.To{3n}, r2_10yxyyyyyyyyyx(), B.Cut{4n, B.To{2n}, r2_10yxyyyyyyyyyyx(), B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, r2_10yxyyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r2_10yxyyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r2_10yxyyyyyyyyyyyyyx(), B.Cut{4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}}}}}}}}, T.foot(), r2_10yxyyyyyyym(), Nil{}, r2_10yxyyyyyyyxm(), r2_10yxyyyyyyyym(), r2_10yxyyyyyyyxe(), r2_10yxyyyyyyyye(), r2_10yxyyyyyyyx_ok(), r2_10yxyyyyyyyy_ok())

def r2_10yxyyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Aims{Game.North{}}, r2_10yxyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r2_10yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r2_10yxyyyyyyyyx(), B.Cut{3n, B.To{3n}, r2_10yxyyyyyyyyyx(), B.Cut{4n, B.To{2n}, r2_10yxyyyyyyyyyyx(), B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, r2_10yxyyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r2_10yxyyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r2_10yxyyyyyyyyyyyyyx(), B.Cut{4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}}}}}}}}}}, T.foot(), r2_10yxyyyyyym(), Nil{})):
  C.cut_ok(3n, B.Aims{Game.North{}}, r2_10yxyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r2_10yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r2_10yxyyyyyyyyx(), B.Cut{3n, B.To{3n}, r2_10yxyyyyyyyyyx(), B.Cut{4n, B.To{2n}, r2_10yxyyyyyyyyyyx(), B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, r2_10yxyyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r2_10yxyyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r2_10yxyyyyyyyyyyyyyx(), B.Cut{4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}}}}}}}}}, T.foot(), r2_10yxyyyyyym(), Nil{}, r2_10yxyyyyyyxm(), r2_10yxyyyyyyym(), r2_10yxyyyyyyxe(), r2_10yxyyyyyyye(), r2_10yxyyyyyyx_ok(), r2_10yxyyyyyyy_ok())

def r2_10yxyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Passes{B.Sil{}}, r2_10yxyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r2_10yxyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r2_10yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r2_10yxyyyyyyyyx(), B.Cut{3n, B.To{3n}, r2_10yxyyyyyyyyyx(), B.Cut{4n, B.To{2n}, r2_10yxyyyyyyyyyyx(), B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, r2_10yxyyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r2_10yxyyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r2_10yxyyyyyyyyyyyyyx(), B.Cut{4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}, T.foot(), r2_10yxyyyyym(), Nil{})):
  C.cut_ok(3n, B.Passes{B.Sil{}}, r2_10yxyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r2_10yxyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r2_10yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r2_10yxyyyyyyyyx(), B.Cut{3n, B.To{3n}, r2_10yxyyyyyyyyyx(), B.Cut{4n, B.To{2n}, r2_10yxyyyyyyyyyyx(), B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, r2_10yxyyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r2_10yxyyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r2_10yxyyyyyyyyyyyyyx(), B.Cut{4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}}}}}}}}}}, T.foot(), r2_10yxyyyyym(), Nil{}, r2_10yxyyyyyxm(), r2_10yxyyyyyym(), r2_10yxyyyyyxe(), r2_10yxyyyyyye(), r2_10yxyyyyyx_ok(), r2_10yxyyyyyy_ok())

def r2_10yxyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Points{Game.South{}}, r2_10yxyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r2_10yxyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r2_10yxyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r2_10yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r2_10yxyyyyyyyyx(), B.Cut{3n, B.To{3n}, r2_10yxyyyyyyyyyx(), B.Cut{4n, B.To{2n}, r2_10yxyyyyyyyyyyx(), B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, r2_10yxyyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r2_10yxyyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r2_10yxyyyyyyyyyyyyyx(), B.Cut{4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}, T.foot(), r2_10yxyyyym(), Nil{})):
  C.cut_ok(3n, B.Points{Game.South{}}, r2_10yxyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r2_10yxyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r2_10yxyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r2_10yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r2_10yxyyyyyyyyx(), B.Cut{3n, B.To{3n}, r2_10yxyyyyyyyyyx(), B.Cut{4n, B.To{2n}, r2_10yxyyyyyyyyyyx(), B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, r2_10yxyyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r2_10yxyyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r2_10yxyyyyyyyyyyyyyx(), B.Cut{4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}, T.foot(), r2_10yxyyyym(), Nil{}, r2_10yxyyyyxm(), r2_10yxyyyyym(), r2_10yxyyyyxe(), r2_10yxyyyyye(), r2_10yxyyyyx_ok(), r2_10yxyyyyy_ok())

def r2_10yxyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Points{Game.West{}}, r2_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r2_10yxyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r2_10yxyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r2_10yxyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r2_10yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r2_10yxyyyyyyyyx(), B.Cut{3n, B.To{3n}, r2_10yxyyyyyyyyyx(), B.Cut{4n, B.To{2n}, r2_10yxyyyyyyyyyyx(), B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, r2_10yxyyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r2_10yxyyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r2_10yxyyyyyyyyyyyyyx(), B.Cut{4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}, T.foot(), r2_10yxyyym(), Nil{})):
  C.cut_ok(3n, B.Points{Game.West{}}, r2_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r2_10yxyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r2_10yxyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r2_10yxyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r2_10yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r2_10yxyyyyyyyyx(), B.Cut{3n, B.To{3n}, r2_10yxyyyyyyyyyx(), B.Cut{4n, B.To{2n}, r2_10yxyyyyyyyyyyx(), B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, r2_10yxyyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r2_10yxyyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r2_10yxyyyyyyyyyyyyyx(), B.Cut{4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}, T.foot(), r2_10yxyyym(), Nil{}, r2_10yxyyyxm(), r2_10yxyyyym(), r2_10yxyyyxe(), r2_10yxyyyye(), r2_10yxyyyx_ok(), r2_10yxyyyy_ok())

def r2_10yxyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Points{Game.East{}}, r2_10yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r2_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r2_10yxyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r2_10yxyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r2_10yxyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r2_10yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r2_10yxyyyyyyyyx(), B.Cut{3n, B.To{3n}, r2_10yxyyyyyyyyyx(), B.Cut{4n, B.To{2n}, r2_10yxyyyyyyyyyyx(), B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, r2_10yxyyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r2_10yxyyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r2_10yxyyyyyyyyyyyyyx(), B.Cut{4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, T.foot(), r2_10yxyym(), Nil{})):
  C.cut_ok(3n, B.Points{Game.East{}}, r2_10yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r2_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r2_10yxyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r2_10yxyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r2_10yxyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r2_10yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r2_10yxyyyyyyyyx(), B.Cut{3n, B.To{3n}, r2_10yxyyyyyyyyyx(), B.Cut{4n, B.To{2n}, r2_10yxyyyyyyyyyyx(), B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, r2_10yxyyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r2_10yxyyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r2_10yxyyyyyyyyyyyyyx(), B.Cut{4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}, T.foot(), r2_10yxyym(), Nil{}, r2_10yxyyxm(), r2_10yxyyym(), r2_10yxyyxe(), r2_10yxyyye(), r2_10yxyyx_ok(), r2_10yxyyy_ok())

def r2_10yxy_ok() -> M.Yes(B.check(B.Cut{3n, B.Ends{}, r2_10yxyx(), B.Cut{3n, B.Points{Game.East{}}, r2_10yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r2_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r2_10yxyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r2_10yxyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r2_10yxyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r2_10yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r2_10yxyyyyyyyyx(), B.Cut{3n, B.To{3n}, r2_10yxyyyyyyyyyx(), B.Cut{4n, B.To{2n}, r2_10yxyyyyyyyyyyx(), B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, r2_10yxyyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r2_10yxyyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r2_10yxyyyyyyyyyyyyyx(), B.Cut{4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}, T.foot(), r2_10yxym(), Nil{})):
  C.cut_ok(3n, B.Ends{}, r2_10yxyx(), B.Cut{3n, B.Points{Game.East{}}, r2_10yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r2_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r2_10yxyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r2_10yxyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r2_10yxyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r2_10yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r2_10yxyyyyyyyyx(), B.Cut{3n, B.To{3n}, r2_10yxyyyyyyyyyx(), B.Cut{4n, B.To{2n}, r2_10yxyyyyyyyyyyx(), B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, r2_10yxyyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r2_10yxyyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r2_10yxyyyyyyyyyyyyyx(), B.Cut{4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, T.foot(), r2_10yxym(), Nil{}, r2_10yxyxm(), r2_10yxyym(), r2_10yxyxe(), r2_10yxyye(), r2_10yxyx_ok(), r2_10yxyy_ok())

def r2_10yx_ok() -> M.Yes(B.check(B.Cut{3n, B.Crosses{}, r2_10yxx(), B.Cut{3n, B.Ends{}, r2_10yxyx(), B.Cut{3n, B.Points{Game.East{}}, r2_10yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r2_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r2_10yxyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r2_10yxyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r2_10yxyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r2_10yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r2_10yxyyyyyyyyx(), B.Cut{3n, B.To{3n}, r2_10yxyyyyyyyyyx(), B.Cut{4n, B.To{2n}, r2_10yxyyyyyyyyyyx(), B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, r2_10yxyyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r2_10yxyyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r2_10yxyyyyyyyyyyyyyx(), B.Cut{4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}, T.foot(), r2_10yxm(), Nil{})):
  C.cut_ok(3n, B.Crosses{}, r2_10yxx(), B.Cut{3n, B.Ends{}, r2_10yxyx(), B.Cut{3n, B.Points{Game.East{}}, r2_10yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r2_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r2_10yxyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r2_10yxyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r2_10yxyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r2_10yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r2_10yxyyyyyyyyx(), B.Cut{3n, B.To{3n}, r2_10yxyyyyyyyyyx(), B.Cut{4n, B.To{2n}, r2_10yxyyyyyyyyyyx(), B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, r2_10yxyyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r2_10yxyyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r2_10yxyyyyyyyyyyyyyx(), B.Cut{4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}, T.foot(), r2_10yxm(), Nil{}, r2_10yxxm(), r2_10yxym(), r2_10yxxe(), r2_10yxye(), r2_10yxx_ok(), r2_10yxy_ok())

def r2_10yym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10yye() -> {r2_10yym() == B.cut(r2_10ym(), 2n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r2_10yy() -> B.Tree:
  B.Full{}

def r2_10yy_ok() -> M.Yes(B.check(r2_10yy(), T.foot(), r2_10yym(), Nil{})):
  {==}

def r2_10y_ok() -> M.Yes(B.check(B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r2_10yxx(), B.Cut{3n, B.Ends{}, r2_10yxyx(), B.Cut{3n, B.Points{Game.East{}}, r2_10yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r2_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r2_10yxyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r2_10yxyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r2_10yxyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r2_10yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r2_10yxyyyyyyyyx(), B.Cut{3n, B.To{3n}, r2_10yxyyyyyyyyyx(), B.Cut{4n, B.To{2n}, r2_10yxyyyyyyyyyyx(), B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, r2_10yxyyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r2_10yxyyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r2_10yxyyyyyyyyyyyyyx(), B.Cut{4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}, r2_10yy()}, T.foot(), r2_10ym(), Nil{})):
  C.cut_ok(2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r2_10yxx(), B.Cut{3n, B.Ends{}, r2_10yxyx(), B.Cut{3n, B.Points{Game.East{}}, r2_10yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r2_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r2_10yxyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r2_10yxyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r2_10yxyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r2_10yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r2_10yxyyyyyyyyx(), B.Cut{3n, B.To{3n}, r2_10yxyyyyyyyyyx(), B.Cut{4n, B.To{2n}, r2_10yxyyyyyyyyyyx(), B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, r2_10yxyyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r2_10yxyyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r2_10yxyyyyyyyyyyyyyx(), B.Cut{4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}, r2_10yy(), T.foot(), r2_10ym(), Nil{}, r2_10yxm(), r2_10yym(), r2_10yxe(), r2_10yye(), r2_10yx_ok(), r2_10yy_ok())

def r2_10_ok() -> M.Yes(B.check(B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r2_10xx(), B.Cut{2n, B.Dead{}, r2_10xyx(), B.Cut{2n, B.Crosses{}, r2_10xyyx(), B.Cut{2n, B.Ends{}, r2_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r2_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r2_10xyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r2_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r2_10xyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r2_10xyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r2_10xyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r2_10xyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r2_10xyyyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r2_10xyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r2_10xyyyyyyyyyyyyyx(), r2_10xyyyyyyyyyyyyyy()}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r2_10yxx(), B.Cut{3n, B.Ends{}, r2_10yxyx(), B.Cut{3n, B.Points{Game.East{}}, r2_10yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r2_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r2_10yxyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r2_10yxyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r2_10yxyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r2_10yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r2_10yxyyyyyyyyx(), B.Cut{3n, B.To{3n}, r2_10yxyyyyyyyyyx(), B.Cut{4n, B.To{2n}, r2_10yxyyyyyyyyyyx(), B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, r2_10yxyyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r2_10yxyyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r2_10yxyyyyyyyyyyyyyx(), B.Cut{4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}, r2_10yy()}}, T.foot(), r2_10m(), Nil{})):
  C.cut_ok(3n, B.Dead{}, B.Cut{1n, B.To{3n}, r2_10xx(), B.Cut{2n, B.Dead{}, r2_10xyx(), B.Cut{2n, B.Crosses{}, r2_10xyyx(), B.Cut{2n, B.Ends{}, r2_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r2_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r2_10xyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r2_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r2_10xyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r2_10xyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r2_10xyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r2_10xyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r2_10xyyyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r2_10xyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r2_10xyyyyyyyyyyyyyx(), r2_10xyyyyyyyyyyyyyy()}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r2_10yxx(), B.Cut{3n, B.Ends{}, r2_10yxyx(), B.Cut{3n, B.Points{Game.East{}}, r2_10yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r2_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r2_10yxyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r2_10yxyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r2_10yxyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r2_10yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r2_10yxyyyyyyyyx(), B.Cut{3n, B.To{3n}, r2_10yxyyyyyyyyyx(), B.Cut{4n, B.To{2n}, r2_10yxyyyyyyyyyyx(), B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, r2_10yxyyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r2_10yxyyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r2_10yxyyyyyyyyyyyyyx(), B.Cut{4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}, r2_10yy()}, T.foot(), r2_10m(), Nil{}, r2_10xm(), r2_10ym(), r2_10xe(), r2_10ye(), r2_10x_ok(), r2_10y_ok())

def r2_11m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_11e() -> {r2_11m() == B.meld(T.a2(), T.b11()) : +List<B.Mask>}:
  {==}

def r2_11() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Dead{}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 2n}, B.Cut{2n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 1n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 1n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Unls{}, B.Cut{2n, B.Lets{B.Coal{}}, B.Cut{2n, B.Lets{B.Sand{}}, B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, B.Starve{B.Sil{}, 1n}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}]}}, B.Starve{B.Sil{}, 1n}}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Coal{}, 2n}}}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 2n}, B.Cut{3n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 1n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 1n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Unls{}, B.Cut{3n, B.Lets{B.Coal{}}, B.Cut{3n, B.Lets{B.Sand{}}, B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, B.Starve{B.Sil{}, 1n}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}]}}, B.Starve{B.Sil{}, 1n}}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Coal{}, 2n}}}}}}}}}}}}}}}, B.Full{}}}

def r2_11_ok() -> M.Yes(B.check(r2_11(), T.foot(), r2_11m(), Nil{})):
  {==}

def row2() -> +List<B.Tree>:
  [r2_0(), r2_1(), r2_2(), r2_3(), r2_4(), r2_5(), B.Cut{3n, B.Dead{}, r2_6x(), r2_6y()}, r2_7(), r2_8(), B.Cut{3n, B.Dead{}, r2_9x(), r2_9y()}, B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r2_10xx(), B.Cut{2n, B.Dead{}, r2_10xyx(), B.Cut{2n, B.Crosses{}, r2_10xyyx(), B.Cut{2n, B.Ends{}, r2_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r2_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r2_10xyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r2_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r2_10xyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r2_10xyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r2_10xyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r2_10xyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r2_10xyyyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r2_10xyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r2_10xyyyyyyyyyyyyyx(), r2_10xyyyyyyyyyyyyyy()}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r2_10yxx(), B.Cut{3n, B.Ends{}, r2_10yxyx(), B.Cut{3n, B.Points{Game.East{}}, r2_10yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r2_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r2_10yxyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r2_10yxyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r2_10yxyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r2_10yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r2_10yxyyyyyyyyx(), B.Cut{3n, B.To{3n}, r2_10yxyyyyyyyyyx(), B.Cut{4n, B.To{2n}, r2_10yxyyyyyyyyyyx(), B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, r2_10yxyyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r2_10yxyyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r2_10yxyyyyyyyyyyyyyx(), B.Cut{4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}, r2_10yy()}}, r2_11()]

def row2_is() -> {[r2_0(), r2_1(), r2_2(), r2_3(), r2_4(), r2_5(), B.Cut{3n, B.Dead{}, r2_6x(), r2_6y()}, r2_7(), r2_8(), B.Cut{3n, B.Dead{}, r2_9x(), r2_9y()}, B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r2_10xx(), B.Cut{2n, B.Dead{}, r2_10xyx(), B.Cut{2n, B.Crosses{}, r2_10xyyx(), B.Cut{2n, B.Ends{}, r2_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r2_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r2_10xyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r2_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r2_10xyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r2_10xyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r2_10xyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r2_10xyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r2_10xyyyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r2_10xyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r2_10xyyyyyyyyyyyyyx(), r2_10xyyyyyyyyyyyyyy()}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r2_10yxx(), B.Cut{3n, B.Ends{}, r2_10yxyx(), B.Cut{3n, B.Points{Game.East{}}, r2_10yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r2_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r2_10yxyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r2_10yxyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r2_10yxyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r2_10yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r2_10yxyyyyyyyyx(), B.Cut{3n, B.To{3n}, r2_10yxyyyyyyyyyx(), B.Cut{4n, B.To{2n}, r2_10yxyyyyyyyyyyx(), B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, r2_10yxyyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r2_10yxyyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r2_10yxyyyyyyyyyyyyyx(), B.Cut{4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}, r2_10yy()}}, r2_11()] == row2() : +List<B.Tree>}:
  {==}

def row2_bs() -> {[T.b0(), T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()] == T.bs() : +List<+List<B.Mask>>}:
  {==}

def row2_ok() -> M.Yes(B.row(row2(), T.foot(), T.a2(), T.bs())):
  %row2_is() : M.Yes(B.row(_, T.foot(), T.a2(), T.bs()))
  %row2_bs() : M.Yes(B.row([r2_0(), r2_1(), r2_2(), r2_3(), r2_4(), r2_5(), B.Cut{3n, B.Dead{}, r2_6x(), r2_6y()}, r2_7(), r2_8(), B.Cut{3n, B.Dead{}, r2_9x(), r2_9y()}, B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r2_10xx(), B.Cut{2n, B.Dead{}, r2_10xyx(), B.Cut{2n, B.Crosses{}, r2_10xyyx(), B.Cut{2n, B.Ends{}, r2_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r2_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r2_10xyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r2_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r2_10xyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r2_10xyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r2_10xyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r2_10xyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r2_10xyyyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r2_10xyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r2_10xyyyyyyyyyyyyyx(), r2_10xyyyyyyyyyyyyyy()}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r2_10yxx(), B.Cut{3n, B.Ends{}, r2_10yxyx(), B.Cut{3n, B.Points{Game.East{}}, r2_10yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r2_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r2_10yxyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r2_10yxyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r2_10yxyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r2_10yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r2_10yxyyyyyyyyx(), B.Cut{3n, B.To{3n}, r2_10yxyyyyyyyyyx(), B.Cut{4n, B.To{2n}, r2_10yxyyyyyyyyyyx(), B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, r2_10yxyyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r2_10yxyyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r2_10yxyyyyyyyyyyyyyx(), B.Cut{4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}, r2_10yy()}}, r2_11()], T.foot(), T.a2(), _))
  C.row_ok(r2_0(), [r2_1(), r2_2(), r2_3(), r2_4(), r2_5(), B.Cut{3n, B.Dead{}, r2_6x(), r2_6y()}, r2_7(), r2_8(), B.Cut{3n, B.Dead{}, r2_9x(), r2_9y()}, B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r2_10xx(), B.Cut{2n, B.Dead{}, r2_10xyx(), B.Cut{2n, B.Crosses{}, r2_10xyyx(), B.Cut{2n, B.Ends{}, r2_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r2_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r2_10xyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r2_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r2_10xyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r2_10xyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r2_10xyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r2_10xyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r2_10xyyyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r2_10xyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r2_10xyyyyyyyyyyyyyx(), r2_10xyyyyyyyyyyyyyy()}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r2_10yxx(), B.Cut{3n, B.Ends{}, r2_10yxyx(), B.Cut{3n, B.Points{Game.East{}}, r2_10yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r2_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r2_10yxyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r2_10yxyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r2_10yxyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r2_10yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r2_10yxyyyyyyyyx(), B.Cut{3n, B.To{3n}, r2_10yxyyyyyyyyyx(), B.Cut{4n, B.To{2n}, r2_10yxyyyyyyyyyyx(), B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, r2_10yxyyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r2_10yxyyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r2_10yxyyyyyyyyyyyyyx(), B.Cut{4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}, r2_10yy()}}, r2_11()], T.foot(), T.a2(), T.b0(), [T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r2_0m(), r2_0e(), r2_0_ok(), C.row_ok(r2_1(), [r2_2(), r2_3(), r2_4(), r2_5(), B.Cut{3n, B.Dead{}, r2_6x(), r2_6y()}, r2_7(), r2_8(), B.Cut{3n, B.Dead{}, r2_9x(), r2_9y()}, B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r2_10xx(), B.Cut{2n, B.Dead{}, r2_10xyx(), B.Cut{2n, B.Crosses{}, r2_10xyyx(), B.Cut{2n, B.Ends{}, r2_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r2_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r2_10xyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r2_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r2_10xyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r2_10xyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r2_10xyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r2_10xyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r2_10xyyyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r2_10xyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r2_10xyyyyyyyyyyyyyx(), r2_10xyyyyyyyyyyyyyy()}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r2_10yxx(), B.Cut{3n, B.Ends{}, r2_10yxyx(), B.Cut{3n, B.Points{Game.East{}}, r2_10yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r2_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r2_10yxyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r2_10yxyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r2_10yxyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r2_10yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r2_10yxyyyyyyyyx(), B.Cut{3n, B.To{3n}, r2_10yxyyyyyyyyyx(), B.Cut{4n, B.To{2n}, r2_10yxyyyyyyyyyyx(), B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, r2_10yxyyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r2_10yxyyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r2_10yxyyyyyyyyyyyyyx(), B.Cut{4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}, r2_10yy()}}, r2_11()], T.foot(), T.a2(), T.b1(), [T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r2_1m(), r2_1e(), r2_1_ok(), C.row_ok(r2_2(), [r2_3(), r2_4(), r2_5(), B.Cut{3n, B.Dead{}, r2_6x(), r2_6y()}, r2_7(), r2_8(), B.Cut{3n, B.Dead{}, r2_9x(), r2_9y()}, B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r2_10xx(), B.Cut{2n, B.Dead{}, r2_10xyx(), B.Cut{2n, B.Crosses{}, r2_10xyyx(), B.Cut{2n, B.Ends{}, r2_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r2_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r2_10xyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r2_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r2_10xyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r2_10xyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r2_10xyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r2_10xyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r2_10xyyyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r2_10xyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r2_10xyyyyyyyyyyyyyx(), r2_10xyyyyyyyyyyyyyy()}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r2_10yxx(), B.Cut{3n, B.Ends{}, r2_10yxyx(), B.Cut{3n, B.Points{Game.East{}}, r2_10yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r2_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r2_10yxyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r2_10yxyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r2_10yxyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r2_10yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r2_10yxyyyyyyyyx(), B.Cut{3n, B.To{3n}, r2_10yxyyyyyyyyyx(), B.Cut{4n, B.To{2n}, r2_10yxyyyyyyyyyyx(), B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, r2_10yxyyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r2_10yxyyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r2_10yxyyyyyyyyyyyyyx(), B.Cut{4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}, r2_10yy()}}, r2_11()], T.foot(), T.a2(), T.b2(), [T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r2_2m(), r2_2e(), r2_2_ok(), C.row_ok(r2_3(), [r2_4(), r2_5(), B.Cut{3n, B.Dead{}, r2_6x(), r2_6y()}, r2_7(), r2_8(), B.Cut{3n, B.Dead{}, r2_9x(), r2_9y()}, B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r2_10xx(), B.Cut{2n, B.Dead{}, r2_10xyx(), B.Cut{2n, B.Crosses{}, r2_10xyyx(), B.Cut{2n, B.Ends{}, r2_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r2_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r2_10xyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r2_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r2_10xyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r2_10xyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r2_10xyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r2_10xyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r2_10xyyyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r2_10xyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r2_10xyyyyyyyyyyyyyx(), r2_10xyyyyyyyyyyyyyy()}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r2_10yxx(), B.Cut{3n, B.Ends{}, r2_10yxyx(), B.Cut{3n, B.Points{Game.East{}}, r2_10yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r2_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r2_10yxyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r2_10yxyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r2_10yxyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r2_10yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r2_10yxyyyyyyyyx(), B.Cut{3n, B.To{3n}, r2_10yxyyyyyyyyyx(), B.Cut{4n, B.To{2n}, r2_10yxyyyyyyyyyyx(), B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, r2_10yxyyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r2_10yxyyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r2_10yxyyyyyyyyyyyyyx(), B.Cut{4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}, r2_10yy()}}, r2_11()], T.foot(), T.a2(), T.b3(), [T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r2_3m(), r2_3e(), r2_3_ok(), C.row_ok(r2_4(), [r2_5(), B.Cut{3n, B.Dead{}, r2_6x(), r2_6y()}, r2_7(), r2_8(), B.Cut{3n, B.Dead{}, r2_9x(), r2_9y()}, B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r2_10xx(), B.Cut{2n, B.Dead{}, r2_10xyx(), B.Cut{2n, B.Crosses{}, r2_10xyyx(), B.Cut{2n, B.Ends{}, r2_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r2_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r2_10xyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r2_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r2_10xyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r2_10xyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r2_10xyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r2_10xyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r2_10xyyyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r2_10xyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r2_10xyyyyyyyyyyyyyx(), r2_10xyyyyyyyyyyyyyy()}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r2_10yxx(), B.Cut{3n, B.Ends{}, r2_10yxyx(), B.Cut{3n, B.Points{Game.East{}}, r2_10yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r2_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r2_10yxyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r2_10yxyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r2_10yxyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r2_10yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r2_10yxyyyyyyyyx(), B.Cut{3n, B.To{3n}, r2_10yxyyyyyyyyyx(), B.Cut{4n, B.To{2n}, r2_10yxyyyyyyyyyyx(), B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, r2_10yxyyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r2_10yxyyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r2_10yxyyyyyyyyyyyyyx(), B.Cut{4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}, r2_10yy()}}, r2_11()], T.foot(), T.a2(), T.b4(), [T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r2_4m(), r2_4e(), r2_4_ok(), C.row_ok(r2_5(), [B.Cut{3n, B.Dead{}, r2_6x(), r2_6y()}, r2_7(), r2_8(), B.Cut{3n, B.Dead{}, r2_9x(), r2_9y()}, B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r2_10xx(), B.Cut{2n, B.Dead{}, r2_10xyx(), B.Cut{2n, B.Crosses{}, r2_10xyyx(), B.Cut{2n, B.Ends{}, r2_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r2_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r2_10xyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r2_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r2_10xyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r2_10xyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r2_10xyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r2_10xyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r2_10xyyyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r2_10xyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r2_10xyyyyyyyyyyyyyx(), r2_10xyyyyyyyyyyyyyy()}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r2_10yxx(), B.Cut{3n, B.Ends{}, r2_10yxyx(), B.Cut{3n, B.Points{Game.East{}}, r2_10yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r2_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r2_10yxyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r2_10yxyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r2_10yxyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r2_10yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r2_10yxyyyyyyyyx(), B.Cut{3n, B.To{3n}, r2_10yxyyyyyyyyyx(), B.Cut{4n, B.To{2n}, r2_10yxyyyyyyyyyyx(), B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, r2_10yxyyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r2_10yxyyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r2_10yxyyyyyyyyyyyyyx(), B.Cut{4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}, r2_10yy()}}, r2_11()], T.foot(), T.a2(), T.b5(), [T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r2_5m(), r2_5e(), r2_5_ok(), C.row_ok(B.Cut{3n, B.Dead{}, r2_6x(), r2_6y()}, [r2_7(), r2_8(), B.Cut{3n, B.Dead{}, r2_9x(), r2_9y()}, B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r2_10xx(), B.Cut{2n, B.Dead{}, r2_10xyx(), B.Cut{2n, B.Crosses{}, r2_10xyyx(), B.Cut{2n, B.Ends{}, r2_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r2_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r2_10xyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r2_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r2_10xyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r2_10xyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r2_10xyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r2_10xyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r2_10xyyyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r2_10xyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r2_10xyyyyyyyyyyyyyx(), r2_10xyyyyyyyyyyyyyy()}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r2_10yxx(), B.Cut{3n, B.Ends{}, r2_10yxyx(), B.Cut{3n, B.Points{Game.East{}}, r2_10yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r2_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r2_10yxyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r2_10yxyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r2_10yxyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r2_10yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r2_10yxyyyyyyyyx(), B.Cut{3n, B.To{3n}, r2_10yxyyyyyyyyyx(), B.Cut{4n, B.To{2n}, r2_10yxyyyyyyyyyyx(), B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, r2_10yxyyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r2_10yxyyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r2_10yxyyyyyyyyyyyyyx(), B.Cut{4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}, r2_10yy()}}, r2_11()], T.foot(), T.a2(), T.b6(), [T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r2_6m(), r2_6e(), r2_6_ok(), C.row_ok(r2_7(), [r2_8(), B.Cut{3n, B.Dead{}, r2_9x(), r2_9y()}, B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r2_10xx(), B.Cut{2n, B.Dead{}, r2_10xyx(), B.Cut{2n, B.Crosses{}, r2_10xyyx(), B.Cut{2n, B.Ends{}, r2_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r2_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r2_10xyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r2_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r2_10xyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r2_10xyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r2_10xyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r2_10xyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r2_10xyyyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r2_10xyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r2_10xyyyyyyyyyyyyyx(), r2_10xyyyyyyyyyyyyyy()}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r2_10yxx(), B.Cut{3n, B.Ends{}, r2_10yxyx(), B.Cut{3n, B.Points{Game.East{}}, r2_10yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r2_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r2_10yxyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r2_10yxyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r2_10yxyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r2_10yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r2_10yxyyyyyyyyx(), B.Cut{3n, B.To{3n}, r2_10yxyyyyyyyyyx(), B.Cut{4n, B.To{2n}, r2_10yxyyyyyyyyyyx(), B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, r2_10yxyyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r2_10yxyyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r2_10yxyyyyyyyyyyyyyx(), B.Cut{4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}, r2_10yy()}}, r2_11()], T.foot(), T.a2(), T.b7(), [T.b8(), T.b9(), T.b10(), T.b11()], r2_7m(), r2_7e(), r2_7_ok(), C.row_ok(r2_8(), [B.Cut{3n, B.Dead{}, r2_9x(), r2_9y()}, B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r2_10xx(), B.Cut{2n, B.Dead{}, r2_10xyx(), B.Cut{2n, B.Crosses{}, r2_10xyyx(), B.Cut{2n, B.Ends{}, r2_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r2_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r2_10xyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r2_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r2_10xyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r2_10xyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r2_10xyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r2_10xyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r2_10xyyyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r2_10xyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r2_10xyyyyyyyyyyyyyx(), r2_10xyyyyyyyyyyyyyy()}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r2_10yxx(), B.Cut{3n, B.Ends{}, r2_10yxyx(), B.Cut{3n, B.Points{Game.East{}}, r2_10yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r2_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r2_10yxyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r2_10yxyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r2_10yxyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r2_10yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r2_10yxyyyyyyyyx(), B.Cut{3n, B.To{3n}, r2_10yxyyyyyyyyyx(), B.Cut{4n, B.To{2n}, r2_10yxyyyyyyyyyyx(), B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, r2_10yxyyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r2_10yxyyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r2_10yxyyyyyyyyyyyyyx(), B.Cut{4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}, r2_10yy()}}, r2_11()], T.foot(), T.a2(), T.b8(), [T.b9(), T.b10(), T.b11()], r2_8m(), r2_8e(), r2_8_ok(), C.row_ok(B.Cut{3n, B.Dead{}, r2_9x(), r2_9y()}, [B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r2_10xx(), B.Cut{2n, B.Dead{}, r2_10xyx(), B.Cut{2n, B.Crosses{}, r2_10xyyx(), B.Cut{2n, B.Ends{}, r2_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r2_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r2_10xyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r2_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r2_10xyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r2_10xyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r2_10xyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r2_10xyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r2_10xyyyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r2_10xyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r2_10xyyyyyyyyyyyyyx(), r2_10xyyyyyyyyyyyyyy()}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r2_10yxx(), B.Cut{3n, B.Ends{}, r2_10yxyx(), B.Cut{3n, B.Points{Game.East{}}, r2_10yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r2_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r2_10yxyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r2_10yxyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r2_10yxyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r2_10yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r2_10yxyyyyyyyyx(), B.Cut{3n, B.To{3n}, r2_10yxyyyyyyyyyx(), B.Cut{4n, B.To{2n}, r2_10yxyyyyyyyyyyx(), B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, r2_10yxyyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r2_10yxyyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r2_10yxyyyyyyyyyyyyyx(), B.Cut{4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}, r2_10yy()}}, r2_11()], T.foot(), T.a2(), T.b9(), [T.b10(), T.b11()], r2_9m(), r2_9e(), r2_9_ok(), C.row_ok(B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r2_10xx(), B.Cut{2n, B.Dead{}, r2_10xyx(), B.Cut{2n, B.Crosses{}, r2_10xyyx(), B.Cut{2n, B.Ends{}, r2_10xyyyx(), B.Cut{2n, B.Points{Game.East{}}, r2_10xyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r2_10xyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r2_10xyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r2_10xyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r2_10xyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r2_10xyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r2_10xyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r2_10xyyyyyyyyyyyx(), B.Cut{5n, B.Belts{}, r2_10xyyyyyyyyyyyyx(), B.Cut{5n, B.Passes{B.Sil{}}, r2_10xyyyyyyyyyyyyyx(), r2_10xyyyyyyyyyyyyyy()}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Crosses{}, r2_10yxx(), B.Cut{3n, B.Ends{}, r2_10yxyx(), B.Cut{3n, B.Points{Game.East{}}, r2_10yxyyx(), B.Cut{3n, B.Points{Game.West{}}, r2_10yxyyyx(), B.Cut{3n, B.Points{Game.South{}}, r2_10yxyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r2_10yxyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r2_10yxyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r2_10yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r2_10yxyyyyyyyyx(), B.Cut{3n, B.To{3n}, r2_10yxyyyyyyyyyx(), B.Cut{4n, B.To{2n}, r2_10yxyyyyyyyyyyx(), B.Gap{0n, Game.South{}, B.Of{B.Sand{}}, r2_10yxyyyyyyyyyyyx(), B.Cut{4n, B.Hubs{}, r2_10yxyyyyyyyyyyyyx(), B.Cut{4n, B.Overs{}, r2_10yxyyyyyyyyyyyyyx(), B.Cut{4n, B.Gates{}, r2_10yxyyyyyyyyyyyyyyx(), B.Cut{4n, B.Unls{}, r2_10yxyyyyyyyyyyyyyyyx(), B.Cut{4n, B.Links{}, r2_10yxyyyyyyyyyyyyyyyyx(), r2_10yxyyyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}}}, r2_10yy()}}, [r2_11()], T.foot(), T.a2(), T.b10(), [T.b11()], r2_10m(), r2_10e(), r2_10_ok(), C.row_ok(r2_11(), [], T.foot(), T.a2(), T.b11(), [], r2_11m(), r2_11e(), r2_11_ok(), {==}))))))))))))

def r3_0m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{4n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_0e() -> {r3_0m() == B.meld(T.a3(), T.b0()) : +List<B.Mask>}:
  {==}

def r3_0() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Cut{3n, B.Aims{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Coal{}, 0n}}}}}}}}, B.Full{}}}

def r3_0_ok() -> M.Yes(B.check(r3_0(), T.foot(), r3_0m(), Nil{})):
  {==}

def r3_1m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_1e() -> {r3_1m() == B.meld(T.a3(), T.b1()) : +List<B.Mask>}:
  {==}

def r3_1() -> B.Tree:
  B.Cut{5n, B.To{1n}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Cut{3n, B.Dead{}, B.Starve{B.Sil{}, 3n}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Starve{B.Coal{}, 0n}}}}}}}}, B.Full{}}}}

def r3_1_ok() -> M.Yes(B.check(r3_1(), T.foot(), r3_1m(), Nil{})):
  {==}

def r3_2m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_2e() -> {r3_2m() == B.meld(T.a3(), T.b2()) : +List<B.Mask>}:
  {==}

def r3_2() -> B.Tree:
  B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Ends{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Links{}, B.Cut{2n, B.Aims{Game.East{}}, B.Cut{2n, B.To{2n}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Dead{}, B.Starve{B.Sil{}, 2n}, B.Full{}}}, B.Starve{B.Coal{}, 3n}}, B.Starve{B.Coal{}, 3n}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Overs{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Gates{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Unls{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Ends{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Links{}, B.Cut{2n, B.Aims{Game.East{}}, B.Cut{2n, B.To{2n}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Dead{}, B.Starve{B.Sil{}, 2n}, B.Full{}}}, B.Starve{B.Sand{}, 3n}}, B.Starve{B.Sand{}, 3n}}}}}}}}}}

def r3_2_ok() -> M.Yes(B.check(r3_2(), T.foot(), r3_2m(), Nil{})):
  {==}

def r3_3m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{5n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_3e() -> {r3_3m() == B.meld(T.a3(), T.b3()) : +List<B.Mask>}:
  {==}

def r3_3() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Cut{3n, B.Aims{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Coal{}, 0n}}}}}}}}, B.Full{}}}

def r3_3_ok() -> M.Yes(B.check(r3_3(), T.foot(), r3_3m(), Nil{})):
  {==}

def r3_4m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_4e() -> {r3_4m() == B.meld(T.a3(), T.b4()) : +List<B.Mask>}:
  {==}

def r3_4() -> B.Tree:
  B.Cut{3n, B.To{1n}, B.Cut{2n, B.Dead{}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Starve{B.Coal{}, 0n}}}, B.Full{}}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Aims{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Aims{Game.West{}}, B.Cut{2n, B.To{0n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{2n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Full{}}}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}

def r3_4_ok() -> M.Yes(B.check(r3_4(), T.foot(), r3_4m(), Nil{})):
  {==}

def r3_5m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r3_5e() -> {r3_5m() == B.meld(T.a3(), T.b5()) : +List<B.Mask>}:
  {==}

def r3_5() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Starve{B.Coal{}, 0n}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Starve{B.Coal{}, 0n}}}}}}}}, B.Full{}}}

def r3_5_ok() -> M.Yes(B.check(r3_5(), T.foot(), r3_5m(), Nil{})):
  {==}

def r3_6m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_6e() -> {r3_6m() == B.meld(T.a3(), T.b6()) : +List<B.Mask>}:
  {==}

def r3_6() -> B.Tree:
  B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Links{}, B.Cut{3n, B.Aims{Game.East{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Coal{}, 3n}}}}}}}}, B.Full{}}}, B.Cut{3n, B.Dead{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Hubs{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Sand{}, 2n}, B.Cut{3n, B.Overs{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Gates{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Unls{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Links{}, B.Cut{3n, B.Aims{Game.East{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Sand{}, 2n}}, B.Starve{B.Sand{}, 3n}}}}}}}}, B.Full{}}}}

def r3_6_ok() -> M.Yes(B.check(r3_6(), T.foot(), r3_6m(), Nil{})):
  {==}

def r3_7m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_7e() -> {r3_7m() == B.meld(T.a3(), T.b7()) : +List<B.Mask>}:
  {==}

def r3_7() -> B.Tree:
  B.Cut{3n, B.To{1n}, B.Cut{2n, B.Dead{}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Starve{B.Coal{}, 0n}}}, B.Full{}}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Aims{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Aims{Game.West{}}, B.Cut{2n, B.To{0n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{2n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Full{}}}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}

def r3_7_ok() -> M.Yes(B.check(r3_7(), T.foot(), r3_7m(), Nil{})):
  {==}

def r3_8m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_8e() -> {r3_8m() == B.meld(T.a3(), T.b8()) : +List<B.Mask>}:
  {==}

def r3_8() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Starve{B.Coal{}, 0n}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Starve{B.Coal{}, 0n}}}}}}}}, B.Full{}}}

def r3_8_ok() -> M.Yes(B.check(r3_8(), T.foot(), r3_8m(), Nil{})):
  {==}

def r3_9m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r3_9e() -> {r3_9m() == B.meld(T.a3(), T.b9()) : +List<B.Mask>}:
  {==}

def r3_9() -> B.Tree:
  B.Cut{4n, B.To{0n}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Starve{B.Coal{}, 0n}}}}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Coal{}, 0n}}}}}}}}, B.Full{}}}}

def r3_9_ok() -> M.Yes(B.check(r3_9(), T.foot(), r3_9m(), Nil{})):
  {==}

def r3_10m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r3_10e() -> {r3_10m() == B.meld(T.a3(), T.b10()) : +List<B.Mask>}:
  {==}

def r3_10xm() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r3_10xe() -> {r3_10xm() == B.cut(r3_10m(), 3n, B.To{1n}, True{}) : +List<B.Mask>}:
  {==}

def r3_10x() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{3n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Cut{4n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Links{}, B.Cut{4n, B.To{0n}, B.Cut{5n, B.Sorts{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}}}, B.Full{}}

def r3_10x_ok() -> M.Yes(B.check(r3_10x(), T.foot(), r3_10xm(), Nil{})):
  {==}

def r3_10ym() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r3_10ye() -> {r3_10ym() == B.cut(r3_10m(), 3n, B.To{1n}, False{}) : +List<B.Mask>}:
  {==}

def r3_10yxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r3_10yxe() -> {r3_10yxm() == B.cut(r3_10ym(), 2n, B.Links{}, True{}) : +List<B.Mask>}:
  {==}

def r3_10yx() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Cut{2n, B.Aims{Game.East{}}, B.Cut{2n, B.To{2n}, B.Starve{B.Coal{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Cut{4n, B.Hubs{}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Overs{}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Unls{}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}}}}}}, B.Starve{B.Coal{}, 0n}}}}, B.Starve{B.Coal{}, 2n}}, B.Cut{2n, B.Aims{Game.East{}}, B.Cut{2n, B.To{2n}, B.Starve{B.Sand{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, B.Cut{4n, B.Hubs{}, B.Leak{B.Sand{}, [B.At{2n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Overs{}, B.Leak{B.Sand{}, [B.At{2n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Unls{}, B.Leak{B.Sand{}, [B.At{2n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Links{}, B.Starve{B.Sand{}, 2n}, B.Leak{B.Sand{}, [B.At{2n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}}}}}}, B.Starve{B.Sand{}, 0n}}}}}, B.Starve{B.Sand{}, 2n}}}, B.Full{}}

def r3_10yx_ok() -> M.Yes(B.check(r3_10yx(), T.foot(), r3_10yxm(), Nil{})):
  {==}

def r3_10yym() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r3_10yye() -> {r3_10yym() == B.cut(r3_10ym(), 2n, B.Links{}, False{}) : +List<B.Mask>}:
  {==}

def r3_10yy() -> B.Tree:
  B.Cut{4n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Links{}, B.Cut{4n, B.To{0n}, B.Cut{5n, B.Sorts{}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Cut{3n, B.Aims{Game.East{}}, B.Cut{3n, B.To{3n}, B.Starve{B.Coal{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Starve{B.Coal{}, 0n}}}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}}}, B.Full{}}}, B.Cut{3n, B.Dead{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Links{}, B.Cut{3n, B.Aims{Game.East{}}, B.Cut{3n, B.To{3n}, B.Starve{B.Sand{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{3n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Starve{B.Sand{}, 0n}}}}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Sand{}, 0n}}}}}}}}, B.Full{}}}}}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}

def r3_10yy_ok() -> M.Yes(B.check(r3_10yy(), T.foot(), r3_10yym(), Nil{})):
  {==}

def r3_10y_ok() -> M.Yes(B.check(B.Cut{2n, B.Links{}, r3_10yx(), r3_10yy()}, T.foot(), r3_10ym(), Nil{})):
  C.cut_ok(2n, B.Links{}, r3_10yx(), r3_10yy(), T.foot(), r3_10ym(), Nil{}, r3_10yxm(), r3_10yym(), r3_10yxe(), r3_10yye(), r3_10yx_ok(), r3_10yy_ok())

def r3_10_ok() -> M.Yes(B.check(B.Cut{3n, B.To{1n}, r3_10x(), B.Cut{2n, B.Links{}, r3_10yx(), r3_10yy()}}, T.foot(), r3_10m(), Nil{})):
  C.cut_ok(3n, B.To{1n}, r3_10x(), B.Cut{2n, B.Links{}, r3_10yx(), r3_10yy()}, T.foot(), r3_10m(), Nil{}, r3_10xm(), r3_10ym(), r3_10xe(), r3_10ye(), r3_10x_ok(), r3_10y_ok())

def r3_11m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r3_11e() -> {r3_11m() == B.meld(T.a3(), T.b11()) : +List<B.Mask>}:
  {==}

def r3_11() -> B.Tree:
  B.Cut{4n, B.To{0n}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Cut{2n, B.Dead{}, B.Starve{B.Sil{}, 3n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Sil{}, 3n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Sil{}, 3n}, B.Cut{2n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 3n}, B.Cut{2n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 3n}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Sil{}, 3n}, B.Cut{2n, B.Aims{Game.South{}}, B.Starve{B.Sil{}, 3n}, B.Cut{2n, B.To{0n}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{2n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Cut{2n, B.Aims{Game.West{}}, B.Starve{B.Sil{}, 3n}, B.Cut{2n, B.To{2n}, B.Starve{B.Sil{}, 3n}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Full{}}}}}}}}}}}}}

def r3_11_ok() -> M.Yes(B.check(r3_11(), T.foot(), r3_11m(), Nil{})):
  {==}

def row3() -> +List<B.Tree>:
  [r3_0(), r3_1(), r3_2(), r3_3(), r3_4(), r3_5(), r3_6(), r3_7(), r3_8(), r3_9(), B.Cut{3n, B.To{1n}, r3_10x(), B.Cut{2n, B.Links{}, r3_10yx(), r3_10yy()}}, r3_11()]

def row3_is() -> {[r3_0(), r3_1(), r3_2(), r3_3(), r3_4(), r3_5(), r3_6(), r3_7(), r3_8(), r3_9(), B.Cut{3n, B.To{1n}, r3_10x(), B.Cut{2n, B.Links{}, r3_10yx(), r3_10yy()}}, r3_11()] == row3() : +List<B.Tree>}:
  {==}

def row3_bs() -> {[T.b0(), T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()] == T.bs() : +List<+List<B.Mask>>}:
  {==}

def row3_ok() -> M.Yes(B.row(row3(), T.foot(), T.a3(), T.bs())):
  %row3_is() : M.Yes(B.row(_, T.foot(), T.a3(), T.bs()))
  %row3_bs() : M.Yes(B.row([r3_0(), r3_1(), r3_2(), r3_3(), r3_4(), r3_5(), r3_6(), r3_7(), r3_8(), r3_9(), B.Cut{3n, B.To{1n}, r3_10x(), B.Cut{2n, B.Links{}, r3_10yx(), r3_10yy()}}, r3_11()], T.foot(), T.a3(), _))
  C.row_ok(r3_0(), [r3_1(), r3_2(), r3_3(), r3_4(), r3_5(), r3_6(), r3_7(), r3_8(), r3_9(), B.Cut{3n, B.To{1n}, r3_10x(), B.Cut{2n, B.Links{}, r3_10yx(), r3_10yy()}}, r3_11()], T.foot(), T.a3(), T.b0(), [T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r3_0m(), r3_0e(), r3_0_ok(), C.row_ok(r3_1(), [r3_2(), r3_3(), r3_4(), r3_5(), r3_6(), r3_7(), r3_8(), r3_9(), B.Cut{3n, B.To{1n}, r3_10x(), B.Cut{2n, B.Links{}, r3_10yx(), r3_10yy()}}, r3_11()], T.foot(), T.a3(), T.b1(), [T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r3_1m(), r3_1e(), r3_1_ok(), C.row_ok(r3_2(), [r3_3(), r3_4(), r3_5(), r3_6(), r3_7(), r3_8(), r3_9(), B.Cut{3n, B.To{1n}, r3_10x(), B.Cut{2n, B.Links{}, r3_10yx(), r3_10yy()}}, r3_11()], T.foot(), T.a3(), T.b2(), [T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r3_2m(), r3_2e(), r3_2_ok(), C.row_ok(r3_3(), [r3_4(), r3_5(), r3_6(), r3_7(), r3_8(), r3_9(), B.Cut{3n, B.To{1n}, r3_10x(), B.Cut{2n, B.Links{}, r3_10yx(), r3_10yy()}}, r3_11()], T.foot(), T.a3(), T.b3(), [T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r3_3m(), r3_3e(), r3_3_ok(), C.row_ok(r3_4(), [r3_5(), r3_6(), r3_7(), r3_8(), r3_9(), B.Cut{3n, B.To{1n}, r3_10x(), B.Cut{2n, B.Links{}, r3_10yx(), r3_10yy()}}, r3_11()], T.foot(), T.a3(), T.b4(), [T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r3_4m(), r3_4e(), r3_4_ok(), C.row_ok(r3_5(), [r3_6(), r3_7(), r3_8(), r3_9(), B.Cut{3n, B.To{1n}, r3_10x(), B.Cut{2n, B.Links{}, r3_10yx(), r3_10yy()}}, r3_11()], T.foot(), T.a3(), T.b5(), [T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r3_5m(), r3_5e(), r3_5_ok(), C.row_ok(r3_6(), [r3_7(), r3_8(), r3_9(), B.Cut{3n, B.To{1n}, r3_10x(), B.Cut{2n, B.Links{}, r3_10yx(), r3_10yy()}}, r3_11()], T.foot(), T.a3(), T.b6(), [T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r3_6m(), r3_6e(), r3_6_ok(), C.row_ok(r3_7(), [r3_8(), r3_9(), B.Cut{3n, B.To{1n}, r3_10x(), B.Cut{2n, B.Links{}, r3_10yx(), r3_10yy()}}, r3_11()], T.foot(), T.a3(), T.b7(), [T.b8(), T.b9(), T.b10(), T.b11()], r3_7m(), r3_7e(), r3_7_ok(), C.row_ok(r3_8(), [r3_9(), B.Cut{3n, B.To{1n}, r3_10x(), B.Cut{2n, B.Links{}, r3_10yx(), r3_10yy()}}, r3_11()], T.foot(), T.a3(), T.b8(), [T.b9(), T.b10(), T.b11()], r3_8m(), r3_8e(), r3_8_ok(), C.row_ok(r3_9(), [B.Cut{3n, B.To{1n}, r3_10x(), B.Cut{2n, B.Links{}, r3_10yx(), r3_10yy()}}, r3_11()], T.foot(), T.a3(), T.b9(), [T.b10(), T.b11()], r3_9m(), r3_9e(), r3_9_ok(), C.row_ok(B.Cut{3n, B.To{1n}, r3_10x(), B.Cut{2n, B.Links{}, r3_10yx(), r3_10yy()}}, [r3_11()], T.foot(), T.a3(), T.b10(), [T.b11()], r3_10m(), r3_10e(), r3_10_ok(), C.row_ok(r3_11(), [], T.foot(), T.a3(), T.b11(), [], r3_11m(), r3_11e(), r3_11_ok(), {==}))))))))))))
