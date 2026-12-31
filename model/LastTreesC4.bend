import Base
import ./Game.bend as Game
import ./LastBoard.bend as B
import ./LastCheck.bend as C
import ./Machine.bend as M
import ./LastTreesC.bend as T

# The trees for one drawing of four smelters: a pair of boxes each.
# Printed by explore/columns/emit.py; the kernel checks it.

def r8_0m() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_0e() -> {r8_0m() == B.meld(T.a8(), T.b0()) : +List<B.Mask>}:
  {==}

def r8_0() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Faces{Game.East{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.North{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.West{}}, B.Lone{3n}, B.Cut{3n, B.Dead{}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}, B.Dark{0n}}}}}}}}}

def r8_0_ok() -> M.Yes(B.check(r8_0(), T.foot(), T.lamps(), r8_0m(), Nil{})):
  {==}

def r8_1m() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}, B.Tray{}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_1e() -> {r8_1m() == B.meld(T.a8(), T.b1()) : +List<B.Mask>}:
  {==}

def r8_1() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Faces{Game.East{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.North{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.West{}}, B.Lone{3n}, B.Cut{3n, B.Dead{}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}, B.Dark{0n}}}}}}}}}

def r8_1_ok() -> M.Yes(B.check(r8_1(), T.foot(), T.lamps(), r8_1m(), Nil{})):
  {==}

def r8_2m() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{4n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_2e() -> {r8_2m() == B.meld(T.a8(), T.b2()) : +List<B.Mask>}:
  {==}

def r8_2() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Faces{Game.East{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.North{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.West{}}, B.Lone{3n}, B.Cut{3n, B.Dead{}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Sole{0n, Game.South{}, B.Sand{}, B.Leak{B.Sand{}, [B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Sole{1n, Game.North{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Sole{1n, Game.North{}, B.Sand{}, B.Leak{B.Sand{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Cut{3n, B.Aims{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Aims{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Aims{Game.West{}}, B.Starve{B.Sil{}, 1n}, B.Starve{B.Coal{}, 0n}}}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}, B.Dark{0n}}}}}}}}}

def r8_2_ok() -> M.Yes(B.check(r8_2(), T.foot(), T.lamps(), r8_2m(), Nil{})):
  {==}

def r8_3m() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_3e() -> {r8_3m() == B.meld(T.a8(), T.b3()) : +List<B.Mask>}:
  {==}

def r8_3() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Faces{Game.East{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.North{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.West{}}, B.Lone{3n}, B.Cut{3n, B.Dead{}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Packs{}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Loads{}, B.Lone{3n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Points{Game.South{}}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Aims{Game.North{}}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Aims{Game.West{}}, B.Starve{B.Sil{}, 1n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}}, B.Dark{0n}}}}}}}}}

def r8_3_ok() -> M.Yes(B.check(r8_3(), T.foot(), T.lamps(), r8_3m(), Nil{})):
  {==}

def r8_4m() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4e() -> {r8_4m() == B.meld(T.a8(), T.b4()) : +List<B.Mask>}:
  {==}

