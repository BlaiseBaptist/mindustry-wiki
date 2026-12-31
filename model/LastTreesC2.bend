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
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_0e() -> {r4_0m() == B.meld(T.a4(), T.b0()) : +List<B.Mask>}:
  {==}

def r4_0() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Faces{Game.East{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.North{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.West{}}, B.Lone{3n}, B.Cut{2n, B.Dead{}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, B.Starve{B.Sil{}, 0n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{1n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}, B.Dark{0n}}}}}}}}}

def r4_0_ok() -> M.Yes(B.check(r4_0(), T.foot(), T.lamps(), r4_0m(), Nil{})):
  {==}

def r4_1m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}, B.Tray{}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_1e() -> {r4_1m() == B.meld(T.a4(), T.b1()) : +List<B.Mask>}:
  {==}

def r4_1() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Faces{Game.East{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.North{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.West{}}, B.Lone{3n}, B.Cut{2n, B.Dead{}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, B.Starve{B.Sil{}, 0n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{1n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}, B.Dark{0n}}}}}}}}}

def r4_1_ok() -> M.Yes(B.check(r4_1(), T.foot(), T.lamps(), r4_1m(), Nil{})):
  {==}

def r4_2m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{4n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_2e() -> {r4_2m() == B.meld(T.a4(), T.b2()) : +List<B.Mask>}:
  {==}

def r4_2() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Faces{Game.East{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.North{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.West{}}, B.Lone{3n}, B.Cut{2n, B.Dead{}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, B.Starve{B.Sil{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Sole{0n, Game.South{}, B.Sand{}, B.Leak{B.Sand{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Sole{1n, Game.North{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Sole{1n, Game.North{}, B.Sand{}, B.Leak{B.Sand{}, [B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Aims{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Aims{Game.West{}}, B.Starve{B.Sil{}, 1n}, B.Starve{B.Coal{}, 0n}}}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}, B.Dark{0n}}}}}}}}}

def r4_2_ok() -> M.Yes(B.check(r4_2(), T.foot(), T.lamps(), r4_2m(), Nil{})):
  {==}

def r4_3m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_3e() -> {r4_3m() == B.meld(T.a4(), T.b3()) : +List<B.Mask>}:
  {==}

def r4_3() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Faces{Game.East{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.North{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.West{}}, B.Lone{3n}, B.Cut{2n, B.Dead{}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, B.Starve{B.Sil{}, 0n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{1n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Packs{}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Loads{}, B.Lone{2n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Points{Game.North{}}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Aims{Game.North{}}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Aims{Game.West{}}, B.Starve{B.Sil{}, 1n}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}, B.Dark{0n}}}}}}}}}

def r4_3_ok() -> M.Yes(B.check(r4_3(), T.foot(), T.lamps(), r4_3m(), Nil{})):
  {==}

def r4_4m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_4e() -> {r4_4m() == B.meld(T.a4(), T.b4()) : +List<B.Mask>}:
  {==}

def r4_4() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Dead{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Dead{}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Dark{0n}}}}}}

def r4_4_ok() -> M.Yes(B.check(r4_4(), T.foot(), T.lamps(), r4_4m(), Nil{})):
  {==}

def r4_5m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_5e() -> {r4_5m() == B.meld(T.a4(), T.b5()) : +List<B.Mask>}:
  {==}

def r4_5() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Dead{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Dead{}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Dark{0n}}}}}}

def r4_5_ok() -> M.Yes(B.check(r4_5(), T.foot(), T.lamps(), r4_5m(), Nil{})):
  {==}

def r4_6m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{5n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_6e() -> {r4_6m() == B.meld(T.a4(), T.b6()) : +List<B.Mask>}:
  {==}

def r4_6() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Faces{Game.East{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.North{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.West{}}, B.Lone{3n}, B.Cut{2n, B.Dead{}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, B.Starve{B.Sil{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Sole{0n, Game.South{}, B.Sand{}, B.Leak{B.Sand{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Sole{1n, Game.North{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Sole{1n, Game.North{}, B.Sand{}, B.Leak{B.Sand{}, [B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Aims{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Aims{Game.West{}}, B.Starve{B.Sil{}, 1n}, B.Starve{B.Coal{}, 0n}}}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}, B.Dark{0n}}}}}}}}}

def r4_6_ok() -> M.Yes(B.check(r4_6(), T.foot(), T.lamps(), r4_6m(), Nil{})):
  {==}

def r4_7m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r4_7e() -> {r4_7m() == B.meld(T.a4(), T.b7()) : +List<B.Mask>}:
  {==}

def r4_7xm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r4_7xe() -> {r4_7xm() == B.cut(r4_7m(), 2n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_7x() -> B.Tree:
  B.Lone{2n}

def r4_7x_ok() -> M.Yes(B.check(r4_7x(), T.foot(), T.lamps(), r4_7xm(), Nil{})):
  {==}

def r4_7ym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r4_7ye() -> {r4_7ym() == B.cut(r4_7m(), 2n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_7yxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r4_7yxe() -> {r4_7yxm() == B.cut(r4_7ym(), 2n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_7yx() -> B.Tree:
  B.Lone{2n}

def r4_7yx_ok() -> M.Yes(B.check(r4_7yx(), T.foot(), T.lamps(), r4_7yxm(), Nil{})):
  {==}

def r4_7yym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r4_7yye() -> {r4_7yym() == B.cut(r4_7ym(), 2n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_7yyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r4_7yyxe() -> {r4_7yyxm() == B.cut(r4_7yym(), 2n, B.Faces{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_7yyx() -> B.Tree:
  B.Lone{2n}

def r4_7yyx_ok() -> M.Yes(B.check(r4_7yyx(), T.foot(), T.lamps(), r4_7yyxm(), Nil{})):
  {==}

def r4_7yyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r4_7yyye() -> {r4_7yyym() == B.cut(r4_7yym(), 2n, B.Faces{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_7yyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r4_7yyyxe() -> {r4_7yyyxm() == B.cut(r4_7yyym(), 3n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_7yyyx() -> B.Tree:
  B.Lone{3n}

def r4_7yyyx_ok() -> M.Yes(B.check(r4_7yyyx(), T.foot(), T.lamps(), r4_7yyyxm(), Nil{})):
  {==}

def r4_7yyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r4_7yyyye() -> {r4_7yyyym() == B.cut(r4_7yyym(), 3n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_7yyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.North{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r4_7yyyyxe() -> {r4_7yyyyxm() == B.cut(r4_7yyyym(), 3n, B.Faces{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_7yyyyx() -> B.Tree:
  B.Lone{3n}

def r4_7yyyyx_ok() -> M.Yes(B.check(r4_7yyyyx(), T.foot(), T.lamps(), r4_7yyyyxm(), Nil{})):
  {==}

def r4_7yyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r4_7yyyyye() -> {r4_7yyyyym() == B.cut(r4_7yyyym(), 3n, B.Faces{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_7yyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r4_7yyyyyxe() -> {r4_7yyyyyxm() == B.cut(r4_7yyyyym(), 3n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_7yyyyyx() -> B.Tree:
  B.Lone{3n}

def r4_7yyyyyx_ok() -> M.Yes(B.check(r4_7yyyyyx(), T.foot(), T.lamps(), r4_7yyyyyxm(), Nil{})):
  {==}

def r4_7yyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r4_7yyyyyye() -> {r4_7yyyyyym() == B.cut(r4_7yyyyym(), 3n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_7yyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r4_7yyyyyyxe() -> {r4_7yyyyyyxm() == B.cut(r4_7yyyyyym(), 3n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r4_7yyyyyyx() -> B.Tree:
  B.Cut{1n, B.To{3n}, B.Starve{B.Sil{}, 0n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{1n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Dead{}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Packs{}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Loads{}, B.Lone{2n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 2n}, B.Cut{2n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 1n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 1n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Lets{B.Coal{}}, B.Cut{2n, B.Lets{B.Sand{}}, B.Sole{0n, Game.South{}, B.Sand{}, B.Tap{2n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Tap{2n}}}, B.Starve{B.Sil{}, 1n}}, B.Starve{B.Coal{}, 2n}}}}}}}}}}}}}}}}}}}}}

def r4_7yyyyyyx_ok() -> M.Yes(B.check(r4_7yyyyyyx(), T.foot(), T.lamps(), r4_7yyyyyyxm(), Nil{})):
  {==}

def r4_7yyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r4_7yyyyyyye() -> {r4_7yyyyyyym() == B.cut(r4_7yyyyyym(), 3n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r4_7yyyyyyy() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{1n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Packs{}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Loads{}, B.Lone{3n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 2n}, B.Cut{3n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 1n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 1n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Lets{B.Coal{}}, B.Cut{3n, B.Lets{B.Sand{}}, B.Sole{0n, Game.South{}, B.Sand{}, B.Tap{3n}, B.Sole{3n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Tap{3n}}}, B.Starve{B.Sil{}, 1n}}, B.Starve{B.Coal{}, 2n}}}}}}}}}}}}}}}}}}}}}, B.Dark{0n}}

def r4_7yyyyyyy_ok() -> M.Yes(B.check(r4_7yyyyyyy(), T.foot(), T.lamps(), r4_7yyyyyyym(), Nil{})):
  {==}

def r4_7yyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Dead{}, r4_7yyyyyyx(), r4_7yyyyyyy()}, T.foot(), T.lamps(), r4_7yyyyyym(), Nil{})):
  C.cut_ok(3n, B.Dead{}, r4_7yyyyyyx(), r4_7yyyyyyy(), T.foot(), T.lamps(), r4_7yyyyyym(), Nil{}, r4_7yyyyyyxm(), r4_7yyyyyyym(), r4_7yyyyyyxe(), r4_7yyyyyyye(), r4_7yyyyyyx_ok(), r4_7yyyyyyy_ok())

def r4_7yyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.West{}}, r4_7yyyyyx(), B.Cut{3n, B.Dead{}, r4_7yyyyyyx(), r4_7yyyyyyy()}}, T.foot(), T.lamps(), r4_7yyyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.West{}}, r4_7yyyyyx(), B.Cut{3n, B.Dead{}, r4_7yyyyyyx(), r4_7yyyyyyy()}, T.foot(), T.lamps(), r4_7yyyyym(), Nil{}, r4_7yyyyyxm(), r4_7yyyyyym(), r4_7yyyyyxe(), r4_7yyyyyye(), r4_7yyyyyx_ok(), r4_7yyyyyy_ok())

def r4_7yyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.North{}}, r4_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_7yyyyyx(), B.Cut{3n, B.Dead{}, r4_7yyyyyyx(), r4_7yyyyyyy()}}}, T.foot(), T.lamps(), r4_7yyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.North{}}, r4_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_7yyyyyx(), B.Cut{3n, B.Dead{}, r4_7yyyyyyx(), r4_7yyyyyyy()}}, T.foot(), T.lamps(), r4_7yyyym(), Nil{}, r4_7yyyyxm(), r4_7yyyyym(), r4_7yyyyxe(), r4_7yyyyye(), r4_7yyyyx_ok(), r4_7yyyyy_ok())

def r4_7yyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.East{}}, r4_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_7yyyyyx(), B.Cut{3n, B.Dead{}, r4_7yyyyyyx(), r4_7yyyyyyy()}}}}, T.foot(), T.lamps(), r4_7yyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.East{}}, r4_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_7yyyyyx(), B.Cut{3n, B.Dead{}, r4_7yyyyyyx(), r4_7yyyyyyy()}}}, T.foot(), T.lamps(), r4_7yyym(), Nil{}, r4_7yyyxm(), r4_7yyyym(), r4_7yyyxe(), r4_7yyyye(), r4_7yyyx_ok(), r4_7yyyy_ok())

def r4_7yy_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.South{}}, r4_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_7yyyyyx(), B.Cut{3n, B.Dead{}, r4_7yyyyyyx(), r4_7yyyyyyy()}}}}}, T.foot(), T.lamps(), r4_7yym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.South{}}, r4_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_7yyyyyx(), B.Cut{3n, B.Dead{}, r4_7yyyyyyx(), r4_7yyyyyyy()}}}}, T.foot(), T.lamps(), r4_7yym(), Nil{}, r4_7yyxm(), r4_7yyym(), r4_7yyxe(), r4_7yyye(), r4_7yyx_ok(), r4_7yyy_ok())

def r4_7y_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.West{}}, r4_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_7yyyyyx(), B.Cut{3n, B.Dead{}, r4_7yyyyyyx(), r4_7yyyyyyy()}}}}}}, T.foot(), T.lamps(), r4_7ym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.West{}}, r4_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_7yyyyyx(), B.Cut{3n, B.Dead{}, r4_7yyyyyyx(), r4_7yyyyyyy()}}}}}, T.foot(), T.lamps(), r4_7ym(), Nil{}, r4_7yxm(), r4_7yym(), r4_7yxe(), r4_7yye(), r4_7yx_ok(), r4_7yy_ok())

def r4_7_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.East{}}, r4_7x(), B.Cut{2n, B.Faces{Game.West{}}, r4_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_7yyyyyx(), B.Cut{3n, B.Dead{}, r4_7yyyyyyx(), r4_7yyyyyyy()}}}}}}}, T.foot(), T.lamps(), r4_7m(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.East{}}, r4_7x(), B.Cut{2n, B.Faces{Game.West{}}, r4_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_7yyyyyx(), B.Cut{3n, B.Dead{}, r4_7yyyyyyx(), r4_7yyyyyyy()}}}}}}, T.foot(), T.lamps(), r4_7m(), Nil{}, r4_7xm(), r4_7ym(), r4_7xe(), r4_7ye(), r4_7x_ok(), r4_7y_ok())

def r4_8m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8e() -> {r4_8m() == B.meld(T.a4(), T.b8()) : +List<B.Mask>}:
  {==}

def r4_8xm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8xe() -> {r4_8xm() == B.cut(r4_8m(), 2n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_8x() -> B.Tree:
  B.Lone{2n}

def r4_8x_ok() -> M.Yes(B.check(r4_8x(), T.foot(), T.lamps(), r4_8xm(), Nil{})):
  {==}

def r4_8ym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8ye() -> {r4_8ym() == B.cut(r4_8m(), 2n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_8yxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8yxe() -> {r4_8yxm() == B.cut(r4_8ym(), 2n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_8yx() -> B.Tree:
  B.Lone{2n}

def r4_8yx_ok() -> M.Yes(B.check(r4_8yx(), T.foot(), T.lamps(), r4_8yxm(), Nil{})):
  {==}

def r4_8yym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8yye() -> {r4_8yym() == B.cut(r4_8ym(), 2n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_8yyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8yyxe() -> {r4_8yyxm() == B.cut(r4_8yym(), 2n, B.Faces{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_8yyx() -> B.Tree:
  B.Lone{2n}

def r4_8yyx_ok() -> M.Yes(B.check(r4_8yyx(), T.foot(), T.lamps(), r4_8yyxm(), Nil{})):
  {==}

def r4_8yyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8yyye() -> {r4_8yyym() == B.cut(r4_8yym(), 2n, B.Faces{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_8yyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8yyyxe() -> {r4_8yyyxm() == B.cut(r4_8yyym(), 3n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_8yyyx() -> B.Tree:
  B.Lone{3n}

def r4_8yyyx_ok() -> M.Yes(B.check(r4_8yyyx(), T.foot(), T.lamps(), r4_8yyyxm(), Nil{})):
  {==}

def r4_8yyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8yyyye() -> {r4_8yyyym() == B.cut(r4_8yyym(), 3n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_8yyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.North{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8yyyyxe() -> {r4_8yyyyxm() == B.cut(r4_8yyyym(), 3n, B.Faces{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_8yyyyx() -> B.Tree:
  B.Lone{3n}

def r4_8yyyyx_ok() -> M.Yes(B.check(r4_8yyyyx(), T.foot(), T.lamps(), r4_8yyyyxm(), Nil{})):
  {==}

def r4_8yyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8yyyyye() -> {r4_8yyyyym() == B.cut(r4_8yyyym(), 3n, B.Faces{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_8yyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8yyyyyxe() -> {r4_8yyyyyxm() == B.cut(r4_8yyyyym(), 3n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_8yyyyyx() -> B.Tree:
  B.Lone{3n}

def r4_8yyyyyx_ok() -> M.Yes(B.check(r4_8yyyyyx(), T.foot(), T.lamps(), r4_8yyyyyxm(), Nil{})):
  {==}

def r4_8yyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8yyyyyye() -> {r4_8yyyyyym() == B.cut(r4_8yyyyym(), 3n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_8yyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8yyyyyyxe() -> {r4_8yyyyyyxm() == B.cut(r4_8yyyyyym(), 3n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r4_8yyyyyyxxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8yyyyyyxxe() -> {r4_8yyyyyyxxm() == B.cut(r4_8yyyyyyxm(), 1n, B.To{3n}, True{}) : +List<B.Mask>}:
  {==}

def r4_8yyyyyyxx() -> B.Tree:
  B.Starve{B.Sil{}, 0n}

def r4_8yyyyyyxx_ok() -> M.Yes(B.check(r4_8yyyyyyxx(), T.foot(), T.lamps(), r4_8yyyyyyxxm(), Nil{})):
  {==}

def r4_8yyyyyyxym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8yyyyyyxye() -> {r4_8yyyyyyxym() == B.cut(r4_8yyyyyyxm(), 1n, B.To{3n}, False{}) : +List<B.Mask>}:
  {==}

def r4_8yyyyyyxyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8yyyyyyxyxe() -> {r4_8yyyyyyxyxm() == B.cut(r4_8yyyyyyxym(), 2n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r4_8yyyyyyxyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r4_8yyyyyyxyx_ok() -> M.Yes(B.check(r4_8yyyyyyxyx(), T.foot(), T.lamps(), r4_8yyyyyyxyxm(), Nil{})):
  {==}

def r4_8yyyyyyxyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8yyyyyyxyye() -> {r4_8yyyyyyxyym() == B.cut(r4_8yyyyyyxym(), 2n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r4_8yyyyyyxyy() -> B.Tree:
  B.Cut{2n, B.Crosses{}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Packs{}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Loads{}, B.Lone{2n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Points{Game.North{}}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Aims{Game.North{}}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Aims{Game.West{}}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Links{}, B.Starve{B.Sil{}, 1n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 1n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Frees{}, B.Tap{2n}, B.Cut{2n, B.Lets{B.Coal{}}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Lets{B.Sand{}}, B.Starve{B.Sil{}, 1n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{3n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{4n, B.To{0n}, B.Gap{5n, Game.North{}, B.Outs{}, B.Sole{0n, Game.South{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Sole{0n, Game.South{}, B.Sand{}, B.Leak{B.Sand{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Sole{1n, Game.North{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Sole{1n, Game.North{}, B.Sand{}, B.Leak{B.Sand{}, [B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{4n, Game.South{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Starve{B.Coal{}, 0n}}}}}}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Sil{}, 0n}, B.Sole{0n, Game.South{}, B.Sand{}, B.Starve{B.Sil{}, 0n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Sole{1n, Game.North{}, B.Sand{}, B.Leak{B.Sand{}, [B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Sole{4n, Game.South{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Sole{4n, Game.South{}, B.Sand{}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{5n, Game.North{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Leak{B.Sand{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}}}}}}}}}}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}}}}}}}}

def r4_8yyyyyyxyy_ok() -> M.Yes(B.check(r4_8yyyyyyxyy(), T.foot(), T.lamps(), r4_8yyyyyyxyym(), Nil{})):
  {==}

def r4_8yyyyyyxy_ok() -> M.Yes(B.check(B.Cut{2n, B.Dead{}, r4_8yyyyyyxyx(), r4_8yyyyyyxyy()}, T.foot(), T.lamps(), r4_8yyyyyyxym(), Nil{})):
  C.cut_ok(2n, B.Dead{}, r4_8yyyyyyxyx(), r4_8yyyyyyxyy(), T.foot(), T.lamps(), r4_8yyyyyyxym(), Nil{}, r4_8yyyyyyxyxm(), r4_8yyyyyyxyym(), r4_8yyyyyyxyxe(), r4_8yyyyyyxyye(), r4_8yyyyyyxyx_ok(), r4_8yyyyyyxyy_ok())

def r4_8yyyyyyx_ok() -> M.Yes(B.check(B.Cut{1n, B.To{3n}, r4_8yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_8yyyyyyxyx(), r4_8yyyyyyxyy()}}, T.foot(), T.lamps(), r4_8yyyyyyxm(), Nil{})):
  C.cut_ok(1n, B.To{3n}, r4_8yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_8yyyyyyxyx(), r4_8yyyyyyxyy()}, T.foot(), T.lamps(), r4_8yyyyyyxm(), Nil{}, r4_8yyyyyyxxm(), r4_8yyyyyyxym(), r4_8yyyyyyxxe(), r4_8yyyyyyxye(), r4_8yyyyyyxx_ok(), r4_8yyyyyyxy_ok())

def r4_8yyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8yyyyyyye() -> {r4_8yyyyyyym() == B.cut(r4_8yyyyyym(), 3n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r4_8yyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8yyyyyyyxe() -> {r4_8yyyyyyyxm() == B.cut(r4_8yyyyyyym(), 2n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r4_8yyyyyyyxxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8yyyyyyyxxe() -> {r4_8yyyyyyyxxm() == B.sole(r4_8yyyyyyyxm(), 2n, Game.South{}, B.Coal{}) : +List<B.Mask>}:
  {==}

def r4_8yyyyyyyxx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r4_8yyyyyyyxx_ok() -> M.Yes(B.check(r4_8yyyyyyyxx(), T.foot(), T.lamps(), r4_8yyyyyyyxxm(), Nil{})):
  {==}

def r4_8yyyyyyyxym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8yyyyyyyxye() -> {r4_8yyyyyyyxym() == B.gap(r4_8yyyyyyyxm(), 2n, Game.South{}, B.Of{B.Coal{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_8yyyyyyyxyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8yyyyyyyxyxe() -> {r4_8yyyyyyyxyxm() == B.sole(r4_8yyyyyyyxym(), 2n, Game.South{}, B.Sand{}) : +List<B.Mask>}:
  {==}

def r4_8yyyyyyyxyx() -> B.Tree:
  B.Starve{B.Sand{}, 0n}

def r4_8yyyyyyyxyx_ok() -> M.Yes(B.check(r4_8yyyyyyyxyx(), T.foot(), T.lamps(), r4_8yyyyyyyxyxm(), Nil{})):
  {==}

def r4_8yyyyyyyxyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8yyyyyyyxyye() -> {r4_8yyyyyyyxyym() == B.gap(r4_8yyyyyyyxym(), 2n, Game.South{}, B.Of{B.Sand{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_8yyyyyyyxyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Cross{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8yyyyyyyxyyxe() -> {r4_8yyyyyyyxyyxm() == B.cut(r4_8yyyyyyyxyym(), 3n, B.Crosses{}, True{}) : +List<B.Mask>}:
  {==}

def r4_8yyyyyyyxyyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r4_8yyyyyyyxyyx_ok() -> M.Yes(B.check(r4_8yyyyyyyxyyx(), T.foot(), T.lamps(), r4_8yyyyyyyxyyxm(), Nil{})):
  {==}

def r4_8yyyyyyyxyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8yyyyyyyxyyye() -> {r4_8yyyyyyyxyyym() == B.cut(r4_8yyyyyyyxyym(), 3n, B.Crosses{}, False{}) : +List<B.Mask>}:
  {==}

def r4_8yyyyyyyxyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8yyyyyyyxyyyxe() -> {r4_8yyyyyyyxyyyxm() == B.cut(r4_8yyyyyyyxyyym(), 3n, B.Ends{}, True{}) : +List<B.Mask>}:
  {==}

def r4_8yyyyyyyxyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r4_8yyyyyyyxyyyx_ok() -> M.Yes(B.check(r4_8yyyyyyyxyyyx(), T.foot(), T.lamps(), r4_8yyyyyyyxyyyxm(), Nil{})):
  {==}

def r4_8yyyyyyyxyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8yyyyyyyxyyyye() -> {r4_8yyyyyyyxyyyym() == B.cut(r4_8yyyyyyyxyyym(), 3n, B.Ends{}, False{}) : +List<B.Mask>}:
  {==}

def r4_8yyyyyyyxyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Tray{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8yyyyyyyxyyyyxe() -> {r4_8yyyyyyyxyyyyxm() == B.cut(r4_8yyyyyyyxyyyym(), 3n, B.Packs{}, True{}) : +List<B.Mask>}:
  {==}

def r4_8yyyyyyyxyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r4_8yyyyyyyxyyyyx_ok() -> M.Yes(B.check(r4_8yyyyyyyxyyyyx(), T.foot(), T.lamps(), r4_8yyyyyyyxyyyyxm(), Nil{})):
  {==}

def r4_8yyyyyyyxyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8yyyyyyyxyyyyye() -> {r4_8yyyyyyyxyyyyym() == B.cut(r4_8yyyyyyyxyyyym(), 3n, B.Packs{}, False{}) : +List<B.Mask>}:
  {==}

def r4_8yyyyyyyxyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Load{Game.South{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8yyyyyyyxyyyyyxe() -> {r4_8yyyyyyyxyyyyyxm() == B.cut(r4_8yyyyyyyxyyyyym(), 3n, B.Loads{}, True{}) : +List<B.Mask>}:
  {==}

def r4_8yyyyyyyxyyyyyx() -> B.Tree:
  B.Lone{3n}

def r4_8yyyyyyyxyyyyyx_ok() -> M.Yes(B.check(r4_8yyyyyyyxyyyyyx(), T.foot(), T.lamps(), r4_8yyyyyyyxyyyyyxm(), Nil{})):
  {==}

def r4_8yyyyyyyxyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8yyyyyyyxyyyyyye() -> {r4_8yyyyyyyxyyyyyym() == B.cut(r4_8yyyyyyyxyyyyym(), 3n, B.Loads{}, False{}) : +List<B.Mask>}:
  {==}

def r4_8yyyyyyyxyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Belt{Game.East{}}, B.Arm{Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8yyyyyyyxyyyyyyxe() -> {r4_8yyyyyyyxyyyyyyxm() == B.cut(r4_8yyyyyyyxyyyyyym(), 3n, B.Points{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_8yyyyyyyxyyyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r4_8yyyyyyyxyyyyyyx_ok() -> M.Yes(B.check(r4_8yyyyyyyxyyyyyyx(), T.foot(), T.lamps(), r4_8yyyyyyyxyyyyyyxm(), Nil{})):
  {==}

def r4_8yyyyyyyxyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8yyyyyyyxyyyyyyye() -> {r4_8yyyyyyyxyyyyyyym() == B.cut(r4_8yyyyyyyxyyyyyym(), 3n, B.Points{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_8yyyyyyyxyyyyyyy() -> B.Tree:
  B.Cut{3n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Points{Game.South{}}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Aims{Game.East{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Aims{Game.North{}}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Aims{Game.West{}}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Links{}, B.Starve{B.Sil{}, 1n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 1n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{3n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Frees{}, B.Tap{3n}, B.Cut{3n, B.Lets{B.Coal{}}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Lets{B.Sand{}}, B.Starve{B.Sil{}, 1n}, B.Cut{4n, B.To{0n}, B.Cut{1n, B.To{3n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 2n}, B.Sole{0n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 2n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{1n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Sole{4n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 2n}, B.Sole{4n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 2n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{5n, Game.North{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}, B.Gap{5n, Game.North{}, B.Outs{}, B.Sole{0n, Game.South{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Sole{0n, Game.South{}, B.Sand{}, B.Leak{B.Sand{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Sole{1n, Game.North{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Sole{1n, Game.North{}, B.Sand{}, B.Leak{B.Sand{}, [B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{4n, Game.South{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Starve{B.Coal{}, 0n}}}}}}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Sil{}, 0n}, B.Sole{0n, Game.South{}, B.Sand{}, B.Starve{B.Sil{}, 0n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Sole{1n, Game.North{}, B.Sand{}, B.Leak{B.Sand{}, [B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Sole{4n, Game.South{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Sole{4n, Game.South{}, B.Sand{}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{5n, Game.North{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Leak{B.Sand{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}}}}}}}}}}}}, B.Starve{B.Sil{}, 3n}}}}}}}}}}}}}}}

def r4_8yyyyyyyxyyyyyyy_ok() -> M.Yes(B.check(r4_8yyyyyyyxyyyyyyy(), T.foot(), T.lamps(), r4_8yyyyyyyxyyyyyyym(), Nil{})):
  {==}

def r4_8yyyyyyyxyyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Points{Game.East{}}, r4_8yyyyyyyxyyyyyyx(), r4_8yyyyyyyxyyyyyyy()}, T.foot(), T.lamps(), r4_8yyyyyyyxyyyyyym(), Nil{})):
  C.cut_ok(3n, B.Points{Game.East{}}, r4_8yyyyyyyxyyyyyyx(), r4_8yyyyyyyxyyyyyyy(), T.foot(), T.lamps(), r4_8yyyyyyyxyyyyyym(), Nil{}, r4_8yyyyyyyxyyyyyyxm(), r4_8yyyyyyyxyyyyyyym(), r4_8yyyyyyyxyyyyyyxe(), r4_8yyyyyyyxyyyyyyye(), r4_8yyyyyyyxyyyyyyx_ok(), r4_8yyyyyyyxyyyyyyy_ok())

def r4_8yyyyyyyxyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Loads{}, r4_8yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_8yyyyyyyxyyyyyyx(), r4_8yyyyyyyxyyyyyyy()}}, T.foot(), T.lamps(), r4_8yyyyyyyxyyyyym(), Nil{})):
  C.cut_ok(3n, B.Loads{}, r4_8yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_8yyyyyyyxyyyyyyx(), r4_8yyyyyyyxyyyyyyy()}, T.foot(), T.lamps(), r4_8yyyyyyyxyyyyym(), Nil{}, r4_8yyyyyyyxyyyyyxm(), r4_8yyyyyyyxyyyyyym(), r4_8yyyyyyyxyyyyyxe(), r4_8yyyyyyyxyyyyyye(), r4_8yyyyyyyxyyyyyx_ok(), r4_8yyyyyyyxyyyyyy_ok())

def r4_8yyyyyyyxyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Packs{}, r4_8yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_8yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_8yyyyyyyxyyyyyyx(), r4_8yyyyyyyxyyyyyyy()}}}, T.foot(), T.lamps(), r4_8yyyyyyyxyyyym(), Nil{})):
  C.cut_ok(3n, B.Packs{}, r4_8yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_8yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_8yyyyyyyxyyyyyyx(), r4_8yyyyyyyxyyyyyyy()}}, T.foot(), T.lamps(), r4_8yyyyyyyxyyyym(), Nil{}, r4_8yyyyyyyxyyyyxm(), r4_8yyyyyyyxyyyyym(), r4_8yyyyyyyxyyyyxe(), r4_8yyyyyyyxyyyyye(), r4_8yyyyyyyxyyyyx_ok(), r4_8yyyyyyyxyyyyy_ok())

def r4_8yyyyyyyxyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Ends{}, r4_8yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_8yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_8yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_8yyyyyyyxyyyyyyx(), r4_8yyyyyyyxyyyyyyy()}}}}, T.foot(), T.lamps(), r4_8yyyyyyyxyyym(), Nil{})):
  C.cut_ok(3n, B.Ends{}, r4_8yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_8yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_8yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_8yyyyyyyxyyyyyyx(), r4_8yyyyyyyxyyyyyyy()}}}, T.foot(), T.lamps(), r4_8yyyyyyyxyyym(), Nil{}, r4_8yyyyyyyxyyyxm(), r4_8yyyyyyyxyyyym(), r4_8yyyyyyyxyyyxe(), r4_8yyyyyyyxyyyye(), r4_8yyyyyyyxyyyx_ok(), r4_8yyyyyyyxyyyy_ok())

def r4_8yyyyyyyxyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Crosses{}, r4_8yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_8yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_8yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_8yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_8yyyyyyyxyyyyyyx(), r4_8yyyyyyyxyyyyyyy()}}}}}, T.foot(), T.lamps(), r4_8yyyyyyyxyym(), Nil{})):
  C.cut_ok(3n, B.Crosses{}, r4_8yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_8yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_8yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_8yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_8yyyyyyyxyyyyyyx(), r4_8yyyyyyyxyyyyyyy()}}}}, T.foot(), T.lamps(), r4_8yyyyyyyxyym(), Nil{}, r4_8yyyyyyyxyyxm(), r4_8yyyyyyyxyyym(), r4_8yyyyyyyxyyxe(), r4_8yyyyyyyxyyye(), r4_8yyyyyyyxyyx_ok(), r4_8yyyyyyyxyyy_ok())

def r4_8yyyyyyyxy_ok() -> M.Yes(B.check(B.Sole{2n, Game.South{}, B.Sand{}, r4_8yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_8yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_8yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_8yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_8yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_8yyyyyyyxyyyyyyx(), r4_8yyyyyyyxyyyyyyy()}}}}}}, T.foot(), T.lamps(), r4_8yyyyyyyxym(), Nil{})):
  C.sole_ok(2n, Game.South{}, B.Sand{}, r4_8yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_8yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_8yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_8yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_8yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_8yyyyyyyxyyyyyyx(), r4_8yyyyyyyxyyyyyyy()}}}}}, T.foot(), T.lamps(), r4_8yyyyyyyxym(), Nil{}, r4_8yyyyyyyxyxm(), r4_8yyyyyyyxyym(), {==}, r4_8yyyyyyyxyxe(), r4_8yyyyyyyxyye(), r4_8yyyyyyyxyx_ok(), r4_8yyyyyyyxyy_ok())

def r4_8yyyyyyyx_ok() -> M.Yes(B.check(B.Sole{2n, Game.South{}, B.Coal{}, r4_8yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_8yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_8yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_8yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_8yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_8yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_8yyyyyyyxyyyyyyx(), r4_8yyyyyyyxyyyyyyy()}}}}}}}, T.foot(), T.lamps(), r4_8yyyyyyyxm(), Nil{})):
  C.sole_ok(2n, Game.South{}, B.Coal{}, r4_8yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_8yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_8yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_8yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_8yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_8yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_8yyyyyyyxyyyyyyx(), r4_8yyyyyyyxyyyyyyy()}}}}}}, T.foot(), T.lamps(), r4_8yyyyyyyxm(), Nil{}, r4_8yyyyyyyxxm(), r4_8yyyyyyyxym(), {==}, r4_8yyyyyyyxxe(), r4_8yyyyyyyxye(), r4_8yyyyyyyxx_ok(), r4_8yyyyyyyxy_ok())

def r4_8yyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_8yyyyyyyye() -> {r4_8yyyyyyyym() == B.cut(r4_8yyyyyyym(), 2n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r4_8yyyyyyyy() -> B.Tree:
  B.Dark{0n}

def r4_8yyyyyyyy_ok() -> M.Yes(B.check(r4_8yyyyyyyy(), T.foot(), T.lamps(), r4_8yyyyyyyym(), Nil{})):
  {==}

def r4_8yyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_8yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_8yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_8yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_8yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_8yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_8yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_8yyyyyyyxyyyyyyx(), r4_8yyyyyyyxyyyyyyy()}}}}}}}, r4_8yyyyyyyy()}, T.foot(), T.lamps(), r4_8yyyyyyym(), Nil{})):
  C.cut_ok(2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_8yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_8yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_8yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_8yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_8yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_8yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_8yyyyyyyxyyyyyyx(), r4_8yyyyyyyxyyyyyyy()}}}}}}}, r4_8yyyyyyyy(), T.foot(), T.lamps(), r4_8yyyyyyym(), Nil{}, r4_8yyyyyyyxm(), r4_8yyyyyyyym(), r4_8yyyyyyyxe(), r4_8yyyyyyyye(), r4_8yyyyyyyx_ok(), r4_8yyyyyyyy_ok())

