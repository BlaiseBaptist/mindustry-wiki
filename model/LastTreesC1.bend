import Base
import ./Game.bend as Game
import ./LastBoard.bend as B
import ./LastCheck.bend as C
import ./Machine.bend as M
import ./LastTreesC.bend as T

# The trees for one drawing of four smelters: a pair of boxes each.
# Printed by explore/columns/emit.py; the kernel checks it.

def r2_0m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_0e() -> {r2_0m() == B.meld(T.a2(), T.b0()) : +List<B.Mask>}:
  {==}

def r2_0() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Faces{Game.East{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.North{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.West{}}, B.Lone{3n}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Starve{B.Coal{}, 0n}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}, B.Dark{0n}}}}}}}}}

def r2_0_ok() -> M.Yes(B.check(r2_0(), T.foot(), T.lamps(), r2_0m(), Nil{})):
  {==}

def r2_1m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}, B.Tray{}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_1e() -> {r2_1m() == B.meld(T.a2(), T.b1()) : +List<B.Mask>}:
  {==}

def r2_1() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Faces{Game.East{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.North{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.West{}}, B.Lone{3n}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Starve{B.Coal{}, 0n}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}, B.Dark{0n}}}}}}}}}

def r2_1_ok() -> M.Yes(B.check(r2_1(), T.foot(), T.lamps(), r2_1m(), Nil{})):
  {==}

def r2_2m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{4n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_2e() -> {r2_2m() == B.meld(T.a2(), T.b2()) : +List<B.Mask>}:
  {==}

def r2_2() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Faces{Game.East{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.North{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.West{}}, B.Lone{3n}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Cut{3n, B.Aims{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}, B.Dark{0n}}}}}}}}}

def r2_2_ok() -> M.Yes(B.check(r2_2(), T.foot(), T.lamps(), r2_2m(), Nil{})):
  {==}

def r2_3m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_3e() -> {r2_3m() == B.meld(T.a2(), T.b3()) : +List<B.Mask>}:
  {==}

def r2_3() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Faces{Game.East{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.North{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.West{}}, B.Lone{3n}, B.Cut{2n, B.To{0n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Sole{2n, Game.South{}, B.Sand{}, B.Leak{B.Sand{}, [B.At{2n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Dark{0n}}}}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Cut{3n, B.Aims{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Aims{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Aims{Game.West{}}, B.Cut{3n, B.To{1n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Starve{B.Coal{}, 0n}}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}, B.Dark{0n}}}}}}}}}}

def r2_3_ok() -> M.Yes(B.check(r2_3(), T.foot(), T.lamps(), r2_3m(), Nil{})):
  {==}

def r2_4m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_4e() -> {r2_4m() == B.meld(T.a2(), T.b4()) : +List<B.Mask>}:
  {==}

def r2_4xm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_4xe() -> {r2_4xm() == B.cut(r2_4m(), 2n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r2_4x() -> B.Tree:
  B.Lone{2n}

def r2_4x_ok() -> M.Yes(B.check(r2_4x(), T.foot(), T.lamps(), r2_4xm(), Nil{})):
  {==}

def r2_4ym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_4ye() -> {r2_4ym() == B.cut(r2_4m(), 2n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r2_4yxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_4yxe() -> {r2_4yxm() == B.cut(r2_4ym(), 2n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r2_4yx() -> B.Tree:
  B.Lone{2n}

def r2_4yx_ok() -> M.Yes(B.check(r2_4yx(), T.foot(), T.lamps(), r2_4yxm(), Nil{})):
  {==}

def r2_4yym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_4yye() -> {r2_4yym() == B.cut(r2_4ym(), 2n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r2_4yyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_4yyxe() -> {r2_4yyxm() == B.cut(r2_4yym(), 2n, B.Faces{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r2_4yyx() -> B.Tree:
  B.Lone{2n}

def r2_4yyx_ok() -> M.Yes(B.check(r2_4yyx(), T.foot(), T.lamps(), r2_4yyxm(), Nil{})):
  {==}

def r2_4yyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_4yyye() -> {r2_4yyym() == B.cut(r2_4yym(), 2n, B.Faces{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r2_4yyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_4yyyxe() -> {r2_4yyyxm() == B.cut(r2_4yyym(), 3n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r2_4yyyx() -> B.Tree:
  B.Lone{3n}

def r2_4yyyx_ok() -> M.Yes(B.check(r2_4yyyx(), T.foot(), T.lamps(), r2_4yyyxm(), Nil{})):
  {==}

def r2_4yyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_4yyyye() -> {r2_4yyyym() == B.cut(r2_4yyym(), 3n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r2_4yyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.North{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_4yyyyxe() -> {r2_4yyyyxm() == B.cut(r2_4yyyym(), 3n, B.Faces{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r2_4yyyyx() -> B.Tree:
  B.Lone{3n}

def r2_4yyyyx_ok() -> M.Yes(B.check(r2_4yyyyx(), T.foot(), T.lamps(), r2_4yyyyxm(), Nil{})):
  {==}

def r2_4yyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_4yyyyye() -> {r2_4yyyyym() == B.cut(r2_4yyyym(), 3n, B.Faces{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r2_4yyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_4yyyyyxe() -> {r2_4yyyyyxm() == B.cut(r2_4yyyyym(), 3n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r2_4yyyyyx() -> B.Tree:
  B.Lone{3n}

def r2_4yyyyyx_ok() -> M.Yes(B.check(r2_4yyyyyx(), T.foot(), T.lamps(), r2_4yyyyyxm(), Nil{})):
  {==}

def r2_4yyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_4yyyyyye() -> {r2_4yyyyyym() == B.cut(r2_4yyyyym(), 3n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r2_4yyyyyy() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Dead{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Packs{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Loads{}, B.Lone{3n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Points{Game.South{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Aims{Game.East{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Aims{Game.North{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Aims{Game.South{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.To{3n}, B.Starve{B.Sil{}, 2n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 3n}, B.Sole{3n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 3n}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 3n}, B.Sole{4n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 3n}, B.Starve{B.Coal{}, 3n}}}}}}}}}}}}}}}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Ends{}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Packs{}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Loads{}, B.Lone{2n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Points{Game.North{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Aims{Game.North{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Aims{Game.South{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.To{2n}, B.Starve{B.Sil{}, 2n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 3n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 3n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{3n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 3n}, B.Sole{4n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 3n}, B.Starve{B.Coal{}, 3n}}}}}}}}}}}}}}}}}}}, B.Dark{0n}}}

def r2_4yyyyyy_ok() -> M.Yes(B.check(r2_4yyyyyy(), T.foot(), T.lamps(), r2_4yyyyyym(), Nil{})):
  {==}

def r2_4yyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.West{}}, r2_4yyyyyx(), r2_4yyyyyy()}, T.foot(), T.lamps(), r2_4yyyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.West{}}, r2_4yyyyyx(), r2_4yyyyyy(), T.foot(), T.lamps(), r2_4yyyyym(), Nil{}, r2_4yyyyyxm(), r2_4yyyyyym(), r2_4yyyyyxe(), r2_4yyyyyye(), r2_4yyyyyx_ok(), r2_4yyyyyy_ok())

def r2_4yyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.North{}}, r2_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_4yyyyyx(), r2_4yyyyyy()}}, T.foot(), T.lamps(), r2_4yyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.North{}}, r2_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_4yyyyyx(), r2_4yyyyyy()}, T.foot(), T.lamps(), r2_4yyyym(), Nil{}, r2_4yyyyxm(), r2_4yyyyym(), r2_4yyyyxe(), r2_4yyyyye(), r2_4yyyyx_ok(), r2_4yyyyy_ok())

def r2_4yyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.East{}}, r2_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_4yyyyyx(), r2_4yyyyyy()}}}, T.foot(), T.lamps(), r2_4yyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.East{}}, r2_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_4yyyyyx(), r2_4yyyyyy()}}, T.foot(), T.lamps(), r2_4yyym(), Nil{}, r2_4yyyxm(), r2_4yyyym(), r2_4yyyxe(), r2_4yyyye(), r2_4yyyx_ok(), r2_4yyyy_ok())

def r2_4yy_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.South{}}, r2_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_4yyyyyx(), r2_4yyyyyy()}}}}, T.foot(), T.lamps(), r2_4yym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.South{}}, r2_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_4yyyyyx(), r2_4yyyyyy()}}}, T.foot(), T.lamps(), r2_4yym(), Nil{}, r2_4yyxm(), r2_4yyym(), r2_4yyxe(), r2_4yyye(), r2_4yyx_ok(), r2_4yyy_ok())

def r2_4y_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.West{}}, r2_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r2_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_4yyyyyx(), r2_4yyyyyy()}}}}}, T.foot(), T.lamps(), r2_4ym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.West{}}, r2_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r2_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_4yyyyyx(), r2_4yyyyyy()}}}}, T.foot(), T.lamps(), r2_4ym(), Nil{}, r2_4yxm(), r2_4yym(), r2_4yxe(), r2_4yye(), r2_4yx_ok(), r2_4yy_ok())

def r2_4_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.East{}}, r2_4x(), B.Cut{2n, B.Faces{Game.West{}}, r2_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r2_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_4yyyyyx(), r2_4yyyyyy()}}}}}}, T.foot(), T.lamps(), r2_4m(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.East{}}, r2_4x(), B.Cut{2n, B.Faces{Game.West{}}, r2_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r2_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_4yyyyyx(), r2_4yyyyyy()}}}}}, T.foot(), T.lamps(), r2_4m(), Nil{}, r2_4xm(), r2_4ym(), r2_4xe(), r2_4ye(), r2_4x_ok(), r2_4y_ok())

def r2_5m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_5e() -> {r2_5m() == B.meld(T.a2(), T.b5()) : +List<B.Mask>}:
  {==}

def r2_5xm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_5xe() -> {r2_5xm() == B.cut(r2_5m(), 2n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r2_5x() -> B.Tree:
  B.Lone{2n}

def r2_5x_ok() -> M.Yes(B.check(r2_5x(), T.foot(), T.lamps(), r2_5xm(), Nil{})):
  {==}

def r2_5ym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_5ye() -> {r2_5ym() == B.cut(r2_5m(), 2n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r2_5yxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_5yxe() -> {r2_5yxm() == B.cut(r2_5ym(), 2n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r2_5yx() -> B.Tree:
  B.Lone{2n}

def r2_5yx_ok() -> M.Yes(B.check(r2_5yx(), T.foot(), T.lamps(), r2_5yxm(), Nil{})):
  {==}

def r2_5yym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_5yye() -> {r2_5yym() == B.cut(r2_5ym(), 2n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r2_5yy() -> B.Tree:
  B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Faces{Game.East{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.North{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.West{}}, B.Lone{3n}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Packs{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Loads{}, B.Lone{2n}, B.Cut{2n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Points{Game.West{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 2n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{3n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{5n, B.To{1n}, B.Sole{5n, Game.North{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 2n}, B.Starve{B.Coal{}, 0n}}}}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Packs{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Loads{}, B.Lone{3n}, B.Cut{3n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Points{Game.West{}}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 2n}, B.Cut{5n, B.To{1n}, B.Sole{5n, Game.North{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Sand{}, 2n}, B.Starve{B.Coal{}, 0n}}}}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}, B.Dark{0n}}}}}}}

def r2_5yy_ok() -> M.Yes(B.check(r2_5yy(), T.foot(), T.lamps(), r2_5yym(), Nil{})):
  {==}

def r2_5y_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.West{}}, r2_5yx(), r2_5yy()}, T.foot(), T.lamps(), r2_5ym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.West{}}, r2_5yx(), r2_5yy(), T.foot(), T.lamps(), r2_5ym(), Nil{}, r2_5yxm(), r2_5yym(), r2_5yxe(), r2_5yye(), r2_5yx_ok(), r2_5yy_ok())

def r2_5_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.East{}}, r2_5x(), B.Cut{2n, B.Faces{Game.West{}}, r2_5yx(), r2_5yy()}}, T.foot(), T.lamps(), r2_5m(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.East{}}, r2_5x(), B.Cut{2n, B.Faces{Game.West{}}, r2_5yx(), r2_5yy()}, T.foot(), T.lamps(), r2_5m(), Nil{}, r2_5xm(), r2_5ym(), r2_5xe(), r2_5ye(), r2_5x_ok(), r2_5y_ok())

def r2_6m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{5n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_6e() -> {r2_6m() == B.meld(T.a2(), T.b6()) : +List<B.Mask>}:
  {==}

def r2_6() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Faces{Game.East{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.North{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.West{}}, B.Lone{3n}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Cut{3n, B.Aims{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}, B.Dark{0n}}}}}}}}}

def r2_6_ok() -> M.Yes(B.check(r2_6(), T.foot(), T.lamps(), r2_6m(), Nil{})):
  {==}

def r2_7m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r2_7e() -> {r2_7m() == B.meld(T.a2(), T.b7()) : +List<B.Mask>}:
  {==}