def r8_4xm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4xe() -> {r8_4xm() == B.cut(r8_4m(), 2n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r8_4x() -> B.Tree:
  B.Lone{2n}

def r8_4x_ok() -> M.Yes(B.check(r8_4x(), T.foot(), T.lamps(), r8_4xm(), Nil{})):
  {==}

def r8_4ym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4ye() -> {r8_4ym() == B.cut(r8_4m(), 2n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r8_4yxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4yxe() -> {r8_4yxm() == B.cut(r8_4ym(), 2n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r8_4yx() -> B.Tree:
  B.Lone{2n}

def r8_4yx_ok() -> M.Yes(B.check(r8_4yx(), T.foot(), T.lamps(), r8_4yxm(), Nil{})):
  {==}

def r8_4yym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4yye() -> {r8_4yym() == B.cut(r8_4ym(), 2n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r8_4yyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4yyxe() -> {r8_4yyxm() == B.cut(r8_4yym(), 2n, B.Faces{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r8_4yyx() -> B.Tree:
  B.Lone{2n}

def r8_4yyx_ok() -> M.Yes(B.check(r8_4yyx(), T.foot(), T.lamps(), r8_4yyxm(), Nil{})):
  {==}

def r8_4yyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4yyye() -> {r8_4yyym() == B.cut(r8_4yym(), 2n, B.Faces{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r8_4yyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4yyyxe() -> {r8_4yyyxm() == B.cut(r8_4yyym(), 3n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r8_4yyyx() -> B.Tree:
  B.Lone{3n}

def r8_4yyyx_ok() -> M.Yes(B.check(r8_4yyyx(), T.foot(), T.lamps(), r8_4yyyxm(), Nil{})):
  {==}

def r8_4yyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4yyyye() -> {r8_4yyyym() == B.cut(r8_4yyym(), 3n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r8_4yyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.North{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4yyyyxe() -> {r8_4yyyyxm() == B.cut(r8_4yyyym(), 3n, B.Faces{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r8_4yyyyx() -> B.Tree:
  B.Lone{3n}

def r8_4yyyyx_ok() -> M.Yes(B.check(r8_4yyyyx(), T.foot(), T.lamps(), r8_4yyyyxm(), Nil{})):
  {==}

def r8_4yyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4yyyyye() -> {r8_4yyyyym() == B.cut(r8_4yyyym(), 3n, B.Faces{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r8_4yyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4yyyyyxe() -> {r8_4yyyyyxm() == B.cut(r8_4yyyyym(), 3n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r8_4yyyyyx() -> B.Tree:
  B.Lone{3n}

def r8_4yyyyyx_ok() -> M.Yes(B.check(r8_4yyyyyx(), T.foot(), T.lamps(), r8_4yyyyyxm(), Nil{})):
  {==}

def r8_4yyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4yyyyyye() -> {r8_4yyyyyym() == B.cut(r8_4yyyyym(), 3n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r8_4yyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4yyyyyyxe() -> {r8_4yyyyyyxm() == B.cut(r8_4yyyyyym(), 3n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r8_4yyyyyyxxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4yyyyyyxxe() -> {r8_4yyyyyyxxm() == B.cut(r8_4yyyyyyxm(), 2n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r8_4yyyyyyxx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r8_4yyyyyyxx_ok() -> M.Yes(B.check(r8_4yyyyyyxx(), T.foot(), T.lamps(), r8_4yyyyyyxxm(), Nil{})):
  {==}

def r8_4yyyyyyxym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4yyyyyyxye() -> {r8_4yyyyyyxym() == B.cut(r8_4yyyyyyxm(), 2n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r8_4yyyyyyxyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4yyyyyyxyxe() -> {r8_4yyyyyyxyxm() == B.cut(r8_4yyyyyyxym(), 2n, B.Crosses{}, True{}) : +List<B.Mask>}:
  {==}

def r8_4yyyyyyxyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r8_4yyyyyyxyx_ok() -> M.Yes(B.check(r8_4yyyyyyxyx(), T.foot(), T.lamps(), r8_4yyyyyyxyxm(), Nil{})):
  {==}

def r8_4yyyyyyxyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4yyyyyyxyye() -> {r8_4yyyyyyxyym() == B.cut(r8_4yyyyyyxym(), 2n, B.Crosses{}, False{}) : +List<B.Mask>}:
  {==}

def r8_4yyyyyyxyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4yyyyyyxyyxe() -> {r8_4yyyyyyxyyxm() == B.cut(r8_4yyyyyyxyym(), 2n, B.Ends{}, True{}) : +List<B.Mask>}:
  {==}

def r8_4yyyyyyxyyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r8_4yyyyyyxyyx_ok() -> M.Yes(B.check(r8_4yyyyyyxyyx(), T.foot(), T.lamps(), r8_4yyyyyyxyyxm(), Nil{})):
  {==}

def r8_4yyyyyyxyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4yyyyyyxyyye() -> {r8_4yyyyyyxyyym() == B.cut(r8_4yyyyyyxyym(), 2n, B.Ends{}, False{}) : +List<B.Mask>}:
  {==}

def r8_4yyyyyyxyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Tray{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4yyyyyyxyyyxe() -> {r8_4yyyyyyxyyyxm() == B.cut(r8_4yyyyyyxyyym(), 2n, B.Packs{}, True{}) : +List<B.Mask>}:
  {==}

def r8_4yyyyyyxyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r8_4yyyyyyxyyyx_ok() -> M.Yes(B.check(r8_4yyyyyyxyyyx(), T.foot(), T.lamps(), r8_4yyyyyyxyyyxm(), Nil{})):
  {==}

def r8_4yyyyyyxyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4yyyyyyxyyyye() -> {r8_4yyyyyyxyyyym() == B.cut(r8_4yyyyyyxyyym(), 2n, B.Packs{}, False{}) : +List<B.Mask>}:
  {==}

def r8_4yyyyyyxyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4yyyyyyxyyyyxe() -> {r8_4yyyyyyxyyyyxm() == B.cut(r8_4yyyyyyxyyyym(), 2n, B.Loads{}, True{}) : +List<B.Mask>}:
  {==}

def r8_4yyyyyyxyyyyx() -> B.Tree:
  B.Lone{2n}

def r8_4yyyyyyxyyyyx_ok() -> M.Yes(B.check(r8_4yyyyyyxyyyyx(), T.foot(), T.lamps(), r8_4yyyyyyxyyyyxm(), Nil{})):
  {==}

def r8_4yyyyyyxyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4yyyyyyxyyyyye() -> {r8_4yyyyyyxyyyyym() == B.cut(r8_4yyyyyyxyyyym(), 2n, B.Loads{}, False{}) : +List<B.Mask>}:
  {==}

def r8_4yyyyyyxyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Belt{Game.East{}}, B.Arm{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4yyyyyyxyyyyyxe() -> {r8_4yyyyyyxyyyyyxm() == B.cut(r8_4yyyyyyxyyyyym(), 2n, B.Points{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r8_4yyyyyyxyyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r8_4yyyyyyxyyyyyx_ok() -> M.Yes(B.check(r8_4yyyyyyxyyyyyx(), T.foot(), T.lamps(), r8_4yyyyyyxyyyyyxm(), Nil{})):
  {==}

def r8_4yyyyyyxyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4yyyyyyxyyyyyye() -> {r8_4yyyyyyxyyyyyym() == B.cut(r8_4yyyyyyxyyyyym(), 2n, B.Points{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r8_4yyyyyyxyyyyyy() -> B.Tree:
  B.Cut{2n, B.Points{Game.North{}}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Aims{Game.North{}}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Aims{Game.West{}}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Links{}, B.Starve{B.Sil{}, 1n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 1n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Frees{}, B.Tap{2n}, B.Cut{2n, B.Lets{B.Coal{}}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Lets{B.Sand{}}, B.Starve{B.Sil{}, 1n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{3n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{5n, B.To{1n}, B.Cut{0n, B.To{2n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 2n}, B.Sole{1n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 2n}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Sole{4n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 2n}, B.Starve{B.Coal{}, 2n}}}}}}}, B.Gap{4n, Game.South{}, B.Outs{}, B.Sole{0n, Game.South{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Sole{0n, Game.South{}, B.Sand{}, B.Leak{B.Sand{}, [B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Sole{1n, Game.North{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Sole{1n, Game.North{}, B.Sand{}, B.Leak{B.Sand{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{5n, Game.North{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Starve{B.Coal{}, 0n}}}}}}}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Starve{B.Sil{}, 0n}, B.Sole{0n, Game.South{}, B.Sand{}, B.Leak{B.Sand{}, [B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Sole{1n, Game.North{}, B.Sand{}, B.Starve{B.Sil{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Sole{4n, Game.South{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{5n, Game.North{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Starve{B.Coal{}, 0n}}}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}}}}}}}}}}, B.Starve{B.Sil{}, 3n}}}}}}}}}}}}}}}}}

def r8_4yyyyyyxyyyyyy_ok() -> M.Yes(B.check(r8_4yyyyyyxyyyyyy(), T.foot(), T.lamps(), r8_4yyyyyyxyyyyyym(), Nil{})):
  {==}

def r8_4yyyyyyxyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Points{Game.East{}}, r8_4yyyyyyxyyyyyx(), r8_4yyyyyyxyyyyyy()}, T.foot(), T.lamps(), r8_4yyyyyyxyyyyym(), Nil{})):
  C.cut_ok(2n, B.Points{Game.East{}}, r8_4yyyyyyxyyyyyx(), r8_4yyyyyyxyyyyyy(), T.foot(), T.lamps(), r8_4yyyyyyxyyyyym(), Nil{}, r8_4yyyyyyxyyyyyxm(), r8_4yyyyyyxyyyyyym(), r8_4yyyyyyxyyyyyxe(), r8_4yyyyyyxyyyyyye(), r8_4yyyyyyxyyyyyx_ok(), r8_4yyyyyyxyyyyyy_ok())

def r8_4yyyyyyxyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Loads{}, r8_4yyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4yyyyyyxyyyyyx(), r8_4yyyyyyxyyyyyy()}}, T.foot(), T.lamps(), r8_4yyyyyyxyyyym(), Nil{})):
  C.cut_ok(2n, B.Loads{}, r8_4yyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4yyyyyyxyyyyyx(), r8_4yyyyyyxyyyyyy()}, T.foot(), T.lamps(), r8_4yyyyyyxyyyym(), Nil{}, r8_4yyyyyyxyyyyxm(), r8_4yyyyyyxyyyyym(), r8_4yyyyyyxyyyyxe(), r8_4yyyyyyxyyyyye(), r8_4yyyyyyxyyyyx_ok(), r8_4yyyyyyxyyyyy_ok())

def r8_4yyyyyyxyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Packs{}, r8_4yyyyyyxyyyx(), B.Cut{2n, B.Loads{}, r8_4yyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4yyyyyyxyyyyyx(), r8_4yyyyyyxyyyyyy()}}}, T.foot(), T.lamps(), r8_4yyyyyyxyyym(), Nil{})):
  C.cut_ok(2n, B.Packs{}, r8_4yyyyyyxyyyx(), B.Cut{2n, B.Loads{}, r8_4yyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4yyyyyyxyyyyyx(), r8_4yyyyyyxyyyyyy()}}, T.foot(), T.lamps(), r8_4yyyyyyxyyym(), Nil{}, r8_4yyyyyyxyyyxm(), r8_4yyyyyyxyyyym(), r8_4yyyyyyxyyyxe(), r8_4yyyyyyxyyyye(), r8_4yyyyyyxyyyx_ok(), r8_4yyyyyyxyyyy_ok())

def r8_4yyyyyyxyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Ends{}, r8_4yyyyyyxyyx(), B.Cut{2n, B.Packs{}, r8_4yyyyyyxyyyx(), B.Cut{2n, B.Loads{}, r8_4yyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4yyyyyyxyyyyyx(), r8_4yyyyyyxyyyyyy()}}}}, T.foot(), T.lamps(), r8_4yyyyyyxyym(), Nil{})):
  C.cut_ok(2n, B.Ends{}, r8_4yyyyyyxyyx(), B.Cut{2n, B.Packs{}, r8_4yyyyyyxyyyx(), B.Cut{2n, B.Loads{}, r8_4yyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4yyyyyyxyyyyyx(), r8_4yyyyyyxyyyyyy()}}}, T.foot(), T.lamps(), r8_4yyyyyyxyym(), Nil{}, r8_4yyyyyyxyyxm(), r8_4yyyyyyxyyym(), r8_4yyyyyyxyyxe(), r8_4yyyyyyxyyye(), r8_4yyyyyyxyyx_ok(), r8_4yyyyyyxyyy_ok())

def r8_4yyyyyyxy_ok() -> M.Yes(B.check(B.Cut{2n, B.Crosses{}, r8_4yyyyyyxyx(), B.Cut{2n, B.Ends{}, r8_4yyyyyyxyyx(), B.Cut{2n, B.Packs{}, r8_4yyyyyyxyyyx(), B.Cut{2n, B.Loads{}, r8_4yyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4yyyyyyxyyyyyx(), r8_4yyyyyyxyyyyyy()}}}}}, T.foot(), T.lamps(), r8_4yyyyyyxym(), Nil{})):
  C.cut_ok(2n, B.Crosses{}, r8_4yyyyyyxyx(), B.Cut{2n, B.Ends{}, r8_4yyyyyyxyyx(), B.Cut{2n, B.Packs{}, r8_4yyyyyyxyyyx(), B.Cut{2n, B.Loads{}, r8_4yyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4yyyyyyxyyyyyx(), r8_4yyyyyyxyyyyyy()}}}}, T.foot(), T.lamps(), r8_4yyyyyyxym(), Nil{}, r8_4yyyyyyxyxm(), r8_4yyyyyyxyym(), r8_4yyyyyyxyxe(), r8_4yyyyyyxyye(), r8_4yyyyyyxyx_ok(), r8_4yyyyyyxyy_ok())

def r8_4yyyyyyx_ok() -> M.Yes(B.check(B.Cut{2n, B.Dead{}, r8_4yyyyyyxx(), B.Cut{2n, B.Crosses{}, r8_4yyyyyyxyx(), B.Cut{2n, B.Ends{}, r8_4yyyyyyxyyx(), B.Cut{2n, B.Packs{}, r8_4yyyyyyxyyyx(), B.Cut{2n, B.Loads{}, r8_4yyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4yyyyyyxyyyyyx(), r8_4yyyyyyxyyyyyy()}}}}}}, T.foot(), T.lamps(), r8_4yyyyyyxm(), Nil{})):
  C.cut_ok(2n, B.Dead{}, r8_4yyyyyyxx(), B.Cut{2n, B.Crosses{}, r8_4yyyyyyxyx(), B.Cut{2n, B.Ends{}, r8_4yyyyyyxyyx(), B.Cut{2n, B.Packs{}, r8_4yyyyyyxyyyx(), B.Cut{2n, B.Loads{}, r8_4yyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4yyyyyyxyyyyyx(), r8_4yyyyyyxyyyyyy()}}}}}, T.foot(), T.lamps(), r8_4yyyyyyxm(), Nil{}, r8_4yyyyyyxxm(), r8_4yyyyyyxym(), r8_4yyyyyyxxe(), r8_4yyyyyyxye(), r8_4yyyyyyxx_ok(), r8_4yyyyyyxy_ok())

def r8_4yyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4yyyyyyye() -> {r8_4yyyyyyym() == B.cut(r8_4yyyyyym(), 3n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r8_4yyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4yyyyyyyxe() -> {r8_4yyyyyyyxm() == B.cut(r8_4yyyyyyym(), 2n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r8_4yyyyyyyxxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4yyyyyyyxxe() -> {r8_4yyyyyyyxxm() == B.cut(r8_4yyyyyyyxm(), 0n, B.To{2n}, True{}) : +List<B.Mask>}:
  {==}

def r8_4yyyyyyyxx() -> B.Tree:
  B.Starve{B.Sil{}, 0n}

def r8_4yyyyyyyxx_ok() -> M.Yes(B.check(r8_4yyyyyyyxx(), T.foot(), T.lamps(), r8_4yyyyyyyxxm(), Nil{})):
  {==}

def r8_4yyyyyyyxym() -> +List<B.Mask>:
  [B.Mask{[B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4yyyyyyyxye() -> {r8_4yyyyyyyxym() == B.cut(r8_4yyyyyyyxm(), 0n, B.To{2n}, False{}) : +List<B.Mask>}:
  {==}

def r8_4yyyyyyyxyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4yyyyyyyxyxe() -> {r8_4yyyyyyyxyxm() == B.sole(r8_4yyyyyyyxym(), 2n, Game.South{}, B.Coal{}) : +List<B.Mask>}:
  {==}

def r8_4yyyyyyyxyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r8_4yyyyyyyxyx_ok() -> M.Yes(B.check(r8_4yyyyyyyxyx(), T.foot(), T.lamps(), r8_4yyyyyyyxyxm(), Nil{})):
  {==}

def r8_4yyyyyyyxyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4yyyyyyyxyye() -> {r8_4yyyyyyyxyym() == B.gap(r8_4yyyyyyyxym(), 2n, Game.South{}, B.Of{B.Coal{}}, False{}) : +List<B.Mask>}:
  {==}

def r8_4yyyyyyyxyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4yyyyyyyxyyxe() -> {r8_4yyyyyyyxyyxm() == B.sole(r8_4yyyyyyyxyym(), 2n, Game.South{}, B.Sand{}) : +List<B.Mask>}:
  {==}

def r8_4yyyyyyyxyyx() -> B.Tree:
  B.Starve{B.Sand{}, 0n}

def r8_4yyyyyyyxyyx_ok() -> M.Yes(B.check(r8_4yyyyyyyxyyx(), T.foot(), T.lamps(), r8_4yyyyyyyxyyxm(), Nil{})):
  {==}

def r8_4yyyyyyyxyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4yyyyyyyxyyye() -> {r8_4yyyyyyyxyyym() == B.gap(r8_4yyyyyyyxyym(), 2n, Game.South{}, B.Of{B.Sand{}}, False{}) : +List<B.Mask>}:
  {==}

def r8_4yyyyyyyxyyy() -> B.Tree:
  B.Cut{3n, B.Crosses{}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Packs{}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Loads{}, B.Lone{3n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Points{Game.South{}}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Aims{Game.East{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Aims{Game.North{}}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Aims{Game.West{}}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Links{}, B.Starve{B.Sil{}, 1n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 1n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{3n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Frees{}, B.Tap{3n}, B.Cut{3n, B.Lets{B.Coal{}}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Lets{B.Sand{}}, B.Starve{B.Sil{}, 1n}, B.Cut{5n, B.To{1n}, B.Gap{4n, Game.South{}, B.Outs{}, B.Sole{0n, Game.South{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Sole{0n, Game.South{}, B.Sand{}, B.Leak{B.Sand{}, [B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Sole{1n, Game.North{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Sole{1n, Game.North{}, B.Sand{}, B.Leak{B.Sand{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{5n, Game.North{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Starve{B.Coal{}, 0n}}}}}}}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Starve{B.Sil{}, 0n}, B.Sole{0n, Game.South{}, B.Sand{}, B.Leak{B.Sand{}, [B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Sole{1n, Game.North{}, B.Sand{}, B.Starve{B.Sil{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Sole{4n, Game.South{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{5n, Game.North{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Starve{B.Coal{}, 0n}}}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}}}}}}}}}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}}}}}}}}

def r8_4yyyyyyyxyyy_ok() -> M.Yes(B.check(r8_4yyyyyyyxyyy(), T.foot(), T.lamps(), r8_4yyyyyyyxyyym(), Nil{})):
  {==}

def r8_4yyyyyyyxyy_ok() -> M.Yes(B.check(B.Sole{2n, Game.South{}, B.Sand{}, r8_4yyyyyyyxyyx(), r8_4yyyyyyyxyyy()}, T.foot(), T.lamps(), r8_4yyyyyyyxyym(), Nil{})):
  C.sole_ok(2n, Game.South{}, B.Sand{}, r8_4yyyyyyyxyyx(), r8_4yyyyyyyxyyy(), T.foot(), T.lamps(), r8_4yyyyyyyxyym(), Nil{}, r8_4yyyyyyyxyyxm(), r8_4yyyyyyyxyyym(), {==}, r8_4yyyyyyyxyyxe(), r8_4yyyyyyyxyyye(), r8_4yyyyyyyxyyx_ok(), r8_4yyyyyyyxyyy_ok())

def r8_4yyyyyyyxy_ok() -> M.Yes(B.check(B.Sole{2n, Game.South{}, B.Coal{}, r8_4yyyyyyyxyx(), B.Sole{2n, Game.South{}, B.Sand{}, r8_4yyyyyyyxyyx(), r8_4yyyyyyyxyyy()}}, T.foot(), T.lamps(), r8_4yyyyyyyxym(), Nil{})):
  C.sole_ok(2n, Game.South{}, B.Coal{}, r8_4yyyyyyyxyx(), B.Sole{2n, Game.South{}, B.Sand{}, r8_4yyyyyyyxyyx(), r8_4yyyyyyyxyyy()}, T.foot(), T.lamps(), r8_4yyyyyyyxym(), Nil{}, r8_4yyyyyyyxyxm(), r8_4yyyyyyyxyym(), {==}, r8_4yyyyyyyxyxe(), r8_4yyyyyyyxyye(), r8_4yyyyyyyxyx_ok(), r8_4yyyyyyyxyy_ok())

def r8_4yyyyyyyx_ok() -> M.Yes(B.check(B.Cut{0n, B.To{2n}, r8_4yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Coal{}, r8_4yyyyyyyxyx(), B.Sole{2n, Game.South{}, B.Sand{}, r8_4yyyyyyyxyyx(), r8_4yyyyyyyxyyy()}}}, T.foot(), T.lamps(), r8_4yyyyyyyxm(), Nil{})):
  C.cut_ok(0n, B.To{2n}, r8_4yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Coal{}, r8_4yyyyyyyxyx(), B.Sole{2n, Game.South{}, B.Sand{}, r8_4yyyyyyyxyyx(), r8_4yyyyyyyxyyy()}}, T.foot(), T.lamps(), r8_4yyyyyyyxm(), Nil{}, r8_4yyyyyyyxxm(), r8_4yyyyyyyxym(), r8_4yyyyyyyxxe(), r8_4yyyyyyyxye(), r8_4yyyyyyyxx_ok(), r8_4yyyyyyyxy_ok())

def r8_4yyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_4yyyyyyyye() -> {r8_4yyyyyyyym() == B.cut(r8_4yyyyyyym(), 2n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r8_4yyyyyyyy() -> B.Tree:
  B.Dark{0n}

def r8_4yyyyyyyy_ok() -> M.Yes(B.check(r8_4yyyyyyyy(), T.foot(), T.lamps(), r8_4yyyyyyyym(), Nil{})):
  {==}

def r8_4yyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r8_4yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Coal{}, r8_4yyyyyyyxyx(), B.Sole{2n, Game.South{}, B.Sand{}, r8_4yyyyyyyxyyx(), r8_4yyyyyyyxyyy()}}}, r8_4yyyyyyyy()}, T.foot(), T.lamps(), r8_4yyyyyyym(), Nil{})):
  C.cut_ok(2n, B.Dead{}, B.Cut{0n, B.To{2n}, r8_4yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Coal{}, r8_4yyyyyyyxyx(), B.Sole{2n, Game.South{}, B.Sand{}, r8_4yyyyyyyxyyx(), r8_4yyyyyyyxyyy()}}}, r8_4yyyyyyyy(), T.foot(), T.lamps(), r8_4yyyyyyym(), Nil{}, r8_4yyyyyyyxm(), r8_4yyyyyyyym(), r8_4yyyyyyyxe(), r8_4yyyyyyyye(), r8_4yyyyyyyx_ok(), r8_4yyyyyyyy_ok())

def r8_4yyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r8_4yyyyyyxx(), B.Cut{2n, B.Crosses{}, r8_4yyyyyyxyx(), B.Cut{2n, B.Ends{}, r8_4yyyyyyxyyx(), B.Cut{2n, B.Packs{}, r8_4yyyyyyxyyyx(), B.Cut{2n, B.Loads{}, r8_4yyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4yyyyyyxyyyyyx(), r8_4yyyyyyxyyyyyy()}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r8_4yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Coal{}, r8_4yyyyyyyxyx(), B.Sole{2n, Game.South{}, B.Sand{}, r8_4yyyyyyyxyyx(), r8_4yyyyyyyxyyy()}}}, r8_4yyyyyyyy()}}, T.foot(), T.lamps(), r8_4yyyyyym(), Nil{})):
  C.cut_ok(3n, B.Dead{}, B.Cut{2n, B.Dead{}, r8_4yyyyyyxx(), B.Cut{2n, B.Crosses{}, r8_4yyyyyyxyx(), B.Cut{2n, B.Ends{}, r8_4yyyyyyxyyx(), B.Cut{2n, B.Packs{}, r8_4yyyyyyxyyyx(), B.Cut{2n, B.Loads{}, r8_4yyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4yyyyyyxyyyyyx(), r8_4yyyyyyxyyyyyy()}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r8_4yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Coal{}, r8_4yyyyyyyxyx(), B.Sole{2n, Game.South{}, B.Sand{}, r8_4yyyyyyyxyyx(), r8_4yyyyyyyxyyy()}}}, r8_4yyyyyyyy()}, T.foot(), T.lamps(), r8_4yyyyyym(), Nil{}, r8_4yyyyyyxm(), r8_4yyyyyyym(), r8_4yyyyyyxe(), r8_4yyyyyyye(), r8_4yyyyyyx_ok(), r8_4yyyyyyy_ok())

def r8_4yyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.West{}}, r8_4yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r8_4yyyyyyxx(), B.Cut{2n, B.Crosses{}, r8_4yyyyyyxyx(), B.Cut{2n, B.Ends{}, r8_4yyyyyyxyyx(), B.Cut{2n, B.Packs{}, r8_4yyyyyyxyyyx(), B.Cut{2n, B.Loads{}, r8_4yyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4yyyyyyxyyyyyx(), r8_4yyyyyyxyyyyyy()}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r8_4yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Coal{}, r8_4yyyyyyyxyx(), B.Sole{2n, Game.South{}, B.Sand{}, r8_4yyyyyyyxyyx(), r8_4yyyyyyyxyyy()}}}, r8_4yyyyyyyy()}}}, T.foot(), T.lamps(), r8_4yyyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.West{}}, r8_4yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r8_4yyyyyyxx(), B.Cut{2n, B.Crosses{}, r8_4yyyyyyxyx(), B.Cut{2n, B.Ends{}, r8_4yyyyyyxyyx(), B.Cut{2n, B.Packs{}, r8_4yyyyyyxyyyx(), B.Cut{2n, B.Loads{}, r8_4yyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4yyyyyyxyyyyyx(), r8_4yyyyyyxyyyyyy()}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r8_4yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Coal{}, r8_4yyyyyyyxyx(), B.Sole{2n, Game.South{}, B.Sand{}, r8_4yyyyyyyxyyx(), r8_4yyyyyyyxyyy()}}}, r8_4yyyyyyyy()}}, T.foot(), T.lamps(), r8_4yyyyym(), Nil{}, r8_4yyyyyxm(), r8_4yyyyyym(), r8_4yyyyyxe(), r8_4yyyyyye(), r8_4yyyyyx_ok(), r8_4yyyyyy_ok())

def r8_4yyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.North{}}, r8_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r8_4yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r8_4yyyyyyxx(), B.Cut{2n, B.Crosses{}, r8_4yyyyyyxyx(), B.Cut{2n, B.Ends{}, r8_4yyyyyyxyyx(), B.Cut{2n, B.Packs{}, r8_4yyyyyyxyyyx(), B.Cut{2n, B.Loads{}, r8_4yyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4yyyyyyxyyyyyx(), r8_4yyyyyyxyyyyyy()}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r8_4yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Coal{}, r8_4yyyyyyyxyx(), B.Sole{2n, Game.South{}, B.Sand{}, r8_4yyyyyyyxyyx(), r8_4yyyyyyyxyyy()}}}, r8_4yyyyyyyy()}}}}, T.foot(), T.lamps(), r8_4yyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.North{}}, r8_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r8_4yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r8_4yyyyyyxx(), B.Cut{2n, B.Crosses{}, r8_4yyyyyyxyx(), B.Cut{2n, B.Ends{}, r8_4yyyyyyxyyx(), B.Cut{2n, B.Packs{}, r8_4yyyyyyxyyyx(), B.Cut{2n, B.Loads{}, r8_4yyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4yyyyyyxyyyyyx(), r8_4yyyyyyxyyyyyy()}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r8_4yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Coal{}, r8_4yyyyyyyxyx(), B.Sole{2n, Game.South{}, B.Sand{}, r8_4yyyyyyyxyyx(), r8_4yyyyyyyxyyy()}}}, r8_4yyyyyyyy()}}}, T.foot(), T.lamps(), r8_4yyyym(), Nil{}, r8_4yyyyxm(), r8_4yyyyym(), r8_4yyyyxe(), r8_4yyyyye(), r8_4yyyyx_ok(), r8_4yyyyy_ok())

def r8_4yyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.East{}}, r8_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r8_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r8_4yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r8_4yyyyyyxx(), B.Cut{2n, B.Crosses{}, r8_4yyyyyyxyx(), B.Cut{2n, B.Ends{}, r8_4yyyyyyxyyx(), B.Cut{2n, B.Packs{}, r8_4yyyyyyxyyyx(), B.Cut{2n, B.Loads{}, r8_4yyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4yyyyyyxyyyyyx(), r8_4yyyyyyxyyyyyy()}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r8_4yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Coal{}, r8_4yyyyyyyxyx(), B.Sole{2n, Game.South{}, B.Sand{}, r8_4yyyyyyyxyyx(), r8_4yyyyyyyxyyy()}}}, r8_4yyyyyyyy()}}}}}, T.foot(), T.lamps(), r8_4yyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.East{}}, r8_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r8_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r8_4yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r8_4yyyyyyxx(), B.Cut{2n, B.Crosses{}, r8_4yyyyyyxyx(), B.Cut{2n, B.Ends{}, r8_4yyyyyyxyyx(), B.Cut{2n, B.Packs{}, r8_4yyyyyyxyyyx(), B.Cut{2n, B.Loads{}, r8_4yyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4yyyyyyxyyyyyx(), r8_4yyyyyyxyyyyyy()}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r8_4yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Coal{}, r8_4yyyyyyyxyx(), B.Sole{2n, Game.South{}, B.Sand{}, r8_4yyyyyyyxyyx(), r8_4yyyyyyyxyyy()}}}, r8_4yyyyyyyy()}}}}, T.foot(), T.lamps(), r8_4yyym(), Nil{}, r8_4yyyxm(), r8_4yyyym(), r8_4yyyxe(), r8_4yyyye(), r8_4yyyx_ok(), r8_4yyyy_ok())