def r4_8yyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_8yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_8yyyyyyxyx(), r4_8yyyyyyxyy()}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_8yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_8yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_8yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_8yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_8yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_8yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_8yyyyyyyxyyyyyyx(), r4_8yyyyyyyxyyyyyyy()}}}}}}}, r4_8yyyyyyyy()}}, T.foot(), T.lamps(), r4_8yyyyyym(), Nil{})):
  C.cut_ok(3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_8yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_8yyyyyyxyx(), r4_8yyyyyyxyy()}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_8yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_8yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_8yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_8yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_8yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_8yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_8yyyyyyyxyyyyyyx(), r4_8yyyyyyyxyyyyyyy()}}}}}}}, r4_8yyyyyyyy()}, T.foot(), T.lamps(), r4_8yyyyyym(), Nil{}, r4_8yyyyyyxm(), r4_8yyyyyyym(), r4_8yyyyyyxe(), r4_8yyyyyyye(), r4_8yyyyyyx_ok(), r4_8yyyyyyy_ok())

def r4_8yyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.West{}}, r4_8yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_8yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_8yyyyyyxyx(), r4_8yyyyyyxyy()}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_8yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_8yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_8yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_8yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_8yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_8yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_8yyyyyyyxyyyyyyx(), r4_8yyyyyyyxyyyyyyy()}}}}}}}, r4_8yyyyyyyy()}}}, T.foot(), T.lamps(), r4_8yyyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.West{}}, r4_8yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_8yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_8yyyyyyxyx(), r4_8yyyyyyxyy()}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_8yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_8yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_8yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_8yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_8yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_8yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_8yyyyyyyxyyyyyyx(), r4_8yyyyyyyxyyyyyyy()}}}}}}}, r4_8yyyyyyyy()}}, T.foot(), T.lamps(), r4_8yyyyym(), Nil{}, r4_8yyyyyxm(), r4_8yyyyyym(), r4_8yyyyyxe(), r4_8yyyyyye(), r4_8yyyyyx_ok(), r4_8yyyyyy_ok())

def r4_8yyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.North{}}, r4_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_8yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_8yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_8yyyyyyxyx(), r4_8yyyyyyxyy()}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_8yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_8yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_8yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_8yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_8yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_8yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_8yyyyyyyxyyyyyyx(), r4_8yyyyyyyxyyyyyyy()}}}}}}}, r4_8yyyyyyyy()}}}}, T.foot(), T.lamps(), r4_8yyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.North{}}, r4_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_8yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_8yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_8yyyyyyxyx(), r4_8yyyyyyxyy()}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_8yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_8yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_8yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_8yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_8yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_8yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_8yyyyyyyxyyyyyyx(), r4_8yyyyyyyxyyyyyyy()}}}}}}}, r4_8yyyyyyyy()}}}, T.foot(), T.lamps(), r4_8yyyym(), Nil{}, r4_8yyyyxm(), r4_8yyyyym(), r4_8yyyyxe(), r4_8yyyyye(), r4_8yyyyx_ok(), r4_8yyyyy_ok())

def r4_8yyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.East{}}, r4_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_8yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_8yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_8yyyyyyxyx(), r4_8yyyyyyxyy()}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_8yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_8yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_8yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_8yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_8yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_8yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_8yyyyyyyxyyyyyyx(), r4_8yyyyyyyxyyyyyyy()}}}}}}}, r4_8yyyyyyyy()}}}}}, T.foot(), T.lamps(), r4_8yyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.East{}}, r4_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_8yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_8yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_8yyyyyyxyx(), r4_8yyyyyyxyy()}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_8yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_8yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_8yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_8yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_8yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_8yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_8yyyyyyyxyyyyyyx(), r4_8yyyyyyyxyyyyyyy()}}}}}}}, r4_8yyyyyyyy()}}}}, T.foot(), T.lamps(), r4_8yyym(), Nil{}, r4_8yyyxm(), r4_8yyyym(), r4_8yyyxe(), r4_8yyyye(), r4_8yyyx_ok(), r4_8yyyy_ok())

def r4_8yy_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.South{}}, r4_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_8yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_8yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_8yyyyyyxyx(), r4_8yyyyyyxyy()}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_8yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_8yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_8yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_8yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_8yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_8yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_8yyyyyyyxyyyyyyx(), r4_8yyyyyyyxyyyyyyy()}}}}}}}, r4_8yyyyyyyy()}}}}}}, T.foot(), T.lamps(), r4_8yym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.South{}}, r4_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_8yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_8yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_8yyyyyyxyx(), r4_8yyyyyyxyy()}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_8yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_8yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_8yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_8yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_8yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_8yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_8yyyyyyyxyyyyyyx(), r4_8yyyyyyyxyyyyyyy()}}}}}}}, r4_8yyyyyyyy()}}}}}, T.foot(), T.lamps(), r4_8yym(), Nil{}, r4_8yyxm(), r4_8yyym(), r4_8yyxe(), r4_8yyye(), r4_8yyx_ok(), r4_8yyy_ok())

def r4_8y_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.West{}}, r4_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_8yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_8yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_8yyyyyyxyx(), r4_8yyyyyyxyy()}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_8yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_8yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_8yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_8yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_8yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_8yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_8yyyyyyyxyyyyyyx(), r4_8yyyyyyyxyyyyyyy()}}}}}}}, r4_8yyyyyyyy()}}}}}}}, T.foot(), T.lamps(), r4_8ym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.West{}}, r4_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_8yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_8yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_8yyyyyyxyx(), r4_8yyyyyyxyy()}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_8yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_8yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_8yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_8yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_8yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_8yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_8yyyyyyyxyyyyyyx(), r4_8yyyyyyyxyyyyyyy()}}}}}}}, r4_8yyyyyyyy()}}}}}}, T.foot(), T.lamps(), r4_8ym(), Nil{}, r4_8yxm(), r4_8yym(), r4_8yxe(), r4_8yye(), r4_8yx_ok(), r4_8yy_ok())

def r4_8_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.East{}}, r4_8x(), B.Cut{2n, B.Faces{Game.West{}}, r4_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_8yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_8yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_8yyyyyyxyx(), r4_8yyyyyyxyy()}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_8yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_8yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_8yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_8yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_8yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_8yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_8yyyyyyyxyyyyyyx(), r4_8yyyyyyyxyyyyyyy()}}}}}}}, r4_8yyyyyyyy()}}}}}}}}, T.foot(), T.lamps(), r4_8m(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.East{}}, r4_8x(), B.Cut{2n, B.Faces{Game.West{}}, r4_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_8yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_8yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_8yyyyyyxyx(), r4_8yyyyyyxyy()}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_8yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_8yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_8yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_8yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_8yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_8yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_8yyyyyyyxyyyyyyx(), r4_8yyyyyyyxyyyyyyy()}}}}}}}, r4_8yyyyyyyy()}}}}}}}, T.foot(), T.lamps(), r4_8m(), Nil{}, r4_8xm(), r4_8ym(), r4_8xe(), r4_8ye(), r4_8x_ok(), r4_8y_ok())

def r4_9m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r4_9e() -> {r4_9m() == B.meld(T.a4(), T.b9()) : +List<B.Mask>}:
  {==}

def r4_9() -> B.Tree:
  B.Cut{1n, B.To{3n}, B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Dead{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Dead{}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Dark{0n}}}}}}, B.Starve{B.Sil{}, 0n}}

def r4_9_ok() -> M.Yes(B.check(r4_9(), T.foot(), T.lamps(), r4_9m(), Nil{})):
  {==}

def r4_10m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r4_10e() -> {r4_10m() == B.meld(T.a4(), T.b10()) : +List<B.Mask>}:
  {==}

def r4_10xm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r4_10xe() -> {r4_10xm() == B.cut(r4_10m(), 2n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_10x() -> B.Tree:
  B.Lone{2n}

def r4_10x_ok() -> M.Yes(B.check(r4_10x(), T.foot(), T.lamps(), r4_10xm(), Nil{})):
  {==}

def r4_10ym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r4_10ye() -> {r4_10ym() == B.cut(r4_10m(), 2n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_10yxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r4_10yxe() -> {r4_10yxm() == B.cut(r4_10ym(), 2n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_10yx() -> B.Tree:
  B.Lone{2n}

def r4_10yx_ok() -> M.Yes(B.check(r4_10yx(), T.foot(), T.lamps(), r4_10yxm(), Nil{})):
  {==}

def r4_10yym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r4_10yye() -> {r4_10yym() == B.cut(r4_10ym(), 2n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_10yyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r4_10yyxe() -> {r4_10yyxm() == B.cut(r4_10yym(), 2n, B.Faces{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_10yyx() -> B.Tree:
  B.Lone{2n}

def r4_10yyx_ok() -> M.Yes(B.check(r4_10yyx(), T.foot(), T.lamps(), r4_10yyxm(), Nil{})):
  {==}

def r4_10yyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r4_10yyye() -> {r4_10yyym() == B.cut(r4_10yym(), 2n, B.Faces{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_10yyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r4_10yyyxe() -> {r4_10yyyxm() == B.cut(r4_10yyym(), 3n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_10yyyx() -> B.Tree:
  B.Lone{3n}

def r4_10yyyx_ok() -> M.Yes(B.check(r4_10yyyx(), T.foot(), T.lamps(), r4_10yyyxm(), Nil{})):
  {==}

def r4_10yyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r4_10yyyye() -> {r4_10yyyym() == B.cut(r4_10yyym(), 3n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_10yyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.North{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r4_10yyyyxe() -> {r4_10yyyyxm() == B.cut(r4_10yyyym(), 3n, B.Faces{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_10yyyyx() -> B.Tree:
  B.Lone{3n}

def r4_10yyyyx_ok() -> M.Yes(B.check(r4_10yyyyx(), T.foot(), T.lamps(), r4_10yyyyxm(), Nil{})):
  {==}

def r4_10yyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r4_10yyyyye() -> {r4_10yyyyym() == B.cut(r4_10yyyym(), 3n, B.Faces{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_10yyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r4_10yyyyyxe() -> {r4_10yyyyyxm() == B.cut(r4_10yyyyym(), 3n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_10yyyyyx() -> B.Tree:
  B.Lone{3n}

def r4_10yyyyyx_ok() -> M.Yes(B.check(r4_10yyyyyx(), T.foot(), T.lamps(), r4_10yyyyyxm(), Nil{})):
  {==}

def r4_10yyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r4_10yyyyyye() -> {r4_10yyyyyym() == B.cut(r4_10yyyyym(), 3n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_10yyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r4_10yyyyyyxe() -> {r4_10yyyyyyxm() == B.cut(r4_10yyyyyym(), 3n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r4_10yyyyyyx() -> B.Tree:
  B.Cut{1n, B.To{3n}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Dead{}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Packs{}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Loads{}, B.Lone{2n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Points{Game.North{}}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Aims{Game.North{}}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Aims{Game.West{}}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Aims{Game.South{}}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.To{2n}, B.Starve{B.Sil{}, 1n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{3n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{4n, B.Gates{}, B.Starve{B.Sil{}, 0n}, B.Cut{4n, B.Unls{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Sil{}, 2n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 1n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Frees{}, B.Tap{2n}, B.Cut{2n, B.Lets{B.Coal{}}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Lets{B.Sand{}}, B.Starve{B.Sil{}, 1n}, B.Cut{4n, B.To{0n}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Sil{}, 0n}, B.Sole{0n, Game.South{}, B.Sand{}, B.Starve{B.Sil{}, 0n}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}}}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}}}}}}}}}}}}}

def r4_10yyyyyyx_ok() -> M.Yes(B.check(r4_10yyyyyyx(), T.foot(), T.lamps(), r4_10yyyyyyxm(), Nil{})):
  {==}

def r4_10yyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r4_10yyyyyyye() -> {r4_10yyyyyyym() == B.cut(r4_10yyyyyym(), 3n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r4_10yyyyyyy() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Packs{}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Loads{}, B.Lone{3n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Points{Game.South{}}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Aims{Game.North{}}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Aims{Game.West{}}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Aims{Game.South{}}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.To{3n}, B.Starve{B.Sil{}, 1n}, B.Cut{4n, B.To{2n}, B.Starve{B.Sil{}, 3n}, B.Cut{1n, B.To{3n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Overs{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Gates{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Unls{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Links{}, B.Cut{4n, B.Gates{}, B.Starve{B.Sil{}, 0n}, B.Cut{4n, B.Unls{}, B.Starve{B.Sil{}, 0n}, B.Starve{B.Sil{}, 2n}}}, B.Starve{B.Sand{}, 2n}}}}}}, B.Cut{4n, B.Gates{}, B.Starve{B.Sil{}, 0n}, B.Cut{4n, B.Unls{}, B.Starve{B.Sil{}, 0n}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Sil{}, 0n}, B.Sole{0n, Game.South{}, B.Sand{}, B.Starve{B.Sil{}, 0n}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}}}}}}}}}}}}}}}}}}}}}}, B.Dark{0n}}

def r4_10yyyyyyy_ok() -> M.Yes(B.check(r4_10yyyyyyy(), T.foot(), T.lamps(), r4_10yyyyyyym(), Nil{})):
  {==}

def r4_10yyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Dead{}, r4_10yyyyyyx(), r4_10yyyyyyy()}, T.foot(), T.lamps(), r4_10yyyyyym(), Nil{})):
  C.cut_ok(3n, B.Dead{}, r4_10yyyyyyx(), r4_10yyyyyyy(), T.foot(), T.lamps(), r4_10yyyyyym(), Nil{}, r4_10yyyyyyxm(), r4_10yyyyyyym(), r4_10yyyyyyxe(), r4_10yyyyyyye(), r4_10yyyyyyx_ok(), r4_10yyyyyyy_ok())

def r4_10yyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.West{}}, r4_10yyyyyx(), B.Cut{3n, B.Dead{}, r4_10yyyyyyx(), r4_10yyyyyyy()}}, T.foot(), T.lamps(), r4_10yyyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.West{}}, r4_10yyyyyx(), B.Cut{3n, B.Dead{}, r4_10yyyyyyx(), r4_10yyyyyyy()}, T.foot(), T.lamps(), r4_10yyyyym(), Nil{}, r4_10yyyyyxm(), r4_10yyyyyym(), r4_10yyyyyxe(), r4_10yyyyyye(), r4_10yyyyyx_ok(), r4_10yyyyyy_ok())

def r4_10yyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.North{}}, r4_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_10yyyyyx(), B.Cut{3n, B.Dead{}, r4_10yyyyyyx(), r4_10yyyyyyy()}}}, T.foot(), T.lamps(), r4_10yyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.North{}}, r4_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_10yyyyyx(), B.Cut{3n, B.Dead{}, r4_10yyyyyyx(), r4_10yyyyyyy()}}, T.foot(), T.lamps(), r4_10yyyym(), Nil{}, r4_10yyyyxm(), r4_10yyyyym(), r4_10yyyyxe(), r4_10yyyyye(), r4_10yyyyx_ok(), r4_10yyyyy_ok())

def r4_10yyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.East{}}, r4_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_10yyyyyx(), B.Cut{3n, B.Dead{}, r4_10yyyyyyx(), r4_10yyyyyyy()}}}}, T.foot(), T.lamps(), r4_10yyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.East{}}, r4_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_10yyyyyx(), B.Cut{3n, B.Dead{}, r4_10yyyyyyx(), r4_10yyyyyyy()}}}, T.foot(), T.lamps(), r4_10yyym(), Nil{}, r4_10yyyxm(), r4_10yyyym(), r4_10yyyxe(), r4_10yyyye(), r4_10yyyx_ok(), r4_10yyyy_ok())

def r4_10yy_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.South{}}, r4_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_10yyyyyx(), B.Cut{3n, B.Dead{}, r4_10yyyyyyx(), r4_10yyyyyyy()}}}}}, T.foot(), T.lamps(), r4_10yym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.South{}}, r4_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_10yyyyyx(), B.Cut{3n, B.Dead{}, r4_10yyyyyyx(), r4_10yyyyyyy()}}}}, T.foot(), T.lamps(), r4_10yym(), Nil{}, r4_10yyxm(), r4_10yyym(), r4_10yyxe(), r4_10yyye(), r4_10yyx_ok(), r4_10yyy_ok())

def r4_10y_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.West{}}, r4_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_10yyyyyx(), B.Cut{3n, B.Dead{}, r4_10yyyyyyx(), r4_10yyyyyyy()}}}}}}, T.foot(), T.lamps(), r4_10ym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.West{}}, r4_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_10yyyyyx(), B.Cut{3n, B.Dead{}, r4_10yyyyyyx(), r4_10yyyyyyy()}}}}}, T.foot(), T.lamps(), r4_10ym(), Nil{}, r4_10yxm(), r4_10yym(), r4_10yxe(), r4_10yye(), r4_10yx_ok(), r4_10yy_ok())

def r4_10_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.East{}}, r4_10x(), B.Cut{2n, B.Faces{Game.West{}}, r4_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_10yyyyyx(), B.Cut{3n, B.Dead{}, r4_10yyyyyyx(), r4_10yyyyyyy()}}}}}}}, T.foot(), T.lamps(), r4_10m(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.East{}}, r4_10x(), B.Cut{2n, B.Faces{Game.West{}}, r4_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_10yyyyyx(), B.Cut{3n, B.Dead{}, r4_10yyyyyyx(), r4_10yyyyyyy()}}}}}}, T.foot(), T.lamps(), r4_10m(), Nil{}, r4_10xm(), r4_10ym(), r4_10xe(), r4_10ye(), r4_10x_ok(), r4_10y_ok())

def r4_11m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11e() -> {r4_11m() == B.meld(T.a4(), T.b11()) : +List<B.Mask>}:
  {==}