def r2_7xm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r2_7xe() -> {r2_7xm() == B.cut(r2_7m(), 2n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r2_7x() -> B.Tree:
  B.Lone{2n}

def r2_7x_ok() -> M.Yes(B.check(r2_7x(), T.foot(), T.lamps(), r2_7xm(), Nil{})):
  {==}

def r2_7ym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r2_7ye() -> {r2_7ym() == B.cut(r2_7m(), 2n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r2_7yxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r2_7yxe() -> {r2_7yxm() == B.cut(r2_7ym(), 2n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r2_7yx() -> B.Tree:
  B.Lone{2n}

def r2_7yx_ok() -> M.Yes(B.check(r2_7yx(), T.foot(), T.lamps(), r2_7yxm(), Nil{})):
  {==}

def r2_7yym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r2_7yye() -> {r2_7yym() == B.cut(r2_7ym(), 2n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r2_7yyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r2_7yyxe() -> {r2_7yyxm() == B.cut(r2_7yym(), 2n, B.Faces{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r2_7yyx() -> B.Tree:
  B.Lone{2n}

def r2_7yyx_ok() -> M.Yes(B.check(r2_7yyx(), T.foot(), T.lamps(), r2_7yyxm(), Nil{})):
  {==}

def r2_7yyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r2_7yyye() -> {r2_7yyym() == B.cut(r2_7yym(), 2n, B.Faces{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r2_7yyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r2_7yyyxe() -> {r2_7yyyxm() == B.cut(r2_7yyym(), 3n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r2_7yyyx() -> B.Tree:
  B.Lone{3n}

def r2_7yyyx_ok() -> M.Yes(B.check(r2_7yyyx(), T.foot(), T.lamps(), r2_7yyyxm(), Nil{})):
  {==}

def r2_7yyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r2_7yyyye() -> {r2_7yyyym() == B.cut(r2_7yyym(), 3n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r2_7yyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.North{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r2_7yyyyxe() -> {r2_7yyyyxm() == B.cut(r2_7yyyym(), 3n, B.Faces{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r2_7yyyyx() -> B.Tree:
  B.Lone{3n}

def r2_7yyyyx_ok() -> M.Yes(B.check(r2_7yyyyx(), T.foot(), T.lamps(), r2_7yyyyxm(), Nil{})):
  {==}

def r2_7yyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r2_7yyyyye() -> {r2_7yyyyym() == B.cut(r2_7yyyym(), 3n, B.Faces{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r2_7yyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r2_7yyyyyxe() -> {r2_7yyyyyxm() == B.cut(r2_7yyyyym(), 3n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r2_7yyyyyx() -> B.Tree:
  B.Lone{3n}

def r2_7yyyyyx_ok() -> M.Yes(B.check(r2_7yyyyyx(), T.foot(), T.lamps(), r2_7yyyyyxm(), Nil{})):
  {==}

def r2_7yyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r2_7yyyyyye() -> {r2_7yyyyyym() == B.cut(r2_7yyyyym(), 3n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r2_7yyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r2_7yyyyyyxe() -> {r2_7yyyyyyxm() == B.cut(r2_7yyyyyym(), 2n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r2_7yyyyyyx() -> B.Tree:
  B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Packs{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Loads{}, B.Lone{3n}, B.Cut{3n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Points{Game.West{}}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 2n}, B.Cut{4n, B.To{0n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Unls{}, B.Cut{3n, B.Lets{B.Coal{}}, B.Cut{3n, B.Lets{B.Sand{}}, B.Sole{3n, Game.North{}, B.Sand{}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Sole{4n, Game.South{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}}, B.Tap{3n}}}, B.Starve{B.Sand{}, 2n}}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Coal{}, 2n}}}}}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}

def r2_7yyyyyyx_ok() -> M.Yes(B.check(r2_7yyyyyyx(), T.foot(), T.lamps(), r2_7yyyyyyxm(), Nil{})):
  {==}

def r2_7yyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r2_7yyyyyyye() -> {r2_7yyyyyyym() == B.cut(r2_7yyyyyym(), 2n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r2_7yyyyyyy() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Packs{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Loads{}, B.Lone{2n}, B.Cut{2n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Points{Game.West{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 2n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{3n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{4n, B.To{0n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Unls{}, B.Cut{2n, B.Lets{B.Coal{}}, B.Cut{2n, B.Lets{B.Sand{}}, B.Sole{2n, Game.South{}, B.Sand{}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Sole{4n, Game.South{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}}, B.Tap{2n}}}, B.Starve{B.Sand{}, 2n}}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Coal{}, 2n}}}}}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}, B.Dark{0n}}

def r2_7yyyyyyy_ok() -> M.Yes(B.check(r2_7yyyyyyy(), T.foot(), T.lamps(), r2_7yyyyyyym(), Nil{})):
  {==}

def r2_7yyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Dead{}, r2_7yyyyyyx(), r2_7yyyyyyy()}, T.foot(), T.lamps(), r2_7yyyyyym(), Nil{})):
  C.cut_ok(2n, B.Dead{}, r2_7yyyyyyx(), r2_7yyyyyyy(), T.foot(), T.lamps(), r2_7yyyyyym(), Nil{}, r2_7yyyyyyxm(), r2_7yyyyyyym(), r2_7yyyyyyxe(), r2_7yyyyyyye(), r2_7yyyyyyx_ok(), r2_7yyyyyyy_ok())

def r2_7yyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.West{}}, r2_7yyyyyx(), B.Cut{2n, B.Dead{}, r2_7yyyyyyx(), r2_7yyyyyyy()}}, T.foot(), T.lamps(), r2_7yyyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.West{}}, r2_7yyyyyx(), B.Cut{2n, B.Dead{}, r2_7yyyyyyx(), r2_7yyyyyyy()}, T.foot(), T.lamps(), r2_7yyyyym(), Nil{}, r2_7yyyyyxm(), r2_7yyyyyym(), r2_7yyyyyxe(), r2_7yyyyyye(), r2_7yyyyyx_ok(), r2_7yyyyyy_ok())

def r2_7yyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.North{}}, r2_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_7yyyyyx(), B.Cut{2n, B.Dead{}, r2_7yyyyyyx(), r2_7yyyyyyy()}}}, T.foot(), T.lamps(), r2_7yyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.North{}}, r2_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_7yyyyyx(), B.Cut{2n, B.Dead{}, r2_7yyyyyyx(), r2_7yyyyyyy()}}, T.foot(), T.lamps(), r2_7yyyym(), Nil{}, r2_7yyyyxm(), r2_7yyyyym(), r2_7yyyyxe(), r2_7yyyyye(), r2_7yyyyx_ok(), r2_7yyyyy_ok())

def r2_7yyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.East{}}, r2_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_7yyyyyx(), B.Cut{2n, B.Dead{}, r2_7yyyyyyx(), r2_7yyyyyyy()}}}}, T.foot(), T.lamps(), r2_7yyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.East{}}, r2_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_7yyyyyx(), B.Cut{2n, B.Dead{}, r2_7yyyyyyx(), r2_7yyyyyyy()}}}, T.foot(), T.lamps(), r2_7yyym(), Nil{}, r2_7yyyxm(), r2_7yyyym(), r2_7yyyxe(), r2_7yyyye(), r2_7yyyx_ok(), r2_7yyyy_ok())

def r2_7yy_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.South{}}, r2_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_7yyyyyx(), B.Cut{2n, B.Dead{}, r2_7yyyyyyx(), r2_7yyyyyyy()}}}}}, T.foot(), T.lamps(), r2_7yym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.South{}}, r2_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_7yyyyyx(), B.Cut{2n, B.Dead{}, r2_7yyyyyyx(), r2_7yyyyyyy()}}}}, T.foot(), T.lamps(), r2_7yym(), Nil{}, r2_7yyxm(), r2_7yyym(), r2_7yyxe(), r2_7yyye(), r2_7yyx_ok(), r2_7yyy_ok())

def r2_7y_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.West{}}, r2_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r2_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_7yyyyyx(), B.Cut{2n, B.Dead{}, r2_7yyyyyyx(), r2_7yyyyyyy()}}}}}}, T.foot(), T.lamps(), r2_7ym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.West{}}, r2_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r2_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_7yyyyyx(), B.Cut{2n, B.Dead{}, r2_7yyyyyyx(), r2_7yyyyyyy()}}}}}, T.foot(), T.lamps(), r2_7ym(), Nil{}, r2_7yxm(), r2_7yym(), r2_7yxe(), r2_7yye(), r2_7yx_ok(), r2_7yy_ok())

def r2_7_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.East{}}, r2_7x(), B.Cut{2n, B.Faces{Game.West{}}, r2_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r2_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_7yyyyyx(), B.Cut{2n, B.Dead{}, r2_7yyyyyyx(), r2_7yyyyyyy()}}}}}}}, T.foot(), T.lamps(), r2_7m(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.East{}}, r2_7x(), B.Cut{2n, B.Faces{Game.West{}}, r2_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r2_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_7yyyyyx(), B.Cut{2n, B.Dead{}, r2_7yyyyyyx(), r2_7yyyyyyy()}}}}}}, T.foot(), T.lamps(), r2_7m(), Nil{}, r2_7xm(), r2_7ym(), r2_7xe(), r2_7ye(), r2_7x_ok(), r2_7y_ok())

def r2_8m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_8e() -> {r2_8m() == B.meld(T.a2(), T.b8()) : +List<B.Mask>}:
  {==}

def r2_8xm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_8xe() -> {r2_8xm() == B.cut(r2_8m(), 2n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r2_8x() -> B.Tree:
  B.Lone{2n}

def r2_8x_ok() -> M.Yes(B.check(r2_8x(), T.foot(), T.lamps(), r2_8xm(), Nil{})):
  {==}

def r2_8ym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_8ye() -> {r2_8ym() == B.cut(r2_8m(), 2n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r2_8yxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_8yxe() -> {r2_8yxm() == B.cut(r2_8ym(), 2n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r2_8yx() -> B.Tree:
  B.Lone{2n}

def r2_8yx_ok() -> M.Yes(B.check(r2_8yx(), T.foot(), T.lamps(), r2_8yxm(), Nil{})):
  {==}

def r2_8yym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_8yye() -> {r2_8yym() == B.cut(r2_8ym(), 2n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r2_8yyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_8yyxe() -> {r2_8yyxm() == B.cut(r2_8yym(), 2n, B.Faces{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r2_8yyx() -> B.Tree:
  B.Lone{2n}

def r2_8yyx_ok() -> M.Yes(B.check(r2_8yyx(), T.foot(), T.lamps(), r2_8yyxm(), Nil{})):
  {==}

def r2_8yyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_8yyye() -> {r2_8yyym() == B.cut(r2_8yym(), 2n, B.Faces{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r2_8yyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_8yyyxe() -> {r2_8yyyxm() == B.cut(r2_8yyym(), 3n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r2_8yyyx() -> B.Tree:
  B.Lone{3n}

def r2_8yyyx_ok() -> M.Yes(B.check(r2_8yyyx(), T.foot(), T.lamps(), r2_8yyyxm(), Nil{})):
  {==}

def r2_8yyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_8yyyye() -> {r2_8yyyym() == B.cut(r2_8yyym(), 3n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r2_8yyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.North{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_8yyyyxe() -> {r2_8yyyyxm() == B.cut(r2_8yyyym(), 3n, B.Faces{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r2_8yyyyx() -> B.Tree:
  B.Lone{3n}

def r2_8yyyyx_ok() -> M.Yes(B.check(r2_8yyyyx(), T.foot(), T.lamps(), r2_8yyyyxm(), Nil{})):
  {==}

def r2_8yyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_8yyyyye() -> {r2_8yyyyym() == B.cut(r2_8yyyym(), 3n, B.Faces{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r2_8yyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_8yyyyyxe() -> {r2_8yyyyyxm() == B.cut(r2_8yyyyym(), 3n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r2_8yyyyyx() -> B.Tree:
  B.Lone{3n}

def r2_8yyyyyx_ok() -> M.Yes(B.check(r2_8yyyyyx(), T.foot(), T.lamps(), r2_8yyyyyxm(), Nil{})):
  {==}

def r2_8yyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_8yyyyyye() -> {r2_8yyyyyym() == B.cut(r2_8yyyyym(), 3n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r2_8yyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_8yyyyyyxe() -> {r2_8yyyyyyxm() == B.cut(r2_8yyyyyym(), 3n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r2_8yyyyyyx() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Ends{}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Packs{}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Loads{}, B.Lone{2n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Points{Game.North{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Aims{Game.North{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Aims{Game.South{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.To{2n}, B.Starve{B.Sil{}, 2n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 3n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 3n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{3n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Sole{4n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 3n}, B.Sole{4n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 3n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{5n, Game.North{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}}}}}}

def r2_8yyyyyyx_ok() -> M.Yes(B.check(r2_8yyyyyyx(), T.foot(), T.lamps(), r2_8yyyyyyxm(), Nil{})):
  {==}

def r2_8yyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_8yyyyyyye() -> {r2_8yyyyyyym() == B.cut(r2_8yyyyyym(), 3n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r2_8yyyyyyy() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Packs{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Loads{}, B.Lone{3n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Points{Game.South{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Aims{Game.East{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Aims{Game.North{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Aims{Game.South{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.To{3n}, B.Starve{B.Sil{}, 2n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 3n}, B.Sole{3n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 3n}, B.Cut{4n, B.To{0n}, B.Sole{4n, Game.South{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Sole{4n, Game.South{}, B.Sand{}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{5n, Game.North{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Starve{B.Coal{}, 0n}}}}}, B.Starve{B.Sil{}, 3n}}}}}}}}}}}}}}}}}}, B.Dark{0n}}

def r2_8yyyyyyy_ok() -> M.Yes(B.check(r2_8yyyyyyy(), T.foot(), T.lamps(), r2_8yyyyyyym(), Nil{})):
  {==}

def r2_8yyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Dead{}, r2_8yyyyyyx(), r2_8yyyyyyy()}, T.foot(), T.lamps(), r2_8yyyyyym(), Nil{})):
  C.cut_ok(3n, B.Dead{}, r2_8yyyyyyx(), r2_8yyyyyyy(), T.foot(), T.lamps(), r2_8yyyyyym(), Nil{}, r2_8yyyyyyxm(), r2_8yyyyyyym(), r2_8yyyyyyxe(), r2_8yyyyyyye(), r2_8yyyyyyx_ok(), r2_8yyyyyyy_ok())

def r2_8yyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.West{}}, r2_8yyyyyx(), B.Cut{3n, B.Dead{}, r2_8yyyyyyx(), r2_8yyyyyyy()}}, T.foot(), T.lamps(), r2_8yyyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.West{}}, r2_8yyyyyx(), B.Cut{3n, B.Dead{}, r2_8yyyyyyx(), r2_8yyyyyyy()}, T.foot(), T.lamps(), r2_8yyyyym(), Nil{}, r2_8yyyyyxm(), r2_8yyyyyym(), r2_8yyyyyxe(), r2_8yyyyyye(), r2_8yyyyyx_ok(), r2_8yyyyyy_ok())

def r2_8yyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.North{}}, r2_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_8yyyyyx(), B.Cut{3n, B.Dead{}, r2_8yyyyyyx(), r2_8yyyyyyy()}}}, T.foot(), T.lamps(), r2_8yyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.North{}}, r2_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_8yyyyyx(), B.Cut{3n, B.Dead{}, r2_8yyyyyyx(), r2_8yyyyyyy()}}, T.foot(), T.lamps(), r2_8yyyym(), Nil{}, r2_8yyyyxm(), r2_8yyyyym(), r2_8yyyyxe(), r2_8yyyyye(), r2_8yyyyx_ok(), r2_8yyyyy_ok())

def r2_8yyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.East{}}, r2_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_8yyyyyx(), B.Cut{3n, B.Dead{}, r2_8yyyyyyx(), r2_8yyyyyyy()}}}}, T.foot(), T.lamps(), r2_8yyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.East{}}, r2_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_8yyyyyx(), B.Cut{3n, B.Dead{}, r2_8yyyyyyx(), r2_8yyyyyyy()}}}, T.foot(), T.lamps(), r2_8yyym(), Nil{}, r2_8yyyxm(), r2_8yyyym(), r2_8yyyxe(), r2_8yyyye(), r2_8yyyx_ok(), r2_8yyyy_ok())

def r2_8yy_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.South{}}, r2_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_8yyyyyx(), B.Cut{3n, B.Dead{}, r2_8yyyyyyx(), r2_8yyyyyyy()}}}}}, T.foot(), T.lamps(), r2_8yym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.South{}}, r2_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_8yyyyyx(), B.Cut{3n, B.Dead{}, r2_8yyyyyyx(), r2_8yyyyyyy()}}}}, T.foot(), T.lamps(), r2_8yym(), Nil{}, r2_8yyxm(), r2_8yyym(), r2_8yyxe(), r2_8yyye(), r2_8yyx_ok(), r2_8yyy_ok())

def r2_8y_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.West{}}, r2_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r2_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_8yyyyyx(), B.Cut{3n, B.Dead{}, r2_8yyyyyyx(), r2_8yyyyyyy()}}}}}}, T.foot(), T.lamps(), r2_8ym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.West{}}, r2_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r2_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_8yyyyyx(), B.Cut{3n, B.Dead{}, r2_8yyyyyyx(), r2_8yyyyyyy()}}}}}, T.foot(), T.lamps(), r2_8ym(), Nil{}, r2_8yxm(), r2_8yym(), r2_8yxe(), r2_8yye(), r2_8yx_ok(), r2_8yy_ok())

def r2_8_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.East{}}, r2_8x(), B.Cut{2n, B.Faces{Game.West{}}, r2_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r2_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_8yyyyyx(), B.Cut{3n, B.Dead{}, r2_8yyyyyyx(), r2_8yyyyyyy()}}}}}}}, T.foot(), T.lamps(), r2_8m(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.East{}}, r2_8x(), B.Cut{2n, B.Faces{Game.West{}}, r2_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r2_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_8yyyyyx(), B.Cut{3n, B.Dead{}, r2_8yyyyyyx(), r2_8yyyyyyy()}}}}}}, T.foot(), T.lamps(), r2_8m(), Nil{}, r2_8xm(), r2_8ym(), r2_8xe(), r2_8ye(), r2_8x_ok(), r2_8y_ok())

def r2_9m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r2_9e() -> {r2_9m() == B.meld(T.a2(), T.b9()) : +List<B.Mask>}:
  {==}

def r2_9() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Cut{3n, B.Aims{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}, B.Dark{0n}}}}}}

def r2_9_ok() -> M.Yes(B.check(r2_9(), T.foot(), T.lamps(), r2_9m(), Nil{})):
  {==}

def r2_10m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r2_10e() -> {r2_10m() == B.meld(T.a2(), T.b10()) : +List<B.Mask>}:
  {==}

def r2_10() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Faces{Game.East{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.North{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.West{}}, B.Lone{3n}, B.Cut{4n, B.To{0n}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Sand{}, 2n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Cut{3n, B.Aims{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Sand{}, 2n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}, B.Dark{0n}}}}}}}}}}

def r2_10_ok() -> M.Yes(B.check(r2_10(), T.foot(), T.lamps(), r2_10m(), Nil{})):
  {==}

def r2_11m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_11e() -> {r2_11m() == B.meld(T.a2(), T.b11()) : +List<B.Mask>}:
  {==}