def r8_4yy_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.South{}}, r8_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r8_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r8_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r8_4yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r8_4yyyyyyxx(), B.Cut{2n, B.Crosses{}, r8_4yyyyyyxyx(), B.Cut{2n, B.Ends{}, r8_4yyyyyyxyyx(), B.Cut{2n, B.Packs{}, r8_4yyyyyyxyyyx(), B.Cut{2n, B.Loads{}, r8_4yyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4yyyyyyxyyyyyx(), r8_4yyyyyyxyyyyyy()}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r8_4yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Coal{}, r8_4yyyyyyyxyx(), B.Sole{2n, Game.South{}, B.Sand{}, r8_4yyyyyyyxyyx(), r8_4yyyyyyyxyyy()}}}, r8_4yyyyyyyy()}}}}}}, T.foot(), T.lamps(), r8_4yym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.South{}}, r8_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r8_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r8_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r8_4yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r8_4yyyyyyxx(), B.Cut{2n, B.Crosses{}, r8_4yyyyyyxyx(), B.Cut{2n, B.Ends{}, r8_4yyyyyyxyyx(), B.Cut{2n, B.Packs{}, r8_4yyyyyyxyyyx(), B.Cut{2n, B.Loads{}, r8_4yyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4yyyyyyxyyyyyx(), r8_4yyyyyyxyyyyyy()}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r8_4yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Coal{}, r8_4yyyyyyyxyx(), B.Sole{2n, Game.South{}, B.Sand{}, r8_4yyyyyyyxyyx(), r8_4yyyyyyyxyyy()}}}, r8_4yyyyyyyy()}}}}}, T.foot(), T.lamps(), r8_4yym(), Nil{}, r8_4yyxm(), r8_4yyym(), r8_4yyxe(), r8_4yyye(), r8_4yyx_ok(), r8_4yyy_ok())