def r4_11xm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11xe() -> {r4_11xm() == B.cut(r4_11m(), 2n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_11x() -> B.Tree:
  B.Lone{2n}

def r4_11x_ok() -> M.Yes(B.check(r4_11x(), T.foot(), T.lamps(), r4_11xm(), Nil{})):
  {==}

def r4_11ym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11ye() -> {r4_11ym() == B.cut(r4_11m(), 2n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yxe() -> {r4_11yxm() == B.cut(r4_11ym(), 2n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_11yx() -> B.Tree:
  B.Lone{2n}

def r4_11yx_ok() -> M.Yes(B.check(r4_11yx(), T.foot(), T.lamps(), r4_11yxm(), Nil{})):
  {==}

def r4_11yym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yye() -> {r4_11yym() == B.cut(r4_11ym(), 2n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyxe() -> {r4_11yyxm() == B.cut(r4_11yym(), 2n, B.Faces{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_11yyx() -> B.Tree:
  B.Lone{2n}

def r4_11yyx_ok() -> M.Yes(B.check(r4_11yyx(), T.foot(), T.lamps(), r4_11yyxm(), Nil{})):
  {==}

def r4_11yyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyye() -> {r4_11yyym() == B.cut(r4_11yym(), 2n, B.Faces{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyxe() -> {r4_11yyyxm() == B.cut(r4_11yyym(), 3n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_11yyyx() -> B.Tree:
  B.Lone{3n}

def r4_11yyyx_ok() -> M.Yes(B.check(r4_11yyyx(), T.foot(), T.lamps(), r4_11yyyxm(), Nil{})):
  {==}

def r4_11yyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyye() -> {r4_11yyyym() == B.cut(r4_11yyym(), 3n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.North{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyxe() -> {r4_11yyyyxm() == B.cut(r4_11yyyym(), 3n, B.Faces{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyx() -> B.Tree:
  B.Lone{3n}

def r4_11yyyyx_ok() -> M.Yes(B.check(r4_11yyyyx(), T.foot(), T.lamps(), r4_11yyyyxm(), Nil{})):
  {==}

def r4_11yyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyye() -> {r4_11yyyyym() == B.cut(r4_11yyyym(), 3n, B.Faces{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyxe() -> {r4_11yyyyyxm() == B.cut(r4_11yyyyym(), 3n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyx() -> B.Tree:
  B.Lone{3n}

def r4_11yyyyyx_ok() -> M.Yes(B.check(r4_11yyyyyx(), T.foot(), T.lamps(), r4_11yyyyyxm(), Nil{})):
  {==}

def r4_11yyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyye() -> {r4_11yyyyyym() == B.cut(r4_11yyyyym(), 3n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyxe() -> {r4_11yyyyyyxm() == B.cut(r4_11yyyyyym(), 3n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyxxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyxxe() -> {r4_11yyyyyyxxm() == B.cut(r4_11yyyyyyxm(), 1n, B.To{3n}, True{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyxx() -> B.Tree:
  B.Starve{B.Sil{}, 0n}

def r4_11yyyyyyxx_ok() -> M.Yes(B.check(r4_11yyyyyyxx(), T.foot(), T.lamps(), r4_11yyyyyyxxm(), Nil{})):
  {==}

def r4_11yyyyyyxym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyxye() -> {r4_11yyyyyyxym() == B.cut(r4_11yyyyyyxm(), 1n, B.To{3n}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyxyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyxyxe() -> {r4_11yyyyyyxyxm() == B.cut(r4_11yyyyyyxym(), 2n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyxyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r4_11yyyyyyxyx_ok() -> M.Yes(B.check(r4_11yyyyyyxyx(), T.foot(), T.lamps(), r4_11yyyyyyxyxm(), Nil{})):
  {==}

def r4_11yyyyyyxyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyxyye() -> {r4_11yyyyyyxyym() == B.cut(r4_11yyyyyyxym(), 2n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyxyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyxyyxe() -> {r4_11yyyyyyxyyxm() == B.cut(r4_11yyyyyyxyym(), 2n, B.Crosses{}, True{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyxyyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r4_11yyyyyyxyyx_ok() -> M.Yes(B.check(r4_11yyyyyyxyyx(), T.foot(), T.lamps(), r4_11yyyyyyxyyxm(), Nil{})):
  {==}

def r4_11yyyyyyxyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyxyyye() -> {r4_11yyyyyyxyyym() == B.cut(r4_11yyyyyyxyym(), 2n, B.Crosses{}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyxyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyxyyyxe() -> {r4_11yyyyyyxyyyxm() == B.cut(r4_11yyyyyyxyyym(), 2n, B.Ends{}, True{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyxyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r4_11yyyyyyxyyyx_ok() -> M.Yes(B.check(r4_11yyyyyyxyyyx(), T.foot(), T.lamps(), r4_11yyyyyyxyyyxm(), Nil{})):
  {==}

def r4_11yyyyyyxyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyxyyyye() -> {r4_11yyyyyyxyyyym() == B.cut(r4_11yyyyyyxyyym(), 2n, B.Ends{}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyxyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Tray{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyxyyyyxe() -> {r4_11yyyyyyxyyyyxm() == B.cut(r4_11yyyyyyxyyyym(), 2n, B.Packs{}, True{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyxyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r4_11yyyyyyxyyyyx_ok() -> M.Yes(B.check(r4_11yyyyyyxyyyyx(), T.foot(), T.lamps(), r4_11yyyyyyxyyyyxm(), Nil{})):
  {==}

def r4_11yyyyyyxyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyxyyyyye() -> {r4_11yyyyyyxyyyyym() == B.cut(r4_11yyyyyyxyyyym(), 2n, B.Packs{}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyxyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyxyyyyyxe() -> {r4_11yyyyyyxyyyyyxm() == B.cut(r4_11yyyyyyxyyyyym(), 2n, B.Loads{}, True{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyxyyyyyx() -> B.Tree:
  B.Lone{2n}

def r4_11yyyyyyxyyyyyx_ok() -> M.Yes(B.check(r4_11yyyyyyxyyyyyx(), T.foot(), T.lamps(), r4_11yyyyyyxyyyyyxm(), Nil{})):
  {==}

def r4_11yyyyyyxyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyxyyyyyye() -> {r4_11yyyyyyxyyyyyym() == B.cut(r4_11yyyyyyxyyyyym(), 2n, B.Loads{}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyxyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Belt{Game.East{}}, B.Arm{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyxyyyyyyxe() -> {r4_11yyyyyyxyyyyyyxm() == B.cut(r4_11yyyyyyxyyyyyym(), 2n, B.Points{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyxyyyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r4_11yyyyyyxyyyyyyx_ok() -> M.Yes(B.check(r4_11yyyyyyxyyyyyyx(), T.foot(), T.lamps(), r4_11yyyyyyxyyyyyyxm(), Nil{})):
  {==}

def r4_11yyyyyyxyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyxyyyyyyye() -> {r4_11yyyyyyxyyyyyyym() == B.cut(r4_11yyyyyyxyyyyyym(), 2n, B.Points{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyxyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Belt{Game.North{}}, B.Arm{Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyxyyyyyyyxe() -> {r4_11yyyyyyxyyyyyyyxm() == B.cut(r4_11yyyyyyxyyyyyyym(), 2n, B.Points{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyxyyyyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r4_11yyyyyyxyyyyyyyx_ok() -> M.Yes(B.check(r4_11yyyyyyxyyyyyyyx(), T.foot(), T.lamps(), r4_11yyyyyyxyyyyyyyxm(), Nil{})):
  {==}

def r4_11yyyyyyxyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyxyyyyyyyye() -> {r4_11yyyyyyxyyyyyyyym() == B.cut(r4_11yyyyyyxyyyyyyym(), 2n, B.Points{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyxyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Belt{Game.West{}}, B.Arm{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyxyyyyyyyyxe() -> {r4_11yyyyyyxyyyyyyyyxm() == B.cut(r4_11yyyyyyxyyyyyyyym(), 2n, B.Points{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyxyyyyyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r4_11yyyyyyxyyyyyyyyx_ok() -> M.Yes(B.check(r4_11yyyyyyxyyyyyyyyx(), T.foot(), T.lamps(), r4_11yyyyyyxyyyyyyyyxm(), Nil{})):
  {==}

def r4_11yyyyyyxyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyxyyyyyyyyye() -> {r4_11yyyyyyxyyyyyyyyym() == B.cut(r4_11yyyyyyxyyyyyyyym(), 2n, B.Points{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyxyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyxyyyyyyyyyxe() -> {r4_11yyyyyyxyyyyyyyyyxm() == B.cut(r4_11yyyyyyxyyyyyyyyym(), 2n, B.Passes{B.Sil{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyxyyyyyyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r4_11yyyyyyxyyyyyyyyyx_ok() -> M.Yes(B.check(r4_11yyyyyyxyyyyyyyyyx(), T.foot(), T.lamps(), r4_11yyyyyyxyyyyyyyyyxm(), Nil{})):
  {==}

def r4_11yyyyyyxyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyxyyyyyyyyyye() -> {r4_11yyyyyyxyyyyyyyyyym() == B.cut(r4_11yyyyyyxyyyyyyyyym(), 2n, B.Passes{B.Sil{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyxyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{2n, Game.North{}}, B.Link{3n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyxyyyyyyyyyyxe() -> {r4_11yyyyyyxyyyyyyyyyyxm() == B.cut(r4_11yyyyyyxyyyyyyyyyym(), 2n, B.Aims{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyxyyyyyyyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r4_11yyyyyyxyyyyyyyyyyx_ok() -> M.Yes(B.check(r4_11yyyyyyxyyyyyyyyyyx(), T.foot(), T.lamps(), r4_11yyyyyyxyyyyyyyyyyxm(), Nil{})):
  {==}

def r4_11yyyyyyxyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyxyyyyyyyyyyye() -> {r4_11yyyyyyxyyyyyyyyyyym() == B.cut(r4_11yyyyyyxyyyyyyyyyym(), 2n, B.Aims{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyxyyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyxyyyyyyyyyyyxe() -> {r4_11yyyyyyxyyyyyyyyyyyxm() == B.cut(r4_11yyyyyyxyyyyyyyyyyym(), 2n, B.Aims{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyxyyyyyyyyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r4_11yyyyyyxyyyyyyyyyyyx_ok() -> M.Yes(B.check(r4_11yyyyyyxyyyyyyyyyyyx(), T.foot(), T.lamps(), r4_11yyyyyyxyyyyyyyyyyyxm(), Nil{})):
  {==}

def r4_11yyyyyyxyyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.South{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyxyyyyyyyyyyyye() -> {r4_11yyyyyyxyyyyyyyyyyyym() == B.cut(r4_11yyyyyyxyyyyyyyyyyym(), 2n, B.Aims{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyxyyyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{2n, Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyxyyyyyyyyyyyyxe() -> {r4_11yyyyyyxyyyyyyyyyyyyxm() == B.cut(r4_11yyyyyyxyyyyyyyyyyyym(), 2n, B.Aims{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyxyyyyyyyyyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r4_11yyyyyyxyyyyyyyyyyyyx_ok() -> M.Yes(B.check(r4_11yyyyyyxyyyyyyyyyyyyx(), T.foot(), T.lamps(), r4_11yyyyyyxyyyyyyyyyyyyxm(), Nil{})):
  {==}

def r4_11yyyyyyxyyyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyxyyyyyyyyyyyyye() -> {r4_11yyyyyyxyyyyyyyyyyyyym() == B.cut(r4_11yyyyyyxyyyyyyyyyyyym(), 2n, B.Aims{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyxyyyyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{2n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyxyyyyyyyyyyyyyxe() -> {r4_11yyyyyyxyyyyyyyyyyyyyxm() == B.cut(r4_11yyyyyyxyyyyyyyyyyyyym(), 2n, B.To{2n}, True{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyxyyyyyyyyyyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r4_11yyyyyyxyyyyyyyyyyyyyx_ok() -> M.Yes(B.check(r4_11yyyyyyxyyyyyyyyyyyyyx(), T.foot(), T.lamps(), r4_11yyyyyyxyyyyyyyyyyyyyxm(), Nil{})):
  {==}

def r4_11yyyyyyxyyyyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyxyyyyyyyyyyyyyye() -> {r4_11yyyyyyxyyyyyyyyyyyyyym() == B.cut(r4_11yyyyyyxyyyyyyyyyyyyym(), 2n, B.To{2n}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyxyyyyyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyxyyyyyyyyyyyyyyxe() -> {r4_11yyyyyyxyyyyyyyyyyyyyyxm() == B.sole(r4_11yyyyyyxyyyyyyyyyyyyyym(), 3n, Game.North{}, B.Coal{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyxyyyyyyyyyyyyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r4_11yyyyyyxyyyyyyyyyyyyyyx_ok() -> M.Yes(B.check(r4_11yyyyyyxyyyyyyyyyyyyyyx(), T.foot(), T.lamps(), r4_11yyyyyyxyyyyyyyyyyyyyyxm(), Nil{})):
  {==}

def r4_11yyyyyyxyyyyyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyxyyyyyyyyyyyyyyye() -> {r4_11yyyyyyxyyyyyyyyyyyyyyym() == B.gap(r4_11yyyyyyxyyyyyyyyyyyyyym(), 3n, Game.North{}, B.Of{B.Coal{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyxyyyyyyyyyyyyyyy() -> B.Tree:
  B.Sole{3n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Sole{0n, Game.South{}, B.Sand{}, B.Cut{4n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Links{}, B.Cut{4n, B.To{0n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Cut{5n, B.Unls{}, B.Sole{1n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Sand{}, 2n}, B.Cut{2n, B.Overs{}, B.Starve{B.Sand{}, 2n}, B.Cut{2n, B.Gates{}, B.Starve{B.Sand{}, 2n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 2n}}}}}}, B.Leak{B.Sand{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}, B.Cut{4n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{4n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{4n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{4n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Cut{4n, B.Links{}, B.Cut{4n, B.To{0n}, B.Gap{2n, Game.South{}, B.Outs{}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Sole{1n, Game.North{}, B.Sand{}, B.Cut{2n, B.Frees{}, B.Tap{2n}, B.Cut{2n, B.Lets{B.Coal{}}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Lets{B.Sand{}}, B.Starve{B.Sil{}, 1n}, B.Cut{5n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Sil{}, 2n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}}}}}}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}, B.Cut{2n, B.Hubs{}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Overs{}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Gates{}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Unls{}, B.Starve{B.Sil{}, 1n}, B.Cut{2n, B.Links{}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 2n}, B.Starve{B.Sil{}, 2n}}, B.Starve{B.Sil{}, 1n}}}}}}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Sand{}, 0n}}}}}}}}

def r4_11yyyyyyxyyyyyyyyyyyyyyy_ok() -> M.Yes(B.check(r4_11yyyyyyxyyyyyyyyyyyyyyy(), T.foot(), T.lamps(), r4_11yyyyyyxyyyyyyyyyyyyyyym(), Nil{})):
  {==}

def r4_11yyyyyyxyyyyyyyyyyyyyy_ok() -> M.Yes(B.check(B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}, T.foot(), T.lamps(), r4_11yyyyyyxyyyyyyyyyyyyyym(), Nil{})):
  C.sole_ok(3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy(), T.foot(), T.lamps(), r4_11yyyyyyxyyyyyyyyyyyyyym(), Nil{}, r4_11yyyyyyxyyyyyyyyyyyyyyxm(), r4_11yyyyyyxyyyyyyyyyyyyyyym(), {==}, r4_11yyyyyyxyyyyyyyyyyyyyyxe(), r4_11yyyyyyxyyyyyyyyyyyyyyye(), r4_11yyyyyyxyyyyyyyyyyyyyyx_ok(), r4_11yyyyyyxyyyyyyyyyyyyyyy_ok())

def r4_11yyyyyyxyyyyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}, T.foot(), T.lamps(), r4_11yyyyyyxyyyyyyyyyyyyym(), Nil{})):
  C.cut_ok(2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}, T.foot(), T.lamps(), r4_11yyyyyyxyyyyyyyyyyyyym(), Nil{}, r4_11yyyyyyxyyyyyyyyyyyyyxm(), r4_11yyyyyyxyyyyyyyyyyyyyym(), r4_11yyyyyyxyyyyyyyyyyyyyxe(), r4_11yyyyyyxyyyyyyyyyyyyyye(), r4_11yyyyyyxyyyyyyyyyyyyyx_ok(), r4_11yyyyyyxyyyyyyyyyyyyyy_ok())

def r4_11yyyyyyxyyyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}, T.foot(), T.lamps(), r4_11yyyyyyxyyyyyyyyyyyym(), Nil{})):
  C.cut_ok(2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}, T.foot(), T.lamps(), r4_11yyyyyyxyyyyyyyyyyyym(), Nil{}, r4_11yyyyyyxyyyyyyyyyyyyxm(), r4_11yyyyyyxyyyyyyyyyyyyym(), r4_11yyyyyyxyyyyyyyyyyyyxe(), r4_11yyyyyyxyyyyyyyyyyyyye(), r4_11yyyyyyxyyyyyyyyyyyyx_ok(), r4_11yyyyyyxyyyyyyyyyyyyy_ok())

def r4_11yyyyyyxyyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}, T.foot(), T.lamps(), r4_11yyyyyyxyyyyyyyyyyym(), Nil{})):
  C.cut_ok(2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}, T.foot(), T.lamps(), r4_11yyyyyyxyyyyyyyyyyym(), Nil{}, r4_11yyyyyyxyyyyyyyyyyyxm(), r4_11yyyyyyxyyyyyyyyyyyym(), r4_11yyyyyyxyyyyyyyyyyyxe(), r4_11yyyyyyxyyyyyyyyyyyye(), r4_11yyyyyyxyyyyyyyyyyyx_ok(), r4_11yyyyyyxyyyyyyyyyyyy_ok())

def r4_11yyyyyyxyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}, T.foot(), T.lamps(), r4_11yyyyyyxyyyyyyyyyym(), Nil{})):
  C.cut_ok(2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}, T.foot(), T.lamps(), r4_11yyyyyyxyyyyyyyyyym(), Nil{}, r4_11yyyyyyxyyyyyyyyyyxm(), r4_11yyyyyyxyyyyyyyyyyym(), r4_11yyyyyyxyyyyyyyyyyxe(), r4_11yyyyyyxyyyyyyyyyyye(), r4_11yyyyyyxyyyyyyyyyyx_ok(), r4_11yyyyyyxyyyyyyyyyyy_ok())

def r4_11yyyyyyxyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}, T.foot(), T.lamps(), r4_11yyyyyyxyyyyyyyyym(), Nil{})):
  C.cut_ok(2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}, T.foot(), T.lamps(), r4_11yyyyyyxyyyyyyyyym(), Nil{}, r4_11yyyyyyxyyyyyyyyyxm(), r4_11yyyyyyxyyyyyyyyyym(), r4_11yyyyyyxyyyyyyyyyxe(), r4_11yyyyyyxyyyyyyyyyye(), r4_11yyyyyyxyyyyyyyyyx_ok(), r4_11yyyyyyxyyyyyyyyyy_ok())

def r4_11yyyyyyxyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Points{Game.West{}}, r4_11yyyyyyxyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}}, T.foot(), T.lamps(), r4_11yyyyyyxyyyyyyyym(), Nil{})):
  C.cut_ok(2n, B.Points{Game.West{}}, r4_11yyyyyyxyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}, T.foot(), T.lamps(), r4_11yyyyyyxyyyyyyyym(), Nil{}, r4_11yyyyyyxyyyyyyyyxm(), r4_11yyyyyyxyyyyyyyyym(), r4_11yyyyyyxyyyyyyyyxe(), r4_11yyyyyyxyyyyyyyyye(), r4_11yyyyyyxyyyyyyyyx_ok(), r4_11yyyyyyxyyyyyyyyy_ok())

def r4_11yyyyyyxyyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Points{Game.North{}}, r4_11yyyyyyxyyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yyyyyyxyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}, T.foot(), T.lamps(), r4_11yyyyyyxyyyyyyym(), Nil{})):
  C.cut_ok(2n, B.Points{Game.North{}}, r4_11yyyyyyxyyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yyyyyyxyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}}, T.foot(), T.lamps(), r4_11yyyyyyxyyyyyyym(), Nil{}, r4_11yyyyyyxyyyyyyyxm(), r4_11yyyyyyxyyyyyyyym(), r4_11yyyyyyxyyyyyyyxe(), r4_11yyyyyyxyyyyyyyye(), r4_11yyyyyyxyyyyyyyx_ok(), r4_11yyyyyyxyyyyyyyy_ok())

def r4_11yyyyyyxyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Points{Game.East{}}, r4_11yyyyyyxyyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yyyyyyxyyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yyyyyyxyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}, T.foot(), T.lamps(), r4_11yyyyyyxyyyyyym(), Nil{})):
  C.cut_ok(2n, B.Points{Game.East{}}, r4_11yyyyyyxyyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yyyyyyxyyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yyyyyyxyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}, T.foot(), T.lamps(), r4_11yyyyyyxyyyyyym(), Nil{}, r4_11yyyyyyxyyyyyyxm(), r4_11yyyyyyxyyyyyyym(), r4_11yyyyyyxyyyyyyxe(), r4_11yyyyyyxyyyyyyye(), r4_11yyyyyyxyyyyyyx_ok(), r4_11yyyyyyxyyyyyyy_ok())

def r4_11yyyyyyxyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Loads{}, r4_11yyyyyyxyyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r4_11yyyyyyxyyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yyyyyyxyyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yyyyyyxyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}, T.foot(), T.lamps(), r4_11yyyyyyxyyyyym(), Nil{})):
  C.cut_ok(2n, B.Loads{}, r4_11yyyyyyxyyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r4_11yyyyyyxyyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yyyyyyxyyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yyyyyyxyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}, T.foot(), T.lamps(), r4_11yyyyyyxyyyyym(), Nil{}, r4_11yyyyyyxyyyyyxm(), r4_11yyyyyyxyyyyyym(), r4_11yyyyyyxyyyyyxe(), r4_11yyyyyyxyyyyyye(), r4_11yyyyyyxyyyyyx_ok(), r4_11yyyyyyxyyyyyy_ok())

def r4_11yyyyyyxyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Packs{}, r4_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r4_11yyyyyyxyyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r4_11yyyyyyxyyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yyyyyyxyyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yyyyyyxyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}, T.foot(), T.lamps(), r4_11yyyyyyxyyyym(), Nil{})):
  C.cut_ok(2n, B.Packs{}, r4_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r4_11yyyyyyxyyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r4_11yyyyyyxyyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yyyyyyxyyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yyyyyyxyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}, T.foot(), T.lamps(), r4_11yyyyyyxyyyym(), Nil{}, r4_11yyyyyyxyyyyxm(), r4_11yyyyyyxyyyyym(), r4_11yyyyyyxyyyyxe(), r4_11yyyyyyxyyyyye(), r4_11yyyyyyxyyyyx_ok(), r4_11yyyyyyxyyyyy_ok())

def r4_11yyyyyyxyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Ends{}, r4_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r4_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r4_11yyyyyyxyyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r4_11yyyyyyxyyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yyyyyyxyyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yyyyyyxyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}, T.foot(), T.lamps(), r4_11yyyyyyxyyym(), Nil{})):
  C.cut_ok(2n, B.Ends{}, r4_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r4_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r4_11yyyyyyxyyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r4_11yyyyyyxyyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yyyyyyxyyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yyyyyyxyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}, T.foot(), T.lamps(), r4_11yyyyyyxyyym(), Nil{}, r4_11yyyyyyxyyyxm(), r4_11yyyyyyxyyyym(), r4_11yyyyyyxyyyxe(), r4_11yyyyyyxyyyye(), r4_11yyyyyyxyyyx_ok(), r4_11yyyyyyxyyyy_ok())

def r4_11yyyyyyxyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Crosses{}, r4_11yyyyyyxyyx(), B.Cut{2n, B.Ends{}, r4_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r4_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r4_11yyyyyyxyyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r4_11yyyyyyxyyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yyyyyyxyyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yyyyyyxyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}, T.foot(), T.lamps(), r4_11yyyyyyxyym(), Nil{})):
  C.cut_ok(2n, B.Crosses{}, r4_11yyyyyyxyyx(), B.Cut{2n, B.Ends{}, r4_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r4_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r4_11yyyyyyxyyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r4_11yyyyyyxyyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yyyyyyxyyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yyyyyyxyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}, T.foot(), T.lamps(), r4_11yyyyyyxyym(), Nil{}, r4_11yyyyyyxyyxm(), r4_11yyyyyyxyyym(), r4_11yyyyyyxyyxe(), r4_11yyyyyyxyyye(), r4_11yyyyyyxyyx_ok(), r4_11yyyyyyxyyy_ok())

def r4_11yyyyyyxy_ok() -> M.Yes(B.check(B.Cut{2n, B.Dead{}, r4_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r4_11yyyyyyxyyx(), B.Cut{2n, B.Ends{}, r4_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r4_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r4_11yyyyyyxyyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r4_11yyyyyyxyyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yyyyyyxyyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yyyyyyxyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}, T.foot(), T.lamps(), r4_11yyyyyyxym(), Nil{})):
  C.cut_ok(2n, B.Dead{}, r4_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r4_11yyyyyyxyyx(), B.Cut{2n, B.Ends{}, r4_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r4_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r4_11yyyyyyxyyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r4_11yyyyyyxyyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yyyyyyxyyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yyyyyyxyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}, T.foot(), T.lamps(), r4_11yyyyyyxym(), Nil{}, r4_11yyyyyyxyxm(), r4_11yyyyyyxyym(), r4_11yyyyyyxyxe(), r4_11yyyyyyxyye(), r4_11yyyyyyxyx_ok(), r4_11yyyyyyxyy_ok())

def r4_11yyyyyyx_ok() -> M.Yes(B.check(B.Cut{1n, B.To{3n}, r4_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r4_11yyyyyyxyyx(), B.Cut{2n, B.Ends{}, r4_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r4_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r4_11yyyyyyxyyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r4_11yyyyyyxyyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yyyyyyxyyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yyyyyyxyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, T.foot(), T.lamps(), r4_11yyyyyyxm(), Nil{})):
  C.cut_ok(1n, B.To{3n}, r4_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r4_11yyyyyyxyyx(), B.Cut{2n, B.Ends{}, r4_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r4_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r4_11yyyyyyxyyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r4_11yyyyyyxyyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yyyyyyxyyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yyyyyyxyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}, T.foot(), T.lamps(), r4_11yyyyyyxm(), Nil{}, r4_11yyyyyyxxm(), r4_11yyyyyyxym(), r4_11yyyyyyxxe(), r4_11yyyyyyxye(), r4_11yyyyyyxx_ok(), r4_11yyyyyyxy_ok())

def r4_11yyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyye() -> {r4_11yyyyyyym() == B.cut(r4_11yyyyyym(), 3n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyyxe() -> {r4_11yyyyyyyxm() == B.cut(r4_11yyyyyyym(), 2n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyyxxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyyxxe() -> {r4_11yyyyyyyxxm() == B.sole(r4_11yyyyyyyxm(), 2n, Game.South{}, B.Coal{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyyxx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r4_11yyyyyyyxx_ok() -> M.Yes(B.check(r4_11yyyyyyyxx(), T.foot(), T.lamps(), r4_11yyyyyyyxxm(), Nil{})):
  {==}

def r4_11yyyyyyyxym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyyxye() -> {r4_11yyyyyyyxym() == B.gap(r4_11yyyyyyyxm(), 2n, Game.South{}, B.Of{B.Coal{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyyxyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyyxyxe() -> {r4_11yyyyyyyxyxm() == B.sole(r4_11yyyyyyyxym(), 2n, Game.South{}, B.Sand{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyyxyx() -> B.Tree:
  B.Starve{B.Sand{}, 0n}

def r4_11yyyyyyyxyx_ok() -> M.Yes(B.check(r4_11yyyyyyyxyx(), T.foot(), T.lamps(), r4_11yyyyyyyxyxm(), Nil{})):
  {==}

def r4_11yyyyyyyxyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyyxyye() -> {r4_11yyyyyyyxyym() == B.gap(r4_11yyyyyyyxym(), 2n, Game.South{}, B.Of{B.Sand{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyyxyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Cross{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyyxyyxe() -> {r4_11yyyyyyyxyyxm() == B.cut(r4_11yyyyyyyxyym(), 3n, B.Crosses{}, True{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyyxyyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r4_11yyyyyyyxyyx_ok() -> M.Yes(B.check(r4_11yyyyyyyxyyx(), T.foot(), T.lamps(), r4_11yyyyyyyxyyxm(), Nil{})):
  {==}

def r4_11yyyyyyyxyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyyxyyye() -> {r4_11yyyyyyyxyyym() == B.cut(r4_11yyyyyyyxyym(), 3n, B.Crosses{}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyyxyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyyxyyyxe() -> {r4_11yyyyyyyxyyyxm() == B.cut(r4_11yyyyyyyxyyym(), 3n, B.Ends{}, True{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyyxyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r4_11yyyyyyyxyyyx_ok() -> M.Yes(B.check(r4_11yyyyyyyxyyyx(), T.foot(), T.lamps(), r4_11yyyyyyyxyyyxm(), Nil{})):
  {==}

def r4_11yyyyyyyxyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyyxyyyye() -> {r4_11yyyyyyyxyyyym() == B.cut(r4_11yyyyyyyxyyym(), 3n, B.Ends{}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyyxyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Tray{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyyxyyyyxe() -> {r4_11yyyyyyyxyyyyxm() == B.cut(r4_11yyyyyyyxyyyym(), 3n, B.Packs{}, True{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyyxyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r4_11yyyyyyyxyyyyx_ok() -> M.Yes(B.check(r4_11yyyyyyyxyyyyx(), T.foot(), T.lamps(), r4_11yyyyyyyxyyyyxm(), Nil{})):
  {==}

def r4_11yyyyyyyxyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyyxyyyyye() -> {r4_11yyyyyyyxyyyyym() == B.cut(r4_11yyyyyyyxyyyym(), 3n, B.Packs{}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyyxyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Load{Game.South{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyyxyyyyyxe() -> {r4_11yyyyyyyxyyyyyxm() == B.cut(r4_11yyyyyyyxyyyyym(), 3n, B.Loads{}, True{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyyxyyyyyx() -> B.Tree:
  B.Lone{3n}

def r4_11yyyyyyyxyyyyyx_ok() -> M.Yes(B.check(r4_11yyyyyyyxyyyyyx(), T.foot(), T.lamps(), r4_11yyyyyyyxyyyyyxm(), Nil{})):
  {==}

def r4_11yyyyyyyxyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyyxyyyyyye() -> {r4_11yyyyyyyxyyyyyym() == B.cut(r4_11yyyyyyyxyyyyym(), 3n, B.Loads{}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyyxyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Belt{Game.East{}}, B.Arm{Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyyxyyyyyyxe() -> {r4_11yyyyyyyxyyyyyyxm() == B.cut(r4_11yyyyyyyxyyyyyym(), 3n, B.Points{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyyxyyyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r4_11yyyyyyyxyyyyyyx_ok() -> M.Yes(B.check(r4_11yyyyyyyxyyyyyyx(), T.foot(), T.lamps(), r4_11yyyyyyyxyyyyyyxm(), Nil{})):
  {==}

def r4_11yyyyyyyxyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyyxyyyyyyye() -> {r4_11yyyyyyyxyyyyyyym() == B.cut(r4_11yyyyyyyxyyyyyym(), 3n, B.Points{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyyxyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Belt{Game.West{}}, B.Arm{Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyyxyyyyyyyxe() -> {r4_11yyyyyyyxyyyyyyyxm() == B.cut(r4_11yyyyyyyxyyyyyyym(), 3n, B.Points{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyyxyyyyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r4_11yyyyyyyxyyyyyyyx_ok() -> M.Yes(B.check(r4_11yyyyyyyxyyyyyyyx(), T.foot(), T.lamps(), r4_11yyyyyyyxyyyyyyyxm(), Nil{})):
  {==}

def r4_11yyyyyyyxyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyyxyyyyyyyye() -> {r4_11yyyyyyyxyyyyyyyym() == B.cut(r4_11yyyyyyyxyyyyyyym(), 3n, B.Points{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyyxyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Belt{Game.South{}}, B.Arm{Game.South{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyyxyyyyyyyyxe() -> {r4_11yyyyyyyxyyyyyyyyxm() == B.cut(r4_11yyyyyyyxyyyyyyyym(), 3n, B.Points{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyyxyyyyyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r4_11yyyyyyyxyyyyyyyyx_ok() -> M.Yes(B.check(r4_11yyyyyyyxyyyyyyyyx(), T.foot(), T.lamps(), r4_11yyyyyyyxyyyyyyyyxm(), Nil{})):
  {==}

def r4_11yyyyyyyxyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyyxyyyyyyyyye() -> {r4_11yyyyyyyxyyyyyyyyym() == B.cut(r4_11yyyyyyyxyyyyyyyym(), 3n, B.Points{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyyxyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyyxyyyyyyyyyxe() -> {r4_11yyyyyyyxyyyyyyyyyxm() == B.cut(r4_11yyyyyyyxyyyyyyyyym(), 3n, B.Passes{B.Sil{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyyxyyyyyyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r4_11yyyyyyyxyyyyyyyyyx_ok() -> M.Yes(B.check(r4_11yyyyyyyxyyyyyyyyyx(), T.foot(), T.lamps(), r4_11yyyyyyyxyyyyyyyyyxm(), Nil{})):
  {==}

def r4_11yyyyyyyxyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyyxyyyyyyyyyye() -> {r4_11yyyyyyyxyyyyyyyyyym() == B.cut(r4_11yyyyyyyxyyyyyyyyym(), 3n, B.Passes{B.Sil{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyyxyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.North{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyyxyyyyyyyyyyxe() -> {r4_11yyyyyyyxyyyyyyyyyyxm() == B.cut(r4_11yyyyyyyxyyyyyyyyyym(), 3n, B.Aims{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyyxyyyyyyyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r4_11yyyyyyyxyyyyyyyyyyx_ok() -> M.Yes(B.check(r4_11yyyyyyyxyyyyyyyyyyx(), T.foot(), T.lamps(), r4_11yyyyyyyxyyyyyyyyyyxm(), Nil{})):
  {==}

def r4_11yyyyyyyxyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyyxyyyyyyyyyyye() -> {r4_11yyyyyyyxyyyyyyyyyyym() == B.cut(r4_11yyyyyyyxyyyyyyyyyym(), 3n, B.Aims{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyyxyyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyyxyyyyyyyyyyyxe() -> {r4_11yyyyyyyxyyyyyyyyyyyxm() == B.cut(r4_11yyyyyyyxyyyyyyyyyyym(), 3n, B.Aims{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyyxyyyyyyyyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r4_11yyyyyyyxyyyyyyyyyyyx_ok() -> M.Yes(B.check(r4_11yyyyyyyxyyyyyyyyyyyx(), T.foot(), T.lamps(), r4_11yyyyyyyxyyyyyyyyyyyxm(), Nil{})):
  {==}

def r4_11yyyyyyyxyyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyyxyyyyyyyyyyyye() -> {r4_11yyyyyyyxyyyyyyyyyyyym() == B.cut(r4_11yyyyyyyxyyyyyyyyyyym(), 3n, B.Aims{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyyxyyyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Link{2n, Game.South{}}, B.Link{3n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyyxyyyyyyyyyyyyxe() -> {r4_11yyyyyyyxyyyyyyyyyyyyxm() == B.cut(r4_11yyyyyyyxyyyyyyyyyyyym(), 3n, B.Aims{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyyxyyyyyyyyyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r4_11yyyyyyyxyyyyyyyyyyyyx_ok() -> M.Yes(B.check(r4_11yyyyyyyxyyyyyyyyyyyyx(), T.foot(), T.lamps(), r4_11yyyyyyyxyyyyyyyyyyyyxm(), Nil{})):
  {==}

def r4_11yyyyyyyxyyyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyyxyyyyyyyyyyyyye() -> {r4_11yyyyyyyxyyyyyyyyyyyyym() == B.cut(r4_11yyyyyyyxyyyyyyyyyyyym(), 3n, B.Aims{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyyxyyyyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyyxyyyyyyyyyyyyyxe() -> {r4_11yyyyyyyxyyyyyyyyyyyyyxm() == B.cut(r4_11yyyyyyyxyyyyyyyyyyyyym(), 3n, B.To{3n}, True{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyyxyyyyyyyyyyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 1n}

def r4_11yyyyyyyxyyyyyyyyyyyyyx_ok() -> M.Yes(B.check(r4_11yyyyyyyxyyyyyyyyyyyyyx(), T.foot(), T.lamps(), r4_11yyyyyyyxyyyyyyyyyyyyyxm(), Nil{})):
  {==}

def r4_11yyyyyyyxyyyyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyyxyyyyyyyyyyyyyye() -> {r4_11yyyyyyyxyyyyyyyyyyyyyym() == B.cut(r4_11yyyyyyyxyyyyyyyyyyyyym(), 3n, B.To{3n}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyyxyyyyyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyyxyyyyyyyyyyyyyyxe() -> {r4_11yyyyyyyxyyyyyyyyyyyyyyxm() == B.sole(r4_11yyyyyyyxyyyyyyyyyyyyyym(), 0n, Game.South{}, B.Sand{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyyxyyyyyyyyyyyyyyx() -> B.Tree:
  B.Cut{4n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Links{}, B.Cut{4n, B.To{0n}, B.Gap{3n, Game.North{}, B.Outs{}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Cut{3n, B.Frees{}, B.Tap{3n}, B.Cut{3n, B.Lets{B.Coal{}}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Lets{B.Sand{}}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Links{}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Sil{}, 2n}}, B.Cut{1n, B.To{3n}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}}}}}}}}, B.Starve{B.Coal{}, 0n}}}, B.Cut{3n, B.Hubs{}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Overs{}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Gates{}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Unls{}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Links{}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Sil{}, 2n}}, B.Starve{B.Sil{}, 1n}}}}}}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}

def r4_11yyyyyyyxyyyyyyyyyyyyyyx_ok() -> M.Yes(B.check(r4_11yyyyyyyxyyyyyyyyyyyyyyx(), T.foot(), T.lamps(), r4_11yyyyyyyxyyyyyyyyyyyyyyxm(), Nil{})):
  {==}

def r4_11yyyyyyyxyyyyyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyyxyyyyyyyyyyyyyyye() -> {r4_11yyyyyyyxyyyyyyyyyyyyyyym() == B.gap(r4_11yyyyyyyxyyyyyyyyyyyyyym(), 0n, Game.South{}, B.Of{B.Sand{}}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyyxyyyyyyyyyyyyyyy() -> B.Tree:
  B.Cut{4n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{4n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{4n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{4n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Cut{4n, B.Links{}, B.Cut{4n, B.To{0n}, B.Cut{3n, B.Lets{B.Sil{}}, B.Cut{1n, B.To{3n}, B.Starve{B.Sand{}, 0n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Sole{1n, Game.North{}, B.Sand{}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Lets{B.Coal{}}, B.Tap{3n}, B.Cut{5n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}}}}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}, B.Cut{3n, B.Unls{}, B.Starve{B.Sil{}, 1n}, B.Sole{3n, Game.North{}, B.Sand{}, B.Cut{3n, B.Hubs{}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Overs{}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Gates{}, B.Starve{B.Sil{}, 1n}, B.Cut{3n, B.Links{}, B.Cut{5n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Sil{}, 2n}}, B.Starve{B.Sand{}, 0n}}}}}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Sole{1n, Game.North{}, B.Sand{}, B.Cut{3n, B.Links{}, B.Cut{5n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Sil{}, 2n}}, B.Cut{1n, B.To{3n}, B.Starve{B.Sand{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 1n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Sil{}, 1n}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Cut{5n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}}}, B.Starve{B.Coal{}, 0n}}}}}}}, B.Starve{B.Sand{}, 0n}}}}}}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Sand{}, 0n}}}}}}

def r4_11yyyyyyyxyyyyyyyyyyyyyyy_ok() -> M.Yes(B.check(r4_11yyyyyyyxyyyyyyyyyyyyyyy(), T.foot(), T.lamps(), r4_11yyyyyyyxyyyyyyyyyyyyyyym(), Nil{})):
  {==}

def r4_11yyyyyyyxyyyyyyyyyyyyyy_ok() -> M.Yes(B.check(B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}, T.foot(), T.lamps(), r4_11yyyyyyyxyyyyyyyyyyyyyym(), Nil{})):
  C.sole_ok(0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy(), T.foot(), T.lamps(), r4_11yyyyyyyxyyyyyyyyyyyyyym(), Nil{}, r4_11yyyyyyyxyyyyyyyyyyyyyyxm(), r4_11yyyyyyyxyyyyyyyyyyyyyyym(), {==}, r4_11yyyyyyyxyyyyyyyyyyyyyyxe(), r4_11yyyyyyyxyyyyyyyyyyyyyyye(), r4_11yyyyyyyxyyyyyyyyyyyyyyx_ok(), r4_11yyyyyyyxyyyyyyyyyyyyyyy_ok())

def r4_11yyyyyyyxyyyyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}, T.foot(), T.lamps(), r4_11yyyyyyyxyyyyyyyyyyyyym(), Nil{})):
  C.cut_ok(3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}, T.foot(), T.lamps(), r4_11yyyyyyyxyyyyyyyyyyyyym(), Nil{}, r4_11yyyyyyyxyyyyyyyyyyyyyxm(), r4_11yyyyyyyxyyyyyyyyyyyyyym(), r4_11yyyyyyyxyyyyyyyyyyyyyxe(), r4_11yyyyyyyxyyyyyyyyyyyyyye(), r4_11yyyyyyyxyyyyyyyyyyyyyx_ok(), r4_11yyyyyyyxyyyyyyyyyyyyyy_ok())

def r4_11yyyyyyyxyyyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}, T.foot(), T.lamps(), r4_11yyyyyyyxyyyyyyyyyyyym(), Nil{})):
  C.cut_ok(3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}, T.foot(), T.lamps(), r4_11yyyyyyyxyyyyyyyyyyyym(), Nil{}, r4_11yyyyyyyxyyyyyyyyyyyyxm(), r4_11yyyyyyyxyyyyyyyyyyyyym(), r4_11yyyyyyyxyyyyyyyyyyyyxe(), r4_11yyyyyyyxyyyyyyyyyyyyye(), r4_11yyyyyyyxyyyyyyyyyyyyx_ok(), r4_11yyyyyyyxyyyyyyyyyyyyy_ok())

def r4_11yyyyyyyxyyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}, T.foot(), T.lamps(), r4_11yyyyyyyxyyyyyyyyyyym(), Nil{})):
  C.cut_ok(3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}, T.foot(), T.lamps(), r4_11yyyyyyyxyyyyyyyyyyym(), Nil{}, r4_11yyyyyyyxyyyyyyyyyyyxm(), r4_11yyyyyyyxyyyyyyyyyyyym(), r4_11yyyyyyyxyyyyyyyyyyyxe(), r4_11yyyyyyyxyyyyyyyyyyyye(), r4_11yyyyyyyxyyyyyyyyyyyx_ok(), r4_11yyyyyyyxyyyyyyyyyyyy_ok())

def r4_11yyyyyyyxyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}, T.foot(), T.lamps(), r4_11yyyyyyyxyyyyyyyyyym(), Nil{})):
  C.cut_ok(3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}, T.foot(), T.lamps(), r4_11yyyyyyyxyyyyyyyyyym(), Nil{}, r4_11yyyyyyyxyyyyyyyyyyxm(), r4_11yyyyyyyxyyyyyyyyyyym(), r4_11yyyyyyyxyyyyyyyyyyxe(), r4_11yyyyyyyxyyyyyyyyyyye(), r4_11yyyyyyyxyyyyyyyyyyx_ok(), r4_11yyyyyyyxyyyyyyyyyyy_ok())

def r4_11yyyyyyyxyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}, T.foot(), T.lamps(), r4_11yyyyyyyxyyyyyyyyym(), Nil{})):
  C.cut_ok(3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}, T.foot(), T.lamps(), r4_11yyyyyyyxyyyyyyyyym(), Nil{}, r4_11yyyyyyyxyyyyyyyyyxm(), r4_11yyyyyyyxyyyyyyyyyym(), r4_11yyyyyyyxyyyyyyyyyxe(), r4_11yyyyyyyxyyyyyyyyyye(), r4_11yyyyyyyxyyyyyyyyyx_ok(), r4_11yyyyyyyxyyyyyyyyyy_ok())

def r4_11yyyyyyyxyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}, T.foot(), T.lamps(), r4_11yyyyyyyxyyyyyyyym(), Nil{})):
  C.cut_ok(3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}, T.foot(), T.lamps(), r4_11yyyyyyyxyyyyyyyym(), Nil{}, r4_11yyyyyyyxyyyyyyyyxm(), r4_11yyyyyyyxyyyyyyyyym(), r4_11yyyyyyyxyyyyyyyyxe(), r4_11yyyyyyyxyyyyyyyyye(), r4_11yyyyyyyxyyyyyyyyx_ok(), r4_11yyyyyyyxyyyyyyyyy_ok())

def r4_11yyyyyyyxyyyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Points{Game.West{}}, r4_11yyyyyyyxyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}, T.foot(), T.lamps(), r4_11yyyyyyyxyyyyyyym(), Nil{})):
  C.cut_ok(3n, B.Points{Game.West{}}, r4_11yyyyyyyxyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}, T.foot(), T.lamps(), r4_11yyyyyyyxyyyyyyym(), Nil{}, r4_11yyyyyyyxyyyyyyyxm(), r4_11yyyyyyyxyyyyyyyym(), r4_11yyyyyyyxyyyyyyyxe(), r4_11yyyyyyyxyyyyyyyye(), r4_11yyyyyyyxyyyyyyyx_ok(), r4_11yyyyyyyxyyyyyyyy_ok())

def r4_11yyyyyyyxyyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Points{Game.East{}}, r4_11yyyyyyyxyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_11yyyyyyyxyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}, T.foot(), T.lamps(), r4_11yyyyyyyxyyyyyym(), Nil{})):
  C.cut_ok(3n, B.Points{Game.East{}}, r4_11yyyyyyyxyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_11yyyyyyyxyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}, T.foot(), T.lamps(), r4_11yyyyyyyxyyyyyym(), Nil{}, r4_11yyyyyyyxyyyyyyxm(), r4_11yyyyyyyxyyyyyyym(), r4_11yyyyyyyxyyyyyyxe(), r4_11yyyyyyyxyyyyyyye(), r4_11yyyyyyyxyyyyyyx_ok(), r4_11yyyyyyyxyyyyyyy_ok())

def r4_11yyyyyyyxyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Loads{}, r4_11yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_11yyyyyyyxyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_11yyyyyyyxyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}, T.foot(), T.lamps(), r4_11yyyyyyyxyyyyym(), Nil{})):
  C.cut_ok(3n, B.Loads{}, r4_11yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_11yyyyyyyxyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_11yyyyyyyxyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}, T.foot(), T.lamps(), r4_11yyyyyyyxyyyyym(), Nil{}, r4_11yyyyyyyxyyyyyxm(), r4_11yyyyyyyxyyyyyym(), r4_11yyyyyyyxyyyyyxe(), r4_11yyyyyyyxyyyyyye(), r4_11yyyyyyyxyyyyyx_ok(), r4_11yyyyyyyxyyyyyy_ok())

def r4_11yyyyyyyxyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Packs{}, r4_11yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_11yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_11yyyyyyyxyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_11yyyyyyyxyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}, T.foot(), T.lamps(), r4_11yyyyyyyxyyyym(), Nil{})):
  C.cut_ok(3n, B.Packs{}, r4_11yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_11yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_11yyyyyyyxyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_11yyyyyyyxyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}, T.foot(), T.lamps(), r4_11yyyyyyyxyyyym(), Nil{}, r4_11yyyyyyyxyyyyxm(), r4_11yyyyyyyxyyyyym(), r4_11yyyyyyyxyyyyxe(), r4_11yyyyyyyxyyyyye(), r4_11yyyyyyyxyyyyx_ok(), r4_11yyyyyyyxyyyyy_ok())

def r4_11yyyyyyyxyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Ends{}, r4_11yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_11yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_11yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_11yyyyyyyxyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_11yyyyyyyxyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}, T.foot(), T.lamps(), r4_11yyyyyyyxyyym(), Nil{})):
  C.cut_ok(3n, B.Ends{}, r4_11yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_11yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_11yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_11yyyyyyyxyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_11yyyyyyyxyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}, T.foot(), T.lamps(), r4_11yyyyyyyxyyym(), Nil{}, r4_11yyyyyyyxyyyxm(), r4_11yyyyyyyxyyyym(), r4_11yyyyyyyxyyyxe(), r4_11yyyyyyyxyyyye(), r4_11yyyyyyyxyyyx_ok(), r4_11yyyyyyyxyyyy_ok())

def r4_11yyyyyyyxyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Crosses{}, r4_11yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_11yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_11yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_11yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_11yyyyyyyxyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_11yyyyyyyxyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}, T.foot(), T.lamps(), r4_11yyyyyyyxyym(), Nil{})):
  C.cut_ok(3n, B.Crosses{}, r4_11yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_11yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_11yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_11yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_11yyyyyyyxyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_11yyyyyyyxyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}, T.foot(), T.lamps(), r4_11yyyyyyyxyym(), Nil{}, r4_11yyyyyyyxyyxm(), r4_11yyyyyyyxyyym(), r4_11yyyyyyyxyyxe(), r4_11yyyyyyyxyyye(), r4_11yyyyyyyxyyx_ok(), r4_11yyyyyyyxyyy_ok())

def r4_11yyyyyyyxy_ok() -> M.Yes(B.check(B.Sole{2n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_11yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_11yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_11yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_11yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_11yyyyyyyxyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_11yyyyyyyxyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}, T.foot(), T.lamps(), r4_11yyyyyyyxym(), Nil{})):
  C.sole_ok(2n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_11yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_11yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_11yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_11yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_11yyyyyyyxyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_11yyyyyyyxyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}, T.foot(), T.lamps(), r4_11yyyyyyyxym(), Nil{}, r4_11yyyyyyyxyxm(), r4_11yyyyyyyxyym(), {==}, r4_11yyyyyyyxyxe(), r4_11yyyyyyyxyye(), r4_11yyyyyyyxyx_ok(), r4_11yyyyyyyxyy_ok())

def r4_11yyyyyyyx_ok() -> M.Yes(B.check(B.Sole{2n, Game.South{}, B.Coal{}, r4_11yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_11yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_11yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_11yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_11yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_11yyyyyyyxyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_11yyyyyyyxyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, T.foot(), T.lamps(), r4_11yyyyyyyxm(), Nil{})):
  C.sole_ok(2n, Game.South{}, B.Coal{}, r4_11yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_11yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_11yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_11yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_11yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_11yyyyyyyxyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_11yyyyyyyxyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}, T.foot(), T.lamps(), r4_11yyyyyyyxm(), Nil{}, r4_11yyyyyyyxxm(), r4_11yyyyyyyxym(), {==}, r4_11yyyyyyyxxe(), r4_11yyyyyyyxye(), r4_11yyyyyyyxx_ok(), r4_11yyyyyyyxy_ok())

def r4_11yyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r4_11yyyyyyyye() -> {r4_11yyyyyyyym() == B.cut(r4_11yyyyyyym(), 2n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r4_11yyyyyyyy() -> B.Tree:
  B.Dark{0n}

def r4_11yyyyyyyy_ok() -> M.Yes(B.check(r4_11yyyyyyyy(), T.foot(), T.lamps(), r4_11yyyyyyyym(), Nil{})):
  {==}

def r4_11yyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_11yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_11yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_11yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_11yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_11yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_11yyyyyyyxyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_11yyyyyyyxyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, r4_11yyyyyyyy()}, T.foot(), T.lamps(), r4_11yyyyyyym(), Nil{})):
  C.cut_ok(2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_11yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_11yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_11yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_11yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_11yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_11yyyyyyyxyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_11yyyyyyyxyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, r4_11yyyyyyyy(), T.foot(), T.lamps(), r4_11yyyyyyym(), Nil{}, r4_11yyyyyyyxm(), r4_11yyyyyyyym(), r4_11yyyyyyyxe(), r4_11yyyyyyyye(), r4_11yyyyyyyx_ok(), r4_11yyyyyyyy_ok())

def r4_11yyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r4_11yyyyyyxyyx(), B.Cut{2n, B.Ends{}, r4_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r4_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r4_11yyyyyyxyyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r4_11yyyyyyxyyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yyyyyyxyyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yyyyyyxyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_11yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_11yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_11yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_11yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_11yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_11yyyyyyyxyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_11yyyyyyyxyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, r4_11yyyyyyyy()}}, T.foot(), T.lamps(), r4_11yyyyyym(), Nil{})):
  C.cut_ok(3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r4_11yyyyyyxyyx(), B.Cut{2n, B.Ends{}, r4_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r4_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r4_11yyyyyyxyyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r4_11yyyyyyxyyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yyyyyyxyyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yyyyyyxyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_11yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_11yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_11yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_11yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_11yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_11yyyyyyyxyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_11yyyyyyyxyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, r4_11yyyyyyyy()}, T.foot(), T.lamps(), r4_11yyyyyym(), Nil{}, r4_11yyyyyyxm(), r4_11yyyyyyym(), r4_11yyyyyyxe(), r4_11yyyyyyye(), r4_11yyyyyyx_ok(), r4_11yyyyyyy_ok())

def r4_11yyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.West{}}, r4_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r4_11yyyyyyxyyx(), B.Cut{2n, B.Ends{}, r4_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r4_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r4_11yyyyyyxyyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r4_11yyyyyyxyyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yyyyyyxyyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yyyyyyxyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_11yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_11yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_11yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_11yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_11yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_11yyyyyyyxyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_11yyyyyyyxyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, r4_11yyyyyyyy()}}}, T.foot(), T.lamps(), r4_11yyyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.West{}}, r4_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r4_11yyyyyyxyyx(), B.Cut{2n, B.Ends{}, r4_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r4_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r4_11yyyyyyxyyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r4_11yyyyyyxyyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yyyyyyxyyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yyyyyyxyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_11yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_11yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_11yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_11yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_11yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_11yyyyyyyxyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_11yyyyyyyxyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, r4_11yyyyyyyy()}}, T.foot(), T.lamps(), r4_11yyyyym(), Nil{}, r4_11yyyyyxm(), r4_11yyyyyym(), r4_11yyyyyxe(), r4_11yyyyyye(), r4_11yyyyyx_ok(), r4_11yyyyyy_ok())

def r4_11yyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.North{}}, r4_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r4_11yyyyyyxyyx(), B.Cut{2n, B.Ends{}, r4_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r4_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r4_11yyyyyyxyyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r4_11yyyyyyxyyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yyyyyyxyyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yyyyyyxyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_11yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_11yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_11yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_11yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_11yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_11yyyyyyyxyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_11yyyyyyyxyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, r4_11yyyyyyyy()}}}}, T.foot(), T.lamps(), r4_11yyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.North{}}, r4_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r4_11yyyyyyxyyx(), B.Cut{2n, B.Ends{}, r4_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r4_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r4_11yyyyyyxyyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r4_11yyyyyyxyyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yyyyyyxyyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yyyyyyxyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_11yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_11yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_11yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_11yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_11yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_11yyyyyyyxyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_11yyyyyyyxyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, r4_11yyyyyyyy()}}}, T.foot(), T.lamps(), r4_11yyyym(), Nil{}, r4_11yyyyxm(), r4_11yyyyym(), r4_11yyyyxe(), r4_11yyyyye(), r4_11yyyyx_ok(), r4_11yyyyy_ok())

def r4_11yyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.East{}}, r4_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r4_11yyyyyyxyyx(), B.Cut{2n, B.Ends{}, r4_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r4_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r4_11yyyyyyxyyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r4_11yyyyyyxyyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yyyyyyxyyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yyyyyyxyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_11yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_11yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_11yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_11yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_11yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_11yyyyyyyxyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_11yyyyyyyxyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, r4_11yyyyyyyy()}}}}}, T.foot(), T.lamps(), r4_11yyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.East{}}, r4_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r4_11yyyyyyxyyx(), B.Cut{2n, B.Ends{}, r4_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r4_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r4_11yyyyyyxyyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r4_11yyyyyyxyyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yyyyyyxyyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yyyyyyxyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_11yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_11yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_11yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_11yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_11yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_11yyyyyyyxyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_11yyyyyyyxyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, r4_11yyyyyyyy()}}}}, T.foot(), T.lamps(), r4_11yyym(), Nil{}, r4_11yyyxm(), r4_11yyyym(), r4_11yyyxe(), r4_11yyyye(), r4_11yyyx_ok(), r4_11yyyy_ok())

def r4_11yy_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.South{}}, r4_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r4_11yyyyyyxyyx(), B.Cut{2n, B.Ends{}, r4_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r4_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r4_11yyyyyyxyyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r4_11yyyyyyxyyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yyyyyyxyyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yyyyyyxyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_11yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_11yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_11yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_11yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_11yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_11yyyyyyyxyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_11yyyyyyyxyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, r4_11yyyyyyyy()}}}}}}, T.foot(), T.lamps(), r4_11yym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.South{}}, r4_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r4_11yyyyyyxyyx(), B.Cut{2n, B.Ends{}, r4_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r4_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r4_11yyyyyyxyyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r4_11yyyyyyxyyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yyyyyyxyyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yyyyyyxyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_11yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_11yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_11yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_11yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_11yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_11yyyyyyyxyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_11yyyyyyyxyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, r4_11yyyyyyyy()}}}}}, T.foot(), T.lamps(), r4_11yym(), Nil{}, r4_11yyxm(), r4_11yyym(), r4_11yyxe(), r4_11yyye(), r4_11yyx_ok(), r4_11yyy_ok())

def r4_11y_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.West{}}, r4_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r4_11yyyyyyxyyx(), B.Cut{2n, B.Ends{}, r4_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r4_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r4_11yyyyyyxyyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r4_11yyyyyyxyyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yyyyyyxyyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yyyyyyxyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_11yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_11yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_11yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_11yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_11yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_11yyyyyyyxyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_11yyyyyyyxyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, r4_11yyyyyyyy()}}}}}}}, T.foot(), T.lamps(), r4_11ym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.West{}}, r4_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r4_11yyyyyyxyyx(), B.Cut{2n, B.Ends{}, r4_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r4_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r4_11yyyyyyxyyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r4_11yyyyyyxyyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yyyyyyxyyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yyyyyyxyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_11yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_11yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_11yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_11yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_11yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_11yyyyyyyxyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_11yyyyyyyxyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, r4_11yyyyyyyy()}}}}}}, T.foot(), T.lamps(), r4_11ym(), Nil{}, r4_11yxm(), r4_11yym(), r4_11yxe(), r4_11yye(), r4_11yx_ok(), r4_11yy_ok())

def r4_11_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.East{}}, r4_11x(), B.Cut{2n, B.Faces{Game.West{}}, r4_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r4_11yyyyyyxyyx(), B.Cut{2n, B.Ends{}, r4_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r4_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r4_11yyyyyyxyyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r4_11yyyyyyxyyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yyyyyyxyyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yyyyyyxyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_11yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_11yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_11yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_11yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_11yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_11yyyyyyyxyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_11yyyyyyyxyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, r4_11yyyyyyyy()}}}}}}}}, T.foot(), T.lamps(), r4_11m(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.East{}}, r4_11x(), B.Cut{2n, B.Faces{Game.West{}}, r4_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r4_11yyyyyyxyyx(), B.Cut{2n, B.Ends{}, r4_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r4_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r4_11yyyyyyxyyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r4_11yyyyyyxyyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yyyyyyxyyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yyyyyyxyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_11yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_11yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_11yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_11yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_11yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_11yyyyyyyxyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_11yyyyyyyxyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, r4_11yyyyyyyy()}}}}}}}, T.foot(), T.lamps(), r4_11m(), Nil{}, r4_11xm(), r4_11ym(), r4_11xe(), r4_11ye(), r4_11x_ok(), r4_11y_ok())

def row4() -> +List<B.Tree>:
  [r4_0(), r4_1(), r4_2(), r4_3(), r4_4(), r4_5(), r4_6(), B.Cut{2n, B.Faces{Game.East{}}, r4_7x(), B.Cut{2n, B.Faces{Game.West{}}, r4_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_7yyyyyx(), B.Cut{3n, B.Dead{}, r4_7yyyyyyx(), r4_7yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r4_8x(), B.Cut{2n, B.Faces{Game.West{}}, r4_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_8yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_8yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_8yyyyyyxyx(), r4_8yyyyyyxyy()}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_8yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_8yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_8yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_8yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_8yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_8yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_8yyyyyyyxyyyyyyx(), r4_8yyyyyyyxyyyyyyy()}}}}}}}, r4_8yyyyyyyy()}}}}}}}}, r4_9(), B.Cut{2n, B.Faces{Game.East{}}, r4_10x(), B.Cut{2n, B.Faces{Game.West{}}, r4_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_10yyyyyx(), B.Cut{3n, B.Dead{}, r4_10yyyyyyx(), r4_10yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r4_11x(), B.Cut{2n, B.Faces{Game.West{}}, r4_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r4_11yyyyyyxyyx(), B.Cut{2n, B.Ends{}, r4_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r4_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r4_11yyyyyyxyyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r4_11yyyyyyxyyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yyyyyyxyyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yyyyyyxyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_11yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_11yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_11yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_11yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_11yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_11yyyyyyyxyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_11yyyyyyyxyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, r4_11yyyyyyyy()}}}}}}}}]

def row4_is() -> {[r4_0(), r4_1(), r4_2(), r4_3(), r4_4(), r4_5(), r4_6(), B.Cut{2n, B.Faces{Game.East{}}, r4_7x(), B.Cut{2n, B.Faces{Game.West{}}, r4_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_7yyyyyx(), B.Cut{3n, B.Dead{}, r4_7yyyyyyx(), r4_7yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r4_8x(), B.Cut{2n, B.Faces{Game.West{}}, r4_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_8yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_8yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_8yyyyyyxyx(), r4_8yyyyyyxyy()}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_8yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_8yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_8yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_8yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_8yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_8yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_8yyyyyyyxyyyyyyx(), r4_8yyyyyyyxyyyyyyy()}}}}}}}, r4_8yyyyyyyy()}}}}}}}}, r4_9(), B.Cut{2n, B.Faces{Game.East{}}, r4_10x(), B.Cut{2n, B.Faces{Game.West{}}, r4_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_10yyyyyx(), B.Cut{3n, B.Dead{}, r4_10yyyyyyx(), r4_10yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r4_11x(), B.Cut{2n, B.Faces{Game.West{}}, r4_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r4_11yyyyyyxyyx(), B.Cut{2n, B.Ends{}, r4_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r4_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r4_11yyyyyyxyyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r4_11yyyyyyxyyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yyyyyyxyyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yyyyyyxyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_11yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_11yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_11yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_11yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_11yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_11yyyyyyyxyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_11yyyyyyyxyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, r4_11yyyyyyyy()}}}}}}}}] == row4() : +List<B.Tree>}:
  {==}

def row4_bs() -> {[T.b0(), T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()] == T.bs() : +List<+List<B.Mask>>}:
  {==}

def row4_ok() -> M.Yes(B.row(row4(), T.foot(), T.lamps(), T.a4(), T.bs())):
  %row4_is() : M.Yes(B.row(_, T.foot(), T.lamps(), T.a4(), T.bs()))
  %row4_bs() : M.Yes(B.row([r4_0(), r4_1(), r4_2(), r4_3(), r4_4(), r4_5(), r4_6(), B.Cut{2n, B.Faces{Game.East{}}, r4_7x(), B.Cut{2n, B.Faces{Game.West{}}, r4_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_7yyyyyx(), B.Cut{3n, B.Dead{}, r4_7yyyyyyx(), r4_7yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r4_8x(), B.Cut{2n, B.Faces{Game.West{}}, r4_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_8yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_8yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_8yyyyyyxyx(), r4_8yyyyyyxyy()}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_8yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_8yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_8yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_8yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_8yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_8yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_8yyyyyyyxyyyyyyx(), r4_8yyyyyyyxyyyyyyy()}}}}}}}, r4_8yyyyyyyy()}}}}}}}}, r4_9(), B.Cut{2n, B.Faces{Game.East{}}, r4_10x(), B.Cut{2n, B.Faces{Game.West{}}, r4_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_10yyyyyx(), B.Cut{3n, B.Dead{}, r4_10yyyyyyx(), r4_10yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r4_11x(), B.Cut{2n, B.Faces{Game.West{}}, r4_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r4_11yyyyyyxyyx(), B.Cut{2n, B.Ends{}, r4_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r4_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r4_11yyyyyyxyyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r4_11yyyyyyxyyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yyyyyyxyyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yyyyyyxyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_11yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_11yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_11yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_11yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_11yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_11yyyyyyyxyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_11yyyyyyyxyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, r4_11yyyyyyyy()}}}}}}}}], T.foot(), T.lamps(), T.a4(), _))
  C.row_ok(r4_0(), [r4_1(), r4_2(), r4_3(), r4_4(), r4_5(), r4_6(), B.Cut{2n, B.Faces{Game.East{}}, r4_7x(), B.Cut{2n, B.Faces{Game.West{}}, r4_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_7yyyyyx(), B.Cut{3n, B.Dead{}, r4_7yyyyyyx(), r4_7yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r4_8x(), B.Cut{2n, B.Faces{Game.West{}}, r4_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_8yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_8yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_8yyyyyyxyx(), r4_8yyyyyyxyy()}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_8yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_8yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_8yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_8yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_8yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_8yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_8yyyyyyyxyyyyyyx(), r4_8yyyyyyyxyyyyyyy()}}}}}}}, r4_8yyyyyyyy()}}}}}}}}, r4_9(), B.Cut{2n, B.Faces{Game.East{}}, r4_10x(), B.Cut{2n, B.Faces{Game.West{}}, r4_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_10yyyyyx(), B.Cut{3n, B.Dead{}, r4_10yyyyyyx(), r4_10yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r4_11x(), B.Cut{2n, B.Faces{Game.West{}}, r4_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r4_11yyyyyyxyyx(), B.Cut{2n, B.Ends{}, r4_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r4_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r4_11yyyyyyxyyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r4_11yyyyyyxyyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yyyyyyxyyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yyyyyyxyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_11yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_11yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_11yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_11yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_11yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_11yyyyyyyxyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_11yyyyyyyxyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, r4_11yyyyyyyy()}}}}}}}}], T.foot(), T.lamps(), T.a4(), T.b0(), [T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r4_0m(), r4_0e(), r4_0_ok(), C.row_ok(r4_1(), [r4_2(), r4_3(), r4_4(), r4_5(), r4_6(), B.Cut{2n, B.Faces{Game.East{}}, r4_7x(), B.Cut{2n, B.Faces{Game.West{}}, r4_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_7yyyyyx(), B.Cut{3n, B.Dead{}, r4_7yyyyyyx(), r4_7yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r4_8x(), B.Cut{2n, B.Faces{Game.West{}}, r4_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_8yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_8yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_8yyyyyyxyx(), r4_8yyyyyyxyy()}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_8yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_8yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_8yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_8yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_8yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_8yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_8yyyyyyyxyyyyyyx(), r4_8yyyyyyyxyyyyyyy()}}}}}}}, r4_8yyyyyyyy()}}}}}}}}, r4_9(), B.Cut{2n, B.Faces{Game.East{}}, r4_10x(), B.Cut{2n, B.Faces{Game.West{}}, r4_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_10yyyyyx(), B.Cut{3n, B.Dead{}, r4_10yyyyyyx(), r4_10yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r4_11x(), B.Cut{2n, B.Faces{Game.West{}}, r4_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r4_11yyyyyyxyyx(), B.Cut{2n, B.Ends{}, r4_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r4_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r4_11yyyyyyxyyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r4_11yyyyyyxyyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yyyyyyxyyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yyyyyyxyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_11yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_11yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_11yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_11yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_11yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_11yyyyyyyxyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_11yyyyyyyxyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, r4_11yyyyyyyy()}}}}}}}}], T.foot(), T.lamps(), T.a4(), T.b1(), [T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r4_1m(), r4_1e(), r4_1_ok(), C.row_ok(r4_2(), [r4_3(), r4_4(), r4_5(), r4_6(), B.Cut{2n, B.Faces{Game.East{}}, r4_7x(), B.Cut{2n, B.Faces{Game.West{}}, r4_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_7yyyyyx(), B.Cut{3n, B.Dead{}, r4_7yyyyyyx(), r4_7yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r4_8x(), B.Cut{2n, B.Faces{Game.West{}}, r4_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_8yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_8yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_8yyyyyyxyx(), r4_8yyyyyyxyy()}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_8yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_8yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_8yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_8yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_8yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_8yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_8yyyyyyyxyyyyyyx(), r4_8yyyyyyyxyyyyyyy()}}}}}}}, r4_8yyyyyyyy()}}}}}}}}, r4_9(), B.Cut{2n, B.Faces{Game.East{}}, r4_10x(), B.Cut{2n, B.Faces{Game.West{}}, r4_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_10yyyyyx(), B.Cut{3n, B.Dead{}, r4_10yyyyyyx(), r4_10yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r4_11x(), B.Cut{2n, B.Faces{Game.West{}}, r4_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r4_11yyyyyyxyyx(), B.Cut{2n, B.Ends{}, r4_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r4_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r4_11yyyyyyxyyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r4_11yyyyyyxyyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yyyyyyxyyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yyyyyyxyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_11yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_11yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_11yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_11yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_11yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_11yyyyyyyxyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_11yyyyyyyxyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, r4_11yyyyyyyy()}}}}}}}}], T.foot(), T.lamps(), T.a4(), T.b2(), [T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r4_2m(), r4_2e(), r4_2_ok(), C.row_ok(r4_3(), [r4_4(), r4_5(), r4_6(), B.Cut{2n, B.Faces{Game.East{}}, r4_7x(), B.Cut{2n, B.Faces{Game.West{}}, r4_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_7yyyyyx(), B.Cut{3n, B.Dead{}, r4_7yyyyyyx(), r4_7yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r4_8x(), B.Cut{2n, B.Faces{Game.West{}}, r4_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_8yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_8yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_8yyyyyyxyx(), r4_8yyyyyyxyy()}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_8yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_8yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_8yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_8yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_8yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_8yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_8yyyyyyyxyyyyyyx(), r4_8yyyyyyyxyyyyyyy()}}}}}}}, r4_8yyyyyyyy()}}}}}}}}, r4_9(), B.Cut{2n, B.Faces{Game.East{}}, r4_10x(), B.Cut{2n, B.Faces{Game.West{}}, r4_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_10yyyyyx(), B.Cut{3n, B.Dead{}, r4_10yyyyyyx(), r4_10yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r4_11x(), B.Cut{2n, B.Faces{Game.West{}}, r4_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r4_11yyyyyyxyyx(), B.Cut{2n, B.Ends{}, r4_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r4_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r4_11yyyyyyxyyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r4_11yyyyyyxyyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yyyyyyxyyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yyyyyyxyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_11yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_11yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_11yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_11yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_11yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_11yyyyyyyxyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_11yyyyyyyxyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, r4_11yyyyyyyy()}}}}}}}}], T.foot(), T.lamps(), T.a4(), T.b3(), [T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r4_3m(), r4_3e(), r4_3_ok(), C.row_ok(r4_4(), [r4_5(), r4_6(), B.Cut{2n, B.Faces{Game.East{}}, r4_7x(), B.Cut{2n, B.Faces{Game.West{}}, r4_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_7yyyyyx(), B.Cut{3n, B.Dead{}, r4_7yyyyyyx(), r4_7yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r4_8x(), B.Cut{2n, B.Faces{Game.West{}}, r4_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_8yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_8yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_8yyyyyyxyx(), r4_8yyyyyyxyy()}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_8yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_8yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_8yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_8yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_8yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_8yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_8yyyyyyyxyyyyyyx(), r4_8yyyyyyyxyyyyyyy()}}}}}}}, r4_8yyyyyyyy()}}}}}}}}, r4_9(), B.Cut{2n, B.Faces{Game.East{}}, r4_10x(), B.Cut{2n, B.Faces{Game.West{}}, r4_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_10yyyyyx(), B.Cut{3n, B.Dead{}, r4_10yyyyyyx(), r4_10yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r4_11x(), B.Cut{2n, B.Faces{Game.West{}}, r4_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r4_11yyyyyyxyyx(), B.Cut{2n, B.Ends{}, r4_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r4_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r4_11yyyyyyxyyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r4_11yyyyyyxyyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yyyyyyxyyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yyyyyyxyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_11yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_11yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_11yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_11yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_11yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_11yyyyyyyxyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_11yyyyyyyxyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, r4_11yyyyyyyy()}}}}}}}}], T.foot(), T.lamps(), T.a4(), T.b4(), [T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r4_4m(), r4_4e(), r4_4_ok(), C.row_ok(r4_5(), [r4_6(), B.Cut{2n, B.Faces{Game.East{}}, r4_7x(), B.Cut{2n, B.Faces{Game.West{}}, r4_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_7yyyyyx(), B.Cut{3n, B.Dead{}, r4_7yyyyyyx(), r4_7yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r4_8x(), B.Cut{2n, B.Faces{Game.West{}}, r4_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_8yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_8yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_8yyyyyyxyx(), r4_8yyyyyyxyy()}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_8yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_8yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_8yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_8yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_8yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_8yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_8yyyyyyyxyyyyyyx(), r4_8yyyyyyyxyyyyyyy()}}}}}}}, r4_8yyyyyyyy()}}}}}}}}, r4_9(), B.Cut{2n, B.Faces{Game.East{}}, r4_10x(), B.Cut{2n, B.Faces{Game.West{}}, r4_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_10yyyyyx(), B.Cut{3n, B.Dead{}, r4_10yyyyyyx(), r4_10yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r4_11x(), B.Cut{2n, B.Faces{Game.West{}}, r4_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r4_11yyyyyyxyyx(), B.Cut{2n, B.Ends{}, r4_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r4_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r4_11yyyyyyxyyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r4_11yyyyyyxyyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yyyyyyxyyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yyyyyyxyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_11yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_11yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_11yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_11yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_11yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_11yyyyyyyxyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_11yyyyyyyxyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, r4_11yyyyyyyy()}}}}}}}}], T.foot(), T.lamps(), T.a4(), T.b5(), [T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r4_5m(), r4_5e(), r4_5_ok(), C.row_ok(r4_6(), [B.Cut{2n, B.Faces{Game.East{}}, r4_7x(), B.Cut{2n, B.Faces{Game.West{}}, r4_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_7yyyyyx(), B.Cut{3n, B.Dead{}, r4_7yyyyyyx(), r4_7yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r4_8x(), B.Cut{2n, B.Faces{Game.West{}}, r4_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_8yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_8yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_8yyyyyyxyx(), r4_8yyyyyyxyy()}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_8yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_8yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_8yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_8yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_8yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_8yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_8yyyyyyyxyyyyyyx(), r4_8yyyyyyyxyyyyyyy()}}}}}}}, r4_8yyyyyyyy()}}}}}}}}, r4_9(), B.Cut{2n, B.Faces{Game.East{}}, r4_10x(), B.Cut{2n, B.Faces{Game.West{}}, r4_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_10yyyyyx(), B.Cut{3n, B.Dead{}, r4_10yyyyyyx(), r4_10yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r4_11x(), B.Cut{2n, B.Faces{Game.West{}}, r4_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r4_11yyyyyyxyyx(), B.Cut{2n, B.Ends{}, r4_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r4_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r4_11yyyyyyxyyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r4_11yyyyyyxyyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yyyyyyxyyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yyyyyyxyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_11yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_11yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_11yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_11yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_11yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_11yyyyyyyxyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_11yyyyyyyxyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, r4_11yyyyyyyy()}}}}}}}}], T.foot(), T.lamps(), T.a4(), T.b6(), [T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r4_6m(), r4_6e(), r4_6_ok(), C.row_ok(B.Cut{2n, B.Faces{Game.East{}}, r4_7x(), B.Cut{2n, B.Faces{Game.West{}}, r4_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_7yyyyyx(), B.Cut{3n, B.Dead{}, r4_7yyyyyyx(), r4_7yyyyyyy()}}}}}}}, [B.Cut{2n, B.Faces{Game.East{}}, r4_8x(), B.Cut{2n, B.Faces{Game.West{}}, r4_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_8yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_8yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_8yyyyyyxyx(), r4_8yyyyyyxyy()}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_8yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_8yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_8yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_8yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_8yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_8yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_8yyyyyyyxyyyyyyx(), r4_8yyyyyyyxyyyyyyy()}}}}}}}, r4_8yyyyyyyy()}}}}}}}}, r4_9(), B.Cut{2n, B.Faces{Game.East{}}, r4_10x(), B.Cut{2n, B.Faces{Game.West{}}, r4_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_10yyyyyx(), B.Cut{3n, B.Dead{}, r4_10yyyyyyx(), r4_10yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r4_11x(), B.Cut{2n, B.Faces{Game.West{}}, r4_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r4_11yyyyyyxyyx(), B.Cut{2n, B.Ends{}, r4_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r4_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r4_11yyyyyyxyyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r4_11yyyyyyxyyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yyyyyyxyyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yyyyyyxyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_11yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_11yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_11yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_11yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_11yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_11yyyyyyyxyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_11yyyyyyyxyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, r4_11yyyyyyyy()}}}}}}}}], T.foot(), T.lamps(), T.a4(), T.b7(), [T.b8(), T.b9(), T.b10(), T.b11()], r4_7m(), r4_7e(), r4_7_ok(), C.row_ok(B.Cut{2n, B.Faces{Game.East{}}, r4_8x(), B.Cut{2n, B.Faces{Game.West{}}, r4_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_8yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_8yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_8yyyyyyxyx(), r4_8yyyyyyxyy()}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_8yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_8yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_8yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_8yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_8yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_8yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_8yyyyyyyxyyyyyyx(), r4_8yyyyyyyxyyyyyyy()}}}}}}}, r4_8yyyyyyyy()}}}}}}}}, [r4_9(), B.Cut{2n, B.Faces{Game.East{}}, r4_10x(), B.Cut{2n, B.Faces{Game.West{}}, r4_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_10yyyyyx(), B.Cut{3n, B.Dead{}, r4_10yyyyyyx(), r4_10yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r4_11x(), B.Cut{2n, B.Faces{Game.West{}}, r4_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r4_11yyyyyyxyyx(), B.Cut{2n, B.Ends{}, r4_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r4_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r4_11yyyyyyxyyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r4_11yyyyyyxyyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yyyyyyxyyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yyyyyyxyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_11yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_11yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_11yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_11yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_11yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_11yyyyyyyxyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_11yyyyyyyxyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, r4_11yyyyyyyy()}}}}}}}}], T.foot(), T.lamps(), T.a4(), T.b8(), [T.b9(), T.b10(), T.b11()], r4_8m(), r4_8e(), r4_8_ok(), C.row_ok(r4_9(), [B.Cut{2n, B.Faces{Game.East{}}, r4_10x(), B.Cut{2n, B.Faces{Game.West{}}, r4_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_10yyyyyx(), B.Cut{3n, B.Dead{}, r4_10yyyyyyx(), r4_10yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r4_11x(), B.Cut{2n, B.Faces{Game.West{}}, r4_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r4_11yyyyyyxyyx(), B.Cut{2n, B.Ends{}, r4_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r4_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r4_11yyyyyyxyyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r4_11yyyyyyxyyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yyyyyyxyyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yyyyyyxyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_11yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_11yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_11yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_11yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_11yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_11yyyyyyyxyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_11yyyyyyyxyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, r4_11yyyyyyyy()}}}}}}}}], T.foot(), T.lamps(), T.a4(), T.b9(), [T.b10(), T.b11()], r4_9m(), r4_9e(), r4_9_ok(), C.row_ok(B.Cut{2n, B.Faces{Game.East{}}, r4_10x(), B.Cut{2n, B.Faces{Game.West{}}, r4_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_10yyyyyx(), B.Cut{3n, B.Dead{}, r4_10yyyyyyx(), r4_10yyyyyyy()}}}}}}}, [B.Cut{2n, B.Faces{Game.East{}}, r4_11x(), B.Cut{2n, B.Faces{Game.West{}}, r4_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r4_11yyyyyyxyyx(), B.Cut{2n, B.Ends{}, r4_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r4_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r4_11yyyyyyxyyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r4_11yyyyyyxyyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yyyyyyxyyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yyyyyyxyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_11yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_11yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_11yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_11yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_11yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_11yyyyyyyxyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_11yyyyyyyxyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, r4_11yyyyyyyy()}}}}}}}}], T.foot(), T.lamps(), T.a4(), T.b10(), [T.b11()], r4_10m(), r4_10e(), r4_10_ok(), C.row_ok(B.Cut{2n, B.Faces{Game.East{}}, r4_11x(), B.Cut{2n, B.Faces{Game.West{}}, r4_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r4_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r4_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r4_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r4_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r4_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r4_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r4_11yyyyyyxyyx(), B.Cut{2n, B.Ends{}, r4_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r4_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r4_11yyyyyyxyyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r4_11yyyyyyxyyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r4_11yyyyyyxyyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r4_11yyyyyyxyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r4_11yyyyyyxyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.North{}}, r4_11yyyyyyxyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.West{}}, r4_11yyyyyyxyyyyyyyyyyyx(), B.Cut{2n, B.Aims{Game.South{}}, r4_11yyyyyyxyyyyyyyyyyyyx(), B.Cut{2n, B.To{2n}, r4_11yyyyyyxyyyyyyyyyyyyyx(), B.Sole{3n, Game.North{}, B.Coal{}, r4_11yyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r4_11yyyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyx(), B.Cut{3n, B.Crosses{}, r4_11yyyyyyyxyyx(), B.Cut{3n, B.Ends{}, r4_11yyyyyyyxyyyx(), B.Cut{3n, B.Packs{}, r4_11yyyyyyyxyyyyx(), B.Cut{3n, B.Loads{}, r4_11yyyyyyyxyyyyyx(), B.Cut{3n, B.Points{Game.East{}}, r4_11yyyyyyyxyyyyyyx(), B.Cut{3n, B.Points{Game.West{}}, r4_11yyyyyyyxyyyyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r4_11yyyyyyyxyyyyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r4_11yyyyyyyxyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r4_11yyyyyyyxyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.West{}}, r4_11yyyyyyyxyyyyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r4_11yyyyyyyxyyyyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r4_11yyyyyyyxyyyyyyyyyyyyyx(), B.Sole{0n, Game.South{}, B.Sand{}, r4_11yyyyyyyxyyyyyyyyyyyyyyx(), r4_11yyyyyyyxyyyyyyyyyyyyyyy()}}}}}}}}}}}}}}}, r4_11yyyyyyyy()}}}}}}}}, [], T.foot(), T.lamps(), T.a4(), T.b11(), [], r4_11m(), r4_11e(), r4_11_ok(), {==}))))))))))))