def r2_11xm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_11xe() -> {r2_11xm() == B.cut(r2_11m(), 2n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r2_11x() -> B.Tree:
  B.Lone{2n}

def r2_11x_ok() -> M.Yes(B.check(r2_11x(), T.foot(), T.lamps(), r2_11xm(), Nil{})):
  {==}

def r2_11ym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_11ye() -> {r2_11ym() == B.cut(r2_11m(), 2n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r2_11yxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_11yxe() -> {r2_11yxm() == B.cut(r2_11ym(), 2n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r2_11yx() -> B.Tree:
  B.Lone{2n}

def r2_11yx_ok() -> M.Yes(B.check(r2_11yx(), T.foot(), T.lamps(), r2_11yxm(), Nil{})):
  {==}

def r2_11yym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_11yye() -> {r2_11yym() == B.cut(r2_11ym(), 2n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r2_11yy() -> B.Tree:
  B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Faces{Game.East{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.North{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.West{}}, B.Lone{3n}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Packs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Loads{}, B.Lone{2n}, B.Cut{2n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.West{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Aims{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Aims{Game.West{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Aims{Game.South{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.To{2n}, B.Starve{B.Coal{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Packs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Loads{}, B.Lone{3n}, B.Cut{3n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.West{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Aims{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Aims{Game.West{}}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Aims{Game.South{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.To{3n}, B.Starve{B.Coal{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}}, B.Dark{0n}}}}}}}

def r2_11yy_ok() -> M.Yes(B.check(r2_11yy(), T.foot(), T.lamps(), r2_11yym(), Nil{})):
  {==}

def r2_11y_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.West{}}, r2_11yx(), r2_11yy()}, T.foot(), T.lamps(), r2_11ym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.West{}}, r2_11yx(), r2_11yy(), T.foot(), T.lamps(), r2_11ym(), Nil{}, r2_11yxm(), r2_11yym(), r2_11yxe(), r2_11yye(), r2_11yx_ok(), r2_11yy_ok())

def r2_11_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.East{}}, r2_11x(), B.Cut{2n, B.Faces{Game.West{}}, r2_11yx(), r2_11yy()}}, T.foot(), T.lamps(), r2_11m(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.East{}}, r2_11x(), B.Cut{2n, B.Faces{Game.West{}}, r2_11yx(), r2_11yy()}, T.foot(), T.lamps(), r2_11m(), Nil{}, r2_11xm(), r2_11ym(), r2_11xe(), r2_11ye(), r2_11x_ok(), r2_11y_ok())

def row2() -> +List<B.Tree>:
  [r2_0(), r2_1(), r2_2(), r2_3(), B.Cut{2n, B.Faces{Game.East{}}, r2_4x(), B.Cut{2n, B.Faces{Game.West{}}, r2_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r2_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_4yyyyyx(), r2_4yyyyyy()}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r2_5x(), B.Cut{2n, B.Faces{Game.West{}}, r2_5yx(), r2_5yy()}}, r2_6(), B.Cut{2n, B.Faces{Game.East{}}, r2_7x(), B.Cut{2n, B.Faces{Game.West{}}, r2_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r2_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_7yyyyyx(), B.Cut{2n, B.Dead{}, r2_7yyyyyyx(), r2_7yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r2_8x(), B.Cut{2n, B.Faces{Game.West{}}, r2_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r2_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_8yyyyyx(), B.Cut{3n, B.Dead{}, r2_8yyyyyyx(), r2_8yyyyyyy()}}}}}}}, r2_9(), r2_10(), B.Cut{2n, B.Faces{Game.East{}}, r2_11x(), B.Cut{2n, B.Faces{Game.West{}}, r2_11yx(), r2_11yy()}}]

def row2_is() -> {[r2_0(), r2_1(), r2_2(), r2_3(), B.Cut{2n, B.Faces{Game.East{}}, r2_4x(), B.Cut{2n, B.Faces{Game.West{}}, r2_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r2_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_4yyyyyx(), r2_4yyyyyy()}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r2_5x(), B.Cut{2n, B.Faces{Game.West{}}, r2_5yx(), r2_5yy()}}, r2_6(), B.Cut{2n, B.Faces{Game.East{}}, r2_7x(), B.Cut{2n, B.Faces{Game.West{}}, r2_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r2_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_7yyyyyx(), B.Cut{2n, B.Dead{}, r2_7yyyyyyx(), r2_7yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r2_8x(), B.Cut{2n, B.Faces{Game.West{}}, r2_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r2_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_8yyyyyx(), B.Cut{3n, B.Dead{}, r2_8yyyyyyx(), r2_8yyyyyyy()}}}}}}}, r2_9(), r2_10(), B.Cut{2n, B.Faces{Game.East{}}, r2_11x(), B.Cut{2n, B.Faces{Game.West{}}, r2_11yx(), r2_11yy()}}] == row2() : +List<B.Tree>}:
  {==}

def row2_bs() -> {[T.b0(), T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()] == T.bs() : +List<+List<B.Mask>>}:
  {==}

def row2_ok() -> M.Yes(B.row(row2(), T.foot(), T.lamps(), T.a2(), T.bs())):
  %row2_is() : M.Yes(B.row(_, T.foot(), T.lamps(), T.a2(), T.bs()))
  %row2_bs() : M.Yes(B.row([r2_0(), r2_1(), r2_2(), r2_3(), B.Cut{2n, B.Faces{Game.East{}}, r2_4x(), B.Cut{2n, B.Faces{Game.West{}}, r2_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r2_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_4yyyyyx(), r2_4yyyyyy()}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r2_5x(), B.Cut{2n, B.Faces{Game.West{}}, r2_5yx(), r2_5yy()}}, r2_6(), B.Cut{2n, B.Faces{Game.East{}}, r2_7x(), B.Cut{2n, B.Faces{Game.West{}}, r2_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r2_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_7yyyyyx(), B.Cut{2n, B.Dead{}, r2_7yyyyyyx(), r2_7yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r2_8x(), B.Cut{2n, B.Faces{Game.West{}}, r2_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r2_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_8yyyyyx(), B.Cut{3n, B.Dead{}, r2_8yyyyyyx(), r2_8yyyyyyy()}}}}}}}, r2_9(), r2_10(), B.Cut{2n, B.Faces{Game.East{}}, r2_11x(), B.Cut{2n, B.Faces{Game.West{}}, r2_11yx(), r2_11yy()}}], T.foot(), T.lamps(), T.a2(), _))
  C.row_ok(r2_0(), [r2_1(), r2_2(), r2_3(), B.Cut{2n, B.Faces{Game.East{}}, r2_4x(), B.Cut{2n, B.Faces{Game.West{}}, r2_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r2_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_4yyyyyx(), r2_4yyyyyy()}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r2_5x(), B.Cut{2n, B.Faces{Game.West{}}, r2_5yx(), r2_5yy()}}, r2_6(), B.Cut{2n, B.Faces{Game.East{}}, r2_7x(), B.Cut{2n, B.Faces{Game.West{}}, r2_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r2_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_7yyyyyx(), B.Cut{2n, B.Dead{}, r2_7yyyyyyx(), r2_7yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r2_8x(), B.Cut{2n, B.Faces{Game.West{}}, r2_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r2_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_8yyyyyx(), B.Cut{3n, B.Dead{}, r2_8yyyyyyx(), r2_8yyyyyyy()}}}}}}}, r2_9(), r2_10(), B.Cut{2n, B.Faces{Game.East{}}, r2_11x(), B.Cut{2n, B.Faces{Game.West{}}, r2_11yx(), r2_11yy()}}], T.foot(), T.lamps(), T.a2(), T.b0(), [T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r2_0m(), r2_0e(), r2_0_ok(), C.row_ok(r2_1(), [r2_2(), r2_3(), B.Cut{2n, B.Faces{Game.East{}}, r2_4x(), B.Cut{2n, B.Faces{Game.West{}}, r2_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r2_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_4yyyyyx(), r2_4yyyyyy()}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r2_5x(), B.Cut{2n, B.Faces{Game.West{}}, r2_5yx(), r2_5yy()}}, r2_6(), B.Cut{2n, B.Faces{Game.East{}}, r2_7x(), B.Cut{2n, B.Faces{Game.West{}}, r2_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r2_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_7yyyyyx(), B.Cut{2n, B.Dead{}, r2_7yyyyyyx(), r2_7yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r2_8x(), B.Cut{2n, B.Faces{Game.West{}}, r2_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r2_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_8yyyyyx(), B.Cut{3n, B.Dead{}, r2_8yyyyyyx(), r2_8yyyyyyy()}}}}}}}, r2_9(), r2_10(), B.Cut{2n, B.Faces{Game.East{}}, r2_11x(), B.Cut{2n, B.Faces{Game.West{}}, r2_11yx(), r2_11yy()}}], T.foot(), T.lamps(), T.a2(), T.b1(), [T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r2_1m(), r2_1e(), r2_1_ok(), C.row_ok(r2_2(), [r2_3(), B.Cut{2n, B.Faces{Game.East{}}, r2_4x(), B.Cut{2n, B.Faces{Game.West{}}, r2_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r2_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_4yyyyyx(), r2_4yyyyyy()}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r2_5x(), B.Cut{2n, B.Faces{Game.West{}}, r2_5yx(), r2_5yy()}}, r2_6(), B.Cut{2n, B.Faces{Game.East{}}, r2_7x(), B.Cut{2n, B.Faces{Game.West{}}, r2_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r2_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_7yyyyyx(), B.Cut{2n, B.Dead{}, r2_7yyyyyyx(), r2_7yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r2_8x(), B.Cut{2n, B.Faces{Game.West{}}, r2_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r2_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_8yyyyyx(), B.Cut{3n, B.Dead{}, r2_8yyyyyyx(), r2_8yyyyyyy()}}}}}}}, r2_9(), r2_10(), B.Cut{2n, B.Faces{Game.East{}}, r2_11x(), B.Cut{2n, B.Faces{Game.West{}}, r2_11yx(), r2_11yy()}}], T.foot(), T.lamps(), T.a2(), T.b2(), [T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r2_2m(), r2_2e(), r2_2_ok(), C.row_ok(r2_3(), [B.Cut{2n, B.Faces{Game.East{}}, r2_4x(), B.Cut{2n, B.Faces{Game.West{}}, r2_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r2_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_4yyyyyx(), r2_4yyyyyy()}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r2_5x(), B.Cut{2n, B.Faces{Game.West{}}, r2_5yx(), r2_5yy()}}, r2_6(), B.Cut{2n, B.Faces{Game.East{}}, r2_7x(), B.Cut{2n, B.Faces{Game.West{}}, r2_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r2_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_7yyyyyx(), B.Cut{2n, B.Dead{}, r2_7yyyyyyx(), r2_7yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r2_8x(), B.Cut{2n, B.Faces{Game.West{}}, r2_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r2_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_8yyyyyx(), B.Cut{3n, B.Dead{}, r2_8yyyyyyx(), r2_8yyyyyyy()}}}}}}}, r2_9(), r2_10(), B.Cut{2n, B.Faces{Game.East{}}, r2_11x(), B.Cut{2n, B.Faces{Game.West{}}, r2_11yx(), r2_11yy()}}], T.foot(), T.lamps(), T.a2(), T.b3(), [T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r2_3m(), r2_3e(), r2_3_ok(), C.row_ok(B.Cut{2n, B.Faces{Game.East{}}, r2_4x(), B.Cut{2n, B.Faces{Game.West{}}, r2_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r2_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_4yyyyyx(), r2_4yyyyyy()}}}}}}, [B.Cut{2n, B.Faces{Game.East{}}, r2_5x(), B.Cut{2n, B.Faces{Game.West{}}, r2_5yx(), r2_5yy()}}, r2_6(), B.Cut{2n, B.Faces{Game.East{}}, r2_7x(), B.Cut{2n, B.Faces{Game.West{}}, r2_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r2_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_7yyyyyx(), B.Cut{2n, B.Dead{}, r2_7yyyyyyx(), r2_7yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r2_8x(), B.Cut{2n, B.Faces{Game.West{}}, r2_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r2_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_8yyyyyx(), B.Cut{3n, B.Dead{}, r2_8yyyyyyx(), r2_8yyyyyyy()}}}}}}}, r2_9(), r2_10(), B.Cut{2n, B.Faces{Game.East{}}, r2_11x(), B.Cut{2n, B.Faces{Game.West{}}, r2_11yx(), r2_11yy()}}], T.foot(), T.lamps(), T.a2(), T.b4(), [T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r2_4m(), r2_4e(), r2_4_ok(), C.row_ok(B.Cut{2n, B.Faces{Game.East{}}, r2_5x(), B.Cut{2n, B.Faces{Game.West{}}, r2_5yx(), r2_5yy()}}, [r2_6(), B.Cut{2n, B.Faces{Game.East{}}, r2_7x(), B.Cut{2n, B.Faces{Game.West{}}, r2_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r2_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_7yyyyyx(), B.Cut{2n, B.Dead{}, r2_7yyyyyyx(), r2_7yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r2_8x(), B.Cut{2n, B.Faces{Game.West{}}, r2_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r2_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_8yyyyyx(), B.Cut{3n, B.Dead{}, r2_8yyyyyyx(), r2_8yyyyyyy()}}}}}}}, r2_9(), r2_10(), B.Cut{2n, B.Faces{Game.East{}}, r2_11x(), B.Cut{2n, B.Faces{Game.West{}}, r2_11yx(), r2_11yy()}}], T.foot(), T.lamps(), T.a2(), T.b5(), [T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r2_5m(), r2_5e(), r2_5_ok(), C.row_ok(r2_6(), [B.Cut{2n, B.Faces{Game.East{}}, r2_7x(), B.Cut{2n, B.Faces{Game.West{}}, r2_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r2_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_7yyyyyx(), B.Cut{2n, B.Dead{}, r2_7yyyyyyx(), r2_7yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r2_8x(), B.Cut{2n, B.Faces{Game.West{}}, r2_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r2_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_8yyyyyx(), B.Cut{3n, B.Dead{}, r2_8yyyyyyx(), r2_8yyyyyyy()}}}}}}}, r2_9(), r2_10(), B.Cut{2n, B.Faces{Game.East{}}, r2_11x(), B.Cut{2n, B.Faces{Game.West{}}, r2_11yx(), r2_11yy()}}], T.foot(), T.lamps(), T.a2(), T.b6(), [T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r2_6m(), r2_6e(), r2_6_ok(), C.row_ok(B.Cut{2n, B.Faces{Game.East{}}, r2_7x(), B.Cut{2n, B.Faces{Game.West{}}, r2_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r2_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_7yyyyyx(), B.Cut{2n, B.Dead{}, r2_7yyyyyyx(), r2_7yyyyyyy()}}}}}}}, [B.Cut{2n, B.Faces{Game.East{}}, r2_8x(), B.Cut{2n, B.Faces{Game.West{}}, r2_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r2_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_8yyyyyx(), B.Cut{3n, B.Dead{}, r2_8yyyyyyx(), r2_8yyyyyyy()}}}}}}}, r2_9(), r2_10(), B.Cut{2n, B.Faces{Game.East{}}, r2_11x(), B.Cut{2n, B.Faces{Game.West{}}, r2_11yx(), r2_11yy()}}], T.foot(), T.lamps(), T.a2(), T.b7(), [T.b8(), T.b9(), T.b10(), T.b11()], r2_7m(), r2_7e(), r2_7_ok(), C.row_ok(B.Cut{2n, B.Faces{Game.East{}}, r2_8x(), B.Cut{2n, B.Faces{Game.West{}}, r2_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r2_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r2_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r2_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r2_8yyyyyx(), B.Cut{3n, B.Dead{}, r2_8yyyyyyx(), r2_8yyyyyyy()}}}}}}}, [r2_9(), r2_10(), B.Cut{2n, B.Faces{Game.East{}}, r2_11x(), B.Cut{2n, B.Faces{Game.West{}}, r2_11yx(), r2_11yy()}}], T.foot(), T.lamps(), T.a2(), T.b8(), [T.b9(), T.b10(), T.b11()], r2_8m(), r2_8e(), r2_8_ok(), C.row_ok(r2_9(), [r2_10(), B.Cut{2n, B.Faces{Game.East{}}, r2_11x(), B.Cut{2n, B.Faces{Game.West{}}, r2_11yx(), r2_11yy()}}], T.foot(), T.lamps(), T.a2(), T.b9(), [T.b10(), T.b11()], r2_9m(), r2_9e(), r2_9_ok(), C.row_ok(r2_10(), [B.Cut{2n, B.Faces{Game.East{}}, r2_11x(), B.Cut{2n, B.Faces{Game.West{}}, r2_11yx(), r2_11yy()}}], T.foot(), T.lamps(), T.a2(), T.b10(), [T.b11()], r2_10m(), r2_10e(), r2_10_ok(), C.row_ok(B.Cut{2n, B.Faces{Game.East{}}, r2_11x(), B.Cut{2n, B.Faces{Game.West{}}, r2_11yx(), r2_11yy()}}, [], T.foot(), T.lamps(), T.a2(), T.b11(), [], r2_11m(), r2_11e(), r2_11_ok(), {==}))))))))))))