def r8_4y_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.West{}}, r8_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r8_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r8_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r8_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r8_4yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r8_4yyyyyyxx(), B.Cut{2n, B.Crosses{}, r8_4yyyyyyxyx(), B.Cut{2n, B.Ends{}, r8_4yyyyyyxyyx(), B.Cut{2n, B.Packs{}, r8_4yyyyyyxyyyx(), B.Cut{2n, B.Loads{}, r8_4yyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4yyyyyyxyyyyyx(), r8_4yyyyyyxyyyyyy()}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r8_4yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Coal{}, r8_4yyyyyyyxyx(), B.Sole{2n, Game.South{}, B.Sand{}, r8_4yyyyyyyxyyx(), r8_4yyyyyyyxyyy()}}}, r8_4yyyyyyyy()}}}}}}}, T.foot(), T.lamps(), r8_4ym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.West{}}, r8_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r8_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r8_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r8_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r8_4yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r8_4yyyyyyxx(), B.Cut{2n, B.Crosses{}, r8_4yyyyyyxyx(), B.Cut{2n, B.Ends{}, r8_4yyyyyyxyyx(), B.Cut{2n, B.Packs{}, r8_4yyyyyyxyyyx(), B.Cut{2n, B.Loads{}, r8_4yyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4yyyyyyxyyyyyx(), r8_4yyyyyyxyyyyyy()}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r8_4yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Coal{}, r8_4yyyyyyyxyx(), B.Sole{2n, Game.South{}, B.Sand{}, r8_4yyyyyyyxyyx(), r8_4yyyyyyyxyyy()}}}, r8_4yyyyyyyy()}}}}}}, T.foot(), T.lamps(), r8_4ym(), Nil{}, r8_4yxm(), r8_4yym(), r8_4yxe(), r8_4yye(), r8_4yx_ok(), r8_4yy_ok())

def r8_4_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.East{}}, r8_4x(), B.Cut{2n, B.Faces{Game.West{}}, r8_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r8_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r8_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r8_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r8_4yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r8_4yyyyyyxx(), B.Cut{2n, B.Crosses{}, r8_4yyyyyyxyx(), B.Cut{2n, B.Ends{}, r8_4yyyyyyxyyx(), B.Cut{2n, B.Packs{}, r8_4yyyyyyxyyyx(), B.Cut{2n, B.Loads{}, r8_4yyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4yyyyyyxyyyyyx(), r8_4yyyyyyxyyyyyy()}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r8_4yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Coal{}, r8_4yyyyyyyxyx(), B.Sole{2n, Game.South{}, B.Sand{}, r8_4yyyyyyyxyyx(), r8_4yyyyyyyxyyy()}}}, r8_4yyyyyyyy()}}}}}}}}, T.foot(), T.lamps(), r8_4m(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.East{}}, r8_4x(), B.Cut{2n, B.Faces{Game.West{}}, r8_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r8_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r8_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r8_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r8_4yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r8_4yyyyyyxx(), B.Cut{2n, B.Crosses{}, r8_4yyyyyyxyx(), B.Cut{2n, B.Ends{}, r8_4yyyyyyxyyx(), B.Cut{2n, B.Packs{}, r8_4yyyyyyxyyyx(), B.Cut{2n, B.Loads{}, r8_4yyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4yyyyyyxyyyyyx(), r8_4yyyyyyxyyyyyy()}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r8_4yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Coal{}, r8_4yyyyyyyxyx(), B.Sole{2n, Game.South{}, B.Sand{}, r8_4yyyyyyyxyyx(), r8_4yyyyyyyxyyy()}}}, r8_4yyyyyyyy()}}}}}}}, T.foot(), T.lamps(), r8_4m(), Nil{}, r8_4xm(), r8_4ym(), r8_4xe(), r8_4ye(), r8_4x_ok(), r8_4y_ok())