def r5_0m() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_0e() -> {r5_0m() == B.meld(T.a5(), T.b0()) : +List<B.Mask>}:
  {==}

def r5_0xm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_0xe() -> {r5_0xm() == B.cut(r5_0m(), 2n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_0x() -> B.Tree:
  B.Lone{2n}

def r5_0x_ok() -> M.Yes(B.check(r5_0x(), T.foot(), T.lamps(), r5_0xm(), Nil{})):
  {==}

def r5_0ym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_0ye() -> {r5_0ym() == B.cut(r5_0m(), 2n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_0yxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_0yxe() -> {r5_0yxm() == B.cut(r5_0ym(), 2n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_0yx() -> B.Tree:
  B.Lone{2n}

def r5_0yx_ok() -> M.Yes(B.check(r5_0yx(), T.foot(), T.lamps(), r5_0yxm(), Nil{})):
  {==}

def r5_0yym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_0yye() -> {r5_0yym() == B.cut(r5_0ym(), 2n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_0yyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_0yyxe() -> {r5_0yyxm() == B.cut(r5_0yym(), 2n, B.Faces{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_0yyx() -> B.Tree:
  B.Lone{2n}

def r5_0yyx_ok() -> M.Yes(B.check(r5_0yyx(), T.foot(), T.lamps(), r5_0yyxm(), Nil{})):
  {==}

def r5_0yyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_0yyye() -> {r5_0yyym() == B.cut(r5_0yym(), 2n, B.Faces{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_0yyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_0yyyxe() -> {r5_0yyyxm() == B.cut(r5_0yyym(), 3n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_0yyyx() -> B.Tree:
  B.Lone{3n}

def r5_0yyyx_ok() -> M.Yes(B.check(r5_0yyyx(), T.foot(), T.lamps(), r5_0yyyxm(), Nil{})):
  {==}

def r5_0yyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_0yyyye() -> {r5_0yyyym() == B.cut(r5_0yyym(), 3n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_0yyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.North{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_0yyyyxe() -> {r5_0yyyyxm() == B.cut(r5_0yyyym(), 3n, B.Faces{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_0yyyyx() -> B.Tree:
  B.Lone{3n}

def r5_0yyyyx_ok() -> M.Yes(B.check(r5_0yyyyx(), T.foot(), T.lamps(), r5_0yyyyxm(), Nil{})):
  {==}

def r5_0yyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_0yyyyye() -> {r5_0yyyyym() == B.cut(r5_0yyyym(), 3n, B.Faces{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_0yyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_0yyyyyxe() -> {r5_0yyyyyxm() == B.cut(r5_0yyyyym(), 3n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_0yyyyyx() -> B.Tree:
  B.Lone{3n}

def r5_0yyyyyx_ok() -> M.Yes(B.check(r5_0yyyyyx(), T.foot(), T.lamps(), r5_0yyyyyxm(), Nil{})):
  {==}

def r5_0yyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_0yyyyyye() -> {r5_0yyyyyym() == B.cut(r5_0yyyyym(), 3n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_0yyyyyy() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, B.Starve{B.Sil{}, 0n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{1n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Packs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Loads{}, B.Lone{2n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Packs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Loads{}, B.Lone{3n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Sole{3n, Game.North{}, B.Sand{}, B.Cut{1n, B.To{3n}, B.Starve{B.Sil{}, 0n}, B.Starve{B.Coal{}, 0n}}, B.Cut{1n, B.To{3n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Sole{1n, Game.North{}, B.Sand{}, B.Cut{3n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Sil{}, 0n}, B.Leak{B.Sand{}, [B.At{1n, Game.East{}, 0n}, B.At{3n, Game.East{}, 0n}]}}}}}}, B.Starve{B.Sand{}, 0n}}}}, B.Starve{B.Sand{}, 0n}}}}}}}}}}}}}}, B.Dark{0n}}}

def r5_0yyyyyy_ok() -> M.Yes(B.check(r5_0yyyyyy(), T.foot(), T.lamps(), r5_0yyyyyym(), Nil{})):
  {==}

def r5_0yyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.West{}}, r5_0yyyyyx(), r5_0yyyyyy()}, T.foot(), T.lamps(), r5_0yyyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.West{}}, r5_0yyyyyx(), r5_0yyyyyy(), T.foot(), T.lamps(), r5_0yyyyym(), Nil{}, r5_0yyyyyxm(), r5_0yyyyyym(), r5_0yyyyyxe(), r5_0yyyyyye(), r5_0yyyyyx_ok(), r5_0yyyyyy_ok())

def r5_0yyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.North{}}, r5_0yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_0yyyyyx(), r5_0yyyyyy()}}, T.foot(), T.lamps(), r5_0yyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.North{}}, r5_0yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_0yyyyyx(), r5_0yyyyyy()}, T.foot(), T.lamps(), r5_0yyyym(), Nil{}, r5_0yyyyxm(), r5_0yyyyym(), r5_0yyyyxe(), r5_0yyyyye(), r5_0yyyyx_ok(), r5_0yyyyy_ok())

def r5_0yyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.East{}}, r5_0yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_0yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_0yyyyyx(), r5_0yyyyyy()}}}, T.foot(), T.lamps(), r5_0yyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.East{}}, r5_0yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_0yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_0yyyyyx(), r5_0yyyyyy()}}, T.foot(), T.lamps(), r5_0yyym(), Nil{}, r5_0yyyxm(), r5_0yyyym(), r5_0yyyxe(), r5_0yyyye(), r5_0yyyx_ok(), r5_0yyyy_ok())