def r3_0m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_0e() -> {r3_0m() == B.meld(T.a3(), T.b0()) : +List<B.Mask>}:
  {==}

def r3_0() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Faces{Game.East{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.North{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.West{}}, B.Lone{3n}, B.Cut{2n, B.Dead{}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}, B.Dark{0n}}}}}}}}}

def r3_0_ok() -> M.Yes(B.check(r3_0(), T.foot(), T.lamps(), r3_0m(), Nil{})):
  {==}

def r3_1m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}, B.Tray{}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_1e() -> {r3_1m() == B.meld(T.a3(), T.b1()) : +List<B.Mask>}:
  {==}

def r3_1() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Faces{Game.East{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.North{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.West{}}, B.Lone{3n}, B.Cut{2n, B.Dead{}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}, B.Dark{0n}}}}}}}}}

def r3_1_ok() -> M.Yes(B.check(r3_1(), T.foot(), T.lamps(), r3_1m(), Nil{})):
  {==}

def r3_2m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{4n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_2e() -> {r3_2m() == B.meld(T.a3(), T.b2()) : +List<B.Mask>}:
  {==}

def r3_2() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Faces{Game.East{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.North{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.West{}}, B.Lone{3n}, B.Cut{2n, B.To{4n}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Dead{}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Dark{0n}}}}}}}}}}

def r3_2_ok() -> M.Yes(B.check(r3_2(), T.foot(), T.lamps(), r3_2m(), Nil{})):
  {==}

def r3_3m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_3e() -> {r3_3m() == B.meld(T.a3(), T.b3()) : +List<B.Mask>}:
  {==}

def r3_3() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Faces{Game.East{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.North{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.West{}}, B.Lone{3n}, B.Sole{4n, Game.South{}, B.Sand{}, B.Cut{2n, B.Dead{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Links{}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 3n}}, B.Starve{B.Sand{}, 0n}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Overs{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Gates{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Unls{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Ends{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Links{}, B.Cut{2n, B.Aims{Game.East{}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Starve{B.Sand{}, 3n}}, B.Starve{B.Sand{}, 3n}}}}}}}}}}}}}}}}

def r3_3_ok() -> M.Yes(B.check(r3_3(), T.foot(), T.lamps(), r3_3m(), Nil{})):
  {==}

def r3_4m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_4e() -> {r3_4m() == B.meld(T.a3(), T.b4()) : +List<B.Mask>}:
  {==}

def r3_4() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Faces{Game.East{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.North{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.West{}}, B.Lone{3n}, B.Cut{2n, B.Dead{}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Ends{}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Packs{}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Loads{}, B.Lone{2n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Points{Game.North{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Sil{}, 2n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 3n}, B.Sole{0n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Cut{2n, B.Aims{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Aims{Game.West{}}, B.Cut{2n, B.To{0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}, B.Dark{0n}}}}}}}}}

def r3_4_ok() -> M.Yes(B.check(r3_4(), T.foot(), T.lamps(), r3_4m(), Nil{})):
  {==}

def r3_5m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_5e() -> {r3_5m() == B.meld(T.a3(), T.b5()) : +List<B.Mask>}:
  {==}

def r3_5() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Faces{Game.East{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.North{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.West{}}, B.Lone{3n}, B.Cut{2n, B.Dead{}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}, B.Dark{0n}}}}}}}}}

def r3_5_ok() -> M.Yes(B.check(r3_5(), T.foot(), T.lamps(), r3_5m(), Nil{})):
  {==}

def r3_6m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{5n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_6e() -> {r3_6m() == B.meld(T.a3(), T.b6()) : +List<B.Mask>}:
  {==}

def r3_6() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Faces{Game.East{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.North{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.West{}}, B.Lone{3n}, B.Cut{2n, B.To{4n}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Dead{}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Dark{0n}}}}}}}}}}

def r3_6_ok() -> M.Yes(B.check(r3_6(), T.foot(), T.lamps(), r3_6m(), Nil{})):
  {==}

def r3_7m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r3_7e() -> {r3_7m() == B.meld(T.a3(), T.b7()) : +List<B.Mask>}:
  {==}

def r3_7xm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r3_7xe() -> {r3_7xm() == B.cut(r3_7m(), 2n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r3_7x() -> B.Tree:
  B.Lone{2n}

def r3_7x_ok() -> M.Yes(B.check(r3_7x(), T.foot(), T.lamps(), r3_7xm(), Nil{})):
  {==}

def r3_7ym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r3_7ye() -> {r3_7ym() == B.cut(r3_7m(), 2n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r3_7yxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r3_7yxe() -> {r3_7yxm() == B.cut(r3_7ym(), 2n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r3_7yx() -> B.Tree:
  B.Lone{2n}

def r3_7yx_ok() -> M.Yes(B.check(r3_7yx(), T.foot(), T.lamps(), r3_7yxm(), Nil{})):
  {==}

def r3_7yym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r3_7yye() -> {r3_7yym() == B.cut(r3_7ym(), 2n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r3_7yyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r3_7yyxe() -> {r3_7yyxm() == B.cut(r3_7yym(), 2n, B.Faces{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r3_7yyx() -> B.Tree:
  B.Lone{2n}

def r3_7yyx_ok() -> M.Yes(B.check(r3_7yyx(), T.foot(), T.lamps(), r3_7yyxm(), Nil{})):
  {==}

def r3_7yyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r3_7yyye() -> {r3_7yyym() == B.cut(r3_7yym(), 2n, B.Faces{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r3_7yyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r3_7yyyxe() -> {r3_7yyyxm() == B.cut(r3_7yyym(), 3n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r3_7yyyx() -> B.Tree:
  B.Lone{3n}

def r3_7yyyx_ok() -> M.Yes(B.check(r3_7yyyx(), T.foot(), T.lamps(), r3_7yyyxm(), Nil{})):
  {==}

def r3_7yyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r3_7yyyye() -> {r3_7yyyym() == B.cut(r3_7yyym(), 3n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r3_7yyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.North{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r3_7yyyyxe() -> {r3_7yyyyxm() == B.cut(r3_7yyyym(), 3n, B.Faces{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r3_7yyyyx() -> B.Tree:
  B.Lone{3n}

def r3_7yyyyx_ok() -> M.Yes(B.check(r3_7yyyyx(), T.foot(), T.lamps(), r3_7yyyyxm(), Nil{})):
  {==}

def r3_7yyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r3_7yyyyye() -> {r3_7yyyyym() == B.cut(r3_7yyyym(), 3n, B.Faces{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r3_7yyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r3_7yyyyyxe() -> {r3_7yyyyyxm() == B.cut(r3_7yyyyym(), 3n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r3_7yyyyyx() -> B.Tree:
  B.Lone{3n}

def r3_7yyyyyx_ok() -> M.Yes(B.check(r3_7yyyyyx(), T.foot(), T.lamps(), r3_7yyyyyxm(), Nil{})):
  {==}

def r3_7yyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r3_7yyyyyye() -> {r3_7yyyyyym() == B.cut(r3_7yyyyym(), 3n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r3_7yyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r3_7yyyyyyxe() -> {r3_7yyyyyyxm() == B.cut(r3_7yyyyyym(), 2n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r3_7yyyyyyxxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r3_7yyyyyyxxe() -> {r3_7yyyyyyxxm() == B.sole(r3_7yyyyyyxm(), 2n, Game.South{}, B.Coal{}) : +List<B.Mask>}:
  {==}

def r3_7yyyyyyxx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r3_7yyyyyyxx_ok() -> M.Yes(B.check(r3_7yyyyyyxx(), T.foot(), T.lamps(), r3_7yyyyyyxxm(), Nil{})):
  {==}

def r3_7yyyyyyxym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r3_7yyyyyyxye() -> {r3_7yyyyyyxym() == B.gap(r3_7yyyyyyxm(), 2n, Game.South{}, B.Of{B.Coal{}}, False{}) : +List<B.Mask>}:
  {==}

def r3_7yyyyyyxyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r3_7yyyyyyxyxe() -> {r3_7yyyyyyxyxm() == B.sole(r3_7yyyyyyxym(), 2n, Game.South{}, B.Sand{}) : +List<B.Mask>}:
  {==}

def r3_7yyyyyyxyx() -> B.Tree:
  B.Starve{B.Sand{}, 0n}

def r3_7yyyyyyxyx_ok() -> M.Yes(B.check(r3_7yyyyyyxyx(), T.foot(), T.lamps(), r3_7yyyyyyxyxm(), Nil{})):
  {==}

def r3_7yyyyyyxyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r3_7yyyyyyxyye() -> {r3_7yyyyyyxyym() == B.gap(r3_7yyyyyyxym(), 2n, Game.South{}, B.Of{B.Sand{}}, False{}) : +List<B.Mask>}:
  {==}

def r3_7yyyyyyxyy() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Packs{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Loads{}, B.Lone{3n}, B.Cut{3n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Points{Game.West{}}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 2n}, B.Cut{4n, B.To{0n}, B.Sole{3n, Game.North{}, B.Sand{}, B.Gap{0n, Game.South{}, B.Outs{}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Cut{1n, B.Hubs{}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Cut{1n, B.Overs{}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.North{}, 1n}]}, B.Cut{1n, B.Gates{}, B.Starve{B.Sil{}, 2n}, B.Cut{1n, B.Unls{}, B.Starve{B.Sil{}, 2n}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}}}}}}, B.Cut{3n, B.Hubs{}, B.Starve{B.Sand{}, 2n}, B.Cut{3n, B.Overs{}, B.Starve{B.Sand{}, 2n}, B.Cut{3n, B.Gates{}, B.Starve{B.Sand{}, 2n}, B.Cut{3n, B.Unls{}, B.Cut{3n, B.Lets{B.Coal{}}, B.Cut{3n, B.Lets{B.Sand{}}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Sole{4n, Game.South{}, B.Sand{}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Cut{1n, B.Hubs{}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Cut{1n, B.Overs{}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.North{}, 1n}]}, B.Cut{1n, B.Gates{}, B.Starve{B.Sil{}, 2n}, B.Cut{1n, B.Unls{}, B.Starve{B.Sil{}, 2n}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}}}}}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Sole{0n, Game.South{}, B.Sand{}, B.Cut{1n, B.Hubs{}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Cut{1n, B.Overs{}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.North{}, 1n}]}, B.Cut{1n, B.Gates{}, B.Starve{B.Sil{}, 2n}, B.Cut{1n, B.Unls{}, B.Starve{B.Sil{}, 2n}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}}}}}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}}}}}, B.Tap{3n}}}, B.Starve{B.Sand{}, 2n}}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Sand{}, 2n}}}}}}, B.Starve{B.Sil{}, 3n}}}}}}}}}}}}

def r3_7yyyyyyxyy_ok() -> M.Yes(B.check(r3_7yyyyyyxyy(), T.foot(), T.lamps(), r3_7yyyyyyxyym(), Nil{})):
  {==}

def r3_7yyyyyyxy_ok() -> M.Yes(B.check(B.Sole{2n, Game.South{}, B.Sand{}, r3_7yyyyyyxyx(), r3_7yyyyyyxyy()}, T.foot(), T.lamps(), r3_7yyyyyyxym(), Nil{})):
  C.sole_ok(2n, Game.South{}, B.Sand{}, r3_7yyyyyyxyx(), r3_7yyyyyyxyy(), T.foot(), T.lamps(), r3_7yyyyyyxym(), Nil{}, r3_7yyyyyyxyxm(), r3_7yyyyyyxyym(), {==}, r3_7yyyyyyxyxe(), r3_7yyyyyyxyye(), r3_7yyyyyyxyx_ok(), r3_7yyyyyyxyy_ok())

def r3_7yyyyyyx_ok() -> M.Yes(B.check(B.Sole{2n, Game.South{}, B.Coal{}, r3_7yyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r3_7yyyyyyxyx(), r3_7yyyyyyxyy()}}, T.foot(), T.lamps(), r3_7yyyyyyxm(), Nil{})):
  C.sole_ok(2n, Game.South{}, B.Coal{}, r3_7yyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r3_7yyyyyyxyx(), r3_7yyyyyyxyy()}, T.foot(), T.lamps(), r3_7yyyyyyxm(), Nil{}, r3_7yyyyyyxxm(), r3_7yyyyyyxym(), {==}, r3_7yyyyyyxxe(), r3_7yyyyyyxye(), r3_7yyyyyyxx_ok(), r3_7yyyyyyxy_ok())

def r3_7yyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r3_7yyyyyyye() -> {r3_7yyyyyyym() == B.cut(r3_7yyyyyym(), 2n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r3_7yyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r3_7yyyyyyyxe() -> {r3_7yyyyyyyxm() == B.cut(r3_7yyyyyyym(), 3n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r3_7yyyyyyyxxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r3_7yyyyyyyxxe() -> {r3_7yyyyyyyxxm() == B.cut(r3_7yyyyyyyxm(), 2n, B.Crosses{}, True{}) : +List<B.Mask>}:
  {==}

def r3_7yyyyyyyxx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r3_7yyyyyyyxx_ok() -> M.Yes(B.check(r3_7yyyyyyyxx(), T.foot(), T.lamps(), r3_7yyyyyyyxxm(), Nil{})):
  {==}

def r3_7yyyyyyyxym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r3_7yyyyyyyxye() -> {r3_7yyyyyyyxym() == B.cut(r3_7yyyyyyyxm(), 2n, B.Crosses{}, False{}) : +List<B.Mask>}:
  {==}

def r3_7yyyyyyyxyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r3_7yyyyyyyxyxe() -> {r3_7yyyyyyyxyxm() == B.cut(r3_7yyyyyyyxym(), 2n, B.Links{}, True{}) : +List<B.Mask>}:
  {==}

def r3_7yyyyyyyxyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r3_7yyyyyyyxyx_ok() -> M.Yes(B.check(r3_7yyyyyyyxyx(), T.foot(), T.lamps(), r3_7yyyyyyyxyxm(), Nil{})):
  {==}

def r3_7yyyyyyyxyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r3_7yyyyyyyxyye() -> {r3_7yyyyyyyxyym() == B.cut(r3_7yyyyyyyxym(), 2n, B.Links{}, False{}) : +List<B.Mask>}:
  {==}

def r3_7yyyyyyyxyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Tray{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r3_7yyyyyyyxyyxe() -> {r3_7yyyyyyyxyyxm() == B.cut(r3_7yyyyyyyxyym(), 2n, B.Packs{}, True{}) : +List<B.Mask>}:
  {==}

def r3_7yyyyyyyxyyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r3_7yyyyyyyxyyx_ok() -> M.Yes(B.check(r3_7yyyyyyyxyyx(), T.foot(), T.lamps(), r3_7yyyyyyyxyyxm(), Nil{})):
  {==}

def r3_7yyyyyyyxyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r3_7yyyyyyyxyyye() -> {r3_7yyyyyyyxyyym() == B.cut(r3_7yyyyyyyxyym(), 2n, B.Packs{}, False{}) : +List<B.Mask>}:
  {==}

def r3_7yyyyyyyxyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r3_7yyyyyyyxyyyxe() -> {r3_7yyyyyyyxyyyxm() == B.cut(r3_7yyyyyyyxyyym(), 2n, B.Loads{}, True{}) : +List<B.Mask>}:
  {==}

def r3_7yyyyyyyxyyyx() -> B.Tree:
  B.Lone{2n}

def r3_7yyyyyyyxyyyx_ok() -> M.Yes(B.check(r3_7yyyyyyyxyyyx(), T.foot(), T.lamps(), r3_7yyyyyyyxyyyxm(), Nil{})):
  {==}

def r3_7yyyyyyyxyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r3_7yyyyyyyxyyyye() -> {r3_7yyyyyyyxyyyym() == B.cut(r3_7yyyyyyyxyyym(), 2n, B.Loads{}, False{}) : +List<B.Mask>}:
  {==}

def r3_7yyyyyyyxyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Belt{Game.North{}}, B.Arm{Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r3_7yyyyyyyxyyyyxe() -> {r3_7yyyyyyyxyyyyxm() == B.cut(r3_7yyyyyyyxyyyym(), 2n, B.Points{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r3_7yyyyyyyxyyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r3_7yyyyyyyxyyyyx_ok() -> M.Yes(B.check(r3_7yyyyyyyxyyyyx(), T.foot(), T.lamps(), r3_7yyyyyyyxyyyyxm(), Nil{})):
  {==}

def r3_7yyyyyyyxyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r3_7yyyyyyyxyyyyye() -> {r3_7yyyyyyyxyyyyym() == B.cut(r3_7yyyyyyyxyyyym(), 2n, B.Points{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r3_7yyyyyyyxyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Belt{Game.West{}}, B.Arm{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r3_7yyyyyyyxyyyyyxe() -> {r3_7yyyyyyyxyyyyyxm() == B.cut(r3_7yyyyyyyxyyyyym(), 2n, B.Points{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r3_7yyyyyyyxyyyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r3_7yyyyyyyxyyyyyx_ok() -> M.Yes(B.check(r3_7yyyyyyyxyyyyyx(), T.foot(), T.lamps(), r3_7yyyyyyyxyyyyyxm(), Nil{})):
  {==}

def r3_7yyyyyyyxyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r3_7yyyyyyyxyyyyyye() -> {r3_7yyyyyyyxyyyyyym() == B.cut(r3_7yyyyyyyxyyyyym(), 2n, B.Points{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r3_7yyyyyyyxyyyyyy() -> B.Tree:
  B.Cut{2n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 2n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{3n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Ends{}, B.Cut{4n, B.To{0n}, B.Starve{B.Coal{}, 2n}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 2n}}}}}}}, B.Cut{2n, B.Hubs{}, B.Starve{B.Sand{}, 2n}, B.Cut{2n, B.Overs{}, B.Starve{B.Sand{}, 2n}, B.Cut{2n, B.Gates{}, B.Starve{B.Sand{}, 2n}, B.Cut{2n, B.Belts{}, B.Starve{B.Sand{}, 2n}, B.Sole{0n, Game.South{}, B.Sand{}, B.Cut{1n, B.Hubs{}, B.Leak{B.Sand{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Cut{1n, B.Overs{}, B.Leak{B.Sand{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.North{}, 1n}]}, B.Cut{1n, B.Belts{}, B.Leak{B.Sand{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Cut{2n, B.Unls{}, B.Cut{2n, B.Lets{B.Coal{}}, B.Cut{2n, B.Lets{B.Sand{}}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 2n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Tap{2n}}}, B.Starve{B.Sand{}, 2n}}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Sand{}, 2n}}}}}, B.Cut{4n, B.To{0n}, B.Cut{2n, B.Unls{}, B.Cut{2n, B.Lets{B.Coal{}}, B.Cut{2n, B.Lets{B.Sand{}}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Sole{4n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Cut{1n, B.Hubs{}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Cut{1n, B.Overs{}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.North{}, 1n}]}, B.Cut{1n, B.Gates{}, B.Starve{B.Sil{}, 2n}, B.Cut{1n, B.Unls{}, B.Starve{B.Sil{}, 2n}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}}}}}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}}}}, B.Tap{2n}}}, B.Starve{B.Sand{}, 2n}}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Sand{}, 2n}}, B.Starve{B.Sand{}, 0n}}}}}}}}}}}}}

def r3_7yyyyyyyxyyyyyy_ok() -> M.Yes(B.check(r3_7yyyyyyyxyyyyyy(), T.foot(), T.lamps(), r3_7yyyyyyyxyyyyyym(), Nil{})):
  {==}

def r3_7yyyyyyyxyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Points{Game.West{}}, r3_7yyyyyyyxyyyyyx(), r3_7yyyyyyyxyyyyyy()}, T.foot(), T.lamps(), r3_7yyyyyyyxyyyyym(), Nil{})):
  C.cut_ok(2n, B.Points{Game.West{}}, r3_7yyyyyyyxyyyyyx(), r3_7yyyyyyyxyyyyyy(), T.foot(), T.lamps(), r3_7yyyyyyyxyyyyym(), Nil{}, r3_7yyyyyyyxyyyyyxm(), r3_7yyyyyyyxyyyyyym(), r3_7yyyyyyyxyyyyyxe(), r3_7yyyyyyyxyyyyyye(), r3_7yyyyyyyxyyyyyx_ok(), r3_7yyyyyyyxyyyyyy_ok())

def r3_7yyyyyyyxyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Points{Game.North{}}, r3_7yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r3_7yyyyyyyxyyyyyx(), r3_7yyyyyyyxyyyyyy()}}, T.foot(), T.lamps(), r3_7yyyyyyyxyyyym(), Nil{})):
  C.cut_ok(2n, B.Points{Game.North{}}, r3_7yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r3_7yyyyyyyxyyyyyx(), r3_7yyyyyyyxyyyyyy()}, T.foot(), T.lamps(), r3_7yyyyyyyxyyyym(), Nil{}, r3_7yyyyyyyxyyyyxm(), r3_7yyyyyyyxyyyyym(), r3_7yyyyyyyxyyyyxe(), r3_7yyyyyyyxyyyyye(), r3_7yyyyyyyxyyyyx_ok(), r3_7yyyyyyyxyyyyy_ok())