def r8_5m() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_5e() -> {r8_5m() == B.meld(T.a8(), T.b5()) : +List<B.Mask>}:
  {==}

def r8_5xm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_5xe() -> {r8_5xm() == B.cut(r8_5m(), 2n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r8_5x() -> B.Tree:
  B.Lone{2n}

def r8_5x_ok() -> M.Yes(B.check(r8_5x(), T.foot(), T.lamps(), r8_5xm(), Nil{})):
  {==}

def r8_5ym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_5ye() -> {r8_5ym() == B.cut(r8_5m(), 2n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r8_5yxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_5yxe() -> {r8_5yxm() == B.cut(r8_5ym(), 2n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r8_5yx() -> B.Tree:
  B.Lone{2n}

def r8_5yx_ok() -> M.Yes(B.check(r8_5yx(), T.foot(), T.lamps(), r8_5yxm(), Nil{})):
  {==}

def r8_5yym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_5yye() -> {r8_5yym() == B.cut(r8_5ym(), 2n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r8_5yyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_5yyxe() -> {r8_5yyxm() == B.cut(r8_5yym(), 2n, B.Faces{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r8_5yyx() -> B.Tree:
  B.Lone{2n}

def r8_5yyx_ok() -> M.Yes(B.check(r8_5yyx(), T.foot(), T.lamps(), r8_5yyxm(), Nil{})):
  {==}

def r8_5yyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_5yyye() -> {r8_5yyym() == B.cut(r8_5yym(), 2n, B.Faces{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r8_5yyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_5yyyxe() -> {r8_5yyyxm() == B.cut(r8_5yyym(), 3n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r8_5yyyx() -> B.Tree:
  B.Lone{3n}

def r8_5yyyx_ok() -> M.Yes(B.check(r8_5yyyx(), T.foot(), T.lamps(), r8_5yyyxm(), Nil{})):
  {==}

def r8_5yyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_5yyyye() -> {r8_5yyyym() == B.cut(r8_5yyym(), 3n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r8_5yyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.North{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_5yyyyxe() -> {r8_5yyyyxm() == B.cut(r8_5yyyym(), 3n, B.Faces{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r8_5yyyyx() -> B.Tree:
  B.Lone{3n}

def r8_5yyyyx_ok() -> M.Yes(B.check(r8_5yyyyx(), T.foot(), T.lamps(), r8_5yyyyxm(), Nil{})):
  {==}

def r8_5yyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_5yyyyye() -> {r8_5yyyyym() == B.cut(r8_5yyyym(), 3n, B.Faces{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r8_5yyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_5yyyyyxe() -> {r8_5yyyyyxm() == B.cut(r8_5yyyyym(), 3n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r8_5yyyyyx() -> B.Tree:
  B.Lone{3n}

def r8_5yyyyyx_ok() -> M.Yes(B.check(r8_5yyyyyx(), T.foot(), T.lamps(), r8_5yyyyyxm(), Nil{})):
  {==}

def r8_5yyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_5yyyyyye() -> {r8_5yyyyyym() == B.cut(r8_5yyyyym(), 3n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r8_5yyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_5yyyyyyxe() -> {r8_5yyyyyyxm() == B.cut(r8_5yyyyyym(), 2n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r8_5yyyyyyx() -> B.Tree:
  B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Dead{}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Packs{}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Loads{}, B.Lone{3n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 2n}, B.Cut{3n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 1n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 1n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Lets{B.Coal{}}, B.Cut{3n, B.Lets{B.Sand{}}, B.Sole{1n, Game.North{}, B.Sand{}, B.Tap{3n}, B.Sole{3n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Tap{3n}}}, B.Starve{B.Sil{}, 1n}}, B.Starve{B.Coal{}, 2n}}}}}}}}}}}}}}}}}}}}}}}

def r8_5yyyyyyx_ok() -> M.Yes(B.check(r8_5yyyyyyx(), T.foot(), T.lamps(), r8_5yyyyyyxm(), Nil{})):
  {==}

def r8_5yyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_5yyyyyyye() -> {r8_5yyyyyyym() == B.cut(r8_5yyyyyym(), 2n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r8_5yyyyyyy() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Packs{}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Loads{}, B.Lone{2n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 2n}, B.Cut{2n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 1n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 1n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Lets{B.Coal{}}, B.Cut{2n, B.Lets{B.Sand{}}, B.Sole{1n, Game.North{}, B.Sand{}, B.Tap{2n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Tap{2n}}}, B.Starve{B.Sil{}, 1n}}, B.Starve{B.Coal{}, 2n}}}}}}}}}}}}}}}}}}}, B.Dark{0n}}

def r8_5yyyyyyy_ok() -> M.Yes(B.check(r8_5yyyyyyy(), T.foot(), T.lamps(), r8_5yyyyyyym(), Nil{})):
  {==}

def r8_5yyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Dead{}, r8_5yyyyyyx(), r8_5yyyyyyy()}, T.foot(), T.lamps(), r8_5yyyyyym(), Nil{})):
  C.cut_ok(2n, B.Dead{}, r8_5yyyyyyx(), r8_5yyyyyyy(), T.foot(), T.lamps(), r8_5yyyyyym(), Nil{}, r8_5yyyyyyxm(), r8_5yyyyyyym(), r8_5yyyyyyxe(), r8_5yyyyyyye(), r8_5yyyyyyx_ok(), r8_5yyyyyyy_ok())

def r8_5yyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.West{}}, r8_5yyyyyx(), B.Cut{2n, B.Dead{}, r8_5yyyyyyx(), r8_5yyyyyyy()}}, T.foot(), T.lamps(), r8_5yyyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.West{}}, r8_5yyyyyx(), B.Cut{2n, B.Dead{}, r8_5yyyyyyx(), r8_5yyyyyyy()}, T.foot(), T.lamps(), r8_5yyyyym(), Nil{}, r8_5yyyyyxm(), r8_5yyyyyym(), r8_5yyyyyxe(), r8_5yyyyyye(), r8_5yyyyyx_ok(), r8_5yyyyyy_ok())

def r8_5yyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.North{}}, r8_5yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r8_5yyyyyx(), B.Cut{2n, B.Dead{}, r8_5yyyyyyx(), r8_5yyyyyyy()}}}, T.foot(), T.lamps(), r8_5yyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.North{}}, r8_5yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r8_5yyyyyx(), B.Cut{2n, B.Dead{}, r8_5yyyyyyx(), r8_5yyyyyyy()}}, T.foot(), T.lamps(), r8_5yyyym(), Nil{}, r8_5yyyyxm(), r8_5yyyyym(), r8_5yyyyxe(), r8_5yyyyye(), r8_5yyyyx_ok(), r8_5yyyyy_ok())

def r8_5yyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.East{}}, r8_5yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r8_5yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r8_5yyyyyx(), B.Cut{2n, B.Dead{}, r8_5yyyyyyx(), r8_5yyyyyyy()}}}}, T.foot(), T.lamps(), r8_5yyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.East{}}, r8_5yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r8_5yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r8_5yyyyyx(), B.Cut{2n, B.Dead{}, r8_5yyyyyyx(), r8_5yyyyyyy()}}}, T.foot(), T.lamps(), r8_5yyym(), Nil{}, r8_5yyyxm(), r8_5yyyym(), r8_5yyyxe(), r8_5yyyye(), r8_5yyyx_ok(), r8_5yyyy_ok())

def r8_5yy_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.South{}}, r8_5yyx(), B.Cut{3n, B.Faces{Game.East{}}, r8_5yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r8_5yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r8_5yyyyyx(), B.Cut{2n, B.Dead{}, r8_5yyyyyyx(), r8_5yyyyyyy()}}}}}, T.foot(), T.lamps(), r8_5yym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.South{}}, r8_5yyx(), B.Cut{3n, B.Faces{Game.East{}}, r8_5yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r8_5yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r8_5yyyyyx(), B.Cut{2n, B.Dead{}, r8_5yyyyyyx(), r8_5yyyyyyy()}}}}, T.foot(), T.lamps(), r8_5yym(), Nil{}, r8_5yyxm(), r8_5yyym(), r8_5yyxe(), r8_5yyye(), r8_5yyx_ok(), r8_5yyy_ok())

def r8_5y_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.West{}}, r8_5yx(), B.Cut{2n, B.Faces{Game.South{}}, r8_5yyx(), B.Cut{3n, B.Faces{Game.East{}}, r8_5yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r8_5yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r8_5yyyyyx(), B.Cut{2n, B.Dead{}, r8_5yyyyyyx(), r8_5yyyyyyy()}}}}}}, T.foot(), T.lamps(), r8_5ym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.West{}}, r8_5yx(), B.Cut{2n, B.Faces{Game.South{}}, r8_5yyx(), B.Cut{3n, B.Faces{Game.East{}}, r8_5yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r8_5yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r8_5yyyyyx(), B.Cut{2n, B.Dead{}, r8_5yyyyyyx(), r8_5yyyyyyy()}}}}}, T.foot(), T.lamps(), r8_5ym(), Nil{}, r8_5yxm(), r8_5yym(), r8_5yxe(), r8_5yye(), r8_5yx_ok(), r8_5yy_ok())