def r5_0yy_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.South{}}, r5_0yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_0yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_0yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_0yyyyyx(), r5_0yyyyyy()}}}}, T.foot(), T.lamps(), r5_0yym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.South{}}, r5_0yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_0yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_0yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_0yyyyyx(), r5_0yyyyyy()}}}, T.foot(), T.lamps(), r5_0yym(), Nil{}, r5_0yyxm(), r5_0yyym(), r5_0yyxe(), r5_0yyye(), r5_0yyx_ok(), r5_0yyy_ok())

def r5_0y_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.West{}}, r5_0yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_0yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_0yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_0yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_0yyyyyx(), r5_0yyyyyy()}}}}}, T.foot(), T.lamps(), r5_0ym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.West{}}, r5_0yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_0yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_0yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_0yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_0yyyyyx(), r5_0yyyyyy()}}}}, T.foot(), T.lamps(), r5_0ym(), Nil{}, r5_0yxm(), r5_0yym(), r5_0yxe(), r5_0yye(), r5_0yx_ok(), r5_0yy_ok())

def r5_0_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.East{}}, r5_0x(), B.Cut{2n, B.Faces{Game.West{}}, r5_0yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_0yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_0yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_0yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_0yyyyyx(), r5_0yyyyyy()}}}}}}, T.foot(), T.lamps(), r5_0m(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.East{}}, r5_0x(), B.Cut{2n, B.Faces{Game.West{}}, r5_0yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_0yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_0yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_0yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_0yyyyyx(), r5_0yyyyyy()}}}}}, T.foot(), T.lamps(), r5_0m(), Nil{}, r5_0xm(), r5_0ym(), r5_0xe(), r5_0ye(), r5_0x_ok(), r5_0y_ok())

def r5_1m() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}, B.Tray{}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_1e() -> {r5_1m() == B.meld(T.a5(), T.b1()) : +List<B.Mask>}:
  {==}

def r5_1xm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}, B.Tray{}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_1xe() -> {r5_1xm() == B.cut(r5_1m(), 2n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_1x() -> B.Tree:
  B.Lone{2n}

def r5_1x_ok() -> M.Yes(B.check(r5_1x(), T.foot(), T.lamps(), r5_1xm(), Nil{})):
  {==}

def r5_1ym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}, B.Tray{}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_1ye() -> {r5_1ym() == B.cut(r5_1m(), 2n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_1yxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}, B.Tray{}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_1yxe() -> {r5_1yxm() == B.cut(r5_1ym(), 2n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_1yx() -> B.Tree:
  B.Lone{2n}

def r5_1yx_ok() -> M.Yes(B.check(r5_1yx(), T.foot(), T.lamps(), r5_1yxm(), Nil{})):
  {==}

def r5_1yym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}, B.Tray{}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_1yye() -> {r5_1yym() == B.cut(r5_1ym(), 2n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_1yyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}, B.Tray{}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_1yyxe() -> {r5_1yyxm() == B.cut(r5_1yym(), 2n, B.Faces{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_1yyx() -> B.Tree:
  B.Lone{2n}

def r5_1yyx_ok() -> M.Yes(B.check(r5_1yyx(), T.foot(), T.lamps(), r5_1yyxm(), Nil{})):
  {==}

def r5_1yyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}, B.Tray{}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_1yyye() -> {r5_1yyym() == B.cut(r5_1yym(), 2n, B.Faces{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_1yyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}, B.Tray{}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_1yyyxe() -> {r5_1yyyxm() == B.cut(r5_1yyym(), 3n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_1yyyx() -> B.Tree:
  B.Lone{3n}

def r5_1yyyx_ok() -> M.Yes(B.check(r5_1yyyx(), T.foot(), T.lamps(), r5_1yyyxm(), Nil{})):
  {==}

def r5_1yyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}, B.Tray{}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_1yyyye() -> {r5_1yyyym() == B.cut(r5_1yyym(), 3n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_1yyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.North{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}, B.Tray{}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_1yyyyxe() -> {r5_1yyyyxm() == B.cut(r5_1yyyym(), 3n, B.Faces{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_1yyyyx() -> B.Tree:
  B.Lone{3n}

def r5_1yyyyx_ok() -> M.Yes(B.check(r5_1yyyyx(), T.foot(), T.lamps(), r5_1yyyyxm(), Nil{})):
  {==}

def r5_1yyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}, B.Tray{}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_1yyyyye() -> {r5_1yyyyym() == B.cut(r5_1yyyym(), 3n, B.Faces{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_1yyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}, B.Tray{}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_1yyyyyxe() -> {r5_1yyyyyxm() == B.cut(r5_1yyyyym(), 3n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_1yyyyyx() -> B.Tree:
  B.Lone{3n}

def r5_1yyyyyx_ok() -> M.Yes(B.check(r5_1yyyyyx(), T.foot(), T.lamps(), r5_1yyyyyxm(), Nil{})):
  {==}

def r5_1yyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}, B.Tray{}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_1yyyyyye() -> {r5_1yyyyyym() == B.cut(r5_1yyyyym(), 3n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_1yyyyyy() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, B.Starve{B.Sil{}, 0n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{1n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Packs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Loads{}, B.Lone{2n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Packs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Loads{}, B.Lone{3n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Sole{3n, Game.North{}, B.Sand{}, B.Cut{1n, B.To{3n}, B.Starve{B.Sil{}, 0n}, B.Starve{B.Coal{}, 0n}}, B.Cut{1n, B.To{3n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Sole{1n, Game.North{}, B.Sand{}, B.Cut{3n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Sil{}, 0n}, B.Leak{B.Sand{}, [B.At{1n, Game.East{}, 0n}, B.At{3n, Game.East{}, 0n}]}}}}}}, B.Starve{B.Sand{}, 0n}}}}, B.Starve{B.Sand{}, 0n}}}}}}}}}}}}}}, B.Dark{0n}}}

def r5_1yyyyyy_ok() -> M.Yes(B.check(r5_1yyyyyy(), T.foot(), T.lamps(), r5_1yyyyyym(), Nil{})):
  {==}

def r5_1yyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.West{}}, r5_1yyyyyx(), r5_1yyyyyy()}, T.foot(), T.lamps(), r5_1yyyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.West{}}, r5_1yyyyyx(), r5_1yyyyyy(), T.foot(), T.lamps(), r5_1yyyyym(), Nil{}, r5_1yyyyyxm(), r5_1yyyyyym(), r5_1yyyyyxe(), r5_1yyyyyye(), r5_1yyyyyx_ok(), r5_1yyyyyy_ok())

def r5_1yyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.North{}}, r5_1yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_1yyyyyx(), r5_1yyyyyy()}}, T.foot(), T.lamps(), r5_1yyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.North{}}, r5_1yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_1yyyyyx(), r5_1yyyyyy()}, T.foot(), T.lamps(), r5_1yyyym(), Nil{}, r5_1yyyyxm(), r5_1yyyyym(), r5_1yyyyxe(), r5_1yyyyye(), r5_1yyyyx_ok(), r5_1yyyyy_ok())

def r5_1yyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.East{}}, r5_1yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_1yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_1yyyyyx(), r5_1yyyyyy()}}}, T.foot(), T.lamps(), r5_1yyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.East{}}, r5_1yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_1yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_1yyyyyx(), r5_1yyyyyy()}}, T.foot(), T.lamps(), r5_1yyym(), Nil{}, r5_1yyyxm(), r5_1yyyym(), r5_1yyyxe(), r5_1yyyye(), r5_1yyyx_ok(), r5_1yyyy_ok())

def r5_1yy_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.South{}}, r5_1yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_1yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_1yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_1yyyyyx(), r5_1yyyyyy()}}}}, T.foot(), T.lamps(), r5_1yym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.South{}}, r5_1yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_1yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_1yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_1yyyyyx(), r5_1yyyyyy()}}}, T.foot(), T.lamps(), r5_1yym(), Nil{}, r5_1yyxm(), r5_1yyym(), r5_1yyxe(), r5_1yyye(), r5_1yyx_ok(), r5_1yyy_ok())