def r3_7yyyyyyyxyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Loads{}, r3_7yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.North{}}, r3_7yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r3_7yyyyyyyxyyyyyx(), r3_7yyyyyyyxyyyyyy()}}}, T.foot(), T.lamps(), r3_7yyyyyyyxyyym(), Nil{})):
  C.cut_ok(2n, B.Loads{}, r3_7yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.North{}}, r3_7yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r3_7yyyyyyyxyyyyyx(), r3_7yyyyyyyxyyyyyy()}}, T.foot(), T.lamps(), r3_7yyyyyyyxyyym(), Nil{}, r3_7yyyyyyyxyyyxm(), r3_7yyyyyyyxyyyym(), r3_7yyyyyyyxyyyxe(), r3_7yyyyyyyxyyyye(), r3_7yyyyyyyxyyyx_ok(), r3_7yyyyyyyxyyyy_ok())

def r3_7yyyyyyyxyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Packs{}, r3_7yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r3_7yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.North{}}, r3_7yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r3_7yyyyyyyxyyyyyx(), r3_7yyyyyyyxyyyyyy()}}}}, T.foot(), T.lamps(), r3_7yyyyyyyxyym(), Nil{})):
  C.cut_ok(2n, B.Packs{}, r3_7yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r3_7yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.North{}}, r3_7yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r3_7yyyyyyyxyyyyyx(), r3_7yyyyyyyxyyyyyy()}}}, T.foot(), T.lamps(), r3_7yyyyyyyxyym(), Nil{}, r3_7yyyyyyyxyyxm(), r3_7yyyyyyyxyyym(), r3_7yyyyyyyxyyxe(), r3_7yyyyyyyxyyye(), r3_7yyyyyyyxyyx_ok(), r3_7yyyyyyyxyyy_ok())

def r3_7yyyyyyyxy_ok() -> M.Yes(B.check(B.Cut{2n, B.Links{}, r3_7yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r3_7yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r3_7yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.North{}}, r3_7yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r3_7yyyyyyyxyyyyyx(), r3_7yyyyyyyxyyyyyy()}}}}}, T.foot(), T.lamps(), r3_7yyyyyyyxym(), Nil{})):
  C.cut_ok(2n, B.Links{}, r3_7yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r3_7yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r3_7yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.North{}}, r3_7yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r3_7yyyyyyyxyyyyyx(), r3_7yyyyyyyxyyyyyy()}}}}, T.foot(), T.lamps(), r3_7yyyyyyyxym(), Nil{}, r3_7yyyyyyyxyxm(), r3_7yyyyyyyxyym(), r3_7yyyyyyyxyxe(), r3_7yyyyyyyxyye(), r3_7yyyyyyyxyx_ok(), r3_7yyyyyyyxyy_ok())

def r3_7yyyyyyyx_ok() -> M.Yes(B.check(B.Cut{2n, B.Crosses{}, r3_7yyyyyyyxx(), B.Cut{2n, B.Links{}, r3_7yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r3_7yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r3_7yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.North{}}, r3_7yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r3_7yyyyyyyxyyyyyx(), r3_7yyyyyyyxyyyyyy()}}}}}}, T.foot(), T.lamps(), r3_7yyyyyyyxm(), Nil{})):
  C.cut_ok(2n, B.Crosses{}, r3_7yyyyyyyxx(), B.Cut{2n, B.Links{}, r3_7yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r3_7yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r3_7yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.North{}}, r3_7yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r3_7yyyyyyyxyyyyyx(), r3_7yyyyyyyxyyyyyy()}}}}}, T.foot(), T.lamps(), r3_7yyyyyyyxm(), Nil{}, r3_7yyyyyyyxxm(), r3_7yyyyyyyxym(), r3_7yyyyyyyxxe(), r3_7yyyyyyyxye(), r3_7yyyyyyyxx_ok(), r3_7yyyyyyyxy_ok())

def r3_7yyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r3_7yyyyyyyye() -> {r3_7yyyyyyyym() == B.cut(r3_7yyyyyyym(), 3n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r3_7yyyyyyyy() -> B.Tree:
  B.Dark{0n}

def r3_7yyyyyyyy_ok() -> M.Yes(B.check(r3_7yyyyyyyy(), T.foot(), T.lamps(), r3_7yyyyyyyym(), Nil{})):
  {==}

def r3_7yyyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r3_7yyyyyyyxx(), B.Cut{2n, B.Links{}, r3_7yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r3_7yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r3_7yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.North{}}, r3_7yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r3_7yyyyyyyxyyyyyx(), r3_7yyyyyyyxyyyyyy()}}}}}}, r3_7yyyyyyyy()}, T.foot(), T.lamps(), r3_7yyyyyyym(), Nil{})):
  C.cut_ok(3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r3_7yyyyyyyxx(), B.Cut{2n, B.Links{}, r3_7yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r3_7yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r3_7yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.North{}}, r3_7yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r3_7yyyyyyyxyyyyyx(), r3_7yyyyyyyxyyyyyy()}}}}}}, r3_7yyyyyyyy(), T.foot(), T.lamps(), r3_7yyyyyyym(), Nil{}, r3_7yyyyyyyxm(), r3_7yyyyyyyym(), r3_7yyyyyyyxe(), r3_7yyyyyyyye(), r3_7yyyyyyyx_ok(), r3_7yyyyyyyy_ok())

def r3_7yyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r3_7yyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r3_7yyyyyyxyx(), r3_7yyyyyyxyy()}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r3_7yyyyyyyxx(), B.Cut{2n, B.Links{}, r3_7yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r3_7yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r3_7yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.North{}}, r3_7yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r3_7yyyyyyyxyyyyyx(), r3_7yyyyyyyxyyyyyy()}}}}}}, r3_7yyyyyyyy()}}, T.foot(), T.lamps(), r3_7yyyyyym(), Nil{})):
  C.cut_ok(2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r3_7yyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r3_7yyyyyyxyx(), r3_7yyyyyyxyy()}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r3_7yyyyyyyxx(), B.Cut{2n, B.Links{}, r3_7yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r3_7yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r3_7yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.North{}}, r3_7yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r3_7yyyyyyyxyyyyyx(), r3_7yyyyyyyxyyyyyy()}}}}}}, r3_7yyyyyyyy()}, T.foot(), T.lamps(), r3_7yyyyyym(), Nil{}, r3_7yyyyyyxm(), r3_7yyyyyyym(), r3_7yyyyyyxe(), r3_7yyyyyyye(), r3_7yyyyyyx_ok(), r3_7yyyyyyy_ok())

def r3_7yyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.West{}}, r3_7yyyyyx(), B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r3_7yyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r3_7yyyyyyxyx(), r3_7yyyyyyxyy()}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r3_7yyyyyyyxx(), B.Cut{2n, B.Links{}, r3_7yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r3_7yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r3_7yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.North{}}, r3_7yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r3_7yyyyyyyxyyyyyx(), r3_7yyyyyyyxyyyyyy()}}}}}}, r3_7yyyyyyyy()}}}, T.foot(), T.lamps(), r3_7yyyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.West{}}, r3_7yyyyyx(), B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r3_7yyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r3_7yyyyyyxyx(), r3_7yyyyyyxyy()}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r3_7yyyyyyyxx(), B.Cut{2n, B.Links{}, r3_7yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r3_7yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r3_7yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.North{}}, r3_7yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r3_7yyyyyyyxyyyyyx(), r3_7yyyyyyyxyyyyyy()}}}}}}, r3_7yyyyyyyy()}}, T.foot(), T.lamps(), r3_7yyyyym(), Nil{}, r3_7yyyyyxm(), r3_7yyyyyym(), r3_7yyyyyxe(), r3_7yyyyyye(), r3_7yyyyyx_ok(), r3_7yyyyyy_ok())

def r3_7yyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.North{}}, r3_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_7yyyyyx(), B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r3_7yyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r3_7yyyyyyxyx(), r3_7yyyyyyxyy()}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r3_7yyyyyyyxx(), B.Cut{2n, B.Links{}, r3_7yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r3_7yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r3_7yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.North{}}, r3_7yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r3_7yyyyyyyxyyyyyx(), r3_7yyyyyyyxyyyyyy()}}}}}}, r3_7yyyyyyyy()}}}}, T.foot(), T.lamps(), r3_7yyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.North{}}, r3_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_7yyyyyx(), B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r3_7yyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r3_7yyyyyyxyx(), r3_7yyyyyyxyy()}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r3_7yyyyyyyxx(), B.Cut{2n, B.Links{}, r3_7yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r3_7yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r3_7yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.North{}}, r3_7yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r3_7yyyyyyyxyyyyyx(), r3_7yyyyyyyxyyyyyy()}}}}}}, r3_7yyyyyyyy()}}}, T.foot(), T.lamps(), r3_7yyyym(), Nil{}, r3_7yyyyxm(), r3_7yyyyym(), r3_7yyyyxe(), r3_7yyyyye(), r3_7yyyyx_ok(), r3_7yyyyy_ok())

def r3_7yyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.East{}}, r3_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_7yyyyyx(), B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r3_7yyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r3_7yyyyyyxyx(), r3_7yyyyyyxyy()}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r3_7yyyyyyyxx(), B.Cut{2n, B.Links{}, r3_7yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r3_7yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r3_7yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.North{}}, r3_7yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r3_7yyyyyyyxyyyyyx(), r3_7yyyyyyyxyyyyyy()}}}}}}, r3_7yyyyyyyy()}}}}}, T.foot(), T.lamps(), r3_7yyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.East{}}, r3_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_7yyyyyx(), B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r3_7yyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r3_7yyyyyyxyx(), r3_7yyyyyyxyy()}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r3_7yyyyyyyxx(), B.Cut{2n, B.Links{}, r3_7yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r3_7yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r3_7yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.North{}}, r3_7yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r3_7yyyyyyyxyyyyyx(), r3_7yyyyyyyxyyyyyy()}}}}}}, r3_7yyyyyyyy()}}}}, T.foot(), T.lamps(), r3_7yyym(), Nil{}, r3_7yyyxm(), r3_7yyyym(), r3_7yyyxe(), r3_7yyyye(), r3_7yyyx_ok(), r3_7yyyy_ok())