def r8_5_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.East{}}, r8_5x(), B.Cut{2n, B.Faces{Game.West{}}, r8_5yx(), B.Cut{2n, B.Faces{Game.South{}}, r8_5yyx(), B.Cut{3n, B.Faces{Game.East{}}, r8_5yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r8_5yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r8_5yyyyyx(), B.Cut{2n, B.Dead{}, r8_5yyyyyyx(), r8_5yyyyyyy()}}}}}}}, T.foot(), T.lamps(), r8_5m(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.East{}}, r8_5x(), B.Cut{2n, B.Faces{Game.West{}}, r8_5yx(), B.Cut{2n, B.Faces{Game.South{}}, r8_5yyx(), B.Cut{3n, B.Faces{Game.East{}}, r8_5yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r8_5yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r8_5yyyyyx(), B.Cut{2n, B.Dead{}, r8_5yyyyyyx(), r8_5yyyyyyy()}}}}}}, T.foot(), T.lamps(), r8_5m(), Nil{}, r8_5xm(), r8_5ym(), r8_5xe(), r8_5ye(), r8_5x_ok(), r8_5y_ok())

def r8_6m() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{5n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_6e() -> {r8_6m() == B.meld(T.a8(), T.b6()) : +List<B.Mask>}:
  {==}

def r8_6() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Faces{Game.East{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.North{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.West{}}, B.Lone{3n}, B.Cut{3n, B.Dead{}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Sole{0n, Game.South{}, B.Sand{}, B.Leak{B.Sand{}, [B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Sole{1n, Game.North{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Sole{1n, Game.North{}, B.Sand{}, B.Leak{B.Sand{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Cut{3n, B.Aims{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Aims{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Aims{Game.West{}}, B.Starve{B.Sil{}, 1n}, B.Starve{B.Coal{}, 0n}}}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}, B.Dark{0n}}}}}}}}}

def r8_6_ok() -> M.Yes(B.check(r8_6(), T.foot(), T.lamps(), r8_6m(), Nil{})):
  {==}

def r8_7m() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r8_7e() -> {r8_7m() == B.meld(T.a8(), T.b7()) : +List<B.Mask>}:
  {==}

def r8_7() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Aims{Game.West{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{2n, B.Aims{Game.South{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}, B.Dark{0n}}}}}}}}}}}}}}

def r8_7_ok() -> M.Yes(B.check(r8_7(), T.foot(), T.lamps(), r8_7m(), Nil{})):
  {==}

def r8_8m() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_8e() -> {r8_8m() == B.meld(T.a8(), T.b8()) : +List<B.Mask>}:
  {==}

def r8_8() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Aims{Game.West{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{2n, B.Aims{Game.South{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}, B.Dark{0n}}}}}}}}}}}}}}

def r8_8_ok() -> M.Yes(B.check(r8_8(), T.foot(), T.lamps(), r8_8m(), Nil{})):
  {==}

def r8_9m() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r8_9e() -> {r8_9m() == B.meld(T.a8(), T.b9()) : +List<B.Mask>}:
  {==}

def r8_9() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 3n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Sole{1n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 2n}, B.Starve{B.Sand{}, 0n}}}}}}}}}}}}}, B.Dark{0n}}}}}}

def r8_9_ok() -> M.Yes(B.check(r8_9(), T.foot(), T.lamps(), r8_9m(), Nil{})):
  {==}

def r8_10m() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r8_10e() -> {r8_10m() == B.meld(T.a8(), T.b10()) : +List<B.Mask>}:
  {==}

def r8_10() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Faces{Game.East{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.North{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.West{}}, B.Lone{3n}, B.Cut{4n, B.Links{}, B.Cut{2n, B.Dead{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Aims{Game.West{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Aims{Game.South{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Starve{B.Sand{}, 3n}, B.Dark{0n}}}}}}}}}}}, B.Cut{3n, B.Dead{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Overs{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Gates{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Unls{}, B.Starve{B.Sand{}, 3n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 2n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}, B.Dark{0n}}}}}}}}}}

def r8_10_ok() -> M.Yes(B.check(r8_10(), T.foot(), T.lamps(), r8_10m(), Nil{})):
  {==}

def r8_11m() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r8_11e() -> {r8_11m() == B.meld(T.a8(), T.b11()) : +List<B.Mask>}:
  {==}

def r8_11() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Faces{Game.East{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.North{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.West{}}, B.Lone{3n}, B.Cut{3n, B.Dead{}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Packs{}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Loads{}, B.Lone{3n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Points{Game.South{}}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Aims{Game.North{}}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Aims{Game.West{}}, B.Starve{B.Sil{}, 1n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}}, B.Dark{0n}}}}}}}}}

def r8_11_ok() -> M.Yes(B.check(r8_11(), T.foot(), T.lamps(), r8_11m(), Nil{})):
  {==}

def row8() -> +List<B.Tree>:
  [r8_0(), r8_1(), r8_2(), r8_3(), B.Cut{2n, B.Faces{Game.East{}}, r8_4x(), B.Cut{2n, B.Faces{Game.West{}}, r8_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r8_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r8_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r8_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r8_4yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r8_4yyyyyyxx(), B.Cut{2n, B.Crosses{}, r8_4yyyyyyxyx(), B.Cut{2n, B.Ends{}, r8_4yyyyyyxyyx(), B.Cut{2n, B.Packs{}, r8_4yyyyyyxyyyx(), B.Cut{2n, B.Loads{}, r8_4yyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4yyyyyyxyyyyyx(), r8_4yyyyyyxyyyyyy()}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r8_4yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Coal{}, r8_4yyyyyyyxyx(), B.Sole{2n, Game.South{}, B.Sand{}, r8_4yyyyyyyxyyx(), r8_4yyyyyyyxyyy()}}}, r8_4yyyyyyyy()}}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r8_5x(), B.Cut{2n, B.Faces{Game.West{}}, r8_5yx(), B.Cut{2n, B.Faces{Game.South{}}, r8_5yyx(), B.Cut{3n, B.Faces{Game.East{}}, r8_5yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r8_5yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r8_5yyyyyx(), B.Cut{2n, B.Dead{}, r8_5yyyyyyx(), r8_5yyyyyyy()}}}}}}}, r8_6(), r8_7(), r8_8(), r8_9(), r8_10(), r8_11()]

def row8_is() -> {[r8_0(), r8_1(), r8_2(), r8_3(), B.Cut{2n, B.Faces{Game.East{}}, r8_4x(), B.Cut{2n, B.Faces{Game.West{}}, r8_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r8_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r8_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r8_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r8_4yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r8_4yyyyyyxx(), B.Cut{2n, B.Crosses{}, r8_4yyyyyyxyx(), B.Cut{2n, B.Ends{}, r8_4yyyyyyxyyx(), B.Cut{2n, B.Packs{}, r8_4yyyyyyxyyyx(), B.Cut{2n, B.Loads{}, r8_4yyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4yyyyyyxyyyyyx(), r8_4yyyyyyxyyyyyy()}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r8_4yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Coal{}, r8_4yyyyyyyxyx(), B.Sole{2n, Game.South{}, B.Sand{}, r8_4yyyyyyyxyyx(), r8_4yyyyyyyxyyy()}}}, r8_4yyyyyyyy()}}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r8_5x(), B.Cut{2n, B.Faces{Game.West{}}, r8_5yx(), B.Cut{2n, B.Faces{Game.South{}}, r8_5yyx(), B.Cut{3n, B.Faces{Game.East{}}, r8_5yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r8_5yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r8_5yyyyyx(), B.Cut{2n, B.Dead{}, r8_5yyyyyyx(), r8_5yyyyyyy()}}}}}}}, r8_6(), r8_7(), r8_8(), r8_9(), r8_10(), r8_11()] == row8() : +List<B.Tree>}:
  {==}

def row8_bs() -> {[T.b0(), T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()] == T.bs() : +List<+List<B.Mask>>}:
  {==}