def r5_1y_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.West{}}, r5_1yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_1yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_1yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_1yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_1yyyyyx(), r5_1yyyyyy()}}}}}, T.foot(), T.lamps(), r5_1ym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.West{}}, r5_1yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_1yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_1yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_1yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_1yyyyyx(), r5_1yyyyyy()}}}}, T.foot(), T.lamps(), r5_1ym(), Nil{}, r5_1yxm(), r5_1yym(), r5_1yxe(), r5_1yye(), r5_1yx_ok(), r5_1yy_ok())

def r5_1_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.East{}}, r5_1x(), B.Cut{2n, B.Faces{Game.West{}}, r5_1yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_1yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_1yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_1yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_1yyyyyx(), r5_1yyyyyy()}}}}}}, T.foot(), T.lamps(), r5_1m(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.East{}}, r5_1x(), B.Cut{2n, B.Faces{Game.West{}}, r5_1yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_1yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_1yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_1yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_1yyyyyx(), r5_1yyyyyy()}}}}}, T.foot(), T.lamps(), r5_1m(), Nil{}, r5_1xm(), r5_1ym(), r5_1xe(), r5_1ye(), r5_1x_ok(), r5_1y_ok())

def r5_2m() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{4n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_2e() -> {r5_2m() == B.meld(T.a5(), T.b2()) : +List<B.Mask>}:
  {==}

def r5_2xm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{4n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_2xe() -> {r5_2xm() == B.cut(r5_2m(), 2n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_2x() -> B.Tree:
  B.Lone{2n}

def r5_2x_ok() -> M.Yes(B.check(r5_2x(), T.foot(), T.lamps(), r5_2xm(), Nil{})):
  {==}

def r5_2ym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{4n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_2ye() -> {r5_2ym() == B.cut(r5_2m(), 2n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_2yxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{4n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_2yxe() -> {r5_2yxm() == B.cut(r5_2ym(), 2n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_2yx() -> B.Tree:
  B.Lone{2n}

def r5_2yx_ok() -> M.Yes(B.check(r5_2yx(), T.foot(), T.lamps(), r5_2yxm(), Nil{})):
  {==}

def r5_2yym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{4n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_2yye() -> {r5_2yym() == B.cut(r5_2ym(), 2n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_2yy() -> B.Tree:
  B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Faces{Game.East{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.North{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.West{}}, B.Lone{3n}, B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, B.Starve{B.Sil{}, 0n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Sole{1n, Game.North{}, B.Sand{}, B.Leak{B.Sand{}, [B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Packs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Loads{}, B.Lone{2n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.To{3n}, B.Starve{B.Coal{}, 3n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Sole{1n, Game.North{}, B.Sand{}, B.Leak{B.Sand{}, [B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Packs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Loads{}, B.Lone{3n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}}, B.Dark{0n}}}}}}}

def r5_2yy_ok() -> M.Yes(B.check(r5_2yy(), T.foot(), T.lamps(), r5_2yym(), Nil{})):
  {==}

def r5_2y_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.West{}}, r5_2yx(), r5_2yy()}, T.foot(), T.lamps(), r5_2ym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.West{}}, r5_2yx(), r5_2yy(), T.foot(), T.lamps(), r5_2ym(), Nil{}, r5_2yxm(), r5_2yym(), r5_2yxe(), r5_2yye(), r5_2yx_ok(), r5_2yy_ok())

def r5_2_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.East{}}, r5_2x(), B.Cut{2n, B.Faces{Game.West{}}, r5_2yx(), r5_2yy()}}, T.foot(), T.lamps(), r5_2m(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.East{}}, r5_2x(), B.Cut{2n, B.Faces{Game.West{}}, r5_2yx(), r5_2yy()}, T.foot(), T.lamps(), r5_2m(), Nil{}, r5_2xm(), r5_2ym(), r5_2xe(), r5_2ye(), r5_2x_ok(), r5_2y_ok())

def r5_3m() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_3e() -> {r5_3m() == B.meld(T.a5(), T.b3()) : +List<B.Mask>}:
  {==}

def r5_3xm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_3xe() -> {r5_3xm() == B.cut(r5_3m(), 2n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_3x() -> B.Tree:
  B.Lone{2n}

def r5_3x_ok() -> M.Yes(B.check(r5_3x(), T.foot(), T.lamps(), r5_3xm(), Nil{})):
  {==}

def r5_3ym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_3ye() -> {r5_3ym() == B.cut(r5_3m(), 2n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_3yxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_3yxe() -> {r5_3yxm() == B.cut(r5_3ym(), 2n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_3yx() -> B.Tree:
  B.Lone{2n}

def r5_3yx_ok() -> M.Yes(B.check(r5_3yx(), T.foot(), T.lamps(), r5_3yxm(), Nil{})):
  {==}

def r5_3yym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_3yye() -> {r5_3yym() == B.cut(r5_3ym(), 2n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_3yyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_3yyxe() -> {r5_3yyxm() == B.cut(r5_3yym(), 2n, B.Faces{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_3yyx() -> B.Tree:
  B.Lone{2n}

def r5_3yyx_ok() -> M.Yes(B.check(r5_3yyx(), T.foot(), T.lamps(), r5_3yyxm(), Nil{})):
  {==}

def r5_3yyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_3yyye() -> {r5_3yyym() == B.cut(r5_3yym(), 2n, B.Faces{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_3yyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_3yyyxe() -> {r5_3yyyxm() == B.cut(r5_3yyym(), 3n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_3yyyx() -> B.Tree:
  B.Lone{3n}

def r5_3yyyx_ok() -> M.Yes(B.check(r5_3yyyx(), T.foot(), T.lamps(), r5_3yyyxm(), Nil{})):
  {==}

def r5_3yyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_3yyyye() -> {r5_3yyyym() == B.cut(r5_3yyym(), 3n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_3yyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.North{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_3yyyyxe() -> {r5_3yyyyxm() == B.cut(r5_3yyyym(), 3n, B.Faces{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_3yyyyx() -> B.Tree:
  B.Lone{3n}

def r5_3yyyyx_ok() -> M.Yes(B.check(r5_3yyyyx(), T.foot(), T.lamps(), r5_3yyyyxm(), Nil{})):
  {==}

def r5_3yyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_3yyyyye() -> {r5_3yyyyym() == B.cut(r5_3yyyym(), 3n, B.Faces{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_3yyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_3yyyyyxe() -> {r5_3yyyyyxm() == B.cut(r5_3yyyyym(), 3n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_3yyyyyx() -> B.Tree:
  B.Lone{3n}

def r5_3yyyyyx_ok() -> M.Yes(B.check(r5_3yyyyyx(), T.foot(), T.lamps(), r5_3yyyyyxm(), Nil{})):
  {==}

def r5_3yyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_3yyyyyye() -> {r5_3yyyyyym() == B.cut(r5_3yyyyym(), 3n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_3yyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_3yyyyyyxe() -> {r5_3yyyyyyxm() == B.cut(r5_3yyyyyym(), 2n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r5_3yyyyyyx() -> B.Tree:
  B.Sole{1n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 3n}, B.Sole{1n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 3n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Packs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Loads{}, B.Lone{3n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Cut{3n, B.Lets{B.Coal{}}, B.Cut{3n, B.Lets{B.Sand{}}, B.Sole{3n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Cut{1n, B.To{3n}, B.Starve{B.Sil{}, 0n}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{4n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}, B.Tap{3n}}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}}}}

def r5_3yyyyyyx_ok() -> M.Yes(B.check(r5_3yyyyyyx(), T.foot(), T.lamps(), r5_3yyyyyyxm(), Nil{})):
  {==}

def r5_3yyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_3yyyyyyye() -> {r5_3yyyyyyym() == B.cut(r5_3yyyyyym(), 2n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r5_3yyyyyyy() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, B.Starve{B.Sil{}, 0n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{1n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Packs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Loads{}, B.Lone{2n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Cut{2n, B.Lets{B.Coal{}}, B.Cut{2n, B.Lets{B.Sand{}}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{3n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{4n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}, B.Tap{2n}}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}}, B.Dark{0n}}

def r5_3yyyyyyy_ok() -> M.Yes(B.check(r5_3yyyyyyy(), T.foot(), T.lamps(), r5_3yyyyyyym(), Nil{})):
  {==}

def r5_3yyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Dead{}, r5_3yyyyyyx(), r5_3yyyyyyy()}, T.foot(), T.lamps(), r5_3yyyyyym(), Nil{})):
  C.cut_ok(2n, B.Dead{}, r5_3yyyyyyx(), r5_3yyyyyyy(), T.foot(), T.lamps(), r5_3yyyyyym(), Nil{}, r5_3yyyyyyxm(), r5_3yyyyyyym(), r5_3yyyyyyxe(), r5_3yyyyyyye(), r5_3yyyyyyx_ok(), r5_3yyyyyyy_ok())

def r5_3yyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.West{}}, r5_3yyyyyx(), B.Cut{2n, B.Dead{}, r5_3yyyyyyx(), r5_3yyyyyyy()}}, T.foot(), T.lamps(), r5_3yyyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.West{}}, r5_3yyyyyx(), B.Cut{2n, B.Dead{}, r5_3yyyyyyx(), r5_3yyyyyyy()}, T.foot(), T.lamps(), r5_3yyyyym(), Nil{}, r5_3yyyyyxm(), r5_3yyyyyym(), r5_3yyyyyxe(), r5_3yyyyyye(), r5_3yyyyyx_ok(), r5_3yyyyyy_ok())

def r5_3yyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.North{}}, r5_3yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_3yyyyyx(), B.Cut{2n, B.Dead{}, r5_3yyyyyyx(), r5_3yyyyyyy()}}}, T.foot(), T.lamps(), r5_3yyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.North{}}, r5_3yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_3yyyyyx(), B.Cut{2n, B.Dead{}, r5_3yyyyyyx(), r5_3yyyyyyy()}}, T.foot(), T.lamps(), r5_3yyyym(), Nil{}, r5_3yyyyxm(), r5_3yyyyym(), r5_3yyyyxe(), r5_3yyyyye(), r5_3yyyyx_ok(), r5_3yyyyy_ok())

def r5_3yyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.East{}}, r5_3yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_3yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_3yyyyyx(), B.Cut{2n, B.Dead{}, r5_3yyyyyyx(), r5_3yyyyyyy()}}}}, T.foot(), T.lamps(), r5_3yyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.East{}}, r5_3yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_3yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_3yyyyyx(), B.Cut{2n, B.Dead{}, r5_3yyyyyyx(), r5_3yyyyyyy()}}}, T.foot(), T.lamps(), r5_3yyym(), Nil{}, r5_3yyyxm(), r5_3yyyym(), r5_3yyyxe(), r5_3yyyye(), r5_3yyyx_ok(), r5_3yyyy_ok())

def r5_3yy_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.South{}}, r5_3yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_3yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_3yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_3yyyyyx(), B.Cut{2n, B.Dead{}, r5_3yyyyyyx(), r5_3yyyyyyy()}}}}}, T.foot(), T.lamps(), r5_3yym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.South{}}, r5_3yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_3yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_3yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_3yyyyyx(), B.Cut{2n, B.Dead{}, r5_3yyyyyyx(), r5_3yyyyyyy()}}}}, T.foot(), T.lamps(), r5_3yym(), Nil{}, r5_3yyxm(), r5_3yyym(), r5_3yyxe(), r5_3yyye(), r5_3yyx_ok(), r5_3yyy_ok())

def r5_3y_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.West{}}, r5_3yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_3yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_3yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_3yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_3yyyyyx(), B.Cut{2n, B.Dead{}, r5_3yyyyyyx(), r5_3yyyyyyy()}}}}}}, T.foot(), T.lamps(), r5_3ym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.West{}}, r5_3yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_3yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_3yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_3yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_3yyyyyx(), B.Cut{2n, B.Dead{}, r5_3yyyyyyx(), r5_3yyyyyyy()}}}}}, T.foot(), T.lamps(), r5_3ym(), Nil{}, r5_3yxm(), r5_3yym(), r5_3yxe(), r5_3yye(), r5_3yx_ok(), r5_3yy_ok())

def r5_3_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.East{}}, r5_3x(), B.Cut{2n, B.Faces{Game.West{}}, r5_3yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_3yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_3yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_3yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_3yyyyyx(), B.Cut{2n, B.Dead{}, r5_3yyyyyyx(), r5_3yyyyyyy()}}}}}}}, T.foot(), T.lamps(), r5_3m(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.East{}}, r5_3x(), B.Cut{2n, B.Faces{Game.West{}}, r5_3yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_3yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_3yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_3yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_3yyyyyx(), B.Cut{2n, B.Dead{}, r5_3yyyyyyx(), r5_3yyyyyyy()}}}}}}, T.foot(), T.lamps(), r5_3m(), Nil{}, r5_3xm(), r5_3ym(), r5_3xe(), r5_3ye(), r5_3x_ok(), r5_3y_ok())

def r5_4m() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_4e() -> {r5_4m() == B.meld(T.a5(), T.b4()) : +List<B.Mask>}:
  {==}

def r5_4() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Dead{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Dead{}, B.Sole{1n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 3n}, B.Sole{1n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 3n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Packs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Loads{}, B.Lone{3n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Belts{}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Lets{B.Coal{}}, B.Cut{3n, B.Lets{B.Sand{}}, B.Sole{3n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Tap{3n}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}}}}}}, B.Dark{0n}}}}}}

def r5_4_ok() -> M.Yes(B.check(r5_4(), T.foot(), T.lamps(), r5_4m(), Nil{})):
  {==}

def r5_5m() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_5e() -> {r5_5m() == B.meld(T.a5(), T.b5()) : +List<B.Mask>}:
  {==}

def r5_5() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Dead{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Packs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Loads{}, B.Lone{3n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Sole{3n, Game.North{}, B.Sand{}, B.Starve{B.Sil{}, 0n}, B.Sole{5n, Game.North{}, B.Sand{}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Cut{1n, B.To{3n}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{3n, Game.East{}, 0n}]}, B.Cut{5n, B.To{1n}, B.Starve{B.Coal{}, 0n}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{3n, Game.East{}, 0n}]}}}, B.Starve{B.Coal{}, 0n}}}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Sole{1n, Game.North{}, B.Sand{}, B.Cut{1n, B.To{3n}, B.Leak{B.Sand{}, [B.At{1n, Game.East{}, 0n}, B.At{3n, Game.East{}, 0n}]}, B.Cut{5n, B.To{1n}, B.Starve{B.Coal{}, 0n}, B.Leak{B.Sand{}, [B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{3n, Game.East{}, 0n}]}}}, B.Starve{B.Sand{}, 0n}}}}}}}}}}}}}}}}}}}}}}}, B.Dark{0n}}}}}}

def r5_5_ok() -> M.Yes(B.check(r5_5(), T.foot(), T.lamps(), r5_5m(), Nil{})):
  {==}

def r5_6m() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{5n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_6e() -> {r5_6m() == B.meld(T.a5(), T.b6()) : +List<B.Mask>}:
  {==}

def r5_6xm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{5n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_6xe() -> {r5_6xm() == B.cut(r5_6m(), 2n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_6x() -> B.Tree:
  B.Lone{2n}

def r5_6x_ok() -> M.Yes(B.check(r5_6x(), T.foot(), T.lamps(), r5_6xm(), Nil{})):
  {==}

def r5_6ym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{5n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_6ye() -> {r5_6ym() == B.cut(r5_6m(), 2n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_6yxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{5n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_6yxe() -> {r5_6yxm() == B.cut(r5_6ym(), 2n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_6yx() -> B.Tree:
  B.Lone{2n}

def r5_6yx_ok() -> M.Yes(B.check(r5_6yx(), T.foot(), T.lamps(), r5_6yxm(), Nil{})):
  {==}

def r5_6yym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{5n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_6yye() -> {r5_6yym() == B.cut(r5_6ym(), 2n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_6yy() -> B.Tree:
  B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Faces{Game.East{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.North{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.West{}}, B.Lone{3n}, B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, B.Starve{B.Sil{}, 0n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Sole{1n, Game.North{}, B.Sand{}, B.Leak{B.Sand{}, [B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Packs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Loads{}, B.Lone{2n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.To{3n}, B.Starve{B.Coal{}, 3n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Sole{1n, Game.North{}, B.Sand{}, B.Leak{B.Sand{}, [B.At{1n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Packs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Loads{}, B.Lone{3n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}}, B.Dark{0n}}}}}}}

def r5_6yy_ok() -> M.Yes(B.check(r5_6yy(), T.foot(), T.lamps(), r5_6yym(), Nil{})):
  {==}

def r5_6y_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.West{}}, r5_6yx(), r5_6yy()}, T.foot(), T.lamps(), r5_6ym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.West{}}, r5_6yx(), r5_6yy(), T.foot(), T.lamps(), r5_6ym(), Nil{}, r5_6yxm(), r5_6yym(), r5_6yxe(), r5_6yye(), r5_6yx_ok(), r5_6yy_ok())

def r5_6_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.East{}}, r5_6x(), B.Cut{2n, B.Faces{Game.West{}}, r5_6yx(), r5_6yy()}}, T.foot(), T.lamps(), r5_6m(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.East{}}, r5_6x(), B.Cut{2n, B.Faces{Game.West{}}, r5_6yx(), r5_6yy()}, T.foot(), T.lamps(), r5_6m(), Nil{}, r5_6xm(), r5_6ym(), r5_6xe(), r5_6ye(), r5_6x_ok(), r5_6y_ok())

def r5_7m() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r5_7e() -> {r5_7m() == B.meld(T.a5(), T.b7()) : +List<B.Mask>}:
  {==}

def r5_7xm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r5_7xe() -> {r5_7xm() == B.cut(r5_7m(), 2n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_7x() -> B.Tree:
  B.Lone{2n}

def r5_7x_ok() -> M.Yes(B.check(r5_7x(), T.foot(), T.lamps(), r5_7xm(), Nil{})):
  {==}

def r5_7ym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r5_7ye() -> {r5_7ym() == B.cut(r5_7m(), 2n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_7yxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r5_7yxe() -> {r5_7yxm() == B.cut(r5_7ym(), 2n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_7yx() -> B.Tree:
  B.Lone{2n}

def r5_7yx_ok() -> M.Yes(B.check(r5_7yx(), T.foot(), T.lamps(), r5_7yxm(), Nil{})):
  {==}

def r5_7yym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r5_7yye() -> {r5_7yym() == B.cut(r5_7ym(), 2n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_7yyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r5_7yyxe() -> {r5_7yyxm() == B.cut(r5_7yym(), 2n, B.Faces{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_7yyx() -> B.Tree:
  B.Lone{2n}

def r5_7yyx_ok() -> M.Yes(B.check(r5_7yyx(), T.foot(), T.lamps(), r5_7yyxm(), Nil{})):
  {==}

def r5_7yyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r5_7yyye() -> {r5_7yyym() == B.cut(r5_7yym(), 2n, B.Faces{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_7yyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r5_7yyyxe() -> {r5_7yyyxm() == B.cut(r5_7yyym(), 3n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_7yyyx() -> B.Tree:
  B.Lone{3n}

def r5_7yyyx_ok() -> M.Yes(B.check(r5_7yyyx(), T.foot(), T.lamps(), r5_7yyyxm(), Nil{})):
  {==}

def r5_7yyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r5_7yyyye() -> {r5_7yyyym() == B.cut(r5_7yyym(), 3n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_7yyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.North{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r5_7yyyyxe() -> {r5_7yyyyxm() == B.cut(r5_7yyyym(), 3n, B.Faces{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_7yyyyx() -> B.Tree:
  B.Lone{3n}

def r5_7yyyyx_ok() -> M.Yes(B.check(r5_7yyyyx(), T.foot(), T.lamps(), r5_7yyyyxm(), Nil{})):
  {==}

def r5_7yyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r5_7yyyyye() -> {r5_7yyyyym() == B.cut(r5_7yyyym(), 3n, B.Faces{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_7yyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r5_7yyyyyxe() -> {r5_7yyyyyxm() == B.cut(r5_7yyyyym(), 3n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_7yyyyyx() -> B.Tree:
  B.Lone{3n}

def r5_7yyyyyx_ok() -> M.Yes(B.check(r5_7yyyyyx(), T.foot(), T.lamps(), r5_7yyyyyxm(), Nil{})):
  {==}

def r5_7yyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r5_7yyyyyye() -> {r5_7yyyyyym() == B.cut(r5_7yyyyym(), 3n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_7yyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r5_7yyyyyyxe() -> {r5_7yyyyyyxm() == B.cut(r5_7yyyyyym(), 3n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r5_7yyyyyyx() -> B.Tree:
  B.Cut{1n, B.To{3n}, B.Starve{B.Sil{}, 0n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{1n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Packs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Loads{}, B.Lone{2n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sil{}, 0n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{3n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{4n, B.To{0n}, B.Starve{B.Coal{}, 0n}, B.Sole{4n, Game.South{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{2n, Game.East{}, 0n}]}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{2n, Game.East{}, 0n}]}}}}}}}}}}}}}}}}}}}}}}}}}

def r5_7yyyyyyx_ok() -> M.Yes(B.check(r5_7yyyyyyx(), T.foot(), T.lamps(), r5_7yyyyyyxm(), Nil{})):
  {==}

def r5_7yyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r5_7yyyyyyye() -> {r5_7yyyyyyym() == B.cut(r5_7yyyyyym(), 3n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r5_7yyyyyyy() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Cut{1n, B.To{3n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Packs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Loads{}, B.Lone{3n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Sil{}, 0n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Sole{3n, Game.North{}, B.Sand{}, B.Starve{B.Sil{}, 0n}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{3n, Game.East{}, 0n}]}}}}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}, B.Starve{B.Sil{}, 0n}}, B.Dark{0n}}

def r5_7yyyyyyy_ok() -> M.Yes(B.check(r5_7yyyyyyy(), T.foot(), T.lamps(), r5_7yyyyyyym(), Nil{})):
  {==}

def r5_7yyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Dead{}, r5_7yyyyyyx(), r5_7yyyyyyy()}, T.foot(), T.lamps(), r5_7yyyyyym(), Nil{})):
  C.cut_ok(3n, B.Dead{}, r5_7yyyyyyx(), r5_7yyyyyyy(), T.foot(), T.lamps(), r5_7yyyyyym(), Nil{}, r5_7yyyyyyxm(), r5_7yyyyyyym(), r5_7yyyyyyxe(), r5_7yyyyyyye(), r5_7yyyyyyx_ok(), r5_7yyyyyyy_ok())

def r5_7yyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.West{}}, r5_7yyyyyx(), B.Cut{3n, B.Dead{}, r5_7yyyyyyx(), r5_7yyyyyyy()}}, T.foot(), T.lamps(), r5_7yyyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.West{}}, r5_7yyyyyx(), B.Cut{3n, B.Dead{}, r5_7yyyyyyx(), r5_7yyyyyyy()}, T.foot(), T.lamps(), r5_7yyyyym(), Nil{}, r5_7yyyyyxm(), r5_7yyyyyym(), r5_7yyyyyxe(), r5_7yyyyyye(), r5_7yyyyyx_ok(), r5_7yyyyyy_ok())

def r5_7yyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.North{}}, r5_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_7yyyyyx(), B.Cut{3n, B.Dead{}, r5_7yyyyyyx(), r5_7yyyyyyy()}}}, T.foot(), T.lamps(), r5_7yyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.North{}}, r5_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_7yyyyyx(), B.Cut{3n, B.Dead{}, r5_7yyyyyyx(), r5_7yyyyyyy()}}, T.foot(), T.lamps(), r5_7yyyym(), Nil{}, r5_7yyyyxm(), r5_7yyyyym(), r5_7yyyyxe(), r5_7yyyyye(), r5_7yyyyx_ok(), r5_7yyyyy_ok())

def r5_7yyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.East{}}, r5_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_7yyyyyx(), B.Cut{3n, B.Dead{}, r5_7yyyyyyx(), r5_7yyyyyyy()}}}}, T.foot(), T.lamps(), r5_7yyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.East{}}, r5_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_7yyyyyx(), B.Cut{3n, B.Dead{}, r5_7yyyyyyx(), r5_7yyyyyyy()}}}, T.foot(), T.lamps(), r5_7yyym(), Nil{}, r5_7yyyxm(), r5_7yyyym(), r5_7yyyxe(), r5_7yyyye(), r5_7yyyx_ok(), r5_7yyyy_ok())

def r5_7yy_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.South{}}, r5_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_7yyyyyx(), B.Cut{3n, B.Dead{}, r5_7yyyyyyx(), r5_7yyyyyyy()}}}}}, T.foot(), T.lamps(), r5_7yym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.South{}}, r5_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_7yyyyyx(), B.Cut{3n, B.Dead{}, r5_7yyyyyyx(), r5_7yyyyyyy()}}}}, T.foot(), T.lamps(), r5_7yym(), Nil{}, r5_7yyxm(), r5_7yyym(), r5_7yyxe(), r5_7yyye(), r5_7yyx_ok(), r5_7yyy_ok())

def r5_7y_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.West{}}, r5_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_7yyyyyx(), B.Cut{3n, B.Dead{}, r5_7yyyyyyx(), r5_7yyyyyyy()}}}}}}, T.foot(), T.lamps(), r5_7ym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.West{}}, r5_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_7yyyyyx(), B.Cut{3n, B.Dead{}, r5_7yyyyyyx(), r5_7yyyyyyy()}}}}}, T.foot(), T.lamps(), r5_7ym(), Nil{}, r5_7yxm(), r5_7yym(), r5_7yxe(), r5_7yye(), r5_7yx_ok(), r5_7yy_ok())

def r5_7_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.East{}}, r5_7x(), B.Cut{2n, B.Faces{Game.West{}}, r5_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_7yyyyyx(), B.Cut{3n, B.Dead{}, r5_7yyyyyyx(), r5_7yyyyyyy()}}}}}}}, T.foot(), T.lamps(), r5_7m(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.East{}}, r5_7x(), B.Cut{2n, B.Faces{Game.West{}}, r5_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_7yyyyyx(), B.Cut{3n, B.Dead{}, r5_7yyyyyyx(), r5_7yyyyyyy()}}}}}}, T.foot(), T.lamps(), r5_7m(), Nil{}, r5_7xm(), r5_7ym(), r5_7xe(), r5_7ye(), r5_7x_ok(), r5_7y_ok())

def r5_8m() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_8e() -> {r5_8m() == B.meld(T.a5(), T.b8()) : +List<B.Mask>}:
  {==}

def r5_8xm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_8xe() -> {r5_8xm() == B.cut(r5_8m(), 2n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_8x() -> B.Tree:
  B.Lone{2n}

def r5_8x_ok() -> M.Yes(B.check(r5_8x(), T.foot(), T.lamps(), r5_8xm(), Nil{})):
  {==}

def r5_8ym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_8ye() -> {r5_8ym() == B.cut(r5_8m(), 2n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_8yxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_8yxe() -> {r5_8yxm() == B.cut(r5_8ym(), 2n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_8yx() -> B.Tree:
  B.Lone{2n}

def r5_8yx_ok() -> M.Yes(B.check(r5_8yx(), T.foot(), T.lamps(), r5_8yxm(), Nil{})):
  {==}

def r5_8yym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_8yye() -> {r5_8yym() == B.cut(r5_8ym(), 2n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_8yyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_8yyxe() -> {r5_8yyxm() == B.cut(r5_8yym(), 2n, B.Faces{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_8yyx() -> B.Tree:
  B.Lone{2n}

def r5_8yyx_ok() -> M.Yes(B.check(r5_8yyx(), T.foot(), T.lamps(), r5_8yyxm(), Nil{})):
  {==}

def r5_8yyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_8yyye() -> {r5_8yyym() == B.cut(r5_8yym(), 2n, B.Faces{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_8yyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_8yyyxe() -> {r5_8yyyxm() == B.cut(r5_8yyym(), 3n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_8yyyx() -> B.Tree:
  B.Lone{3n}

def r5_8yyyx_ok() -> M.Yes(B.check(r5_8yyyx(), T.foot(), T.lamps(), r5_8yyyxm(), Nil{})):
  {==}

def r5_8yyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_8yyyye() -> {r5_8yyyym() == B.cut(r5_8yyym(), 3n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_8yyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.North{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_8yyyyxe() -> {r5_8yyyyxm() == B.cut(r5_8yyyym(), 3n, B.Faces{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_8yyyyx() -> B.Tree:
  B.Lone{3n}

def r5_8yyyyx_ok() -> M.Yes(B.check(r5_8yyyyx(), T.foot(), T.lamps(), r5_8yyyyxm(), Nil{})):
  {==}

def r5_8yyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_8yyyyye() -> {r5_8yyyyym() == B.cut(r5_8yyyym(), 3n, B.Faces{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_8yyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_8yyyyyxe() -> {r5_8yyyyyxm() == B.cut(r5_8yyyyym(), 3n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_8yyyyyx() -> B.Tree:
  B.Lone{3n}

def r5_8yyyyyx_ok() -> M.Yes(B.check(r5_8yyyyyx(), T.foot(), T.lamps(), r5_8yyyyyxm(), Nil{})):
  {==}

def r5_8yyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_8yyyyyye() -> {r5_8yyyyyym() == B.cut(r5_8yyyyym(), 3n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_8yyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_8yyyyyyxe() -> {r5_8yyyyyyxm() == B.cut(r5_8yyyyyym(), 2n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r5_8yyyyyyx() -> B.Tree:
  B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Packs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Loads{}, B.Lone{3n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Belts{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 2n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 2n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Lets{B.Coal{}}, B.Cut{3n, B.Lets{B.Sand{}}, B.Sole{1n, Game.North{}, B.Sand{}, B.Tap{3n}, B.Sole{3n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Tap{3n}}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}}}}}

def r5_8yyyyyyx_ok() -> M.Yes(B.check(r5_8yyyyyyx(), T.foot(), T.lamps(), r5_8yyyyyyxm(), Nil{})):
  {==}

def r5_8yyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_8yyyyyyye() -> {r5_8yyyyyyym() == B.cut(r5_8yyyyyym(), 2n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r5_8yyyyyyy() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Packs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Loads{}, B.Lone{2n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 2n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 2n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Lets{B.Coal{}}, B.Cut{2n, B.Lets{B.Sand{}}, B.Sole{1n, Game.North{}, B.Sand{}, B.Tap{2n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Tap{2n}}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}}}}, B.Dark{0n}}

def r5_8yyyyyyy_ok() -> M.Yes(B.check(r5_8yyyyyyy(), T.foot(), T.lamps(), r5_8yyyyyyym(), Nil{})):
  {==}

def r5_8yyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Dead{}, r5_8yyyyyyx(), r5_8yyyyyyy()}, T.foot(), T.lamps(), r5_8yyyyyym(), Nil{})):
  C.cut_ok(2n, B.Dead{}, r5_8yyyyyyx(), r5_8yyyyyyy(), T.foot(), T.lamps(), r5_8yyyyyym(), Nil{}, r5_8yyyyyyxm(), r5_8yyyyyyym(), r5_8yyyyyyxe(), r5_8yyyyyyye(), r5_8yyyyyyx_ok(), r5_8yyyyyyy_ok())

def r5_8yyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.West{}}, r5_8yyyyyx(), B.Cut{2n, B.Dead{}, r5_8yyyyyyx(), r5_8yyyyyyy()}}, T.foot(), T.lamps(), r5_8yyyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.West{}}, r5_8yyyyyx(), B.Cut{2n, B.Dead{}, r5_8yyyyyyx(), r5_8yyyyyyy()}, T.foot(), T.lamps(), r5_8yyyyym(), Nil{}, r5_8yyyyyxm(), r5_8yyyyyym(), r5_8yyyyyxe(), r5_8yyyyyye(), r5_8yyyyyx_ok(), r5_8yyyyyy_ok())

def r5_8yyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.North{}}, r5_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_8yyyyyx(), B.Cut{2n, B.Dead{}, r5_8yyyyyyx(), r5_8yyyyyyy()}}}, T.foot(), T.lamps(), r5_8yyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.North{}}, r5_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_8yyyyyx(), B.Cut{2n, B.Dead{}, r5_8yyyyyyx(), r5_8yyyyyyy()}}, T.foot(), T.lamps(), r5_8yyyym(), Nil{}, r5_8yyyyxm(), r5_8yyyyym(), r5_8yyyyxe(), r5_8yyyyye(), r5_8yyyyx_ok(), r5_8yyyyy_ok())

def r5_8yyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.East{}}, r5_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_8yyyyyx(), B.Cut{2n, B.Dead{}, r5_8yyyyyyx(), r5_8yyyyyyy()}}}}, T.foot(), T.lamps(), r5_8yyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.East{}}, r5_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_8yyyyyx(), B.Cut{2n, B.Dead{}, r5_8yyyyyyx(), r5_8yyyyyyy()}}}, T.foot(), T.lamps(), r5_8yyym(), Nil{}, r5_8yyyxm(), r5_8yyyym(), r5_8yyyxe(), r5_8yyyye(), r5_8yyyx_ok(), r5_8yyyy_ok())

def r5_8yy_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.South{}}, r5_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_8yyyyyx(), B.Cut{2n, B.Dead{}, r5_8yyyyyyx(), r5_8yyyyyyy()}}}}}, T.foot(), T.lamps(), r5_8yym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.South{}}, r5_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_8yyyyyx(), B.Cut{2n, B.Dead{}, r5_8yyyyyyx(), r5_8yyyyyyy()}}}}, T.foot(), T.lamps(), r5_8yym(), Nil{}, r5_8yyxm(), r5_8yyym(), r5_8yyxe(), r5_8yyye(), r5_8yyx_ok(), r5_8yyy_ok())