def r3_7yy_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.South{}}, r3_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_7yyyyyx(), B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r3_7yyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r3_7yyyyyyxyx(), r3_7yyyyyyxyy()}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r3_7yyyyyyyxx(), B.Cut{2n, B.Links{}, r3_7yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r3_7yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r3_7yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.North{}}, r3_7yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r3_7yyyyyyyxyyyyyx(), r3_7yyyyyyyxyyyyyy()}}}}}}, r3_7yyyyyyyy()}}}}}}, T.foot(), T.lamps(), r3_7yym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.South{}}, r3_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_7yyyyyx(), B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r3_7yyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r3_7yyyyyyxyx(), r3_7yyyyyyxyy()}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r3_7yyyyyyyxx(), B.Cut{2n, B.Links{}, r3_7yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r3_7yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r3_7yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.North{}}, r3_7yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r3_7yyyyyyyxyyyyyx(), r3_7yyyyyyyxyyyyyy()}}}}}}, r3_7yyyyyyyy()}}}}}, T.foot(), T.lamps(), r3_7yym(), Nil{}, r3_7yyxm(), r3_7yyym(), r3_7yyxe(), r3_7yyye(), r3_7yyx_ok(), r3_7yyy_ok())

def r3_7y_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.West{}}, r3_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_7yyyyyx(), B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r3_7yyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r3_7yyyyyyxyx(), r3_7yyyyyyxyy()}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r3_7yyyyyyyxx(), B.Cut{2n, B.Links{}, r3_7yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r3_7yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r3_7yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.North{}}, r3_7yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r3_7yyyyyyyxyyyyyx(), r3_7yyyyyyyxyyyyyy()}}}}}}, r3_7yyyyyyyy()}}}}}}}, T.foot(), T.lamps(), r3_7ym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.West{}}, r3_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_7yyyyyx(), B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r3_7yyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r3_7yyyyyyxyx(), r3_7yyyyyyxyy()}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r3_7yyyyyyyxx(), B.Cut{2n, B.Links{}, r3_7yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r3_7yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r3_7yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.North{}}, r3_7yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r3_7yyyyyyyxyyyyyx(), r3_7yyyyyyyxyyyyyy()}}}}}}, r3_7yyyyyyyy()}}}}}}, T.foot(), T.lamps(), r3_7ym(), Nil{}, r3_7yxm(), r3_7yym(), r3_7yxe(), r3_7yye(), r3_7yx_ok(), r3_7yy_ok())

def r3_7_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.East{}}, r3_7x(), B.Cut{2n, B.Faces{Game.West{}}, r3_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_7yyyyyx(), B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r3_7yyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r3_7yyyyyyxyx(), r3_7yyyyyyxyy()}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r3_7yyyyyyyxx(), B.Cut{2n, B.Links{}, r3_7yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r3_7yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r3_7yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.North{}}, r3_7yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r3_7yyyyyyyxyyyyyx(), r3_7yyyyyyyxyyyyyy()}}}}}}, r3_7yyyyyyyy()}}}}}}}}, T.foot(), T.lamps(), r3_7m(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.East{}}, r3_7x(), B.Cut{2n, B.Faces{Game.West{}}, r3_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_7yyyyyx(), B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r3_7yyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r3_7yyyyyyxyx(), r3_7yyyyyyxyy()}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r3_7yyyyyyyxx(), B.Cut{2n, B.Links{}, r3_7yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r3_7yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r3_7yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.North{}}, r3_7yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r3_7yyyyyyyxyyyyyx(), r3_7yyyyyyyxyyyyyy()}}}}}}, r3_7yyyyyyyy()}}}}}}}, T.foot(), T.lamps(), r3_7m(), Nil{}, r3_7xm(), r3_7ym(), r3_7xe(), r3_7ye(), r3_7x_ok(), r3_7y_ok())

def r3_8m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_8e() -> {r3_8m() == B.meld(T.a3(), T.b8()) : +List<B.Mask>}:
  {==}

def r3_8xm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_8xe() -> {r3_8xm() == B.cut(r3_8m(), 2n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r3_8x() -> B.Tree:
  B.Lone{2n}

def r3_8x_ok() -> M.Yes(B.check(r3_8x(), T.foot(), T.lamps(), r3_8xm(), Nil{})):
  {==}

def r3_8ym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_8ye() -> {r3_8ym() == B.cut(r3_8m(), 2n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r3_8yxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_8yxe() -> {r3_8yxm() == B.cut(r3_8ym(), 2n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r3_8yx() -> B.Tree:
  B.Lone{2n}

def r3_8yx_ok() -> M.Yes(B.check(r3_8yx(), T.foot(), T.lamps(), r3_8yxm(), Nil{})):
  {==}

def r3_8yym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_8yye() -> {r3_8yym() == B.cut(r3_8ym(), 2n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r3_8yyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_8yyxe() -> {r3_8yyxm() == B.cut(r3_8yym(), 2n, B.Faces{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r3_8yyx() -> B.Tree:
  B.Lone{2n}

def r3_8yyx_ok() -> M.Yes(B.check(r3_8yyx(), T.foot(), T.lamps(), r3_8yyxm(), Nil{})):
  {==}

def r3_8yyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_8yyye() -> {r3_8yyym() == B.cut(r3_8yym(), 2n, B.Faces{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r3_8yyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_8yyyxe() -> {r3_8yyyxm() == B.cut(r3_8yyym(), 3n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r3_8yyyx() -> B.Tree:
  B.Lone{3n}

def r3_8yyyx_ok() -> M.Yes(B.check(r3_8yyyx(), T.foot(), T.lamps(), r3_8yyyxm(), Nil{})):
  {==}

def r3_8yyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_8yyyye() -> {r3_8yyyym() == B.cut(r3_8yyym(), 3n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r3_8yyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.North{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_8yyyyxe() -> {r3_8yyyyxm() == B.cut(r3_8yyyym(), 3n, B.Faces{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r3_8yyyyx() -> B.Tree:
  B.Lone{3n}

def r3_8yyyyx_ok() -> M.Yes(B.check(r3_8yyyyx(), T.foot(), T.lamps(), r3_8yyyyxm(), Nil{})):
  {==}

def r3_8yyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_8yyyyye() -> {r3_8yyyyym() == B.cut(r3_8yyyym(), 3n, B.Faces{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r3_8yyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_8yyyyyxe() -> {r3_8yyyyyxm() == B.cut(r3_8yyyyym(), 3n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r3_8yyyyyx() -> B.Tree:
  B.Lone{3n}

def r3_8yyyyyx_ok() -> M.Yes(B.check(r3_8yyyyyx(), T.foot(), T.lamps(), r3_8yyyyyxm(), Nil{})):
  {==}

def r3_8yyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_8yyyyyye() -> {r3_8yyyyyym() == B.cut(r3_8yyyyym(), 3n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r3_8yyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_8yyyyyyxe() -> {r3_8yyyyyyxm() == B.cut(r3_8yyyyyym(), 3n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r3_8yyyyyyx() -> B.Tree:
  B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 3n}, B.Sole{0n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Dead{}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Ends{}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Packs{}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Loads{}, B.Lone{2n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Points{Game.North{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Aims{Game.North{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Aims{Game.South{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.To{2n}, B.Starve{B.Sil{}, 2n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 3n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 3n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{3n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Sole{4n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 3n}, B.Sole{4n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 3n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{5n, Game.North{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}}}}}}}}

def r3_8yyyyyyx_ok() -> M.Yes(B.check(r3_8yyyyyyx(), T.foot(), T.lamps(), r3_8yyyyyyxm(), Nil{})):
  {==}

def r3_8yyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_8yyyyyyye() -> {r3_8yyyyyyym() == B.cut(r3_8yyyyyym(), 3n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r3_8yyyyyyy() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Packs{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Loads{}, B.Lone{3n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Points{Game.South{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Aims{Game.East{}}, B.Starve{B.Sil{}, 2n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 3n}, B.Sole{0n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Aims{Game.North{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Aims{Game.South{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.To{3n}, B.Starve{B.Sil{}, 2n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{3n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{4n, B.To{0n}, B.Sole{4n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 3n}, B.Sole{4n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 3n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{5n, Game.North{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}}}}, B.Dark{0n}}

def r3_8yyyyyyy_ok() -> M.Yes(B.check(r3_8yyyyyyy(), T.foot(), T.lamps(), r3_8yyyyyyym(), Nil{})):
  {==}

def r3_8yyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Dead{}, r3_8yyyyyyx(), r3_8yyyyyyy()}, T.foot(), T.lamps(), r3_8yyyyyym(), Nil{})):
  C.cut_ok(3n, B.Dead{}, r3_8yyyyyyx(), r3_8yyyyyyy(), T.foot(), T.lamps(), r3_8yyyyyym(), Nil{}, r3_8yyyyyyxm(), r3_8yyyyyyym(), r3_8yyyyyyxe(), r3_8yyyyyyye(), r3_8yyyyyyx_ok(), r3_8yyyyyyy_ok())

def r3_8yyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.West{}}, r3_8yyyyyx(), B.Cut{3n, B.Dead{}, r3_8yyyyyyx(), r3_8yyyyyyy()}}, T.foot(), T.lamps(), r3_8yyyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.West{}}, r3_8yyyyyx(), B.Cut{3n, B.Dead{}, r3_8yyyyyyx(), r3_8yyyyyyy()}, T.foot(), T.lamps(), r3_8yyyyym(), Nil{}, r3_8yyyyyxm(), r3_8yyyyyym(), r3_8yyyyyxe(), r3_8yyyyyye(), r3_8yyyyyx_ok(), r3_8yyyyyy_ok())

def r3_8yyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.North{}}, r3_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_8yyyyyx(), B.Cut{3n, B.Dead{}, r3_8yyyyyyx(), r3_8yyyyyyy()}}}, T.foot(), T.lamps(), r3_8yyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.North{}}, r3_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_8yyyyyx(), B.Cut{3n, B.Dead{}, r3_8yyyyyyx(), r3_8yyyyyyy()}}, T.foot(), T.lamps(), r3_8yyyym(), Nil{}, r3_8yyyyxm(), r3_8yyyyym(), r3_8yyyyxe(), r3_8yyyyye(), r3_8yyyyx_ok(), r3_8yyyyy_ok())

def r3_8yyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.East{}}, r3_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_8yyyyyx(), B.Cut{3n, B.Dead{}, r3_8yyyyyyx(), r3_8yyyyyyy()}}}}, T.foot(), T.lamps(), r3_8yyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.East{}}, r3_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_8yyyyyx(), B.Cut{3n, B.Dead{}, r3_8yyyyyyx(), r3_8yyyyyyy()}}}, T.foot(), T.lamps(), r3_8yyym(), Nil{}, r3_8yyyxm(), r3_8yyyym(), r3_8yyyxe(), r3_8yyyye(), r3_8yyyx_ok(), r3_8yyyy_ok())

def r3_8yy_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.South{}}, r3_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_8yyyyyx(), B.Cut{3n, B.Dead{}, r3_8yyyyyyx(), r3_8yyyyyyy()}}}}}, T.foot(), T.lamps(), r3_8yym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.South{}}, r3_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_8yyyyyx(), B.Cut{3n, B.Dead{}, r3_8yyyyyyx(), r3_8yyyyyyy()}}}}, T.foot(), T.lamps(), r3_8yym(), Nil{}, r3_8yyxm(), r3_8yyym(), r3_8yyxe(), r3_8yyye(), r3_8yyx_ok(), r3_8yyy_ok())

def r3_8y_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.West{}}, r3_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_8yyyyyx(), B.Cut{3n, B.Dead{}, r3_8yyyyyyx(), r3_8yyyyyyy()}}}}}}, T.foot(), T.lamps(), r3_8ym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.West{}}, r3_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_8yyyyyx(), B.Cut{3n, B.Dead{}, r3_8yyyyyyx(), r3_8yyyyyyy()}}}}}, T.foot(), T.lamps(), r3_8ym(), Nil{}, r3_8yxm(), r3_8yym(), r3_8yxe(), r3_8yye(), r3_8yx_ok(), r3_8yy_ok())

def r3_8_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.East{}}, r3_8x(), B.Cut{2n, B.Faces{Game.West{}}, r3_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_8yyyyyx(), B.Cut{3n, B.Dead{}, r3_8yyyyyyx(), r3_8yyyyyyy()}}}}}}}, T.foot(), T.lamps(), r3_8m(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.East{}}, r3_8x(), B.Cut{2n, B.Faces{Game.West{}}, r3_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_8yyyyyx(), B.Cut{3n, B.Dead{}, r3_8yyyyyyx(), r3_8yyyyyyy()}}}}}}, T.foot(), T.lamps(), r3_8m(), Nil{}, r3_8xm(), r3_8ym(), r3_8xe(), r3_8ye(), r3_8x_ok(), r3_8y_ok())

def r3_9m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r3_9e() -> {r3_9m() == B.meld(T.a3(), T.b9()) : +List<B.Mask>}:
  {==}

def r3_9() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Dead{}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Dark{0n}}}}}}

def r3_9_ok() -> M.Yes(B.check(r3_9(), T.foot(), T.lamps(), r3_9m(), Nil{})):
  {==}

def r3_10m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r3_10e() -> {r3_10m() == B.meld(T.a3(), T.b10()) : +List<B.Mask>}:
  {==}

def r3_10xm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r3_10xe() -> {r3_10xm() == B.cut(r3_10m(), 2n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r3_10x() -> B.Tree:
  B.Lone{2n}

def r3_10x_ok() -> M.Yes(B.check(r3_10x(), T.foot(), T.lamps(), r3_10xm(), Nil{})):
  {==}

def r3_10ym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r3_10ye() -> {r3_10ym() == B.cut(r3_10m(), 2n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r3_10yxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r3_10yxe() -> {r3_10yxm() == B.cut(r3_10ym(), 2n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r3_10yx() -> B.Tree:
  B.Lone{2n}

def r3_10yx_ok() -> M.Yes(B.check(r3_10yx(), T.foot(), T.lamps(), r3_10yxm(), Nil{})):
  {==}

def r3_10yym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r3_10yye() -> {r3_10yym() == B.cut(r3_10ym(), 2n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r3_10yyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r3_10yyxe() -> {r3_10yyxm() == B.cut(r3_10yym(), 2n, B.Faces{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r3_10yyx() -> B.Tree:
  B.Lone{2n}

def r3_10yyx_ok() -> M.Yes(B.check(r3_10yyx(), T.foot(), T.lamps(), r3_10yyxm(), Nil{})):
  {==}

def r3_10yyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r3_10yyye() -> {r3_10yyym() == B.cut(r3_10yym(), 2n, B.Faces{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r3_10yyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r3_10yyyxe() -> {r3_10yyyxm() == B.cut(r3_10yyym(), 3n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r3_10yyyx() -> B.Tree:
  B.Lone{3n}

def r3_10yyyx_ok() -> M.Yes(B.check(r3_10yyyx(), T.foot(), T.lamps(), r3_10yyyxm(), Nil{})):
  {==}

def r3_10yyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r3_10yyyye() -> {r3_10yyyym() == B.cut(r3_10yyym(), 3n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r3_10yyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.North{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r3_10yyyyxe() -> {r3_10yyyyxm() == B.cut(r3_10yyyym(), 3n, B.Faces{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r3_10yyyyx() -> B.Tree:
  B.Lone{3n}

def r3_10yyyyx_ok() -> M.Yes(B.check(r3_10yyyyx(), T.foot(), T.lamps(), r3_10yyyyxm(), Nil{})):
  {==}

def r3_10yyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r3_10yyyyye() -> {r3_10yyyyym() == B.cut(r3_10yyyym(), 3n, B.Faces{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r3_10yyyyy() -> B.Tree:
  B.Cut{3n, B.Faces{Game.West{}}, B.Lone{3n}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, B.Starve{B.Sand{}, 2n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Sand{}, 2n}, B.Cut{2n, B.Overs{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Gates{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Unls{}, B.Starve{B.Sand{}, 3n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 2n}, B.Sole{0n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 2n}, B.Cut{2n, B.Ends{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Links{}, B.Cut{2n, B.Aims{Game.East{}}, B.Cut{2n, B.To{2n}, B.Starve{B.Sand{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Sand{}, 2n}}}}, B.Starve{B.Sand{}, 0n}}}}}, B.Starve{B.Sand{}, 2n}}, B.Starve{B.Sand{}, 0n}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Sand{}, 2n}, B.Cut{3n, B.Overs{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Gates{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Unls{}, B.Starve{B.Sand{}, 3n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 2n}, B.Sole{0n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 2n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Links{}, B.Cut{3n, B.Aims{Game.East{}}, B.Cut{3n, B.To{3n}, B.Starve{B.Sand{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Sole{3n, Game.North{}, B.Sand{}, B.Cut{4n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Sil{}, 2n}}}, B.Starve{B.Sand{}, 0n}}}}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Sand{}, 0n}}}}}}}}}}}}, B.Dark{0n}}}}

def r3_10yyyyy_ok() -> M.Yes(B.check(r3_10yyyyy(), T.foot(), T.lamps(), r3_10yyyyym(), Nil{})):
  {==}

def r3_10yyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.North{}}, r3_10yyyyx(), r3_10yyyyy()}, T.foot(), T.lamps(), r3_10yyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.North{}}, r3_10yyyyx(), r3_10yyyyy(), T.foot(), T.lamps(), r3_10yyyym(), Nil{}, r3_10yyyyxm(), r3_10yyyyym(), r3_10yyyyxe(), r3_10yyyyye(), r3_10yyyyx_ok(), r3_10yyyyy_ok())

def r3_10yyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.East{}}, r3_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_10yyyyx(), r3_10yyyyy()}}, T.foot(), T.lamps(), r3_10yyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.East{}}, r3_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_10yyyyx(), r3_10yyyyy()}, T.foot(), T.lamps(), r3_10yyym(), Nil{}, r3_10yyyxm(), r3_10yyyym(), r3_10yyyxe(), r3_10yyyye(), r3_10yyyx_ok(), r3_10yyyy_ok())

def r3_10yy_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.South{}}, r3_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_10yyyyx(), r3_10yyyyy()}}}, T.foot(), T.lamps(), r3_10yym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.South{}}, r3_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_10yyyyx(), r3_10yyyyy()}}, T.foot(), T.lamps(), r3_10yym(), Nil{}, r3_10yyxm(), r3_10yyym(), r3_10yyxe(), r3_10yyye(), r3_10yyx_ok(), r3_10yyy_ok())