def row8_ok() -> M.Yes(B.row(row8(), T.foot(), T.lamps(), T.a8(), T.bs())):
  %row8_is() : M.Yes(B.row(_, T.foot(), T.lamps(), T.a8(), T.bs()))
  %row8_bs() : M.Yes(B.row([r8_0(), r8_1(), r8_2(), r8_3(), B.Cut{2n, B.Faces{Game.East{}}, r8_4x(), B.Cut{2n, B.Faces{Game.West{}}, r8_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r8_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r8_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r8_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r8_4yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r8_4yyyyyyxx(), B.Cut{2n, B.Crosses{}, r8_4yyyyyyxyx(), B.Cut{2n, B.Ends{}, r8_4yyyyyyxyyx(), B.Cut{2n, B.Packs{}, r8_4yyyyyyxyyyx(), B.Cut{2n, B.Loads{}, r8_4yyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4yyyyyyxyyyyyx(), r8_4yyyyyyxyyyyyy()}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r8_4yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Coal{}, r8_4yyyyyyyxyx(), B.Sole{2n, Game.South{}, B.Sand{}, r8_4yyyyyyyxyyx(), r8_4yyyyyyyxyyy()}}}, r8_4yyyyyyyy()}}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r8_5x(), B.Cut{2n, B.Faces{Game.West{}}, r8_5yx(), B.Cut{2n, B.Faces{Game.South{}}, r8_5yyx(), B.Cut{3n, B.Faces{Game.East{}}, r8_5yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r8_5yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r8_5yyyyyx(), B.Cut{2n, B.Dead{}, r8_5yyyyyyx(), r8_5yyyyyyy()}}}}}}}, r8_6(), r8_7(), r8_8(), r8_9(), r8_10(), r8_11()], T.foot(), T.lamps(), T.a8(), _))
  C.row_ok(r8_0(), [r8_1(), r8_2(), r8_3(), B.Cut{2n, B.Faces{Game.East{}}, r8_4x(), B.Cut{2n, B.Faces{Game.West{}}, r8_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r8_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r8_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r8_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r8_4yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r8_4yyyyyyxx(), B.Cut{2n, B.Crosses{}, r8_4yyyyyyxyx(), B.Cut{2n, B.Ends{}, r8_4yyyyyyxyyx(), B.Cut{2n, B.Packs{}, r8_4yyyyyyxyyyx(), B.Cut{2n, B.Loads{}, r8_4yyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4yyyyyyxyyyyyx(), r8_4yyyyyyxyyyyyy()}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r8_4yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Coal{}, r8_4yyyyyyyxyx(), B.Sole{2n, Game.South{}, B.Sand{}, r8_4yyyyyyyxyyx(), r8_4yyyyyyyxyyy()}}}, r8_4yyyyyyyy()}}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r8_5x(), B.Cut{2n, B.Faces{Game.West{}}, r8_5yx(), B.Cut{2n, B.Faces{Game.South{}}, r8_5yyx(), B.Cut{3n, B.Faces{Game.East{}}, r8_5yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r8_5yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r8_5yyyyyx(), B.Cut{2n, B.Dead{}, r8_5yyyyyyx(), r8_5yyyyyyy()}}}}}}}, r8_6(), r8_7(), r8_8(), r8_9(), r8_10(), r8_11()], T.foot(), T.lamps(), T.a8(), T.b0(), [T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r8_0m(), r8_0e(), r8_0_ok(), C.row_ok(r8_1(), [r8_2(), r8_3(), B.Cut{2n, B.Faces{Game.East{}}, r8_4x(), B.Cut{2n, B.Faces{Game.West{}}, r8_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r8_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r8_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r8_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r8_4yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r8_4yyyyyyxx(), B.Cut{2n, B.Crosses{}, r8_4yyyyyyxyx(), B.Cut{2n, B.Ends{}, r8_4yyyyyyxyyx(), B.Cut{2n, B.Packs{}, r8_4yyyyyyxyyyx(), B.Cut{2n, B.Loads{}, r8_4yyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4yyyyyyxyyyyyx(), r8_4yyyyyyxyyyyyy()}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r8_4yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Coal{}, r8_4yyyyyyyxyx(), B.Sole{2n, Game.South{}, B.Sand{}, r8_4yyyyyyyxyyx(), r8_4yyyyyyyxyyy()}}}, r8_4yyyyyyyy()}}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r8_5x(), B.Cut{2n, B.Faces{Game.West{}}, r8_5yx(), B.Cut{2n, B.Faces{Game.South{}}, r8_5yyx(), B.Cut{3n, B.Faces{Game.East{}}, r8_5yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r8_5yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r8_5yyyyyx(), B.Cut{2n, B.Dead{}, r8_5yyyyyyx(), r8_5yyyyyyy()}}}}}}}, r8_6(), r8_7(), r8_8(), r8_9(), r8_10(), r8_11()], T.foot(), T.lamps(), T.a8(), T.b1(), [T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r8_1m(), r8_1e(), r8_1_ok(), C.row_ok(r8_2(), [r8_3(), B.Cut{2n, B.Faces{Game.East{}}, r8_4x(), B.Cut{2n, B.Faces{Game.West{}}, r8_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r8_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r8_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r8_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r8_4yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r8_4yyyyyyxx(), B.Cut{2n, B.Crosses{}, r8_4yyyyyyxyx(), B.Cut{2n, B.Ends{}, r8_4yyyyyyxyyx(), B.Cut{2n, B.Packs{}, r8_4yyyyyyxyyyx(), B.Cut{2n, B.Loads{}, r8_4yyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4yyyyyyxyyyyyx(), r8_4yyyyyyxyyyyyy()}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r8_4yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Coal{}, r8_4yyyyyyyxyx(), B.Sole{2n, Game.South{}, B.Sand{}, r8_4yyyyyyyxyyx(), r8_4yyyyyyyxyyy()}}}, r8_4yyyyyyyy()}}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r8_5x(), B.Cut{2n, B.Faces{Game.West{}}, r8_5yx(), B.Cut{2n, B.Faces{Game.South{}}, r8_5yyx(), B.Cut{3n, B.Faces{Game.East{}}, r8_5yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r8_5yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r8_5yyyyyx(), B.Cut{2n, B.Dead{}, r8_5yyyyyyx(), r8_5yyyyyyy()}}}}}}}, r8_6(), r8_7(), r8_8(), r8_9(), r8_10(), r8_11()], T.foot(), T.lamps(), T.a8(), T.b2(), [T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r8_2m(), r8_2e(), r8_2_ok(), C.row_ok(r8_3(), [B.Cut{2n, B.Faces{Game.East{}}, r8_4x(), B.Cut{2n, B.Faces{Game.West{}}, r8_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r8_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r8_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r8_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r8_4yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r8_4yyyyyyxx(), B.Cut{2n, B.Crosses{}, r8_4yyyyyyxyx(), B.Cut{2n, B.Ends{}, r8_4yyyyyyxyyx(), B.Cut{2n, B.Packs{}, r8_4yyyyyyxyyyx(), B.Cut{2n, B.Loads{}, r8_4yyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4yyyyyyxyyyyyx(), r8_4yyyyyyxyyyyyy()}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r8_4yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Coal{}, r8_4yyyyyyyxyx(), B.Sole{2n, Game.South{}, B.Sand{}, r8_4yyyyyyyxyyx(), r8_4yyyyyyyxyyy()}}}, r8_4yyyyyyyy()}}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r8_5x(), B.Cut{2n, B.Faces{Game.West{}}, r8_5yx(), B.Cut{2n, B.Faces{Game.South{}}, r8_5yyx(), B.Cut{3n, B.Faces{Game.East{}}, r8_5yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r8_5yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r8_5yyyyyx(), B.Cut{2n, B.Dead{}, r8_5yyyyyyx(), r8_5yyyyyyy()}}}}}}}, r8_6(), r8_7(), r8_8(), r8_9(), r8_10(), r8_11()], T.foot(), T.lamps(), T.a8(), T.b3(), [T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r8_3m(), r8_3e(), r8_3_ok(), C.row_ok(B.Cut{2n, B.Faces{Game.East{}}, r8_4x(), B.Cut{2n, B.Faces{Game.West{}}, r8_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r8_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r8_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r8_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r8_4yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, r8_4yyyyyyxx(), B.Cut{2n, B.Crosses{}, r8_4yyyyyyxyx(), B.Cut{2n, B.Ends{}, r8_4yyyyyyxyyx(), B.Cut{2n, B.Packs{}, r8_4yyyyyyxyyyx(), B.Cut{2n, B.Loads{}, r8_4yyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r8_4yyyyyyxyyyyyx(), r8_4yyyyyyxyyyyyy()}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r8_4yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Coal{}, r8_4yyyyyyyxyx(), B.Sole{2n, Game.South{}, B.Sand{}, r8_4yyyyyyyxyyx(), r8_4yyyyyyyxyyy()}}}, r8_4yyyyyyyy()}}}}}}}}, [B.Cut{2n, B.Faces{Game.East{}}, r8_5x(), B.Cut{2n, B.Faces{Game.West{}}, r8_5yx(), B.Cut{2n, B.Faces{Game.South{}}, r8_5yyx(), B.Cut{3n, B.Faces{Game.East{}}, r8_5yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r8_5yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r8_5yyyyyx(), B.Cut{2n, B.Dead{}, r8_5yyyyyyx(), r8_5yyyyyyy()}}}}}}}, r8_6(), r8_7(), r8_8(), r8_9(), r8_10(), r8_11()], T.foot(), T.lamps(), T.a8(), T.b4(), [T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r8_4m(), r8_4e(), r8_4_ok(), C.row_ok(B.Cut{2n, B.Faces{Game.East{}}, r8_5x(), B.Cut{2n, B.Faces{Game.West{}}, r8_5yx(), B.Cut{2n, B.Faces{Game.South{}}, r8_5yyx(), B.Cut{3n, B.Faces{Game.East{}}, r8_5yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r8_5yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r8_5yyyyyx(), B.Cut{2n, B.Dead{}, r8_5yyyyyyx(), r8_5yyyyyyy()}}}}}}}, [r8_6(), r8_7(), r8_8(), r8_9(), r8_10(), r8_11()], T.foot(), T.lamps(), T.a8(), T.b5(), [T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r8_5m(), r8_5e(), r8_5_ok(), C.row_ok(r8_6(), [r8_7(), r8_8(), r8_9(), r8_10(), r8_11()], T.foot(), T.lamps(), T.a8(), T.b6(), [T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r8_6m(), r8_6e(), r8_6_ok(), C.row_ok(r8_7(), [r8_8(), r8_9(), r8_10(), r8_11()], T.foot(), T.lamps(), T.a8(), T.b7(), [T.b8(), T.b9(), T.b10(), T.b11()], r8_7m(), r8_7e(), r8_7_ok(), C.row_ok(r8_8(), [r8_9(), r8_10(), r8_11()], T.foot(), T.lamps(), T.a8(), T.b8(), [T.b9(), T.b10(), T.b11()], r8_8m(), r8_8e(), r8_8_ok(), C.row_ok(r8_9(), [r8_10(), r8_11()], T.foot(), T.lamps(), T.a8(), T.b9(), [T.b10(), T.b11()], r8_9m(), r8_9e(), r8_9_ok(), C.row_ok(r8_10(), [r8_11()], T.foot(), T.lamps(), T.a8(), T.b10(), [T.b11()], r8_10m(), r8_10e(), r8_10_ok(), C.row_ok(r8_11(), [], T.foot(), T.lamps(), T.a8(), T.b11(), [], r8_11m(), r8_11e(), r8_11_ok(), {==}))))))))))))