def r5_8y_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.West{}}, r5_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_8yyyyyx(), B.Cut{2n, B.Dead{}, r5_8yyyyyyx(), r5_8yyyyyyy()}}}}}}, T.foot(), T.lamps(), r5_8ym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.West{}}, r5_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_8yyyyyx(), B.Cut{2n, B.Dead{}, r5_8yyyyyyx(), r5_8yyyyyyy()}}}}}, T.foot(), T.lamps(), r5_8ym(), Nil{}, r5_8yxm(), r5_8yym(), r5_8yxe(), r5_8yye(), r5_8yx_ok(), r5_8yy_ok())

def r5_8_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.East{}}, r5_8x(), B.Cut{2n, B.Faces{Game.West{}}, r5_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_8yyyyyx(), B.Cut{2n, B.Dead{}, r5_8yyyyyyx(), r5_8yyyyyyy()}}}}}}}, T.foot(), T.lamps(), r5_8m(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.East{}}, r5_8x(), B.Cut{2n, B.Faces{Game.West{}}, r5_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_8yyyyyx(), B.Cut{2n, B.Dead{}, r5_8yyyyyyx(), r5_8yyyyyyy()}}}}}}, T.foot(), T.lamps(), r5_8m(), Nil{}, r5_8xm(), r5_8ym(), r5_8xe(), r5_8ye(), r5_8x_ok(), r5_8y_ok())

def r5_9m() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r5_9e() -> {r5_9m() == B.meld(T.a5(), T.b9()) : +List<B.Mask>}:
  {==}

def r5_9() -> B.Tree:
  B.Cut{1n, B.To{3n}, B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Dead{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 3n}}}}}}}}}}, B.Dark{0n}}}}}}, B.Starve{B.Sil{}, 0n}}

def r5_9_ok() -> M.Yes(B.check(r5_9(), T.foot(), T.lamps(), r5_9m(), Nil{})):
  {==}

def r5_10m() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r5_10e() -> {r5_10m() == B.meld(T.a5(), T.b10()) : +List<B.Mask>}:
  {==}

def r5_10xm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r5_10xe() -> {r5_10xm() == B.cut(r5_10m(), 2n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_10x() -> B.Tree:
  B.Lone{2n}

def r5_10x_ok() -> M.Yes(B.check(r5_10x(), T.foot(), T.lamps(), r5_10xm(), Nil{})):
  {==}

def r5_10ym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r5_10ye() -> {r5_10ym() == B.cut(r5_10m(), 2n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_10yxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r5_10yxe() -> {r5_10yxm() == B.cut(r5_10ym(), 2n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_10yx() -> B.Tree:
  B.Lone{2n}

def r5_10yx_ok() -> M.Yes(B.check(r5_10yx(), T.foot(), T.lamps(), r5_10yxm(), Nil{})):
  {==}

def r5_10yym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r5_10yye() -> {r5_10yym() == B.cut(r5_10ym(), 2n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_10yyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r5_10yyxe() -> {r5_10yyxm() == B.cut(r5_10yym(), 2n, B.Faces{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_10yyx() -> B.Tree:
  B.Lone{2n}

def r5_10yyx_ok() -> M.Yes(B.check(r5_10yyx(), T.foot(), T.lamps(), r5_10yyxm(), Nil{})):
  {==}

def r5_10yyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r5_10yyye() -> {r5_10yyym() == B.cut(r5_10yym(), 2n, B.Faces{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_10yyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r5_10yyyxe() -> {r5_10yyyxm() == B.cut(r5_10yyym(), 3n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_10yyyx() -> B.Tree:
  B.Lone{3n}

def r5_10yyyx_ok() -> M.Yes(B.check(r5_10yyyx(), T.foot(), T.lamps(), r5_10yyyxm(), Nil{})):
  {==}

def r5_10yyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r5_10yyyye() -> {r5_10yyyym() == B.cut(r5_10yyym(), 3n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_10yyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.North{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r5_10yyyyxe() -> {r5_10yyyyxm() == B.cut(r5_10yyyym(), 3n, B.Faces{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_10yyyyx() -> B.Tree:
  B.Lone{3n}

def r5_10yyyyx_ok() -> M.Yes(B.check(r5_10yyyyx(), T.foot(), T.lamps(), r5_10yyyyxm(), Nil{})):
  {==}

def r5_10yyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r5_10yyyyye() -> {r5_10yyyyym() == B.cut(r5_10yyyym(), 3n, B.Faces{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_10yyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r5_10yyyyyxe() -> {r5_10yyyyyxm() == B.cut(r5_10yyyyym(), 3n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_10yyyyyx() -> B.Tree:
  B.Lone{3n}

def r5_10yyyyyx_ok() -> M.Yes(B.check(r5_10yyyyyx(), T.foot(), T.lamps(), r5_10yyyyyxm(), Nil{})):
  {==}

def r5_10yyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r5_10yyyyyye() -> {r5_10yyyyyym() == B.cut(r5_10yyyyym(), 3n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_10yyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r5_10yyyyyyxe() -> {r5_10yyyyyyxm() == B.cut(r5_10yyyyyym(), 3n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r5_10yyyyyyx() -> B.Tree:
  B.Cut{1n, B.To{3n}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Packs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Loads{}, B.Lone{2n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{3n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{4n, B.Gates{}, B.Starve{B.Sil{}, 0n}, B.Cut{4n, B.Unls{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Belts{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Sole{1n, Game.North{}, B.Sand{}, B.Cut{2n, B.Lets{B.Coal{}}, B.Cut{2n, B.Lets{B.Sand{}}, B.Tap{2n}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Sand{}, 0n}}}}}}}}}}}}}}}}}}}}}}}}}}}

def r5_10yyyyyyx_ok() -> M.Yes(B.check(r5_10yyyyyyx(), T.foot(), T.lamps(), r5_10yyyyyyxm(), Nil{})):
  {==}

def r5_10yyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r5_10yyyyyyye() -> {r5_10yyyyyyym() == B.cut(r5_10yyyyyym(), 3n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r5_10yyyyyyy() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.To{3n}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Packs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Loads{}, B.Lone{3n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Cut{4n, B.Gates{}, B.Starve{B.Sil{}, 0n}, B.Cut{4n, B.Unls{}, B.Starve{B.Sil{}, 0n}, B.Starve{B.Sil{}, 0n}}}}}}}}}}}}}}}, B.Dark{0n}}

def r5_10yyyyyyy_ok() -> M.Yes(B.check(r5_10yyyyyyy(), T.foot(), T.lamps(), r5_10yyyyyyym(), Nil{})):
  {==}

def r5_10yyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Dead{}, r5_10yyyyyyx(), r5_10yyyyyyy()}, T.foot(), T.lamps(), r5_10yyyyyym(), Nil{})):
  C.cut_ok(3n, B.Dead{}, r5_10yyyyyyx(), r5_10yyyyyyy(), T.foot(), T.lamps(), r5_10yyyyyym(), Nil{}, r5_10yyyyyyxm(), r5_10yyyyyyym(), r5_10yyyyyyxe(), r5_10yyyyyyye(), r5_10yyyyyyx_ok(), r5_10yyyyyyy_ok())

def r5_10yyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.West{}}, r5_10yyyyyx(), B.Cut{3n, B.Dead{}, r5_10yyyyyyx(), r5_10yyyyyyy()}}, T.foot(), T.lamps(), r5_10yyyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.West{}}, r5_10yyyyyx(), B.Cut{3n, B.Dead{}, r5_10yyyyyyx(), r5_10yyyyyyy()}, T.foot(), T.lamps(), r5_10yyyyym(), Nil{}, r5_10yyyyyxm(), r5_10yyyyyym(), r5_10yyyyyxe(), r5_10yyyyyye(), r5_10yyyyyx_ok(), r5_10yyyyyy_ok())

def r5_10yyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.North{}}, r5_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_10yyyyyx(), B.Cut{3n, B.Dead{}, r5_10yyyyyyx(), r5_10yyyyyyy()}}}, T.foot(), T.lamps(), r5_10yyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.North{}}, r5_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_10yyyyyx(), B.Cut{3n, B.Dead{}, r5_10yyyyyyx(), r5_10yyyyyyy()}}, T.foot(), T.lamps(), r5_10yyyym(), Nil{}, r5_10yyyyxm(), r5_10yyyyym(), r5_10yyyyxe(), r5_10yyyyye(), r5_10yyyyx_ok(), r5_10yyyyy_ok())

def r5_10yyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.East{}}, r5_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_10yyyyyx(), B.Cut{3n, B.Dead{}, r5_10yyyyyyx(), r5_10yyyyyyy()}}}}, T.foot(), T.lamps(), r5_10yyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.East{}}, r5_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_10yyyyyx(), B.Cut{3n, B.Dead{}, r5_10yyyyyyx(), r5_10yyyyyyy()}}}, T.foot(), T.lamps(), r5_10yyym(), Nil{}, r5_10yyyxm(), r5_10yyyym(), r5_10yyyxe(), r5_10yyyye(), r5_10yyyx_ok(), r5_10yyyy_ok())

def r5_10yy_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.South{}}, r5_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_10yyyyyx(), B.Cut{3n, B.Dead{}, r5_10yyyyyyx(), r5_10yyyyyyy()}}}}}, T.foot(), T.lamps(), r5_10yym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.South{}}, r5_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_10yyyyyx(), B.Cut{3n, B.Dead{}, r5_10yyyyyyx(), r5_10yyyyyyy()}}}}, T.foot(), T.lamps(), r5_10yym(), Nil{}, r5_10yyxm(), r5_10yyym(), r5_10yyxe(), r5_10yyye(), r5_10yyx_ok(), r5_10yyy_ok())

def r5_10y_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.West{}}, r5_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_10yyyyyx(), B.Cut{3n, B.Dead{}, r5_10yyyyyyx(), r5_10yyyyyyy()}}}}}}, T.foot(), T.lamps(), r5_10ym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.West{}}, r5_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_10yyyyyx(), B.Cut{3n, B.Dead{}, r5_10yyyyyyx(), r5_10yyyyyyy()}}}}}, T.foot(), T.lamps(), r5_10ym(), Nil{}, r5_10yxm(), r5_10yym(), r5_10yxe(), r5_10yye(), r5_10yx_ok(), r5_10yy_ok())

def r5_10_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.East{}}, r5_10x(), B.Cut{2n, B.Faces{Game.West{}}, r5_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_10yyyyyx(), B.Cut{3n, B.Dead{}, r5_10yyyyyyx(), r5_10yyyyyyy()}}}}}}}, T.foot(), T.lamps(), r5_10m(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.East{}}, r5_10x(), B.Cut{2n, B.Faces{Game.West{}}, r5_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_10yyyyyx(), B.Cut{3n, B.Dead{}, r5_10yyyyyyx(), r5_10yyyyyyy()}}}}}}, T.foot(), T.lamps(), r5_10m(), Nil{}, r5_10xm(), r5_10ym(), r5_10xe(), r5_10ye(), r5_10x_ok(), r5_10y_ok())

def r5_11m() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_11e() -> {r5_11m() == B.meld(T.a5(), T.b11()) : +List<B.Mask>}:
  {==}

def r5_11xm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_11xe() -> {r5_11xm() == B.cut(r5_11m(), 2n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_11x() -> B.Tree:
  B.Lone{2n}

def r5_11x_ok() -> M.Yes(B.check(r5_11x(), T.foot(), T.lamps(), r5_11xm(), Nil{})):
  {==}

def r5_11ym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_11ye() -> {r5_11ym() == B.cut(r5_11m(), 2n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_11yxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_11yxe() -> {r5_11yxm() == B.cut(r5_11ym(), 2n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_11yx() -> B.Tree:
  B.Lone{2n}

def r5_11yx_ok() -> M.Yes(B.check(r5_11yx(), T.foot(), T.lamps(), r5_11yxm(), Nil{})):
  {==}

def r5_11yym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_11yye() -> {r5_11yym() == B.cut(r5_11ym(), 2n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_11yyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_11yyxe() -> {r5_11yyxm() == B.cut(r5_11yym(), 2n, B.Faces{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_11yyx() -> B.Tree:
  B.Lone{2n}

def r5_11yyx_ok() -> M.Yes(B.check(r5_11yyx(), T.foot(), T.lamps(), r5_11yyxm(), Nil{})):
  {==}

def r5_11yyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_11yyye() -> {r5_11yyym() == B.cut(r5_11yym(), 2n, B.Faces{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_11yyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_11yyyxe() -> {r5_11yyyxm() == B.cut(r5_11yyym(), 3n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_11yyyx() -> B.Tree:
  B.Lone{3n}

def r5_11yyyx_ok() -> M.Yes(B.check(r5_11yyyx(), T.foot(), T.lamps(), r5_11yyyxm(), Nil{})):
  {==}

def r5_11yyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_11yyyye() -> {r5_11yyyym() == B.cut(r5_11yyym(), 3n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_11yyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.North{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_11yyyyxe() -> {r5_11yyyyxm() == B.cut(r5_11yyyym(), 3n, B.Faces{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_11yyyyx() -> B.Tree:
  B.Lone{3n}

def r5_11yyyyx_ok() -> M.Yes(B.check(r5_11yyyyx(), T.foot(), T.lamps(), r5_11yyyyxm(), Nil{})):
  {==}

def r5_11yyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_11yyyyye() -> {r5_11yyyyym() == B.cut(r5_11yyyym(), 3n, B.Faces{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_11yyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_11yyyyyxe() -> {r5_11yyyyyxm() == B.cut(r5_11yyyyym(), 3n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r5_11yyyyyx() -> B.Tree:
  B.Lone{3n}

def r5_11yyyyyx_ok() -> M.Yes(B.check(r5_11yyyyyx(), T.foot(), T.lamps(), r5_11yyyyyxm(), Nil{})):
  {==}

def r5_11yyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_11yyyyyye() -> {r5_11yyyyyym() == B.cut(r5_11yyyyym(), 3n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r5_11yyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_11yyyyyyxe() -> {r5_11yyyyyyxm() == B.cut(r5_11yyyyyym(), 3n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r5_11yyyyyyxxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_11yyyyyyxxe() -> {r5_11yyyyyyxxm() == B.cut(r5_11yyyyyyxm(), 1n, B.To{3n}, True{}) : +List<B.Mask>}:
  {==}

def r5_11yyyyyyxx() -> B.Tree:
  B.Starve{B.Sil{}, 0n}

def r5_11yyyyyyxx_ok() -> M.Yes(B.check(r5_11yyyyyyxx(), T.foot(), T.lamps(), r5_11yyyyyyxxm(), Nil{})):
  {==}

def r5_11yyyyyyxym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_11yyyyyyxye() -> {r5_11yyyyyyxym() == B.cut(r5_11yyyyyyxm(), 1n, B.To{3n}, False{}) : +List<B.Mask>}:
  {==}

def r5_11yyyyyyxyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_11yyyyyyxyxe() -> {r5_11yyyyyyxyxm() == B.cut(r5_11yyyyyyxym(), 2n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r5_11yyyyyyxyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r5_11yyyyyyxyx_ok() -> M.Yes(B.check(r5_11yyyyyyxyx(), T.foot(), T.lamps(), r5_11yyyyyyxyxm(), Nil{})):
  {==}

def r5_11yyyyyyxyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_11yyyyyyxyye() -> {r5_11yyyyyyxyym() == B.cut(r5_11yyyyyyxym(), 2n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r5_11yyyyyyxyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_11yyyyyyxyyxe() -> {r5_11yyyyyyxyyxm() == B.cut(r5_11yyyyyyxyym(), 2n, B.Crosses{}, True{}) : +List<B.Mask>}:
  {==}

def r5_11yyyyyyxyyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r5_11yyyyyyxyyx_ok() -> M.Yes(B.check(r5_11yyyyyyxyyx(), T.foot(), T.lamps(), r5_11yyyyyyxyyxm(), Nil{})):
  {==}

def r5_11yyyyyyxyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_11yyyyyyxyyye() -> {r5_11yyyyyyxyyym() == B.cut(r5_11yyyyyyxyym(), 2n, B.Crosses{}, False{}) : +List<B.Mask>}:
  {==}

def r5_11yyyyyyxyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_11yyyyyyxyyyxe() -> {r5_11yyyyyyxyyyxm() == B.cut(r5_11yyyyyyxyyym(), 2n, B.Links{}, True{}) : +List<B.Mask>}:
  {==}

def r5_11yyyyyyxyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r5_11yyyyyyxyyyx_ok() -> M.Yes(B.check(r5_11yyyyyyxyyyx(), T.foot(), T.lamps(), r5_11yyyyyyxyyyxm(), Nil{})):
  {==}

def r5_11yyyyyyxyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_11yyyyyyxyyyye() -> {r5_11yyyyyyxyyyym() == B.cut(r5_11yyyyyyxyyym(), 2n, B.Links{}, False{}) : +List<B.Mask>}:
  {==}

def r5_11yyyyyyxyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Tray{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_11yyyyyyxyyyyxe() -> {r5_11yyyyyyxyyyyxm() == B.cut(r5_11yyyyyyxyyyym(), 2n, B.Packs{}, True{}) : +List<B.Mask>}:
  {==}

def r5_11yyyyyyxyyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r5_11yyyyyyxyyyyx_ok() -> M.Yes(B.check(r5_11yyyyyyxyyyyx(), T.foot(), T.lamps(), r5_11yyyyyyxyyyyxm(), Nil{})):
  {==}

def r5_11yyyyyyxyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_11yyyyyyxyyyyye() -> {r5_11yyyyyyxyyyyym() == B.cut(r5_11yyyyyyxyyyym(), 2n, B.Packs{}, False{}) : +List<B.Mask>}:
  {==}

def r5_11yyyyyyxyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_11yyyyyyxyyyyyxe() -> {r5_11yyyyyyxyyyyyxm() == B.cut(r5_11yyyyyyxyyyyym(), 2n, B.Loads{}, True{}) : +List<B.Mask>}:
  {==}

def r5_11yyyyyyxyyyyyx() -> B.Tree:
  B.Lone{2n}

def r5_11yyyyyyxyyyyyx_ok() -> M.Yes(B.check(r5_11yyyyyyxyyyyyx(), T.foot(), T.lamps(), r5_11yyyyyyxyyyyyxm(), Nil{})):
  {==}

def r5_11yyyyyyxyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_11yyyyyyxyyyyyye() -> {r5_11yyyyyyxyyyyyym() == B.cut(r5_11yyyyyyxyyyyym(), 2n, B.Loads{}, False{}) : +List<B.Mask>}:
  {==}

def r5_11yyyyyyxyyyyyy() -> B.Tree:
  B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{3n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Ends{}, B.Cut{4n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Links{}, B.Cut{4n, B.To{0n}, B.Starve{B.Coal{}, 0n}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Sil{}, 2n}}}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Coal{}, 0n}}}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Sole{1n, Game.North{}, B.Sand{}, B.Cut{2n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Cut{4n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{4n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{4n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{4n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Cut{4n, B.Links{}, B.Cut{4n, B.To{0n}, B.Starve{B.Sand{}, 0n}, B.Cut{5n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Sil{}, 2n}}}, B.Starve{B.Sand{}, 0n}}}}}}, B.Starve{B.Coal{}, 0n}}}, B.Starve{B.Sand{}, 0n}}}}}}, B.Starve{B.Sand{}, 0n}}}}}}}}}}}}

def r5_11yyyyyyxyyyyyy_ok() -> M.Yes(B.check(r5_11yyyyyyxyyyyyy(), T.foot(), T.lamps(), r5_11yyyyyyxyyyyyym(), Nil{})):
  {==}

def r5_11yyyyyyxyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Loads{}, r5_11yyyyyyxyyyyyx(), r5_11yyyyyyxyyyyyy()}, T.foot(), T.lamps(), r5_11yyyyyyxyyyyym(), Nil{})):
  C.cut_ok(2n, B.Loads{}, r5_11yyyyyyxyyyyyx(), r5_11yyyyyyxyyyyyy(), T.foot(), T.lamps(), r5_11yyyyyyxyyyyym(), Nil{}, r5_11yyyyyyxyyyyyxm(), r5_11yyyyyyxyyyyyym(), r5_11yyyyyyxyyyyyxe(), r5_11yyyyyyxyyyyyye(), r5_11yyyyyyxyyyyyx_ok(), r5_11yyyyyyxyyyyyy_ok())

def r5_11yyyyyyxyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Packs{}, r5_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r5_11yyyyyyxyyyyyx(), r5_11yyyyyyxyyyyyy()}}, T.foot(), T.lamps(), r5_11yyyyyyxyyyym(), Nil{})):
  C.cut_ok(2n, B.Packs{}, r5_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r5_11yyyyyyxyyyyyx(), r5_11yyyyyyxyyyyyy()}, T.foot(), T.lamps(), r5_11yyyyyyxyyyym(), Nil{}, r5_11yyyyyyxyyyyxm(), r5_11yyyyyyxyyyyym(), r5_11yyyyyyxyyyyxe(), r5_11yyyyyyxyyyyye(), r5_11yyyyyyxyyyyx_ok(), r5_11yyyyyyxyyyyy_ok())

def r5_11yyyyyyxyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Links{}, r5_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r5_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r5_11yyyyyyxyyyyyx(), r5_11yyyyyyxyyyyyy()}}}, T.foot(), T.lamps(), r5_11yyyyyyxyyym(), Nil{})):
  C.cut_ok(2n, B.Links{}, r5_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r5_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r5_11yyyyyyxyyyyyx(), r5_11yyyyyyxyyyyyy()}}, T.foot(), T.lamps(), r5_11yyyyyyxyyym(), Nil{}, r5_11yyyyyyxyyyxm(), r5_11yyyyyyxyyyym(), r5_11yyyyyyxyyyxe(), r5_11yyyyyyxyyyye(), r5_11yyyyyyxyyyx_ok(), r5_11yyyyyyxyyyy_ok())

def r5_11yyyyyyxyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Crosses{}, r5_11yyyyyyxyyx(), B.Cut{2n, B.Links{}, r5_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r5_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r5_11yyyyyyxyyyyyx(), r5_11yyyyyyxyyyyyy()}}}}, T.foot(), T.lamps(), r5_11yyyyyyxyym(), Nil{})):
  C.cut_ok(2n, B.Crosses{}, r5_11yyyyyyxyyx(), B.Cut{2n, B.Links{}, r5_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r5_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r5_11yyyyyyxyyyyyx(), r5_11yyyyyyxyyyyyy()}}}, T.foot(), T.lamps(), r5_11yyyyyyxyym(), Nil{}, r5_11yyyyyyxyyxm(), r5_11yyyyyyxyyym(), r5_11yyyyyyxyyxe(), r5_11yyyyyyxyyye(), r5_11yyyyyyxyyx_ok(), r5_11yyyyyyxyyy_ok())

def r5_11yyyyyyxy_ok() -> M.Yes(B.check(B.Cut{2n, B.Dead{}, r5_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r5_11yyyyyyxyyx(), B.Cut{2n, B.Links{}, r5_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r5_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r5_11yyyyyyxyyyyyx(), r5_11yyyyyyxyyyyyy()}}}}}, T.foot(), T.lamps(), r5_11yyyyyyxym(), Nil{})):
  C.cut_ok(2n, B.Dead{}, r5_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r5_11yyyyyyxyyx(), B.Cut{2n, B.Links{}, r5_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r5_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r5_11yyyyyyxyyyyyx(), r5_11yyyyyyxyyyyyy()}}}}, T.foot(), T.lamps(), r5_11yyyyyyxym(), Nil{}, r5_11yyyyyyxyxm(), r5_11yyyyyyxyym(), r5_11yyyyyyxyxe(), r5_11yyyyyyxyye(), r5_11yyyyyyxyx_ok(), r5_11yyyyyyxyy_ok())

def r5_11yyyyyyx_ok() -> M.Yes(B.check(B.Cut{1n, B.To{3n}, r5_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r5_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r5_11yyyyyyxyyx(), B.Cut{2n, B.Links{}, r5_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r5_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r5_11yyyyyyxyyyyyx(), r5_11yyyyyyxyyyyyy()}}}}}}, T.foot(), T.lamps(), r5_11yyyyyyxm(), Nil{})):
  C.cut_ok(1n, B.To{3n}, r5_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r5_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r5_11yyyyyyxyyx(), B.Cut{2n, B.Links{}, r5_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r5_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r5_11yyyyyyxyyyyyx(), r5_11yyyyyyxyyyyyy()}}}}}, T.foot(), T.lamps(), r5_11yyyyyyxm(), Nil{}, r5_11yyyyyyxxm(), r5_11yyyyyyxym(), r5_11yyyyyyxxe(), r5_11yyyyyyxye(), r5_11yyyyyyxx_ok(), r5_11yyyyyyxy_ok())

def r5_11yyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r5_11yyyyyyye() -> {r5_11yyyyyyym() == B.cut(r5_11yyyyyym(), 3n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r5_11yyyyyyy() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Packs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Loads{}, B.Lone{3n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Sole{3n, Game.North{}, B.Sand{}, B.Cut{1n, B.To{3n}, B.Starve{B.Sil{}, 0n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}, B.Starve{B.Coal{}, 0n}}}}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Sole{1n, Game.North{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Sole{1n, Game.North{}, B.Sand{}, B.Cut{3n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.To{3n}, B.Cut{3n, B.Ends{}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Sil{}, 0n}, B.Leak{B.Sand{}, [B.At{1n, Game.East{}, 0n}, B.At{3n, Game.East{}, 0n}]}}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Sand{}, 0n}}}}}}, B.Starve{B.Sand{}, 0n}}}}}}}}}}}}}}}}, B.Dark{0n}}

def r5_11yyyyyyy_ok() -> M.Yes(B.check(r5_11yyyyyyy(), T.foot(), T.lamps(), r5_11yyyyyyym(), Nil{})):
  {==}

def r5_11yyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r5_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r5_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r5_11yyyyyyxyyx(), B.Cut{2n, B.Links{}, r5_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r5_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r5_11yyyyyyxyyyyyx(), r5_11yyyyyyxyyyyyy()}}}}}}, r5_11yyyyyyy()}, T.foot(), T.lamps(), r5_11yyyyyym(), Nil{})):
  C.cut_ok(3n, B.Dead{}, B.Cut{1n, B.To{3n}, r5_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r5_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r5_11yyyyyyxyyx(), B.Cut{2n, B.Links{}, r5_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r5_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r5_11yyyyyyxyyyyyx(), r5_11yyyyyyxyyyyyy()}}}}}}, r5_11yyyyyyy(), T.foot(), T.lamps(), r5_11yyyyyym(), Nil{}, r5_11yyyyyyxm(), r5_11yyyyyyym(), r5_11yyyyyyxe(), r5_11yyyyyyye(), r5_11yyyyyyx_ok(), r5_11yyyyyyy_ok())