def r3_10y_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.West{}}, r3_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_10yyyyx(), r3_10yyyyy()}}}}, T.foot(), T.lamps(), r3_10ym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.West{}}, r3_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_10yyyyx(), r3_10yyyyy()}}}, T.foot(), T.lamps(), r3_10ym(), Nil{}, r3_10yxm(), r3_10yym(), r3_10yxe(), r3_10yye(), r3_10yx_ok(), r3_10yy_ok())

def r3_10_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.East{}}, r3_10x(), B.Cut{2n, B.Faces{Game.West{}}, r3_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_10yyyyx(), r3_10yyyyy()}}}}}, T.foot(), T.lamps(), r3_10m(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.East{}}, r3_10x(), B.Cut{2n, B.Faces{Game.West{}}, r3_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_10yyyyx(), r3_10yyyyy()}}}}, T.foot(), T.lamps(), r3_10m(), Nil{}, r3_10xm(), r3_10ym(), r3_10xe(), r3_10ye(), r3_10x_ok(), r3_10y_ok())

def r3_11m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_11e() -> {r3_11m() == B.meld(T.a3(), T.b11()) : +List<B.Mask>}:
  {==}

def r3_11xm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_11xe() -> {r3_11xm() == B.cut(r3_11m(), 2n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r3_11x() -> B.Tree:
  B.Lone{2n}

def r3_11x_ok() -> M.Yes(B.check(r3_11x(), T.foot(), T.lamps(), r3_11xm(), Nil{})):
  {==}

def r3_11ym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_11ye() -> {r3_11ym() == B.cut(r3_11m(), 2n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r3_11yxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_11yxe() -> {r3_11yxm() == B.cut(r3_11ym(), 2n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r3_11yx() -> B.Tree:
  B.Lone{2n}

def r3_11yx_ok() -> M.Yes(B.check(r3_11yx(), T.foot(), T.lamps(), r3_11yxm(), Nil{})):
  {==}

def r3_11yym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_11yye() -> {r3_11yym() == B.cut(r3_11ym(), 2n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r3_11yyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_11yyxe() -> {r3_11yyxm() == B.cut(r3_11yym(), 2n, B.Faces{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r3_11yyx() -> B.Tree:
  B.Lone{2n}

def r3_11yyx_ok() -> M.Yes(B.check(r3_11yyx(), T.foot(), T.lamps(), r3_11yyxm(), Nil{})):
  {==}

def r3_11yyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_11yyye() -> {r3_11yyym() == B.cut(r3_11yym(), 2n, B.Faces{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r3_11yyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_11yyyxe() -> {r3_11yyyxm() == B.cut(r3_11yyym(), 3n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r3_11yyyx() -> B.Tree:
  B.Lone{3n}

def r3_11yyyx_ok() -> M.Yes(B.check(r3_11yyyx(), T.foot(), T.lamps(), r3_11yyyxm(), Nil{})):
  {==}

def r3_11yyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_11yyyye() -> {r3_11yyyym() == B.cut(r3_11yyym(), 3n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r3_11yyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.North{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_11yyyyxe() -> {r3_11yyyyxm() == B.cut(r3_11yyyym(), 3n, B.Faces{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r3_11yyyyx() -> B.Tree:
  B.Lone{3n}

def r3_11yyyyx_ok() -> M.Yes(B.check(r3_11yyyyx(), T.foot(), T.lamps(), r3_11yyyyxm(), Nil{})):
  {==}

def r3_11yyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_11yyyyye() -> {r3_11yyyyym() == B.cut(r3_11yyyym(), 3n, B.Faces{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r3_11yyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_11yyyyyxe() -> {r3_11yyyyyxm() == B.cut(r3_11yyyyym(), 3n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r3_11yyyyyx() -> B.Tree:
  B.Lone{3n}

def r3_11yyyyyx_ok() -> M.Yes(B.check(r3_11yyyyyx(), T.foot(), T.lamps(), r3_11yyyyyxm(), Nil{})):
  {==}

def r3_11yyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_11yyyyyye() -> {r3_11yyyyyym() == B.cut(r3_11yyyyym(), 3n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r3_11yyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_11yyyyyyxe() -> {r3_11yyyyyyxm() == B.cut(r3_11yyyyyym(), 3n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r3_11yyyyyyx() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Packs{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Loads{}, B.Lone{2n}, B.Cut{2n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Points{Game.West{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 2n}, B.Cut{2n, B.Aims{Game.North{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Aims{Game.West{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Aims{Game.South{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.To{2n}, B.Starve{B.Coal{}, 2n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{3n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Sole{0n, Game.South{}, B.Sand{}, B.Cut{1n, B.Hubs{}, B.Leak{B.Sand{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Cut{1n, B.Overs{}, B.Leak{B.Sand{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.North{}, 1n}]}, B.Cut{1n, B.Belts{}, B.Leak{B.Sand{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Cut{2n, B.Hubs{}, B.Starve{B.Sand{}, 2n}, B.Cut{2n, B.Overs{}, B.Starve{B.Sand{}, 2n}, B.Cut{2n, B.Gates{}, B.Starve{B.Sand{}, 2n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Sand{}, 2n}}}}}}}}, B.Cut{2n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 2n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}}}}}

def r3_11yyyyyyx_ok() -> M.Yes(B.check(r3_11yyyyyyx(), T.foot(), T.lamps(), r3_11yyyyyyxm(), Nil{})):
  {==}

def r3_11yyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_11yyyyyyye() -> {r3_11yyyyyyym() == B.cut(r3_11yyyyyym(), 3n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r3_11yyyyyyy() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Packs{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Loads{}, B.Lone{3n}, B.Cut{3n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Points{Game.West{}}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 2n}, B.Cut{3n, B.Aims{Game.North{}}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Aims{Game.West{}}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Aims{Game.South{}}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.To{3n}, B.Starve{B.Coal{}, 2n}, B.Sole{0n, Game.South{}, B.Sand{}, B.Cut{1n, B.Hubs{}, B.Leak{B.Sand{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Cut{1n, B.Overs{}, B.Leak{B.Sand{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.North{}, 1n}]}, B.Cut{1n, B.Belts{}, B.Leak{B.Sand{}, [B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Cut{3n, B.Hubs{}, B.Starve{B.Sand{}, 2n}, B.Cut{3n, B.Overs{}, B.Starve{B.Sand{}, 2n}, B.Cut{3n, B.Gates{}, B.Starve{B.Sand{}, 2n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Sand{}, 2n}}}}}}}}, B.Cut{3n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 2n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}}}}, B.Dark{0n}}

def r3_11yyyyyyy_ok() -> M.Yes(B.check(r3_11yyyyyyy(), T.foot(), T.lamps(), r3_11yyyyyyym(), Nil{})):
  {==}

def r3_11yyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Dead{}, r3_11yyyyyyx(), r3_11yyyyyyy()}, T.foot(), T.lamps(), r3_11yyyyyym(), Nil{})):
  C.cut_ok(3n, B.Dead{}, r3_11yyyyyyx(), r3_11yyyyyyy(), T.foot(), T.lamps(), r3_11yyyyyym(), Nil{}, r3_11yyyyyyxm(), r3_11yyyyyyym(), r3_11yyyyyyxe(), r3_11yyyyyyye(), r3_11yyyyyyx_ok(), r3_11yyyyyyy_ok())

def r3_11yyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.West{}}, r3_11yyyyyx(), B.Cut{3n, B.Dead{}, r3_11yyyyyyx(), r3_11yyyyyyy()}}, T.foot(), T.lamps(), r3_11yyyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.West{}}, r3_11yyyyyx(), B.Cut{3n, B.Dead{}, r3_11yyyyyyx(), r3_11yyyyyyy()}, T.foot(), T.lamps(), r3_11yyyyym(), Nil{}, r3_11yyyyyxm(), r3_11yyyyyym(), r3_11yyyyyxe(), r3_11yyyyyye(), r3_11yyyyyx_ok(), r3_11yyyyyy_ok())

def r3_11yyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.North{}}, r3_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_11yyyyyx(), B.Cut{3n, B.Dead{}, r3_11yyyyyyx(), r3_11yyyyyyy()}}}, T.foot(), T.lamps(), r3_11yyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.North{}}, r3_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_11yyyyyx(), B.Cut{3n, B.Dead{}, r3_11yyyyyyx(), r3_11yyyyyyy()}}, T.foot(), T.lamps(), r3_11yyyym(), Nil{}, r3_11yyyyxm(), r3_11yyyyym(), r3_11yyyyxe(), r3_11yyyyye(), r3_11yyyyx_ok(), r3_11yyyyy_ok())

def r3_11yyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.East{}}, r3_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_11yyyyyx(), B.Cut{3n, B.Dead{}, r3_11yyyyyyx(), r3_11yyyyyyy()}}}}, T.foot(), T.lamps(), r3_11yyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.East{}}, r3_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_11yyyyyx(), B.Cut{3n, B.Dead{}, r3_11yyyyyyx(), r3_11yyyyyyy()}}}, T.foot(), T.lamps(), r3_11yyym(), Nil{}, r3_11yyyxm(), r3_11yyyym(), r3_11yyyxe(), r3_11yyyye(), r3_11yyyx_ok(), r3_11yyyy_ok())

def r3_11yy_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.South{}}, r3_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_11yyyyyx(), B.Cut{3n, B.Dead{}, r3_11yyyyyyx(), r3_11yyyyyyy()}}}}}, T.foot(), T.lamps(), r3_11yym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.South{}}, r3_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_11yyyyyx(), B.Cut{3n, B.Dead{}, r3_11yyyyyyx(), r3_11yyyyyyy()}}}}, T.foot(), T.lamps(), r3_11yym(), Nil{}, r3_11yyxm(), r3_11yyym(), r3_11yyxe(), r3_11yyye(), r3_11yyx_ok(), r3_11yyy_ok())

def r3_11y_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.West{}}, r3_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_11yyyyyx(), B.Cut{3n, B.Dead{}, r3_11yyyyyyx(), r3_11yyyyyyy()}}}}}}, T.foot(), T.lamps(), r3_11ym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.West{}}, r3_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_11yyyyyx(), B.Cut{3n, B.Dead{}, r3_11yyyyyyx(), r3_11yyyyyyy()}}}}}, T.foot(), T.lamps(), r3_11ym(), Nil{}, r3_11yxm(), r3_11yym(), r3_11yxe(), r3_11yye(), r3_11yx_ok(), r3_11yy_ok())

def r3_11_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.East{}}, r3_11x(), B.Cut{2n, B.Faces{Game.West{}}, r3_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_11yyyyyx(), B.Cut{3n, B.Dead{}, r3_11yyyyyyx(), r3_11yyyyyyy()}}}}}}}, T.foot(), T.lamps(), r3_11m(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.East{}}, r3_11x(), B.Cut{2n, B.Faces{Game.West{}}, r3_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_11yyyyyx(), B.Cut{3n, B.Dead{}, r3_11yyyyyyx(), r3_11yyyyyyy()}}}}}}, T.foot(), T.lamps(), r3_11m(), Nil{}, r3_11xm(), r3_11ym(), r3_11xe(), r3_11ye(), r3_11x_ok(), r3_11y_ok())

def row3() -> +List<B.Tree>:
  [r3_0(), r3_1(), r3_2(), r3_3(), r3_4(), r3_5(), r3_6(), B.Cut{2n, B.Faces{Game.East{}}, r3_7x(), B.Cut{2n, B.Faces{Game.West{}}, r3_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_7yyyyyx(), B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r3_7yyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r3_7yyyyyyxyx(), r3_7yyyyyyxyy()}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r3_7yyyyyyyxx(), B.Cut{2n, B.Links{}, r3_7yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r3_7yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r3_7yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.North{}}, r3_7yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r3_7yyyyyyyxyyyyyx(), r3_7yyyyyyyxyyyyyy()}}}}}}, r3_7yyyyyyyy()}}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r3_8x(), B.Cut{2n, B.Faces{Game.West{}}, r3_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_8yyyyyx(), B.Cut{3n, B.Dead{}, r3_8yyyyyyx(), r3_8yyyyyyy()}}}}}}}, r3_9(), B.Cut{2n, B.Faces{Game.East{}}, r3_10x(), B.Cut{2n, B.Faces{Game.West{}}, r3_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_10yyyyx(), r3_10yyyyy()}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r3_11x(), B.Cut{2n, B.Faces{Game.West{}}, r3_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_11yyyyyx(), B.Cut{3n, B.Dead{}, r3_11yyyyyyx(), r3_11yyyyyyy()}}}}}}}]

def row3_is() -> {[r3_0(), r3_1(), r3_2(), r3_3(), r3_4(), r3_5(), r3_6(), B.Cut{2n, B.Faces{Game.East{}}, r3_7x(), B.Cut{2n, B.Faces{Game.West{}}, r3_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_7yyyyyx(), B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r3_7yyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r3_7yyyyyyxyx(), r3_7yyyyyyxyy()}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r3_7yyyyyyyxx(), B.Cut{2n, B.Links{}, r3_7yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r3_7yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r3_7yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.North{}}, r3_7yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r3_7yyyyyyyxyyyyyx(), r3_7yyyyyyyxyyyyyy()}}}}}}, r3_7yyyyyyyy()}}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r3_8x(), B.Cut{2n, B.Faces{Game.West{}}, r3_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_8yyyyyx(), B.Cut{3n, B.Dead{}, r3_8yyyyyyx(), r3_8yyyyyyy()}}}}}}}, r3_9(), B.Cut{2n, B.Faces{Game.East{}}, r3_10x(), B.Cut{2n, B.Faces{Game.West{}}, r3_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_10yyyyx(), r3_10yyyyy()}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r3_11x(), B.Cut{2n, B.Faces{Game.West{}}, r3_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_11yyyyyx(), B.Cut{3n, B.Dead{}, r3_11yyyyyyx(), r3_11yyyyyyy()}}}}}}}] == row3() : +List<B.Tree>}:
  {==}