def r9_0m() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_0e() -> {r9_0m() == B.meld(T.a9(), T.b0()) : +List<B.Mask>}:
  {==}

def r9_0() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}, B.Dark{0n}}}}}}

def r9_0_ok() -> M.Yes(B.check(r9_0(), T.foot(), T.lamps(), r9_0m(), Nil{})):
  {==}

def r9_1m() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}, B.Tray{}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_1e() -> {r9_1m() == B.meld(T.a9(), T.b1()) : +List<B.Mask>}:
  {==}

def r9_1() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}, B.Dark{0n}}}}}}

def r9_1_ok() -> M.Yes(B.check(r9_1(), T.foot(), T.lamps(), r9_1m(), Nil{})):
  {==}

def r9_2m() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{4n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_2e() -> {r9_2m() == B.meld(T.a9(), T.b2()) : +List<B.Mask>}:
  {==}

def r9_2() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Cut{3n, B.Aims{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}, B.Dark{0n}}}}}}

def r9_2_ok() -> M.Yes(B.check(r9_2(), T.foot(), T.lamps(), r9_2m(), Nil{})):
  {==}

def r9_3m() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_3e() -> {r9_3m() == B.meld(T.a9(), T.b3()) : +List<B.Mask>}:
  {==}

def r9_3() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Cut{3n, B.Aims{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Aims{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Aims{Game.West{}}, B.Cut{3n, B.To{1n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 2n}, B.Starve{B.Coal{}, 0n}}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}, B.Dark{0n}}}}}}

def r9_3_ok() -> M.Yes(B.check(r9_3(), T.foot(), T.lamps(), r9_3m(), Nil{})):
  {==}

def r9_4m() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_4e() -> {r9_4m() == B.meld(T.a9(), T.b4()) : +List<B.Mask>}:
  {==}

def r9_4() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Dead{}, B.Starve{B.Sil{}, 3n}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Links{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Packs{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Loads{}, B.Lone{3n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Points{Game.South{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 2n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 2n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{3n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Frees{}, B.Tap{3n}, B.Cut{3n, B.Lets{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Lets{B.Sand{}}, B.Starve{B.Sil{}, 2n}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Sole{4n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 2n}, B.Starve{B.Coal{}, 2n}}}}}}}}}}}}}}}}}}}}, B.Dark{0n}}}}}}

def r9_4_ok() -> M.Yes(B.check(r9_4(), T.foot(), T.lamps(), r9_4m(), Nil{})):
  {==}

def r9_5m() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_5e() -> {r9_5m() == B.meld(T.a9(), T.b5()) : +List<B.Mask>}:
  {==}

def r9_5() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Dead{}, B.Starve{B.Sil{}, 3n}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Packs{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Loads{}, B.Lone{3n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 2n}, B.Cut{3n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 2n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 2n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 2n}, B.Sole{3n, Game.North{}, B.Sand{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Frees{}, B.Tap{3n}, B.Cut{3n, B.Lets{B.Coal{}}, B.Starve{B.Sand{}, 2n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 2n}, B.Cut{5n, B.To{1n}, B.Starve{B.Coal{}, 2n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}}}}}}, B.Dark{0n}}}}}}

def r9_5_ok() -> M.Yes(B.check(r9_5(), T.foot(), T.lamps(), r9_5m(), Nil{})):
  {==}

def r9_6m() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{5n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_6e() -> {r9_6m() == B.meld(T.a9(), T.b6()) : +List<B.Mask>}:
  {==}

def r9_6() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Cut{3n, B.Aims{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}, B.Dark{0n}}}}}}

def r9_6_ok() -> M.Yes(B.check(r9_6(), T.foot(), T.lamps(), r9_6m(), Nil{})):
  {==}

def r9_7m() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r9_7e() -> {r9_7m() == B.meld(T.a9(), T.b7()) : +List<B.Mask>}:
  {==}

def r9_7() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}, B.Dark{0n}}}}}}

def r9_7_ok() -> M.Yes(B.check(r9_7(), T.foot(), T.lamps(), r9_7m(), Nil{})):
  {==}

def r9_8m() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_8e() -> {r9_8m() == B.meld(T.a9(), T.b8()) : +List<B.Mask>}:
  {==}

def r9_8() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Cut{3n, B.Aims{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Sil{}, 2n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}, B.Dark{0n}}}}}}

def r9_8_ok() -> M.Yes(B.check(r9_8(), T.foot(), T.lamps(), r9_8m(), Nil{})):
  {==}

def r9_9m() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r9_9e() -> {r9_9m() == B.meld(T.a9(), T.b9()) : +List<B.Mask>}:
  {==}

def r9_9() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Cut{3n, B.Aims{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}, B.Dark{0n}}}}}}

def r9_9_ok() -> M.Yes(B.check(r9_9(), T.foot(), T.lamps(), r9_9m(), Nil{})):
  {==}

def r9_10m() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r9_10e() -> {r9_10m() == B.meld(T.a9(), T.b10()) : +List<B.Mask>}:
  {==}

def r9_10() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}, B.Dark{0n}}}}}}

def r9_10_ok() -> M.Yes(B.check(r9_10(), T.foot(), T.lamps(), r9_10m(), Nil{})):
  {==}

def r9_11m() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r9_11e() -> {r9_11m() == B.meld(T.a9(), T.b11()) : +List<B.Mask>}:
  {==}

def r9_11() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Cut{3n, B.Aims{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}, B.Dark{0n}}}}}}

def r9_11_ok() -> M.Yes(B.check(r9_11(), T.foot(), T.lamps(), r9_11m(), Nil{})):
  {==}

def row9() -> +List<B.Tree>:
  [r9_0(), r9_1(), r9_2(), r9_3(), r9_4(), r9_5(), r9_6(), r9_7(), r9_8(), r9_9(), r9_10(), r9_11()]

def row9_is() -> {[r9_0(), r9_1(), r9_2(), r9_3(), r9_4(), r9_5(), r9_6(), r9_7(), r9_8(), r9_9(), r9_10(), r9_11()] == row9() : +List<B.Tree>}:
  {==}

def row9_bs() -> {[T.b0(), T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()] == T.bs() : +List<+List<B.Mask>>}:
  {==}

def row9_ok() -> M.Yes(B.row(row9(), T.foot(), T.lamps(), T.a9(), T.bs())):
  %row9_is() : M.Yes(B.row(_, T.foot(), T.lamps(), T.a9(), T.bs()))
  %row9_bs() : M.Yes(B.row([r9_0(), r9_1(), r9_2(), r9_3(), r9_4(), r9_5(), r9_6(), r9_7(), r9_8(), r9_9(), r9_10(), r9_11()], T.foot(), T.lamps(), T.a9(), _))
  C.row_ok(r9_0(), [r9_1(), r9_2(), r9_3(), r9_4(), r9_5(), r9_6(), r9_7(), r9_8(), r9_9(), r9_10(), r9_11()], T.foot(), T.lamps(), T.a9(), T.b0(), [T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r9_0m(), r9_0e(), r9_0_ok(), C.row_ok(r9_1(), [r9_2(), r9_3(), r9_4(), r9_5(), r9_6(), r9_7(), r9_8(), r9_9(), r9_10(), r9_11()], T.foot(), T.lamps(), T.a9(), T.b1(), [T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r9_1m(), r9_1e(), r9_1_ok(), C.row_ok(r9_2(), [r9_3(), r9_4(), r9_5(), r9_6(), r9_7(), r9_8(), r9_9(), r9_10(), r9_11()], T.foot(), T.lamps(), T.a9(), T.b2(), [T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r9_2m(), r9_2e(), r9_2_ok(), C.row_ok(r9_3(), [r9_4(), r9_5(), r9_6(), r9_7(), r9_8(), r9_9(), r9_10(), r9_11()], T.foot(), T.lamps(), T.a9(), T.b3(), [T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r9_3m(), r9_3e(), r9_3_ok(), C.row_ok(r9_4(), [r9_5(), r9_6(), r9_7(), r9_8(), r9_9(), r9_10(), r9_11()], T.foot(), T.lamps(), T.a9(), T.b4(), [T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r9_4m(), r9_4e(), r9_4_ok(), C.row_ok(r9_5(), [r9_6(), r9_7(), r9_8(), r9_9(), r9_10(), r9_11()], T.foot(), T.lamps(), T.a9(), T.b5(), [T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r9_5m(), r9_5e(), r9_5_ok(), C.row_ok(r9_6(), [r9_7(), r9_8(), r9_9(), r9_10(), r9_11()], T.foot(), T.lamps(), T.a9(), T.b6(), [T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r9_6m(), r9_6e(), r9_6_ok(), C.row_ok(r9_7(), [r9_8(), r9_9(), r9_10(), r9_11()], T.foot(), T.lamps(), T.a9(), T.b7(), [T.b8(), T.b9(), T.b10(), T.b11()], r9_7m(), r9_7e(), r9_7_ok(), C.row_ok(r9_8(), [r9_9(), r9_10(), r9_11()], T.foot(), T.lamps(), T.a9(), T.b8(), [T.b9(), T.b10(), T.b11()], r9_8m(), r9_8e(), r9_8_ok(), C.row_ok(r9_9(), [r9_10(), r9_11()], T.foot(), T.lamps(), T.a9(), T.b9(), [T.b10(), T.b11()], r9_9m(), r9_9e(), r9_9_ok(), C.row_ok(r9_10(), [r9_11()], T.foot(), T.lamps(), T.a9(), T.b10(), [T.b11()], r9_10m(), r9_10e(), r9_10_ok(), C.row_ok(r9_11(), [], T.foot(), T.lamps(), T.a9(), T.b11(), [], r9_11m(), r9_11e(), r9_11_ok(), {==}))))))))))))