def r5_11yyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.West{}}, r5_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r5_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r5_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r5_11yyyyyyxyyx(), B.Cut{2n, B.Links{}, r5_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r5_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r5_11yyyyyyxyyyyyx(), r5_11yyyyyyxyyyyyy()}}}}}}, r5_11yyyyyyy()}}, T.foot(), T.lamps(), r5_11yyyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.West{}}, r5_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r5_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r5_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r5_11yyyyyyxyyx(), B.Cut{2n, B.Links{}, r5_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r5_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r5_11yyyyyyxyyyyyx(), r5_11yyyyyyxyyyyyy()}}}}}}, r5_11yyyyyyy()}, T.foot(), T.lamps(), r5_11yyyyym(), Nil{}, r5_11yyyyyxm(), r5_11yyyyyym(), r5_11yyyyyxe(), r5_11yyyyyye(), r5_11yyyyyx_ok(), r5_11yyyyyy_ok())

def r5_11yyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.North{}}, r5_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r5_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r5_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r5_11yyyyyyxyyx(), B.Cut{2n, B.Links{}, r5_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r5_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r5_11yyyyyyxyyyyyx(), r5_11yyyyyyxyyyyyy()}}}}}}, r5_11yyyyyyy()}}}, T.foot(), T.lamps(), r5_11yyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.North{}}, r5_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r5_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r5_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r5_11yyyyyyxyyx(), B.Cut{2n, B.Links{}, r5_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r5_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r5_11yyyyyyxyyyyyx(), r5_11yyyyyyxyyyyyy()}}}}}}, r5_11yyyyyyy()}}, T.foot(), T.lamps(), r5_11yyyym(), Nil{}, r5_11yyyyxm(), r5_11yyyyym(), r5_11yyyyxe(), r5_11yyyyye(), r5_11yyyyx_ok(), r5_11yyyyy_ok())

def r5_11yyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.East{}}, r5_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r5_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r5_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r5_11yyyyyyxyyx(), B.Cut{2n, B.Links{}, r5_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r5_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r5_11yyyyyyxyyyyyx(), r5_11yyyyyyxyyyyyy()}}}}}}, r5_11yyyyyyy()}}}}, T.foot(), T.lamps(), r5_11yyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.East{}}, r5_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r5_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r5_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r5_11yyyyyyxyyx(), B.Cut{2n, B.Links{}, r5_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r5_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r5_11yyyyyyxyyyyyx(), r5_11yyyyyyxyyyyyy()}}}}}}, r5_11yyyyyyy()}}}, T.foot(), T.lamps(), r5_11yyym(), Nil{}, r5_11yyyxm(), r5_11yyyym(), r5_11yyyxe(), r5_11yyyye(), r5_11yyyx_ok(), r5_11yyyy_ok())

def r5_11yy_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.South{}}, r5_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r5_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r5_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r5_11yyyyyyxyyx(), B.Cut{2n, B.Links{}, r5_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r5_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r5_11yyyyyyxyyyyyx(), r5_11yyyyyyxyyyyyy()}}}}}}, r5_11yyyyyyy()}}}}}, T.foot(), T.lamps(), r5_11yym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.South{}}, r5_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r5_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r5_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r5_11yyyyyyxyyx(), B.Cut{2n, B.Links{}, r5_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r5_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r5_11yyyyyyxyyyyyx(), r5_11yyyyyyxyyyyyy()}}}}}}, r5_11yyyyyyy()}}}}, T.foot(), T.lamps(), r5_11yym(), Nil{}, r5_11yyxm(), r5_11yyym(), r5_11yyxe(), r5_11yyye(), r5_11yyx_ok(), r5_11yyy_ok())

def r5_11y_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.West{}}, r5_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r5_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r5_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r5_11yyyyyyxyyx(), B.Cut{2n, B.Links{}, r5_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r5_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r5_11yyyyyyxyyyyyx(), r5_11yyyyyyxyyyyyy()}}}}}}, r5_11yyyyyyy()}}}}}}, T.foot(), T.lamps(), r5_11ym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.West{}}, r5_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r5_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r5_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r5_11yyyyyyxyyx(), B.Cut{2n, B.Links{}, r5_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r5_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r5_11yyyyyyxyyyyyx(), r5_11yyyyyyxyyyyyy()}}}}}}, r5_11yyyyyyy()}}}}}, T.foot(), T.lamps(), r5_11ym(), Nil{}, r5_11yxm(), r5_11yym(), r5_11yxe(), r5_11yye(), r5_11yx_ok(), r5_11yy_ok())

def r5_11_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.East{}}, r5_11x(), B.Cut{2n, B.Faces{Game.West{}}, r5_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r5_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r5_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r5_11yyyyyyxyyx(), B.Cut{2n, B.Links{}, r5_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r5_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r5_11yyyyyyxyyyyyx(), r5_11yyyyyyxyyyyyy()}}}}}}, r5_11yyyyyyy()}}}}}}}, T.foot(), T.lamps(), r5_11m(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.East{}}, r5_11x(), B.Cut{2n, B.Faces{Game.West{}}, r5_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r5_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r5_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r5_11yyyyyyxyyx(), B.Cut{2n, B.Links{}, r5_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r5_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r5_11yyyyyyxyyyyyx(), r5_11yyyyyyxyyyyyy()}}}}}}, r5_11yyyyyyy()}}}}}}, T.foot(), T.lamps(), r5_11m(), Nil{}, r5_11xm(), r5_11ym(), r5_11xe(), r5_11ye(), r5_11x_ok(), r5_11y_ok())

def row5() -> +List<B.Tree>:
  [B.Cut{2n, B.Faces{Game.East{}}, r5_0x(), B.Cut{2n, B.Faces{Game.West{}}, r5_0yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_0yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_0yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_0yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_0yyyyyx(), r5_0yyyyyy()}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r5_1x(), B.Cut{2n, B.Faces{Game.West{}}, r5_1yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_1yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_1yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_1yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_1yyyyyx(), r5_1yyyyyy()}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r5_2x(), B.Cut{2n, B.Faces{Game.West{}}, r5_2yx(), r5_2yy()}}, B.Cut{2n, B.Faces{Game.East{}}, r5_3x(), B.Cut{2n, B.Faces{Game.West{}}, r5_3yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_3yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_3yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_3yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_3yyyyyx(), B.Cut{2n, B.Dead{}, r5_3yyyyyyx(), r5_3yyyyyyy()}}}}}}}, r5_4(), r5_5(), B.Cut{2n, B.Faces{Game.East{}}, r5_6x(), B.Cut{2n, B.Faces{Game.West{}}, r5_6yx(), r5_6yy()}}, B.Cut{2n, B.Faces{Game.East{}}, r5_7x(), B.Cut{2n, B.Faces{Game.West{}}, r5_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_7yyyyyx(), B.Cut{3n, B.Dead{}, r5_7yyyyyyx(), r5_7yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r5_8x(), B.Cut{2n, B.Faces{Game.West{}}, r5_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_8yyyyyx(), B.Cut{2n, B.Dead{}, r5_8yyyyyyx(), r5_8yyyyyyy()}}}}}}}, r5_9(), B.Cut{2n, B.Faces{Game.East{}}, r5_10x(), B.Cut{2n, B.Faces{Game.West{}}, r5_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_10yyyyyx(), B.Cut{3n, B.Dead{}, r5_10yyyyyyx(), r5_10yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r5_11x(), B.Cut{2n, B.Faces{Game.West{}}, r5_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r5_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r5_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r5_11yyyyyyxyyx(), B.Cut{2n, B.Links{}, r5_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r5_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r5_11yyyyyyxyyyyyx(), r5_11yyyyyyxyyyyyy()}}}}}}, r5_11yyyyyyy()}}}}}}}]

def row5_is() -> {[B.Cut{2n, B.Faces{Game.East{}}, r5_0x(), B.Cut{2n, B.Faces{Game.West{}}, r5_0yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_0yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_0yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_0yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_0yyyyyx(), r5_0yyyyyy()}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r5_1x(), B.Cut{2n, B.Faces{Game.West{}}, r5_1yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_1yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_1yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_1yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_1yyyyyx(), r5_1yyyyyy()}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r5_2x(), B.Cut{2n, B.Faces{Game.West{}}, r5_2yx(), r5_2yy()}}, B.Cut{2n, B.Faces{Game.East{}}, r5_3x(), B.Cut{2n, B.Faces{Game.West{}}, r5_3yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_3yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_3yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_3yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_3yyyyyx(), B.Cut{2n, B.Dead{}, r5_3yyyyyyx(), r5_3yyyyyyy()}}}}}}}, r5_4(), r5_5(), B.Cut{2n, B.Faces{Game.East{}}, r5_6x(), B.Cut{2n, B.Faces{Game.West{}}, r5_6yx(), r5_6yy()}}, B.Cut{2n, B.Faces{Game.East{}}, r5_7x(), B.Cut{2n, B.Faces{Game.West{}}, r5_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_7yyyyyx(), B.Cut{3n, B.Dead{}, r5_7yyyyyyx(), r5_7yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r5_8x(), B.Cut{2n, B.Faces{Game.West{}}, r5_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_8yyyyyx(), B.Cut{2n, B.Dead{}, r5_8yyyyyyx(), r5_8yyyyyyy()}}}}}}}, r5_9(), B.Cut{2n, B.Faces{Game.East{}}, r5_10x(), B.Cut{2n, B.Faces{Game.West{}}, r5_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_10yyyyyx(), B.Cut{3n, B.Dead{}, r5_10yyyyyyx(), r5_10yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r5_11x(), B.Cut{2n, B.Faces{Game.West{}}, r5_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r5_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r5_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r5_11yyyyyyxyyx(), B.Cut{2n, B.Links{}, r5_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r5_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r5_11yyyyyyxyyyyyx(), r5_11yyyyyyxyyyyyy()}}}}}}, r5_11yyyyyyy()}}}}}}}] == row5() : +List<B.Tree>}:
  {==}

def row5_bs() -> {[T.b0(), T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()] == T.bs() : +List<+List<B.Mask>>}:
  {==}

def row5_ok() -> M.Yes(B.row(row5(), T.foot(), T.lamps(), T.a5(), T.bs())):
  %row5_is() : M.Yes(B.row(_, T.foot(), T.lamps(), T.a5(), T.bs()))
  %row5_bs() : M.Yes(B.row([B.Cut{2n, B.Faces{Game.East{}}, r5_0x(), B.Cut{2n, B.Faces{Game.West{}}, r5_0yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_0yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_0yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_0yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_0yyyyyx(), r5_0yyyyyy()}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r5_1x(), B.Cut{2n, B.Faces{Game.West{}}, r5_1yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_1yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_1yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_1yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_1yyyyyx(), r5_1yyyyyy()}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r5_2x(), B.Cut{2n, B.Faces{Game.West{}}, r5_2yx(), r5_2yy()}}, B.Cut{2n, B.Faces{Game.East{}}, r5_3x(), B.Cut{2n, B.Faces{Game.West{}}, r5_3yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_3yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_3yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_3yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_3yyyyyx(), B.Cut{2n, B.Dead{}, r5_3yyyyyyx(), r5_3yyyyyyy()}}}}}}}, r5_4(), r5_5(), B.Cut{2n, B.Faces{Game.East{}}, r5_6x(), B.Cut{2n, B.Faces{Game.West{}}, r5_6yx(), r5_6yy()}}, B.Cut{2n, B.Faces{Game.East{}}, r5_7x(), B.Cut{2n, B.Faces{Game.West{}}, r5_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_7yyyyyx(), B.Cut{3n, B.Dead{}, r5_7yyyyyyx(), r5_7yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r5_8x(), B.Cut{2n, B.Faces{Game.West{}}, r5_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_8yyyyyx(), B.Cut{2n, B.Dead{}, r5_8yyyyyyx(), r5_8yyyyyyy()}}}}}}}, r5_9(), B.Cut{2n, B.Faces{Game.East{}}, r5_10x(), B.Cut{2n, B.Faces{Game.West{}}, r5_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_10yyyyyx(), B.Cut{3n, B.Dead{}, r5_10yyyyyyx(), r5_10yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r5_11x(), B.Cut{2n, B.Faces{Game.West{}}, r5_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r5_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r5_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r5_11yyyyyyxyyx(), B.Cut{2n, B.Links{}, r5_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r5_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r5_11yyyyyyxyyyyyx(), r5_11yyyyyyxyyyyyy()}}}}}}, r5_11yyyyyyy()}}}}}}}], T.foot(), T.lamps(), T.a5(), _))
  C.row_ok(B.Cut{2n, B.Faces{Game.East{}}, r5_0x(), B.Cut{2n, B.Faces{Game.West{}}, r5_0yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_0yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_0yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_0yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_0yyyyyx(), r5_0yyyyyy()}}}}}}, [B.Cut{2n, B.Faces{Game.East{}}, r5_1x(), B.Cut{2n, B.Faces{Game.West{}}, r5_1yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_1yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_1yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_1yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_1yyyyyx(), r5_1yyyyyy()}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r5_2x(), B.Cut{2n, B.Faces{Game.West{}}, r5_2yx(), r5_2yy()}}, B.Cut{2n, B.Faces{Game.East{}}, r5_3x(), B.Cut{2n, B.Faces{Game.West{}}, r5_3yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_3yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_3yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_3yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_3yyyyyx(), B.Cut{2n, B.Dead{}, r5_3yyyyyyx(), r5_3yyyyyyy()}}}}}}}, r5_4(), r5_5(), B.Cut{2n, B.Faces{Game.East{}}, r5_6x(), B.Cut{2n, B.Faces{Game.West{}}, r5_6yx(), r5_6yy()}}, B.Cut{2n, B.Faces{Game.East{}}, r5_7x(), B.Cut{2n, B.Faces{Game.West{}}, r5_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_7yyyyyx(), B.Cut{3n, B.Dead{}, r5_7yyyyyyx(), r5_7yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r5_8x(), B.Cut{2n, B.Faces{Game.West{}}, r5_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_8yyyyyx(), B.Cut{2n, B.Dead{}, r5_8yyyyyyx(), r5_8yyyyyyy()}}}}}}}, r5_9(), B.Cut{2n, B.Faces{Game.East{}}, r5_10x(), B.Cut{2n, B.Faces{Game.West{}}, r5_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_10yyyyyx(), B.Cut{3n, B.Dead{}, r5_10yyyyyyx(), r5_10yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r5_11x(), B.Cut{2n, B.Faces{Game.West{}}, r5_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r5_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r5_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r5_11yyyyyyxyyx(), B.Cut{2n, B.Links{}, r5_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r5_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r5_11yyyyyyxyyyyyx(), r5_11yyyyyyxyyyyyy()}}}}}}, r5_11yyyyyyy()}}}}}}}], T.foot(), T.lamps(), T.a5(), T.b0(), [T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r5_0m(), r5_0e(), r5_0_ok(), C.row_ok(B.Cut{2n, B.Faces{Game.East{}}, r5_1x(), B.Cut{2n, B.Faces{Game.West{}}, r5_1yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_1yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_1yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_1yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_1yyyyyx(), r5_1yyyyyy()}}}}}}, [B.Cut{2n, B.Faces{Game.East{}}, r5_2x(), B.Cut{2n, B.Faces{Game.West{}}, r5_2yx(), r5_2yy()}}, B.Cut{2n, B.Faces{Game.East{}}, r5_3x(), B.Cut{2n, B.Faces{Game.West{}}, r5_3yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_3yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_3yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_3yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_3yyyyyx(), B.Cut{2n, B.Dead{}, r5_3yyyyyyx(), r5_3yyyyyyy()}}}}}}}, r5_4(), r5_5(), B.Cut{2n, B.Faces{Game.East{}}, r5_6x(), B.Cut{2n, B.Faces{Game.West{}}, r5_6yx(), r5_6yy()}}, B.Cut{2n, B.Faces{Game.East{}}, r5_7x(), B.Cut{2n, B.Faces{Game.West{}}, r5_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_7yyyyyx(), B.Cut{3n, B.Dead{}, r5_7yyyyyyx(), r5_7yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r5_8x(), B.Cut{2n, B.Faces{Game.West{}}, r5_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_8yyyyyx(), B.Cut{2n, B.Dead{}, r5_8yyyyyyx(), r5_8yyyyyyy()}}}}}}}, r5_9(), B.Cut{2n, B.Faces{Game.East{}}, r5_10x(), B.Cut{2n, B.Faces{Game.West{}}, r5_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_10yyyyyx(), B.Cut{3n, B.Dead{}, r5_10yyyyyyx(), r5_10yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r5_11x(), B.Cut{2n, B.Faces{Game.West{}}, r5_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r5_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r5_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r5_11yyyyyyxyyx(), B.Cut{2n, B.Links{}, r5_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r5_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r5_11yyyyyyxyyyyyx(), r5_11yyyyyyxyyyyyy()}}}}}}, r5_11yyyyyyy()}}}}}}}], T.foot(), T.lamps(), T.a5(), T.b1(), [T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r5_1m(), r5_1e(), r5_1_ok(), C.row_ok(B.Cut{2n, B.Faces{Game.East{}}, r5_2x(), B.Cut{2n, B.Faces{Game.West{}}, r5_2yx(), r5_2yy()}}, [B.Cut{2n, B.Faces{Game.East{}}, r5_3x(), B.Cut{2n, B.Faces{Game.West{}}, r5_3yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_3yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_3yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_3yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_3yyyyyx(), B.Cut{2n, B.Dead{}, r5_3yyyyyyx(), r5_3yyyyyyy()}}}}}}}, r5_4(), r5_5(), B.Cut{2n, B.Faces{Game.East{}}, r5_6x(), B.Cut{2n, B.Faces{Game.West{}}, r5_6yx(), r5_6yy()}}, B.Cut{2n, B.Faces{Game.East{}}, r5_7x(), B.Cut{2n, B.Faces{Game.West{}}, r5_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_7yyyyyx(), B.Cut{3n, B.Dead{}, r5_7yyyyyyx(), r5_7yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r5_8x(), B.Cut{2n, B.Faces{Game.West{}}, r5_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_8yyyyyx(), B.Cut{2n, B.Dead{}, r5_8yyyyyyx(), r5_8yyyyyyy()}}}}}}}, r5_9(), B.Cut{2n, B.Faces{Game.East{}}, r5_10x(), B.Cut{2n, B.Faces{Game.West{}}, r5_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_10yyyyyx(), B.Cut{3n, B.Dead{}, r5_10yyyyyyx(), r5_10yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r5_11x(), B.Cut{2n, B.Faces{Game.West{}}, r5_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r5_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r5_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r5_11yyyyyyxyyx(), B.Cut{2n, B.Links{}, r5_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r5_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r5_11yyyyyyxyyyyyx(), r5_11yyyyyyxyyyyyy()}}}}}}, r5_11yyyyyyy()}}}}}}}], T.foot(), T.lamps(), T.a5(), T.b2(), [T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r5_2m(), r5_2e(), r5_2_ok(), C.row_ok(B.Cut{2n, B.Faces{Game.East{}}, r5_3x(), B.Cut{2n, B.Faces{Game.West{}}, r5_3yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_3yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_3yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_3yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_3yyyyyx(), B.Cut{2n, B.Dead{}, r5_3yyyyyyx(), r5_3yyyyyyy()}}}}}}}, [r5_4(), r5_5(), B.Cut{2n, B.Faces{Game.East{}}, r5_6x(), B.Cut{2n, B.Faces{Game.West{}}, r5_6yx(), r5_6yy()}}, B.Cut{2n, B.Faces{Game.East{}}, r5_7x(), B.Cut{2n, B.Faces{Game.West{}}, r5_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_7yyyyyx(), B.Cut{3n, B.Dead{}, r5_7yyyyyyx(), r5_7yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r5_8x(), B.Cut{2n, B.Faces{Game.West{}}, r5_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_8yyyyyx(), B.Cut{2n, B.Dead{}, r5_8yyyyyyx(), r5_8yyyyyyy()}}}}}}}, r5_9(), B.Cut{2n, B.Faces{Game.East{}}, r5_10x(), B.Cut{2n, B.Faces{Game.West{}}, r5_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_10yyyyyx(), B.Cut{3n, B.Dead{}, r5_10yyyyyyx(), r5_10yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r5_11x(), B.Cut{2n, B.Faces{Game.West{}}, r5_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r5_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r5_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r5_11yyyyyyxyyx(), B.Cut{2n, B.Links{}, r5_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r5_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r5_11yyyyyyxyyyyyx(), r5_11yyyyyyxyyyyyy()}}}}}}, r5_11yyyyyyy()}}}}}}}], T.foot(), T.lamps(), T.a5(), T.b3(), [T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r5_3m(), r5_3e(), r5_3_ok(), C.row_ok(r5_4(), [r5_5(), B.Cut{2n, B.Faces{Game.East{}}, r5_6x(), B.Cut{2n, B.Faces{Game.West{}}, r5_6yx(), r5_6yy()}}, B.Cut{2n, B.Faces{Game.East{}}, r5_7x(), B.Cut{2n, B.Faces{Game.West{}}, r5_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_7yyyyyx(), B.Cut{3n, B.Dead{}, r5_7yyyyyyx(), r5_7yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r5_8x(), B.Cut{2n, B.Faces{Game.West{}}, r5_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_8yyyyyx(), B.Cut{2n, B.Dead{}, r5_8yyyyyyx(), r5_8yyyyyyy()}}}}}}}, r5_9(), B.Cut{2n, B.Faces{Game.East{}}, r5_10x(), B.Cut{2n, B.Faces{Game.West{}}, r5_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_10yyyyyx(), B.Cut{3n, B.Dead{}, r5_10yyyyyyx(), r5_10yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r5_11x(), B.Cut{2n, B.Faces{Game.West{}}, r5_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r5_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r5_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r5_11yyyyyyxyyx(), B.Cut{2n, B.Links{}, r5_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r5_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r5_11yyyyyyxyyyyyx(), r5_11yyyyyyxyyyyyy()}}}}}}, r5_11yyyyyyy()}}}}}}}], T.foot(), T.lamps(), T.a5(), T.b4(), [T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r5_4m(), r5_4e(), r5_4_ok(), C.row_ok(r5_5(), [B.Cut{2n, B.Faces{Game.East{}}, r5_6x(), B.Cut{2n, B.Faces{Game.West{}}, r5_6yx(), r5_6yy()}}, B.Cut{2n, B.Faces{Game.East{}}, r5_7x(), B.Cut{2n, B.Faces{Game.West{}}, r5_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_7yyyyyx(), B.Cut{3n, B.Dead{}, r5_7yyyyyyx(), r5_7yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r5_8x(), B.Cut{2n, B.Faces{Game.West{}}, r5_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_8yyyyyx(), B.Cut{2n, B.Dead{}, r5_8yyyyyyx(), r5_8yyyyyyy()}}}}}}}, r5_9(), B.Cut{2n, B.Faces{Game.East{}}, r5_10x(), B.Cut{2n, B.Faces{Game.West{}}, r5_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_10yyyyyx(), B.Cut{3n, B.Dead{}, r5_10yyyyyyx(), r5_10yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r5_11x(), B.Cut{2n, B.Faces{Game.West{}}, r5_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r5_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r5_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r5_11yyyyyyxyyx(), B.Cut{2n, B.Links{}, r5_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r5_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r5_11yyyyyyxyyyyyx(), r5_11yyyyyyxyyyyyy()}}}}}}, r5_11yyyyyyy()}}}}}}}], T.foot(), T.lamps(), T.a5(), T.b5(), [T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r5_5m(), r5_5e(), r5_5_ok(), C.row_ok(B.Cut{2n, B.Faces{Game.East{}}, r5_6x(), B.Cut{2n, B.Faces{Game.West{}}, r5_6yx(), r5_6yy()}}, [B.Cut{2n, B.Faces{Game.East{}}, r5_7x(), B.Cut{2n, B.Faces{Game.West{}}, r5_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_7yyyyyx(), B.Cut{3n, B.Dead{}, r5_7yyyyyyx(), r5_7yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r5_8x(), B.Cut{2n, B.Faces{Game.West{}}, r5_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_8yyyyyx(), B.Cut{2n, B.Dead{}, r5_8yyyyyyx(), r5_8yyyyyyy()}}}}}}}, r5_9(), B.Cut{2n, B.Faces{Game.East{}}, r5_10x(), B.Cut{2n, B.Faces{Game.West{}}, r5_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_10yyyyyx(), B.Cut{3n, B.Dead{}, r5_10yyyyyyx(), r5_10yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r5_11x(), B.Cut{2n, B.Faces{Game.West{}}, r5_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r5_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r5_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r5_11yyyyyyxyyx(), B.Cut{2n, B.Links{}, r5_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r5_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r5_11yyyyyyxyyyyyx(), r5_11yyyyyyxyyyyyy()}}}}}}, r5_11yyyyyyy()}}}}}}}], T.foot(), T.lamps(), T.a5(), T.b6(), [T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r5_6m(), r5_6e(), r5_6_ok(), C.row_ok(B.Cut{2n, B.Faces{Game.East{}}, r5_7x(), B.Cut{2n, B.Faces{Game.West{}}, r5_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_7yyyyyx(), B.Cut{3n, B.Dead{}, r5_7yyyyyyx(), r5_7yyyyyyy()}}}}}}}, [B.Cut{2n, B.Faces{Game.East{}}, r5_8x(), B.Cut{2n, B.Faces{Game.West{}}, r5_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_8yyyyyx(), B.Cut{2n, B.Dead{}, r5_8yyyyyyx(), r5_8yyyyyyy()}}}}}}}, r5_9(), B.Cut{2n, B.Faces{Game.East{}}, r5_10x(), B.Cut{2n, B.Faces{Game.West{}}, r5_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_10yyyyyx(), B.Cut{3n, B.Dead{}, r5_10yyyyyyx(), r5_10yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r5_11x(), B.Cut{2n, B.Faces{Game.West{}}, r5_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r5_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r5_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r5_11yyyyyyxyyx(), B.Cut{2n, B.Links{}, r5_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r5_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r5_11yyyyyyxyyyyyx(), r5_11yyyyyyxyyyyyy()}}}}}}, r5_11yyyyyyy()}}}}}}}], T.foot(), T.lamps(), T.a5(), T.b7(), [T.b8(), T.b9(), T.b10(), T.b11()], r5_7m(), r5_7e(), r5_7_ok(), C.row_ok(B.Cut{2n, B.Faces{Game.East{}}, r5_8x(), B.Cut{2n, B.Faces{Game.West{}}, r5_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_8yyyyyx(), B.Cut{2n, B.Dead{}, r5_8yyyyyyx(), r5_8yyyyyyy()}}}}}}}, [r5_9(), B.Cut{2n, B.Faces{Game.East{}}, r5_10x(), B.Cut{2n, B.Faces{Game.West{}}, r5_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_10yyyyyx(), B.Cut{3n, B.Dead{}, r5_10yyyyyyx(), r5_10yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r5_11x(), B.Cut{2n, B.Faces{Game.West{}}, r5_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r5_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r5_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r5_11yyyyyyxyyx(), B.Cut{2n, B.Links{}, r5_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r5_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r5_11yyyyyyxyyyyyx(), r5_11yyyyyyxyyyyyy()}}}}}}, r5_11yyyyyyy()}}}}}}}], T.foot(), T.lamps(), T.a5(), T.b8(), [T.b9(), T.b10(), T.b11()], r5_8m(), r5_8e(), r5_8_ok(), C.row_ok(r5_9(), [B.Cut{2n, B.Faces{Game.East{}}, r5_10x(), B.Cut{2n, B.Faces{Game.West{}}, r5_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_10yyyyyx(), B.Cut{3n, B.Dead{}, r5_10yyyyyyx(), r5_10yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r5_11x(), B.Cut{2n, B.Faces{Game.West{}}, r5_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r5_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r5_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r5_11yyyyyyxyyx(), B.Cut{2n, B.Links{}, r5_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r5_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r5_11yyyyyyxyyyyyx(), r5_11yyyyyyxyyyyyy()}}}}}}, r5_11yyyyyyy()}}}}}}}], T.foot(), T.lamps(), T.a5(), T.b9(), [T.b10(), T.b11()], r5_9m(), r5_9e(), r5_9_ok(), C.row_ok(B.Cut{2n, B.Faces{Game.East{}}, r5_10x(), B.Cut{2n, B.Faces{Game.West{}}, r5_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_10yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_10yyyyyx(), B.Cut{3n, B.Dead{}, r5_10yyyyyyx(), r5_10yyyyyyy()}}}}}}}, [B.Cut{2n, B.Faces{Game.East{}}, r5_11x(), B.Cut{2n, B.Faces{Game.West{}}, r5_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r5_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r5_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r5_11yyyyyyxyyx(), B.Cut{2n, B.Links{}, r5_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r5_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r5_11yyyyyyxyyyyyx(), r5_11yyyyyyxyyyyyy()}}}}}}, r5_11yyyyyyy()}}}}}}}], T.foot(), T.lamps(), T.a5(), T.b10(), [T.b11()], r5_10m(), r5_10e(), r5_10_ok(), C.row_ok(B.Cut{2n, B.Faces{Game.East{}}, r5_11x(), B.Cut{2n, B.Faces{Game.West{}}, r5_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r5_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r5_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r5_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r5_11yyyyyx(), B.Cut{3n, B.Dead{}, B.Cut{1n, B.To{3n}, r5_11yyyyyyxx(), B.Cut{2n, B.Dead{}, r5_11yyyyyyxyx(), B.Cut{2n, B.Crosses{}, r5_11yyyyyyxyyx(), B.Cut{2n, B.Links{}, r5_11yyyyyyxyyyx(), B.Cut{2n, B.Packs{}, r5_11yyyyyyxyyyyx(), B.Cut{2n, B.Loads{}, r5_11yyyyyyxyyyyyx(), r5_11yyyyyyxyyyyyy()}}}}}}, r5_11yyyyyyy()}}}}}}}, [], T.foot(), T.lamps(), T.a5(), T.b11(), [], r5_11m(), r5_11e(), r5_11_ok(), {==}))))))))))))