def row3_bs() -> {[T.b0(), T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()] == T.bs() : +List<+List<B.Mask>>}:
  {==}

def row3_ok() -> M.Yes(B.row(row3(), T.foot(), T.lamps(), T.a3(), T.bs())):
  %row3_is() : M.Yes(B.row(_, T.foot(), T.lamps(), T.a3(), T.bs()))
  %row3_bs() : M.Yes(B.row([r3_0(), r3_1(), r3_2(), r3_3(), r3_4(), r3_5(), r3_6(), B.Cut{2n, B.Faces{Game.East{}}, r3_7x(), B.Cut{2n, B.Faces{Game.West{}}, r3_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_7yyyyyx(), B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r3_7yyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r3_7yyyyyyxyx(), r3_7yyyyyyxyy()}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r3_7yyyyyyyxx(), B.Cut{2n, B.Links{}, r3_7yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r3_7yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r3_7yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.North{}}, r3_7yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r3_7yyyyyyyxyyyyyx(), r3_7yyyyyyyxyyyyyy()}}}}}}, r3_7yyyyyyyy()}}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r3_8x(), B.Cut{2n, B.Faces{Game.West{}}, r3_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_8yyyyyx(), B.Cut{3n, B.Dead{}, r3_8yyyyyyx(), r3_8yyyyyyy()}}}}}}}, r3_9(), B.Cut{2n, B.Faces{Game.East{}}, r3_10x(), B.Cut{2n, B.Faces{Game.West{}}, r3_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_10yyyyx(), r3_10yyyyy()}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r3_11x(), B.Cut{2n, B.Faces{Game.West{}}, r3_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_11yyyyyx(), B.Cut{3n, B.Dead{}, r3_11yyyyyyx(), r3_11yyyyyyy()}}}}}}}], T.foot(), T.lamps(), T.a3(), _))
  C.row_ok(r3_0(), [r3_1(), r3_2(), r3_3(), r3_4(), r3_5(), r3_6(), B.Cut{2n, B.Faces{Game.East{}}, r3_7x(), B.Cut{2n, B.Faces{Game.West{}}, r3_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_7yyyyyx(), B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r3_7yyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r3_7yyyyyyxyx(), r3_7yyyyyyxyy()}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r3_7yyyyyyyxx(), B.Cut{2n, B.Links{}, r3_7yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r3_7yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r3_7yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.North{}}, r3_7yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r3_7yyyyyyyxyyyyyx(), r3_7yyyyyyyxyyyyyy()}}}}}}, r3_7yyyyyyyy()}}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r3_8x(), B.Cut{2n, B.Faces{Game.West{}}, r3_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_8yyyyyx(), B.Cut{3n, B.Dead{}, r3_8yyyyyyx(), r3_8yyyyyyy()}}}}}}}, r3_9(), B.Cut{2n, B.Faces{Game.East{}}, r3_10x(), B.Cut{2n, B.Faces{Game.West{}}, r3_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_10yyyyx(), r3_10yyyyy()}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r3_11x(), B.Cut{2n, B.Faces{Game.West{}}, r3_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_11yyyyyx(), B.Cut{3n, B.Dead{}, r3_11yyyyyyx(), r3_11yyyyyyy()}}}}}}}], T.foot(), T.lamps(), T.a3(), T.b0(), [T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r3_0m(), r3_0e(), r3_0_ok(), C.row_ok(r3_1(), [r3_2(), r3_3(), r3_4(), r3_5(), r3_6(), B.Cut{2n, B.Faces{Game.East{}}, r3_7x(), B.Cut{2n, B.Faces{Game.West{}}, r3_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_7yyyyyx(), B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r3_7yyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r3_7yyyyyyxyx(), r3_7yyyyyyxyy()}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r3_7yyyyyyyxx(), B.Cut{2n, B.Links{}, r3_7yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r3_7yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r3_7yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.North{}}, r3_7yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r3_7yyyyyyyxyyyyyx(), r3_7yyyyyyyxyyyyyy()}}}}}}, r3_7yyyyyyyy()}}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r3_8x(), B.Cut{2n, B.Faces{Game.West{}}, r3_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_8yyyyyx(), B.Cut{3n, B.Dead{}, r3_8yyyyyyx(), r3_8yyyyyyy()}}}}}}}, r3_9(), B.Cut{2n, B.Faces{Game.East{}}, r3_10x(), B.Cut{2n, B.Faces{Game.West{}}, r3_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_10yyyyx(), r3_10yyyyy()}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r3_11x(), B.Cut{2n, B.Faces{Game.West{}}, r3_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_11yyyyyx(), B.Cut{3n, B.Dead{}, r3_11yyyyyyx(), r3_11yyyyyyy()}}}}}}}], T.foot(), T.lamps(), T.a3(), T.b1(), [T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r3_1m(), r3_1e(), r3_1_ok(), C.row_ok(r3_2(), [r3_3(), r3_4(), r3_5(), r3_6(), B.Cut{2n, B.Faces{Game.East{}}, r3_7x(), B.Cut{2n, B.Faces{Game.West{}}, r3_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_7yyyyyx(), B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r3_7yyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r3_7yyyyyyxyx(), r3_7yyyyyyxyy()}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r3_7yyyyyyyxx(), B.Cut{2n, B.Links{}, r3_7yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r3_7yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r3_7yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.North{}}, r3_7yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r3_7yyyyyyyxyyyyyx(), r3_7yyyyyyyxyyyyyy()}}}}}}, r3_7yyyyyyyy()}}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r3_8x(), B.Cut{2n, B.Faces{Game.West{}}, r3_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_8yyyyyx(), B.Cut{3n, B.Dead{}, r3_8yyyyyyx(), r3_8yyyyyyy()}}}}}}}, r3_9(), B.Cut{2n, B.Faces{Game.East{}}, r3_10x(), B.Cut{2n, B.Faces{Game.West{}}, r3_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_10yyyyx(), r3_10yyyyy()}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r3_11x(), B.Cut{2n, B.Faces{Game.West{}}, r3_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_11yyyyyx(), B.Cut{3n, B.Dead{}, r3_11yyyyyyx(), r3_11yyyyyyy()}}}}}}}], T.foot(), T.lamps(), T.a3(), T.b2(), [T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r3_2m(), r3_2e(), r3_2_ok(), C.row_ok(r3_3(), [r3_4(), r3_5(), r3_6(), B.Cut{2n, B.Faces{Game.East{}}, r3_7x(), B.Cut{2n, B.Faces{Game.West{}}, r3_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_7yyyyyx(), B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r3_7yyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r3_7yyyyyyxyx(), r3_7yyyyyyxyy()}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r3_7yyyyyyyxx(), B.Cut{2n, B.Links{}, r3_7yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r3_7yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r3_7yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.North{}}, r3_7yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r3_7yyyyyyyxyyyyyx(), r3_7yyyyyyyxyyyyyy()}}}}}}, r3_7yyyyyyyy()}}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r3_8x(), B.Cut{2n, B.Faces{Game.West{}}, r3_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_8yyyyyx(), B.Cut{3n, B.Dead{}, r3_8yyyyyyx(), r3_8yyyyyyy()}}}}}}}, r3_9(), B.Cut{2n, B.Faces{Game.East{}}, r3_10x(), B.Cut{2n, B.Faces{Game.West{}}, r3_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_10yyyyx(), r3_10yyyyy()}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r3_11x(), B.Cut{2n, B.Faces{Game.West{}}, r3_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_11yyyyyx(), B.Cut{3n, B.Dead{}, r3_11yyyyyyx(), r3_11yyyyyyy()}}}}}}}], T.foot(), T.lamps(), T.a3(), T.b3(), [T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r3_3m(), r3_3e(), r3_3_ok(), C.row_ok(r3_4(), [r3_5(), r3_6(), B.Cut{2n, B.Faces{Game.East{}}, r3_7x(), B.Cut{2n, B.Faces{Game.West{}}, r3_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_7yyyyyx(), B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r3_7yyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r3_7yyyyyyxyx(), r3_7yyyyyyxyy()}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r3_7yyyyyyyxx(), B.Cut{2n, B.Links{}, r3_7yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r3_7yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r3_7yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.North{}}, r3_7yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r3_7yyyyyyyxyyyyyx(), r3_7yyyyyyyxyyyyyy()}}}}}}, r3_7yyyyyyyy()}}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r3_8x(), B.Cut{2n, B.Faces{Game.West{}}, r3_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_8yyyyyx(), B.Cut{3n, B.Dead{}, r3_8yyyyyyx(), r3_8yyyyyyy()}}}}}}}, r3_9(), B.Cut{2n, B.Faces{Game.East{}}, r3_10x(), B.Cut{2n, B.Faces{Game.West{}}, r3_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_10yyyyx(), r3_10yyyyy()}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r3_11x(), B.Cut{2n, B.Faces{Game.West{}}, r3_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_11yyyyyx(), B.Cut{3n, B.Dead{}, r3_11yyyyyyx(), r3_11yyyyyyy()}}}}}}}], T.foot(), T.lamps(), T.a3(), T.b4(), [T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r3_4m(), r3_4e(), r3_4_ok(), C.row_ok(r3_5(), [r3_6(), B.Cut{2n, B.Faces{Game.East{}}, r3_7x(), B.Cut{2n, B.Faces{Game.West{}}, r3_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_7yyyyyx(), B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r3_7yyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r3_7yyyyyyxyx(), r3_7yyyyyyxyy()}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r3_7yyyyyyyxx(), B.Cut{2n, B.Links{}, r3_7yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r3_7yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r3_7yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.North{}}, r3_7yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r3_7yyyyyyyxyyyyyx(), r3_7yyyyyyyxyyyyyy()}}}}}}, r3_7yyyyyyyy()}}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r3_8x(), B.Cut{2n, B.Faces{Game.West{}}, r3_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_8yyyyyx(), B.Cut{3n, B.Dead{}, r3_8yyyyyyx(), r3_8yyyyyyy()}}}}}}}, r3_9(), B.Cut{2n, B.Faces{Game.East{}}, r3_10x(), B.Cut{2n, B.Faces{Game.West{}}, r3_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_10yyyyx(), r3_10yyyyy()}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r3_11x(), B.Cut{2n, B.Faces{Game.West{}}, r3_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_11yyyyyx(), B.Cut{3n, B.Dead{}, r3_11yyyyyyx(), r3_11yyyyyyy()}}}}}}}], T.foot(), T.lamps(), T.a3(), T.b5(), [T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r3_5m(), r3_5e(), r3_5_ok(), C.row_ok(r3_6(), [B.Cut{2n, B.Faces{Game.East{}}, r3_7x(), B.Cut{2n, B.Faces{Game.West{}}, r3_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_7yyyyyx(), B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r3_7yyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r3_7yyyyyyxyx(), r3_7yyyyyyxyy()}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r3_7yyyyyyyxx(), B.Cut{2n, B.Links{}, r3_7yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r3_7yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r3_7yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.North{}}, r3_7yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r3_7yyyyyyyxyyyyyx(), r3_7yyyyyyyxyyyyyy()}}}}}}, r3_7yyyyyyyy()}}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r3_8x(), B.Cut{2n, B.Faces{Game.West{}}, r3_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_8yyyyyx(), B.Cut{3n, B.Dead{}, r3_8yyyyyyx(), r3_8yyyyyyy()}}}}}}}, r3_9(), B.Cut{2n, B.Faces{Game.East{}}, r3_10x(), B.Cut{2n, B.Faces{Game.West{}}, r3_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_10yyyyx(), r3_10yyyyy()}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r3_11x(), B.Cut{2n, B.Faces{Game.West{}}, r3_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_11yyyyyx(), B.Cut{3n, B.Dead{}, r3_11yyyyyyx(), r3_11yyyyyyy()}}}}}}}], T.foot(), T.lamps(), T.a3(), T.b6(), [T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r3_6m(), r3_6e(), r3_6_ok(), C.row_ok(B.Cut{2n, B.Faces{Game.East{}}, r3_7x(), B.Cut{2n, B.Faces{Game.West{}}, r3_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_7yyyyyx(), B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, r3_7yyyyyyxx(), B.Sole{2n, Game.South{}, B.Sand{}, r3_7yyyyyyxyx(), r3_7yyyyyyxyy()}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r3_7yyyyyyyxx(), B.Cut{2n, B.Links{}, r3_7yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r3_7yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r3_7yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.North{}}, r3_7yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r3_7yyyyyyyxyyyyyx(), r3_7yyyyyyyxyyyyyy()}}}}}}, r3_7yyyyyyyy()}}}}}}}}, [B.Cut{2n, B.Faces{Game.East{}}, r3_8x(), B.Cut{2n, B.Faces{Game.West{}}, r3_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_8yyyyyx(), B.Cut{3n, B.Dead{}, r3_8yyyyyyx(), r3_8yyyyyyy()}}}}}}}, r3_9(), B.Cut{2n, B.Faces{Game.East{}}, r3_10x(), B.Cut{2n, B.Faces{Game.West{}}, r3_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_10yyyyx(), r3_10yyyyy()}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r3_11x(), B.Cut{2n, B.Faces{Game.West{}}, r3_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_11yyyyyx(), B.Cut{3n, B.Dead{}, r3_11yyyyyyx(), r3_11yyyyyyy()}}}}}}}], T.foot(), T.lamps(), T.a3(), T.b7(), [T.b8(), T.b9(), T.b10(), T.b11()], r3_7m(), r3_7e(), r3_7_ok(), C.row_ok(B.Cut{2n, B.Faces{Game.East{}}, r3_8x(), B.Cut{2n, B.Faces{Game.West{}}, r3_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_8yyyyyx(), B.Cut{3n, B.Dead{}, r3_8yyyyyyx(), r3_8yyyyyyy()}}}}}}}, [r3_9(), B.Cut{2n, B.Faces{Game.East{}}, r3_10x(), B.Cut{2n, B.Faces{Game.West{}}, r3_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_10yyyyx(), r3_10yyyyy()}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r3_11x(), B.Cut{2n, B.Faces{Game.West{}}, r3_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_11yyyyyx(), B.Cut{3n, B.Dead{}, r3_11yyyyyyx(), r3_11yyyyyyy()}}}}}}}], T.foot(), T.lamps(), T.a3(), T.b8(), [T.b9(), T.b10(), T.b11()], r3_8m(), r3_8e(), r3_8_ok(), C.row_ok(r3_9(), [B.Cut{2n, B.Faces{Game.East{}}, r3_10x(), B.Cut{2n, B.Faces{Game.West{}}, r3_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_10yyyyx(), r3_10yyyyy()}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r3_11x(), B.Cut{2n, B.Faces{Game.West{}}, r3_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_11yyyyyx(), B.Cut{3n, B.Dead{}, r3_11yyyyyyx(), r3_11yyyyyyy()}}}}}}}], T.foot(), T.lamps(), T.a3(), T.b9(), [T.b10(), T.b11()], r3_9m(), r3_9e(), r3_9_ok(), C.row_ok(B.Cut{2n, B.Faces{Game.East{}}, r3_10x(), B.Cut{2n, B.Faces{Game.West{}}, r3_10yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_10yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_10yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_10yyyyx(), r3_10yyyyy()}}}}}, [B.Cut{2n, B.Faces{Game.East{}}, r3_11x(), B.Cut{2n, B.Faces{Game.West{}}, r3_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_11yyyyyx(), B.Cut{3n, B.Dead{}, r3_11yyyyyyx(), r3_11yyyyyyy()}}}}}}}], T.foot(), T.lamps(), T.a3(), T.b10(), [T.b11()], r3_10m(), r3_10e(), r3_10_ok(), C.row_ok(B.Cut{2n, B.Faces{Game.East{}}, r3_11x(), B.Cut{2n, B.Faces{Game.West{}}, r3_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r3_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r3_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r3_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r3_11yyyyyx(), B.Cut{3n, B.Dead{}, r3_11yyyyyyx(), r3_11yyyyyyy()}}}}}}}, [], T.foot(), T.lamps(), T.a3(), T.b11(), [], r3_11m(), r3_11e(), r3_11_ok(), {==}))))))))))))
