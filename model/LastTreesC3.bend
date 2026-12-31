import Base
import ./Game.bend as Game
import ./LastBoard.bend as B
import ./LastCheck.bend as C
import ./Machine.bend as M
import ./LastTreesC.bend as T

# The trees for one drawing of four smelters: a pair of boxes each.
# Printed by explore/columns/emit.py; the kernel checks it.

def r6_0m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r6_0e() -> {r6_0m() == B.meld(T.a6(), T.b0()) : +List<B.Mask>}:
  {==}

def r6_0() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Faces{Game.East{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.North{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.West{}}, B.Lone{3n}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Starve{B.Coal{}, 0n}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}, B.Dark{0n}}}}}}}}}

def r6_0_ok() -> M.Yes(B.check(r6_0(), T.foot(), T.lamps(), r6_0m(), Nil{})):
  {==}

def r6_1m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}, B.Tray{}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r6_1e() -> {r6_1m() == B.meld(T.a6(), T.b1()) : +List<B.Mask>}:
  {==}

def r6_1() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Faces{Game.East{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.North{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.West{}}, B.Lone{3n}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Starve{B.Coal{}, 0n}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}, B.Dark{0n}}}}}}}}}

def r6_1_ok() -> M.Yes(B.check(r6_1(), T.foot(), T.lamps(), r6_1m(), Nil{})):
  {==}

def r6_2m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{4n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r6_2e() -> {r6_2m() == B.meld(T.a6(), T.b2()) : +List<B.Mask>}:
  {==}

def r6_2() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Faces{Game.East{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.North{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.West{}}, B.Lone{3n}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Cut{3n, B.Aims{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}, B.Dark{0n}}}}}}}}}

def r6_2_ok() -> M.Yes(B.check(r6_2(), T.foot(), T.lamps(), r6_2m(), Nil{})):
  {==}

def r6_3m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r6_3e() -> {r6_3m() == B.meld(T.a6(), T.b3()) : +List<B.Mask>}:
  {==}

def r6_3() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Faces{Game.East{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.North{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.West{}}, B.Lone{3n}, B.Cut{2n, B.To{0n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Sole{2n, Game.South{}, B.Sand{}, B.Leak{B.Sand{}, [B.At{2n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Dark{0n}}}}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Cut{3n, B.Aims{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Aims{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Aims{Game.West{}}, B.Cut{3n, B.To{1n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Starve{B.Coal{}, 0n}}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}, B.Dark{0n}}}}}}}}}}

def r6_3_ok() -> M.Yes(B.check(r6_3(), T.foot(), T.lamps(), r6_3m(), Nil{})):
  {==}

def r6_4m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r6_4e() -> {r6_4m() == B.meld(T.a6(), T.b4()) : +List<B.Mask>}:
  {==}

def r6_4xm() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r6_4xe() -> {r6_4xm() == B.cut(r6_4m(), 2n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r6_4x() -> B.Tree:
  B.Lone{2n}

def r6_4x_ok() -> M.Yes(B.check(r6_4x(), T.foot(), T.lamps(), r6_4xm(), Nil{})):
  {==}

def r6_4ym() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r6_4ye() -> {r6_4ym() == B.cut(r6_4m(), 2n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r6_4yxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r6_4yxe() -> {r6_4yxm() == B.cut(r6_4ym(), 2n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r6_4yx() -> B.Tree:
  B.Lone{2n}

def r6_4yx_ok() -> M.Yes(B.check(r6_4yx(), T.foot(), T.lamps(), r6_4yxm(), Nil{})):
  {==}

def r6_4yym() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r6_4yye() -> {r6_4yym() == B.cut(r6_4ym(), 2n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r6_4yyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r6_4yyxe() -> {r6_4yyxm() == B.cut(r6_4yym(), 2n, B.Faces{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r6_4yyx() -> B.Tree:
  B.Lone{2n}

def r6_4yyx_ok() -> M.Yes(B.check(r6_4yyx(), T.foot(), T.lamps(), r6_4yyxm(), Nil{})):
  {==}

def r6_4yyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r6_4yyye() -> {r6_4yyym() == B.cut(r6_4yym(), 2n, B.Faces{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r6_4yyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r6_4yyyxe() -> {r6_4yyyxm() == B.cut(r6_4yyym(), 3n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r6_4yyyx() -> B.Tree:
  B.Lone{3n}

def r6_4yyyx_ok() -> M.Yes(B.check(r6_4yyyx(), T.foot(), T.lamps(), r6_4yyyxm(), Nil{})):
  {==}

def r6_4yyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r6_4yyyye() -> {r6_4yyyym() == B.cut(r6_4yyym(), 3n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r6_4yyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.North{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r6_4yyyyxe() -> {r6_4yyyyxm() == B.cut(r6_4yyyym(), 3n, B.Faces{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r6_4yyyyx() -> B.Tree:
  B.Lone{3n}

def r6_4yyyyx_ok() -> M.Yes(B.check(r6_4yyyyx(), T.foot(), T.lamps(), r6_4yyyyxm(), Nil{})):
  {==}

def r6_4yyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r6_4yyyyye() -> {r6_4yyyyym() == B.cut(r6_4yyyym(), 3n, B.Faces{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r6_4yyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r6_4yyyyyxe() -> {r6_4yyyyyxm() == B.cut(r6_4yyyyym(), 3n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r6_4yyyyyx() -> B.Tree:
  B.Lone{3n}

def r6_4yyyyyx_ok() -> M.Yes(B.check(r6_4yyyyyx(), T.foot(), T.lamps(), r6_4yyyyyxm(), Nil{})):
  {==}

def r6_4yyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r6_4yyyyyye() -> {r6_4yyyyyym() == B.cut(r6_4yyyyym(), 3n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r6_4yyyyyy() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Dead{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Packs{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Loads{}, B.Lone{3n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Points{Game.South{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Aims{Game.East{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Aims{Game.North{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Aims{Game.South{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.To{3n}, B.Starve{B.Sil{}, 2n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 3n}, B.Sole{3n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 3n}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 3n}, B.Sole{4n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 3n}, B.Starve{B.Coal{}, 3n}}}}}}}}}}}}}}}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Ends{}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Packs{}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Loads{}, B.Lone{2n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Points{Game.North{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Aims{Game.North{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Aims{Game.South{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.To{2n}, B.Starve{B.Sil{}, 2n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 3n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 3n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{3n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 3n}, B.Sole{4n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 3n}, B.Starve{B.Coal{}, 3n}}}}}}}}}}}}}}}}}}}, B.Dark{0n}}}

def r6_4yyyyyy_ok() -> M.Yes(B.check(r6_4yyyyyy(), T.foot(), T.lamps(), r6_4yyyyyym(), Nil{})):
  {==}

def r6_4yyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.West{}}, r6_4yyyyyx(), r6_4yyyyyy()}, T.foot(), T.lamps(), r6_4yyyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.West{}}, r6_4yyyyyx(), r6_4yyyyyy(), T.foot(), T.lamps(), r6_4yyyyym(), Nil{}, r6_4yyyyyxm(), r6_4yyyyyym(), r6_4yyyyyxe(), r6_4yyyyyye(), r6_4yyyyyx_ok(), r6_4yyyyyy_ok())

def r6_4yyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.North{}}, r6_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_4yyyyyx(), r6_4yyyyyy()}}, T.foot(), T.lamps(), r6_4yyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.North{}}, r6_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_4yyyyyx(), r6_4yyyyyy()}, T.foot(), T.lamps(), r6_4yyyym(), Nil{}, r6_4yyyyxm(), r6_4yyyyym(), r6_4yyyyxe(), r6_4yyyyye(), r6_4yyyyx_ok(), r6_4yyyyy_ok())

def r6_4yyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.East{}}, r6_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_4yyyyyx(), r6_4yyyyyy()}}}, T.foot(), T.lamps(), r6_4yyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.East{}}, r6_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_4yyyyyx(), r6_4yyyyyy()}}, T.foot(), T.lamps(), r6_4yyym(), Nil{}, r6_4yyyxm(), r6_4yyyym(), r6_4yyyxe(), r6_4yyyye(), r6_4yyyx_ok(), r6_4yyyy_ok())

def r6_4yy_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.South{}}, r6_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_4yyyyyx(), r6_4yyyyyy()}}}}, T.foot(), T.lamps(), r6_4yym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.South{}}, r6_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_4yyyyyx(), r6_4yyyyyy()}}}, T.foot(), T.lamps(), r6_4yym(), Nil{}, r6_4yyxm(), r6_4yyym(), r6_4yyxe(), r6_4yyye(), r6_4yyx_ok(), r6_4yyy_ok())

def r6_4y_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.West{}}, r6_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r6_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_4yyyyyx(), r6_4yyyyyy()}}}}}, T.foot(), T.lamps(), r6_4ym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.West{}}, r6_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r6_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_4yyyyyx(), r6_4yyyyyy()}}}}, T.foot(), T.lamps(), r6_4ym(), Nil{}, r6_4yxm(), r6_4yym(), r6_4yxe(), r6_4yye(), r6_4yx_ok(), r6_4yy_ok())

def r6_4_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.East{}}, r6_4x(), B.Cut{2n, B.Faces{Game.West{}}, r6_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r6_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_4yyyyyx(), r6_4yyyyyy()}}}}}}, T.foot(), T.lamps(), r6_4m(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.East{}}, r6_4x(), B.Cut{2n, B.Faces{Game.West{}}, r6_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r6_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_4yyyyyx(), r6_4yyyyyy()}}}}}, T.foot(), T.lamps(), r6_4m(), Nil{}, r6_4xm(), r6_4ym(), r6_4xe(), r6_4ye(), r6_4x_ok(), r6_4y_ok())

def r6_5m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r6_5e() -> {r6_5m() == B.meld(T.a6(), T.b5()) : +List<B.Mask>}:
  {==}

def r6_5xm() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r6_5xe() -> {r6_5xm() == B.cut(r6_5m(), 2n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r6_5x() -> B.Tree:
  B.Lone{2n}

def r6_5x_ok() -> M.Yes(B.check(r6_5x(), T.foot(), T.lamps(), r6_5xm(), Nil{})):
  {==}

def r6_5ym() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r6_5ye() -> {r6_5ym() == B.cut(r6_5m(), 2n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r6_5yxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r6_5yxe() -> {r6_5yxm() == B.cut(r6_5ym(), 2n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r6_5yx() -> B.Tree:
  B.Lone{2n}

def r6_5yx_ok() -> M.Yes(B.check(r6_5yx(), T.foot(), T.lamps(), r6_5yxm(), Nil{})):
  {==}

def r6_5yym() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r6_5yye() -> {r6_5yym() == B.cut(r6_5ym(), 2n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r6_5yy() -> B.Tree:
  B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Faces{Game.East{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.North{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.West{}}, B.Lone{3n}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Packs{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Loads{}, B.Lone{2n}, B.Cut{2n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Points{Game.West{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 2n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{3n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{5n, B.To{1n}, B.Sole{5n, Game.North{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 2n}, B.Starve{B.Coal{}, 0n}}}}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Packs{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Loads{}, B.Lone{3n}, B.Cut{3n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Points{Game.West{}}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 2n}, B.Cut{5n, B.To{1n}, B.Sole{5n, Game.North{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Sand{}, 2n}, B.Starve{B.Coal{}, 0n}}}}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}, B.Dark{0n}}}}}}}

def r6_5yy_ok() -> M.Yes(B.check(r6_5yy(), T.foot(), T.lamps(), r6_5yym(), Nil{})):
  {==}

def r6_5y_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.West{}}, r6_5yx(), r6_5yy()}, T.foot(), T.lamps(), r6_5ym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.West{}}, r6_5yx(), r6_5yy(), T.foot(), T.lamps(), r6_5ym(), Nil{}, r6_5yxm(), r6_5yym(), r6_5yxe(), r6_5yye(), r6_5yx_ok(), r6_5yy_ok())

def r6_5_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.East{}}, r6_5x(), B.Cut{2n, B.Faces{Game.West{}}, r6_5yx(), r6_5yy()}}, T.foot(), T.lamps(), r6_5m(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.East{}}, r6_5x(), B.Cut{2n, B.Faces{Game.West{}}, r6_5yx(), r6_5yy()}, T.foot(), T.lamps(), r6_5m(), Nil{}, r6_5xm(), r6_5ym(), r6_5xe(), r6_5ye(), r6_5x_ok(), r6_5y_ok())

def r6_6m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{5n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r6_6e() -> {r6_6m() == B.meld(T.a6(), T.b6()) : +List<B.Mask>}:
  {==}

def r6_6() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Faces{Game.East{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.North{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.West{}}, B.Lone{3n}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Cut{3n, B.Aims{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}, B.Dark{0n}}}}}}}}}

def r6_6_ok() -> M.Yes(B.check(r6_6(), T.foot(), T.lamps(), r6_6m(), Nil{})):
  {==}

def r6_7m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r6_7e() -> {r6_7m() == B.meld(T.a6(), T.b7()) : +List<B.Mask>}:
  {==}

def r6_7xm() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r6_7xe() -> {r6_7xm() == B.cut(r6_7m(), 2n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r6_7x() -> B.Tree:
  B.Lone{2n}

def r6_7x_ok() -> M.Yes(B.check(r6_7x(), T.foot(), T.lamps(), r6_7xm(), Nil{})):
  {==}

def r6_7ym() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r6_7ye() -> {r6_7ym() == B.cut(r6_7m(), 2n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r6_7yxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r6_7yxe() -> {r6_7yxm() == B.cut(r6_7ym(), 2n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r6_7yx() -> B.Tree:
  B.Lone{2n}

def r6_7yx_ok() -> M.Yes(B.check(r6_7yx(), T.foot(), T.lamps(), r6_7yxm(), Nil{})):
  {==}

def r6_7yym() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r6_7yye() -> {r6_7yym() == B.cut(r6_7ym(), 2n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r6_7yyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r6_7yyxe() -> {r6_7yyxm() == B.cut(r6_7yym(), 2n, B.Faces{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r6_7yyx() -> B.Tree:
  B.Lone{2n}

def r6_7yyx_ok() -> M.Yes(B.check(r6_7yyx(), T.foot(), T.lamps(), r6_7yyxm(), Nil{})):
  {==}

def r6_7yyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r6_7yyye() -> {r6_7yyym() == B.cut(r6_7yym(), 2n, B.Faces{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r6_7yyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r6_7yyyxe() -> {r6_7yyyxm() == B.cut(r6_7yyym(), 3n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r6_7yyyx() -> B.Tree:
  B.Lone{3n}

def r6_7yyyx_ok() -> M.Yes(B.check(r6_7yyyx(), T.foot(), T.lamps(), r6_7yyyxm(), Nil{})):
  {==}

def r6_7yyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r6_7yyyye() -> {r6_7yyyym() == B.cut(r6_7yyym(), 3n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r6_7yyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.North{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r6_7yyyyxe() -> {r6_7yyyyxm() == B.cut(r6_7yyyym(), 3n, B.Faces{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r6_7yyyyx() -> B.Tree:
  B.Lone{3n}

def r6_7yyyyx_ok() -> M.Yes(B.check(r6_7yyyyx(), T.foot(), T.lamps(), r6_7yyyyxm(), Nil{})):
  {==}

def r6_7yyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r6_7yyyyye() -> {r6_7yyyyym() == B.cut(r6_7yyyym(), 3n, B.Faces{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r6_7yyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r6_7yyyyyxe() -> {r6_7yyyyyxm() == B.cut(r6_7yyyyym(), 3n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r6_7yyyyyx() -> B.Tree:
  B.Lone{3n}

def r6_7yyyyyx_ok() -> M.Yes(B.check(r6_7yyyyyx(), T.foot(), T.lamps(), r6_7yyyyyxm(), Nil{})):
  {==}

def r6_7yyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r6_7yyyyyye() -> {r6_7yyyyyym() == B.cut(r6_7yyyyym(), 3n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r6_7yyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r6_7yyyyyyxe() -> {r6_7yyyyyyxm() == B.cut(r6_7yyyyyym(), 2n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r6_7yyyyyyx() -> B.Tree:
  B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Packs{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Loads{}, B.Lone{3n}, B.Cut{3n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Points{Game.West{}}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 2n}, B.Cut{4n, B.To{0n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Unls{}, B.Cut{3n, B.Lets{B.Coal{}}, B.Cut{3n, B.Lets{B.Sand{}}, B.Sole{3n, Game.North{}, B.Sand{}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Sole{4n, Game.South{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}}, B.Tap{3n}}}, B.Starve{B.Sand{}, 2n}}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Coal{}, 2n}}}}}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}

def r6_7yyyyyyx_ok() -> M.Yes(B.check(r6_7yyyyyyx(), T.foot(), T.lamps(), r6_7yyyyyyxm(), Nil{})):
  {==}

def r6_7yyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r6_7yyyyyyye() -> {r6_7yyyyyyym() == B.cut(r6_7yyyyyym(), 2n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r6_7yyyyyyy() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Packs{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Loads{}, B.Lone{2n}, B.Cut{2n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Points{Game.West{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 2n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{3n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{4n, B.To{0n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Unls{}, B.Cut{2n, B.Lets{B.Coal{}}, B.Cut{2n, B.Lets{B.Sand{}}, B.Sole{2n, Game.South{}, B.Sand{}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Sole{4n, Game.South{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}}, B.Tap{2n}}}, B.Starve{B.Sand{}, 2n}}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Coal{}, 2n}}}}}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}, B.Dark{0n}}

def r6_7yyyyyyy_ok() -> M.Yes(B.check(r6_7yyyyyyy(), T.foot(), T.lamps(), r6_7yyyyyyym(), Nil{})):
  {==}

def r6_7yyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Dead{}, r6_7yyyyyyx(), r6_7yyyyyyy()}, T.foot(), T.lamps(), r6_7yyyyyym(), Nil{})):
  C.cut_ok(2n, B.Dead{}, r6_7yyyyyyx(), r6_7yyyyyyy(), T.foot(), T.lamps(), r6_7yyyyyym(), Nil{}, r6_7yyyyyyxm(), r6_7yyyyyyym(), r6_7yyyyyyxe(), r6_7yyyyyyye(), r6_7yyyyyyx_ok(), r6_7yyyyyyy_ok())

def r6_7yyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.West{}}, r6_7yyyyyx(), B.Cut{2n, B.Dead{}, r6_7yyyyyyx(), r6_7yyyyyyy()}}, T.foot(), T.lamps(), r6_7yyyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.West{}}, r6_7yyyyyx(), B.Cut{2n, B.Dead{}, r6_7yyyyyyx(), r6_7yyyyyyy()}, T.foot(), T.lamps(), r6_7yyyyym(), Nil{}, r6_7yyyyyxm(), r6_7yyyyyym(), r6_7yyyyyxe(), r6_7yyyyyye(), r6_7yyyyyx_ok(), r6_7yyyyyy_ok())

def r6_7yyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.North{}}, r6_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_7yyyyyx(), B.Cut{2n, B.Dead{}, r6_7yyyyyyx(), r6_7yyyyyyy()}}}, T.foot(), T.lamps(), r6_7yyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.North{}}, r6_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_7yyyyyx(), B.Cut{2n, B.Dead{}, r6_7yyyyyyx(), r6_7yyyyyyy()}}, T.foot(), T.lamps(), r6_7yyyym(), Nil{}, r6_7yyyyxm(), r6_7yyyyym(), r6_7yyyyxe(), r6_7yyyyye(), r6_7yyyyx_ok(), r6_7yyyyy_ok())

def r6_7yyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.East{}}, r6_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_7yyyyyx(), B.Cut{2n, B.Dead{}, r6_7yyyyyyx(), r6_7yyyyyyy()}}}}, T.foot(), T.lamps(), r6_7yyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.East{}}, r6_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_7yyyyyx(), B.Cut{2n, B.Dead{}, r6_7yyyyyyx(), r6_7yyyyyyy()}}}, T.foot(), T.lamps(), r6_7yyym(), Nil{}, r6_7yyyxm(), r6_7yyyym(), r6_7yyyxe(), r6_7yyyye(), r6_7yyyx_ok(), r6_7yyyy_ok())

def r6_7yy_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.South{}}, r6_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_7yyyyyx(), B.Cut{2n, B.Dead{}, r6_7yyyyyyx(), r6_7yyyyyyy()}}}}}, T.foot(), T.lamps(), r6_7yym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.South{}}, r6_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_7yyyyyx(), B.Cut{2n, B.Dead{}, r6_7yyyyyyx(), r6_7yyyyyyy()}}}}, T.foot(), T.lamps(), r6_7yym(), Nil{}, r6_7yyxm(), r6_7yyym(), r6_7yyxe(), r6_7yyye(), r6_7yyx_ok(), r6_7yyy_ok())

def r6_7y_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.West{}}, r6_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r6_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_7yyyyyx(), B.Cut{2n, B.Dead{}, r6_7yyyyyyx(), r6_7yyyyyyy()}}}}}}, T.foot(), T.lamps(), r6_7ym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.West{}}, r6_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r6_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_7yyyyyx(), B.Cut{2n, B.Dead{}, r6_7yyyyyyx(), r6_7yyyyyyy()}}}}}, T.foot(), T.lamps(), r6_7ym(), Nil{}, r6_7yxm(), r6_7yym(), r6_7yxe(), r6_7yye(), r6_7yx_ok(), r6_7yy_ok())

def r6_7_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.East{}}, r6_7x(), B.Cut{2n, B.Faces{Game.West{}}, r6_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r6_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_7yyyyyx(), B.Cut{2n, B.Dead{}, r6_7yyyyyyx(), r6_7yyyyyyy()}}}}}}}, T.foot(), T.lamps(), r6_7m(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.East{}}, r6_7x(), B.Cut{2n, B.Faces{Game.West{}}, r6_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r6_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_7yyyyyx(), B.Cut{2n, B.Dead{}, r6_7yyyyyyx(), r6_7yyyyyyy()}}}}}}, T.foot(), T.lamps(), r6_7m(), Nil{}, r6_7xm(), r6_7ym(), r6_7xe(), r6_7ye(), r6_7x_ok(), r6_7y_ok())

def r6_8m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r6_8e() -> {r6_8m() == B.meld(T.a6(), T.b8()) : +List<B.Mask>}:
  {==}

def r6_8xm() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r6_8xe() -> {r6_8xm() == B.cut(r6_8m(), 2n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r6_8x() -> B.Tree:
  B.Lone{2n}

def r6_8x_ok() -> M.Yes(B.check(r6_8x(), T.foot(), T.lamps(), r6_8xm(), Nil{})):
  {==}

def r6_8ym() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r6_8ye() -> {r6_8ym() == B.cut(r6_8m(), 2n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r6_8yxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r6_8yxe() -> {r6_8yxm() == B.cut(r6_8ym(), 2n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r6_8yx() -> B.Tree:
  B.Lone{2n}

def r6_8yx_ok() -> M.Yes(B.check(r6_8yx(), T.foot(), T.lamps(), r6_8yxm(), Nil{})):
  {==}

def r6_8yym() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r6_8yye() -> {r6_8yym() == B.cut(r6_8ym(), 2n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r6_8yyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r6_8yyxe() -> {r6_8yyxm() == B.cut(r6_8yym(), 2n, B.Faces{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r6_8yyx() -> B.Tree:
  B.Lone{2n}

def r6_8yyx_ok() -> M.Yes(B.check(r6_8yyx(), T.foot(), T.lamps(), r6_8yyxm(), Nil{})):
  {==}

def r6_8yyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r6_8yyye() -> {r6_8yyym() == B.cut(r6_8yym(), 2n, B.Faces{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r6_8yyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r6_8yyyxe() -> {r6_8yyyxm() == B.cut(r6_8yyym(), 3n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r6_8yyyx() -> B.Tree:
  B.Lone{3n}

def r6_8yyyx_ok() -> M.Yes(B.check(r6_8yyyx(), T.foot(), T.lamps(), r6_8yyyxm(), Nil{})):
  {==}

def r6_8yyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r6_8yyyye() -> {r6_8yyyym() == B.cut(r6_8yyym(), 3n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r6_8yyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.North{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r6_8yyyyxe() -> {r6_8yyyyxm() == B.cut(r6_8yyyym(), 3n, B.Faces{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r6_8yyyyx() -> B.Tree:
  B.Lone{3n}

def r6_8yyyyx_ok() -> M.Yes(B.check(r6_8yyyyx(), T.foot(), T.lamps(), r6_8yyyyxm(), Nil{})):
  {==}

def r6_8yyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r6_8yyyyye() -> {r6_8yyyyym() == B.cut(r6_8yyyym(), 3n, B.Faces{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r6_8yyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r6_8yyyyyxe() -> {r6_8yyyyyxm() == B.cut(r6_8yyyyym(), 3n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r6_8yyyyyx() -> B.Tree:
  B.Lone{3n}

def r6_8yyyyyx_ok() -> M.Yes(B.check(r6_8yyyyyx(), T.foot(), T.lamps(), r6_8yyyyyxm(), Nil{})):
  {==}

def r6_8yyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r6_8yyyyyye() -> {r6_8yyyyyym() == B.cut(r6_8yyyyym(), 3n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r6_8yyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r6_8yyyyyyxe() -> {r6_8yyyyyyxm() == B.cut(r6_8yyyyyym(), 3n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r6_8yyyyyyx() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Ends{}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Packs{}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Loads{}, B.Lone{2n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Points{Game.North{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Aims{Game.North{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Aims{Game.South{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.To{2n}, B.Starve{B.Sil{}, 2n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 3n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 3n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{3n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Sole{4n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 3n}, B.Sole{4n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 3n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{5n, Game.North{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}}}}}}

def r6_8yyyyyyx_ok() -> M.Yes(B.check(r6_8yyyyyyx(), T.foot(), T.lamps(), r6_8yyyyyyxm(), Nil{})):
  {==}

def r6_8yyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r6_8yyyyyyye() -> {r6_8yyyyyyym() == B.cut(r6_8yyyyyym(), 3n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r6_8yyyyyyy() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Packs{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Loads{}, B.Lone{3n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Points{Game.South{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Aims{Game.East{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Aims{Game.North{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Aims{Game.South{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.To{3n}, B.Starve{B.Sil{}, 2n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 3n}, B.Sole{3n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 3n}, B.Cut{4n, B.To{0n}, B.Sole{4n, Game.South{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Sole{4n, Game.South{}, B.Sand{}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{5n, Game.North{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Starve{B.Coal{}, 0n}}}}}, B.Starve{B.Sil{}, 3n}}}}}}}}}}}}}}}}}}, B.Dark{0n}}

def r6_8yyyyyyy_ok() -> M.Yes(B.check(r6_8yyyyyyy(), T.foot(), T.lamps(), r6_8yyyyyyym(), Nil{})):
  {==}

def r6_8yyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Dead{}, r6_8yyyyyyx(), r6_8yyyyyyy()}, T.foot(), T.lamps(), r6_8yyyyyym(), Nil{})):
  C.cut_ok(3n, B.Dead{}, r6_8yyyyyyx(), r6_8yyyyyyy(), T.foot(), T.lamps(), r6_8yyyyyym(), Nil{}, r6_8yyyyyyxm(), r6_8yyyyyyym(), r6_8yyyyyyxe(), r6_8yyyyyyye(), r6_8yyyyyyx_ok(), r6_8yyyyyyy_ok())

def r6_8yyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.West{}}, r6_8yyyyyx(), B.Cut{3n, B.Dead{}, r6_8yyyyyyx(), r6_8yyyyyyy()}}, T.foot(), T.lamps(), r6_8yyyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.West{}}, r6_8yyyyyx(), B.Cut{3n, B.Dead{}, r6_8yyyyyyx(), r6_8yyyyyyy()}, T.foot(), T.lamps(), r6_8yyyyym(), Nil{}, r6_8yyyyyxm(), r6_8yyyyyym(), r6_8yyyyyxe(), r6_8yyyyyye(), r6_8yyyyyx_ok(), r6_8yyyyyy_ok())

def r6_8yyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.North{}}, r6_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_8yyyyyx(), B.Cut{3n, B.Dead{}, r6_8yyyyyyx(), r6_8yyyyyyy()}}}, T.foot(), T.lamps(), r6_8yyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.North{}}, r6_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_8yyyyyx(), B.Cut{3n, B.Dead{}, r6_8yyyyyyx(), r6_8yyyyyyy()}}, T.foot(), T.lamps(), r6_8yyyym(), Nil{}, r6_8yyyyxm(), r6_8yyyyym(), r6_8yyyyxe(), r6_8yyyyye(), r6_8yyyyx_ok(), r6_8yyyyy_ok())

def r6_8yyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.East{}}, r6_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_8yyyyyx(), B.Cut{3n, B.Dead{}, r6_8yyyyyyx(), r6_8yyyyyyy()}}}}, T.foot(), T.lamps(), r6_8yyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.East{}}, r6_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_8yyyyyx(), B.Cut{3n, B.Dead{}, r6_8yyyyyyx(), r6_8yyyyyyy()}}}, T.foot(), T.lamps(), r6_8yyym(), Nil{}, r6_8yyyxm(), r6_8yyyym(), r6_8yyyxe(), r6_8yyyye(), r6_8yyyx_ok(), r6_8yyyy_ok())

def r6_8yy_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.South{}}, r6_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_8yyyyyx(), B.Cut{3n, B.Dead{}, r6_8yyyyyyx(), r6_8yyyyyyy()}}}}}, T.foot(), T.lamps(), r6_8yym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.South{}}, r6_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_8yyyyyx(), B.Cut{3n, B.Dead{}, r6_8yyyyyyx(), r6_8yyyyyyy()}}}}, T.foot(), T.lamps(), r6_8yym(), Nil{}, r6_8yyxm(), r6_8yyym(), r6_8yyxe(), r6_8yyye(), r6_8yyx_ok(), r6_8yyy_ok())

def r6_8y_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.West{}}, r6_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r6_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_8yyyyyx(), B.Cut{3n, B.Dead{}, r6_8yyyyyyx(), r6_8yyyyyyy()}}}}}}, T.foot(), T.lamps(), r6_8ym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.West{}}, r6_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r6_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_8yyyyyx(), B.Cut{3n, B.Dead{}, r6_8yyyyyyx(), r6_8yyyyyyy()}}}}}, T.foot(), T.lamps(), r6_8ym(), Nil{}, r6_8yxm(), r6_8yym(), r6_8yxe(), r6_8yye(), r6_8yx_ok(), r6_8yy_ok())

def r6_8_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.East{}}, r6_8x(), B.Cut{2n, B.Faces{Game.West{}}, r6_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r6_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_8yyyyyx(), B.Cut{3n, B.Dead{}, r6_8yyyyyyx(), r6_8yyyyyyy()}}}}}}}, T.foot(), T.lamps(), r6_8m(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.East{}}, r6_8x(), B.Cut{2n, B.Faces{Game.West{}}, r6_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r6_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_8yyyyyx(), B.Cut{3n, B.Dead{}, r6_8yyyyyyx(), r6_8yyyyyyy()}}}}}}, T.foot(), T.lamps(), r6_8m(), Nil{}, r6_8xm(), r6_8ym(), r6_8xe(), r6_8ye(), r6_8x_ok(), r6_8y_ok())

def r6_9m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r6_9e() -> {r6_9m() == B.meld(T.a6(), T.b9()) : +List<B.Mask>}:
  {==}

def r6_9() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Cut{3n, B.Aims{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}, B.Dark{0n}}}}}}

def r6_9_ok() -> M.Yes(B.check(r6_9(), T.foot(), T.lamps(), r6_9m(), Nil{})):
  {==}

def r6_10m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r6_10e() -> {r6_10m() == B.meld(T.a6(), T.b10()) : +List<B.Mask>}:
  {==}

def r6_10() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Faces{Game.East{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.North{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.West{}}, B.Lone{3n}, B.Cut{4n, B.To{0n}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}]}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Sand{}, 2n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Cut{3n, B.Aims{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Sand{}, 2n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}, B.Dark{0n}}}}}}}}}}

def r6_10_ok() -> M.Yes(B.check(r6_10(), T.foot(), T.lamps(), r6_10m(), Nil{})):
  {==}

def r6_11m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r6_11e() -> {r6_11m() == B.meld(T.a6(), T.b11()) : +List<B.Mask>}:
  {==}

def r6_11xm() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r6_11xe() -> {r6_11xm() == B.cut(r6_11m(), 2n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r6_11x() -> B.Tree:
  B.Lone{2n}

def r6_11x_ok() -> M.Yes(B.check(r6_11x(), T.foot(), T.lamps(), r6_11xm(), Nil{})):
  {==}

def r6_11ym() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r6_11ye() -> {r6_11ym() == B.cut(r6_11m(), 2n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r6_11yxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r6_11yxe() -> {r6_11yxm() == B.cut(r6_11ym(), 2n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r6_11yx() -> B.Tree:
  B.Lone{2n}

def r6_11yx_ok() -> M.Yes(B.check(r6_11yx(), T.foot(), T.lamps(), r6_11yxm(), Nil{})):
  {==}

def r6_11yym() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r6_11yye() -> {r6_11yym() == B.cut(r6_11ym(), 2n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r6_11yy() -> B.Tree:
  B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Faces{Game.East{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.North{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.West{}}, B.Lone{3n}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Packs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Loads{}, B.Lone{2n}, B.Cut{2n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.West{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Aims{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Aims{Game.West{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Aims{Game.South{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.To{2n}, B.Starve{B.Coal{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Packs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Loads{}, B.Lone{3n}, B.Cut{3n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.West{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Aims{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Aims{Game.West{}}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Aims{Game.South{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.To{3n}, B.Starve{B.Coal{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}}, B.Dark{0n}}}}}}}

def r6_11yy_ok() -> M.Yes(B.check(r6_11yy(), T.foot(), T.lamps(), r6_11yym(), Nil{})):
  {==}

def r6_11y_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.West{}}, r6_11yx(), r6_11yy()}, T.foot(), T.lamps(), r6_11ym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.West{}}, r6_11yx(), r6_11yy(), T.foot(), T.lamps(), r6_11ym(), Nil{}, r6_11yxm(), r6_11yym(), r6_11yxe(), r6_11yye(), r6_11yx_ok(), r6_11yy_ok())

def r6_11_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.East{}}, r6_11x(), B.Cut{2n, B.Faces{Game.West{}}, r6_11yx(), r6_11yy()}}, T.foot(), T.lamps(), r6_11m(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.East{}}, r6_11x(), B.Cut{2n, B.Faces{Game.West{}}, r6_11yx(), r6_11yy()}, T.foot(), T.lamps(), r6_11m(), Nil{}, r6_11xm(), r6_11ym(), r6_11xe(), r6_11ye(), r6_11x_ok(), r6_11y_ok())

def row6() -> +List<B.Tree>:
  [r6_0(), r6_1(), r6_2(), r6_3(), B.Cut{2n, B.Faces{Game.East{}}, r6_4x(), B.Cut{2n, B.Faces{Game.West{}}, r6_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r6_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_4yyyyyx(), r6_4yyyyyy()}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r6_5x(), B.Cut{2n, B.Faces{Game.West{}}, r6_5yx(), r6_5yy()}}, r6_6(), B.Cut{2n, B.Faces{Game.East{}}, r6_7x(), B.Cut{2n, B.Faces{Game.West{}}, r6_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r6_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_7yyyyyx(), B.Cut{2n, B.Dead{}, r6_7yyyyyyx(), r6_7yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r6_8x(), B.Cut{2n, B.Faces{Game.West{}}, r6_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r6_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_8yyyyyx(), B.Cut{3n, B.Dead{}, r6_8yyyyyyx(), r6_8yyyyyyy()}}}}}}}, r6_9(), r6_10(), B.Cut{2n, B.Faces{Game.East{}}, r6_11x(), B.Cut{2n, B.Faces{Game.West{}}, r6_11yx(), r6_11yy()}}]

def row6_is() -> {[r6_0(), r6_1(), r6_2(), r6_3(), B.Cut{2n, B.Faces{Game.East{}}, r6_4x(), B.Cut{2n, B.Faces{Game.West{}}, r6_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r6_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_4yyyyyx(), r6_4yyyyyy()}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r6_5x(), B.Cut{2n, B.Faces{Game.West{}}, r6_5yx(), r6_5yy()}}, r6_6(), B.Cut{2n, B.Faces{Game.East{}}, r6_7x(), B.Cut{2n, B.Faces{Game.West{}}, r6_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r6_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_7yyyyyx(), B.Cut{2n, B.Dead{}, r6_7yyyyyyx(), r6_7yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r6_8x(), B.Cut{2n, B.Faces{Game.West{}}, r6_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r6_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_8yyyyyx(), B.Cut{3n, B.Dead{}, r6_8yyyyyyx(), r6_8yyyyyyy()}}}}}}}, r6_9(), r6_10(), B.Cut{2n, B.Faces{Game.East{}}, r6_11x(), B.Cut{2n, B.Faces{Game.West{}}, r6_11yx(), r6_11yy()}}] == row6() : +List<B.Tree>}:
  {==}

def row6_bs() -> {[T.b0(), T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()] == T.bs() : +List<+List<B.Mask>>}:
  {==}

def row6_ok() -> M.Yes(B.row(row6(), T.foot(), T.lamps(), T.a6(), T.bs())):
  %row6_is() : M.Yes(B.row(_, T.foot(), T.lamps(), T.a6(), T.bs()))
  %row6_bs() : M.Yes(B.row([r6_0(), r6_1(), r6_2(), r6_3(), B.Cut{2n, B.Faces{Game.East{}}, r6_4x(), B.Cut{2n, B.Faces{Game.West{}}, r6_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r6_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_4yyyyyx(), r6_4yyyyyy()}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r6_5x(), B.Cut{2n, B.Faces{Game.West{}}, r6_5yx(), r6_5yy()}}, r6_6(), B.Cut{2n, B.Faces{Game.East{}}, r6_7x(), B.Cut{2n, B.Faces{Game.West{}}, r6_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r6_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_7yyyyyx(), B.Cut{2n, B.Dead{}, r6_7yyyyyyx(), r6_7yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r6_8x(), B.Cut{2n, B.Faces{Game.West{}}, r6_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r6_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_8yyyyyx(), B.Cut{3n, B.Dead{}, r6_8yyyyyyx(), r6_8yyyyyyy()}}}}}}}, r6_9(), r6_10(), B.Cut{2n, B.Faces{Game.East{}}, r6_11x(), B.Cut{2n, B.Faces{Game.West{}}, r6_11yx(), r6_11yy()}}], T.foot(), T.lamps(), T.a6(), _))
  C.row_ok(r6_0(), [r6_1(), r6_2(), r6_3(), B.Cut{2n, B.Faces{Game.East{}}, r6_4x(), B.Cut{2n, B.Faces{Game.West{}}, r6_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r6_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_4yyyyyx(), r6_4yyyyyy()}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r6_5x(), B.Cut{2n, B.Faces{Game.West{}}, r6_5yx(), r6_5yy()}}, r6_6(), B.Cut{2n, B.Faces{Game.East{}}, r6_7x(), B.Cut{2n, B.Faces{Game.West{}}, r6_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r6_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_7yyyyyx(), B.Cut{2n, B.Dead{}, r6_7yyyyyyx(), r6_7yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r6_8x(), B.Cut{2n, B.Faces{Game.West{}}, r6_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r6_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_8yyyyyx(), B.Cut{3n, B.Dead{}, r6_8yyyyyyx(), r6_8yyyyyyy()}}}}}}}, r6_9(), r6_10(), B.Cut{2n, B.Faces{Game.East{}}, r6_11x(), B.Cut{2n, B.Faces{Game.West{}}, r6_11yx(), r6_11yy()}}], T.foot(), T.lamps(), T.a6(), T.b0(), [T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r6_0m(), r6_0e(), r6_0_ok(), C.row_ok(r6_1(), [r6_2(), r6_3(), B.Cut{2n, B.Faces{Game.East{}}, r6_4x(), B.Cut{2n, B.Faces{Game.West{}}, r6_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r6_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_4yyyyyx(), r6_4yyyyyy()}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r6_5x(), B.Cut{2n, B.Faces{Game.West{}}, r6_5yx(), r6_5yy()}}, r6_6(), B.Cut{2n, B.Faces{Game.East{}}, r6_7x(), B.Cut{2n, B.Faces{Game.West{}}, r6_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r6_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_7yyyyyx(), B.Cut{2n, B.Dead{}, r6_7yyyyyyx(), r6_7yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r6_8x(), B.Cut{2n, B.Faces{Game.West{}}, r6_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r6_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_8yyyyyx(), B.Cut{3n, B.Dead{}, r6_8yyyyyyx(), r6_8yyyyyyy()}}}}}}}, r6_9(), r6_10(), B.Cut{2n, B.Faces{Game.East{}}, r6_11x(), B.Cut{2n, B.Faces{Game.West{}}, r6_11yx(), r6_11yy()}}], T.foot(), T.lamps(), T.a6(), T.b1(), [T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r6_1m(), r6_1e(), r6_1_ok(), C.row_ok(r6_2(), [r6_3(), B.Cut{2n, B.Faces{Game.East{}}, r6_4x(), B.Cut{2n, B.Faces{Game.West{}}, r6_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r6_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_4yyyyyx(), r6_4yyyyyy()}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r6_5x(), B.Cut{2n, B.Faces{Game.West{}}, r6_5yx(), r6_5yy()}}, r6_6(), B.Cut{2n, B.Faces{Game.East{}}, r6_7x(), B.Cut{2n, B.Faces{Game.West{}}, r6_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r6_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_7yyyyyx(), B.Cut{2n, B.Dead{}, r6_7yyyyyyx(), r6_7yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r6_8x(), B.Cut{2n, B.Faces{Game.West{}}, r6_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r6_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_8yyyyyx(), B.Cut{3n, B.Dead{}, r6_8yyyyyyx(), r6_8yyyyyyy()}}}}}}}, r6_9(), r6_10(), B.Cut{2n, B.Faces{Game.East{}}, r6_11x(), B.Cut{2n, B.Faces{Game.West{}}, r6_11yx(), r6_11yy()}}], T.foot(), T.lamps(), T.a6(), T.b2(), [T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r6_2m(), r6_2e(), r6_2_ok(), C.row_ok(r6_3(), [B.Cut{2n, B.Faces{Game.East{}}, r6_4x(), B.Cut{2n, B.Faces{Game.West{}}, r6_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r6_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_4yyyyyx(), r6_4yyyyyy()}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r6_5x(), B.Cut{2n, B.Faces{Game.West{}}, r6_5yx(), r6_5yy()}}, r6_6(), B.Cut{2n, B.Faces{Game.East{}}, r6_7x(), B.Cut{2n, B.Faces{Game.West{}}, r6_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r6_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_7yyyyyx(), B.Cut{2n, B.Dead{}, r6_7yyyyyyx(), r6_7yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r6_8x(), B.Cut{2n, B.Faces{Game.West{}}, r6_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r6_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_8yyyyyx(), B.Cut{3n, B.Dead{}, r6_8yyyyyyx(), r6_8yyyyyyy()}}}}}}}, r6_9(), r6_10(), B.Cut{2n, B.Faces{Game.East{}}, r6_11x(), B.Cut{2n, B.Faces{Game.West{}}, r6_11yx(), r6_11yy()}}], T.foot(), T.lamps(), T.a6(), T.b3(), [T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r6_3m(), r6_3e(), r6_3_ok(), C.row_ok(B.Cut{2n, B.Faces{Game.East{}}, r6_4x(), B.Cut{2n, B.Faces{Game.West{}}, r6_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r6_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_4yyyyyx(), r6_4yyyyyy()}}}}}}, [B.Cut{2n, B.Faces{Game.East{}}, r6_5x(), B.Cut{2n, B.Faces{Game.West{}}, r6_5yx(), r6_5yy()}}, r6_6(), B.Cut{2n, B.Faces{Game.East{}}, r6_7x(), B.Cut{2n, B.Faces{Game.West{}}, r6_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r6_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_7yyyyyx(), B.Cut{2n, B.Dead{}, r6_7yyyyyyx(), r6_7yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r6_8x(), B.Cut{2n, B.Faces{Game.West{}}, r6_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r6_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_8yyyyyx(), B.Cut{3n, B.Dead{}, r6_8yyyyyyx(), r6_8yyyyyyy()}}}}}}}, r6_9(), r6_10(), B.Cut{2n, B.Faces{Game.East{}}, r6_11x(), B.Cut{2n, B.Faces{Game.West{}}, r6_11yx(), r6_11yy()}}], T.foot(), T.lamps(), T.a6(), T.b4(), [T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r6_4m(), r6_4e(), r6_4_ok(), C.row_ok(B.Cut{2n, B.Faces{Game.East{}}, r6_5x(), B.Cut{2n, B.Faces{Game.West{}}, r6_5yx(), r6_5yy()}}, [r6_6(), B.Cut{2n, B.Faces{Game.East{}}, r6_7x(), B.Cut{2n, B.Faces{Game.West{}}, r6_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r6_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_7yyyyyx(), B.Cut{2n, B.Dead{}, r6_7yyyyyyx(), r6_7yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r6_8x(), B.Cut{2n, B.Faces{Game.West{}}, r6_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r6_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_8yyyyyx(), B.Cut{3n, B.Dead{}, r6_8yyyyyyx(), r6_8yyyyyyy()}}}}}}}, r6_9(), r6_10(), B.Cut{2n, B.Faces{Game.East{}}, r6_11x(), B.Cut{2n, B.Faces{Game.West{}}, r6_11yx(), r6_11yy()}}], T.foot(), T.lamps(), T.a6(), T.b5(), [T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r6_5m(), r6_5e(), r6_5_ok(), C.row_ok(r6_6(), [B.Cut{2n, B.Faces{Game.East{}}, r6_7x(), B.Cut{2n, B.Faces{Game.West{}}, r6_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r6_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_7yyyyyx(), B.Cut{2n, B.Dead{}, r6_7yyyyyyx(), r6_7yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r6_8x(), B.Cut{2n, B.Faces{Game.West{}}, r6_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r6_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_8yyyyyx(), B.Cut{3n, B.Dead{}, r6_8yyyyyyx(), r6_8yyyyyyy()}}}}}}}, r6_9(), r6_10(), B.Cut{2n, B.Faces{Game.East{}}, r6_11x(), B.Cut{2n, B.Faces{Game.West{}}, r6_11yx(), r6_11yy()}}], T.foot(), T.lamps(), T.a6(), T.b6(), [T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r6_6m(), r6_6e(), r6_6_ok(), C.row_ok(B.Cut{2n, B.Faces{Game.East{}}, r6_7x(), B.Cut{2n, B.Faces{Game.West{}}, r6_7yx(), B.Cut{2n, B.Faces{Game.South{}}, r6_7yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_7yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_7yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_7yyyyyx(), B.Cut{2n, B.Dead{}, r6_7yyyyyyx(), r6_7yyyyyyy()}}}}}}}, [B.Cut{2n, B.Faces{Game.East{}}, r6_8x(), B.Cut{2n, B.Faces{Game.West{}}, r6_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r6_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_8yyyyyx(), B.Cut{3n, B.Dead{}, r6_8yyyyyyx(), r6_8yyyyyyy()}}}}}}}, r6_9(), r6_10(), B.Cut{2n, B.Faces{Game.East{}}, r6_11x(), B.Cut{2n, B.Faces{Game.West{}}, r6_11yx(), r6_11yy()}}], T.foot(), T.lamps(), T.a6(), T.b7(), [T.b8(), T.b9(), T.b10(), T.b11()], r6_7m(), r6_7e(), r6_7_ok(), C.row_ok(B.Cut{2n, B.Faces{Game.East{}}, r6_8x(), B.Cut{2n, B.Faces{Game.West{}}, r6_8yx(), B.Cut{2n, B.Faces{Game.South{}}, r6_8yyx(), B.Cut{3n, B.Faces{Game.East{}}, r6_8yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r6_8yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r6_8yyyyyx(), B.Cut{3n, B.Dead{}, r6_8yyyyyyx(), r6_8yyyyyyy()}}}}}}}, [r6_9(), r6_10(), B.Cut{2n, B.Faces{Game.East{}}, r6_11x(), B.Cut{2n, B.Faces{Game.West{}}, r6_11yx(), r6_11yy()}}], T.foot(), T.lamps(), T.a6(), T.b8(), [T.b9(), T.b10(), T.b11()], r6_8m(), r6_8e(), r6_8_ok(), C.row_ok(r6_9(), [r6_10(), B.Cut{2n, B.Faces{Game.East{}}, r6_11x(), B.Cut{2n, B.Faces{Game.West{}}, r6_11yx(), r6_11yy()}}], T.foot(), T.lamps(), T.a6(), T.b9(), [T.b10(), T.b11()], r6_9m(), r6_9e(), r6_9_ok(), C.row_ok(r6_10(), [B.Cut{2n, B.Faces{Game.East{}}, r6_11x(), B.Cut{2n, B.Faces{Game.West{}}, r6_11yx(), r6_11yy()}}], T.foot(), T.lamps(), T.a6(), T.b10(), [T.b11()], r6_10m(), r6_10e(), r6_10_ok(), C.row_ok(B.Cut{2n, B.Faces{Game.East{}}, r6_11x(), B.Cut{2n, B.Faces{Game.West{}}, r6_11yx(), r6_11yy()}}, [], T.foot(), T.lamps(), T.a6(), T.b11(), [], r6_11m(), r6_11e(), r6_11_ok(), {==}))))))))))))

def r7_0m() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_0e() -> {r7_0m() == B.meld(T.a7(), T.b0()) : +List<B.Mask>}:
  {==}

def r7_0xm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_0xe() -> {r7_0xm() == B.cut(r7_0m(), 2n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r7_0x() -> B.Tree:
  B.Lone{2n}

def r7_0x_ok() -> M.Yes(B.check(r7_0x(), T.foot(), T.lamps(), r7_0xm(), Nil{})):
  {==}

def r7_0ym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_0ye() -> {r7_0ym() == B.cut(r7_0m(), 2n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r7_0yxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_0yxe() -> {r7_0yxm() == B.cut(r7_0ym(), 2n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r7_0yx() -> B.Tree:
  B.Lone{2n}

def r7_0yx_ok() -> M.Yes(B.check(r7_0yx(), T.foot(), T.lamps(), r7_0yxm(), Nil{})):
  {==}

def r7_0yym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_0yye() -> {r7_0yym() == B.cut(r7_0ym(), 2n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r7_0yyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_0yyxe() -> {r7_0yyxm() == B.cut(r7_0yym(), 2n, B.Faces{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r7_0yyx() -> B.Tree:
  B.Lone{2n}

def r7_0yyx_ok() -> M.Yes(B.check(r7_0yyx(), T.foot(), T.lamps(), r7_0yyxm(), Nil{})):
  {==}

def r7_0yyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_0yyye() -> {r7_0yyym() == B.cut(r7_0yym(), 2n, B.Faces{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r7_0yyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_0yyyxe() -> {r7_0yyyxm() == B.cut(r7_0yyym(), 3n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r7_0yyyx() -> B.Tree:
  B.Lone{3n}

def r7_0yyyx_ok() -> M.Yes(B.check(r7_0yyyx(), T.foot(), T.lamps(), r7_0yyyxm(), Nil{})):
  {==}

def r7_0yyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_0yyyye() -> {r7_0yyyym() == B.cut(r7_0yyym(), 3n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r7_0yyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.North{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_0yyyyxe() -> {r7_0yyyyxm() == B.cut(r7_0yyyym(), 3n, B.Faces{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r7_0yyyyx() -> B.Tree:
  B.Lone{3n}

def r7_0yyyyx_ok() -> M.Yes(B.check(r7_0yyyyx(), T.foot(), T.lamps(), r7_0yyyyxm(), Nil{})):
  {==}

def r7_0yyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_0yyyyye() -> {r7_0yyyyym() == B.cut(r7_0yyyym(), 3n, B.Faces{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r7_0yyyyy() -> B.Tree:
  B.Cut{3n, B.Faces{Game.West{}}, B.Lone{3n}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Packs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Loads{}, B.Lone{3n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Packs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Loads{}, B.Lone{2n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{3n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Starve{B.Coal{}, 0n}}, B.Cut{0n, B.To{2n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Sil{}, 0n}, B.Leak{B.Sand{}, [B.At{0n, Game.East{}, 0n}, B.At{2n, Game.East{}, 0n}]}}}}}}}, B.Starve{B.Sand{}, 0n}}}}}}}}}}}}}}, B.Dark{0n}}}}

def r7_0yyyyy_ok() -> M.Yes(B.check(r7_0yyyyy(), T.foot(), T.lamps(), r7_0yyyyym(), Nil{})):
  {==}

def r7_0yyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.North{}}, r7_0yyyyx(), r7_0yyyyy()}, T.foot(), T.lamps(), r7_0yyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.North{}}, r7_0yyyyx(), r7_0yyyyy(), T.foot(), T.lamps(), r7_0yyyym(), Nil{}, r7_0yyyyxm(), r7_0yyyyym(), r7_0yyyyxe(), r7_0yyyyye(), r7_0yyyyx_ok(), r7_0yyyyy_ok())

def r7_0yyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.East{}}, r7_0yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_0yyyyx(), r7_0yyyyy()}}, T.foot(), T.lamps(), r7_0yyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.East{}}, r7_0yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_0yyyyx(), r7_0yyyyy()}, T.foot(), T.lamps(), r7_0yyym(), Nil{}, r7_0yyyxm(), r7_0yyyym(), r7_0yyyxe(), r7_0yyyye(), r7_0yyyx_ok(), r7_0yyyy_ok())

def r7_0yy_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.South{}}, r7_0yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_0yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_0yyyyx(), r7_0yyyyy()}}}, T.foot(), T.lamps(), r7_0yym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.South{}}, r7_0yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_0yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_0yyyyx(), r7_0yyyyy()}}, T.foot(), T.lamps(), r7_0yym(), Nil{}, r7_0yyxm(), r7_0yyym(), r7_0yyxe(), r7_0yyye(), r7_0yyx_ok(), r7_0yyy_ok())

def r7_0y_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.West{}}, r7_0yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_0yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_0yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_0yyyyx(), r7_0yyyyy()}}}}, T.foot(), T.lamps(), r7_0ym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.West{}}, r7_0yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_0yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_0yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_0yyyyx(), r7_0yyyyy()}}}, T.foot(), T.lamps(), r7_0ym(), Nil{}, r7_0yxm(), r7_0yym(), r7_0yxe(), r7_0yye(), r7_0yx_ok(), r7_0yy_ok())

def r7_0_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.East{}}, r7_0x(), B.Cut{2n, B.Faces{Game.West{}}, r7_0yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_0yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_0yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_0yyyyx(), r7_0yyyyy()}}}}}, T.foot(), T.lamps(), r7_0m(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.East{}}, r7_0x(), B.Cut{2n, B.Faces{Game.West{}}, r7_0yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_0yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_0yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_0yyyyx(), r7_0yyyyy()}}}}, T.foot(), T.lamps(), r7_0m(), Nil{}, r7_0xm(), r7_0ym(), r7_0xe(), r7_0ye(), r7_0x_ok(), r7_0y_ok())

def r7_1m() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}, B.Tray{}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_1e() -> {r7_1m() == B.meld(T.a7(), T.b1()) : +List<B.Mask>}:
  {==}

def r7_1xm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}, B.Tray{}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_1xe() -> {r7_1xm() == B.cut(r7_1m(), 2n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r7_1x() -> B.Tree:
  B.Lone{2n}

def r7_1x_ok() -> M.Yes(B.check(r7_1x(), T.foot(), T.lamps(), r7_1xm(), Nil{})):
  {==}

def r7_1ym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}, B.Tray{}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_1ye() -> {r7_1ym() == B.cut(r7_1m(), 2n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r7_1yxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}, B.Tray{}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_1yxe() -> {r7_1yxm() == B.cut(r7_1ym(), 2n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r7_1yx() -> B.Tree:
  B.Lone{2n}

def r7_1yx_ok() -> M.Yes(B.check(r7_1yx(), T.foot(), T.lamps(), r7_1yxm(), Nil{})):
  {==}

def r7_1yym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}, B.Tray{}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_1yye() -> {r7_1yym() == B.cut(r7_1ym(), 2n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r7_1yyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}, B.Tray{}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_1yyxe() -> {r7_1yyxm() == B.cut(r7_1yym(), 2n, B.Faces{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r7_1yyx() -> B.Tree:
  B.Lone{2n}

def r7_1yyx_ok() -> M.Yes(B.check(r7_1yyx(), T.foot(), T.lamps(), r7_1yyxm(), Nil{})):
  {==}

def r7_1yyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}, B.Tray{}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_1yyye() -> {r7_1yyym() == B.cut(r7_1yym(), 2n, B.Faces{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r7_1yyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}, B.Tray{}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_1yyyxe() -> {r7_1yyyxm() == B.cut(r7_1yyym(), 3n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r7_1yyyx() -> B.Tree:
  B.Lone{3n}

def r7_1yyyx_ok() -> M.Yes(B.check(r7_1yyyx(), T.foot(), T.lamps(), r7_1yyyxm(), Nil{})):
  {==}

def r7_1yyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}, B.Tray{}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_1yyyye() -> {r7_1yyyym() == B.cut(r7_1yyym(), 3n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r7_1yyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.North{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}, B.Tray{}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_1yyyyxe() -> {r7_1yyyyxm() == B.cut(r7_1yyyym(), 3n, B.Faces{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r7_1yyyyx() -> B.Tree:
  B.Lone{3n}

def r7_1yyyyx_ok() -> M.Yes(B.check(r7_1yyyyx(), T.foot(), T.lamps(), r7_1yyyyxm(), Nil{})):
  {==}

def r7_1yyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}, B.Tray{}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_1yyyyye() -> {r7_1yyyyym() == B.cut(r7_1yyyym(), 3n, B.Faces{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r7_1yyyyy() -> B.Tree:
  B.Cut{3n, B.Faces{Game.West{}}, B.Lone{3n}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Packs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Loads{}, B.Lone{3n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Packs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Loads{}, B.Lone{2n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{3n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Starve{B.Coal{}, 0n}}, B.Cut{0n, B.To{2n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Sil{}, 0n}, B.Leak{B.Sand{}, [B.At{0n, Game.East{}, 0n}, B.At{2n, Game.East{}, 0n}]}}}}}}}, B.Starve{B.Sand{}, 0n}}}}}}}}}}}}}}, B.Dark{0n}}}}

def r7_1yyyyy_ok() -> M.Yes(B.check(r7_1yyyyy(), T.foot(), T.lamps(), r7_1yyyyym(), Nil{})):
  {==}

def r7_1yyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.North{}}, r7_1yyyyx(), r7_1yyyyy()}, T.foot(), T.lamps(), r7_1yyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.North{}}, r7_1yyyyx(), r7_1yyyyy(), T.foot(), T.lamps(), r7_1yyyym(), Nil{}, r7_1yyyyxm(), r7_1yyyyym(), r7_1yyyyxe(), r7_1yyyyye(), r7_1yyyyx_ok(), r7_1yyyyy_ok())

def r7_1yyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.East{}}, r7_1yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_1yyyyx(), r7_1yyyyy()}}, T.foot(), T.lamps(), r7_1yyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.East{}}, r7_1yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_1yyyyx(), r7_1yyyyy()}, T.foot(), T.lamps(), r7_1yyym(), Nil{}, r7_1yyyxm(), r7_1yyyym(), r7_1yyyxe(), r7_1yyyye(), r7_1yyyx_ok(), r7_1yyyy_ok())

def r7_1yy_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.South{}}, r7_1yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_1yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_1yyyyx(), r7_1yyyyy()}}}, T.foot(), T.lamps(), r7_1yym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.South{}}, r7_1yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_1yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_1yyyyx(), r7_1yyyyy()}}, T.foot(), T.lamps(), r7_1yym(), Nil{}, r7_1yyxm(), r7_1yyym(), r7_1yyxe(), r7_1yyye(), r7_1yyx_ok(), r7_1yyy_ok())

def r7_1y_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.West{}}, r7_1yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_1yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_1yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_1yyyyx(), r7_1yyyyy()}}}}, T.foot(), T.lamps(), r7_1ym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.West{}}, r7_1yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_1yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_1yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_1yyyyx(), r7_1yyyyy()}}}, T.foot(), T.lamps(), r7_1ym(), Nil{}, r7_1yxm(), r7_1yym(), r7_1yxe(), r7_1yye(), r7_1yx_ok(), r7_1yy_ok())

def r7_1_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.East{}}, r7_1x(), B.Cut{2n, B.Faces{Game.West{}}, r7_1yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_1yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_1yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_1yyyyx(), r7_1yyyyy()}}}}}, T.foot(), T.lamps(), r7_1m(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.East{}}, r7_1x(), B.Cut{2n, B.Faces{Game.West{}}, r7_1yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_1yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_1yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_1yyyyx(), r7_1yyyyy()}}}}, T.foot(), T.lamps(), r7_1m(), Nil{}, r7_1xm(), r7_1ym(), r7_1xe(), r7_1ye(), r7_1x_ok(), r7_1y_ok())

def r7_2m() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{4n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_2e() -> {r7_2m() == B.meld(T.a7(), T.b2()) : +List<B.Mask>}:
  {==}

def r7_2() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Faces{Game.East{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.North{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.West{}}, B.Lone{3n}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Leak{B.Sand{}, [B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{0n, B.To{2n}, B.Starve{B.Coal{}, 3n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Leak{B.Sand{}, [B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}}}}}, B.Dark{0n}}}}}}}}}

def r7_2_ok() -> M.Yes(B.check(r7_2(), T.foot(), T.lamps(), r7_2m(), Nil{})):
  {==}

def r7_3m() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_3e() -> {r7_3m() == B.meld(T.a7(), T.b3()) : +List<B.Mask>}:
  {==}

def r7_3xm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_3xe() -> {r7_3xm() == B.cut(r7_3m(), 2n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r7_3x() -> B.Tree:
  B.Lone{2n}

def r7_3x_ok() -> M.Yes(B.check(r7_3x(), T.foot(), T.lamps(), r7_3xm(), Nil{})):
  {==}

def r7_3ym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_3ye() -> {r7_3ym() == B.cut(r7_3m(), 2n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r7_3yxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_3yxe() -> {r7_3yxm() == B.cut(r7_3ym(), 2n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r7_3yx() -> B.Tree:
  B.Lone{2n}

def r7_3yx_ok() -> M.Yes(B.check(r7_3yx(), T.foot(), T.lamps(), r7_3yxm(), Nil{})):
  {==}

def r7_3yym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_3yye() -> {r7_3yym() == B.cut(r7_3ym(), 2n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r7_3yyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_3yyxe() -> {r7_3yyxm() == B.cut(r7_3yym(), 2n, B.Faces{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r7_3yyx() -> B.Tree:
  B.Lone{2n}

def r7_3yyx_ok() -> M.Yes(B.check(r7_3yyx(), T.foot(), T.lamps(), r7_3yyxm(), Nil{})):
  {==}

def r7_3yyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_3yyye() -> {r7_3yyym() == B.cut(r7_3yym(), 2n, B.Faces{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r7_3yyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_3yyyxe() -> {r7_3yyyxm() == B.cut(r7_3yyym(), 3n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r7_3yyyx() -> B.Tree:
  B.Lone{3n}

def r7_3yyyx_ok() -> M.Yes(B.check(r7_3yyyx(), T.foot(), T.lamps(), r7_3yyyxm(), Nil{})):
  {==}

def r7_3yyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_3yyyye() -> {r7_3yyyym() == B.cut(r7_3yyym(), 3n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r7_3yyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.North{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_3yyyyxe() -> {r7_3yyyyxm() == B.cut(r7_3yyyym(), 3n, B.Faces{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r7_3yyyyx() -> B.Tree:
  B.Lone{3n}

def r7_3yyyyx_ok() -> M.Yes(B.check(r7_3yyyyx(), T.foot(), T.lamps(), r7_3yyyyxm(), Nil{})):
  {==}

def r7_3yyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_3yyyyye() -> {r7_3yyyyym() == B.cut(r7_3yyyym(), 3n, B.Faces{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r7_3yyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_3yyyyyxe() -> {r7_3yyyyyxm() == B.cut(r7_3yyyyym(), 3n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r7_3yyyyyx() -> B.Tree:
  B.Lone{3n}

def r7_3yyyyyx_ok() -> M.Yes(B.check(r7_3yyyyyx(), T.foot(), T.lamps(), r7_3yyyyyxm(), Nil{})):
  {==}

def r7_3yyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_3yyyyyye() -> {r7_3yyyyyym() == B.cut(r7_3yyyyym(), 3n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r7_3yyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_3yyyyyyxe() -> {r7_3yyyyyyxm() == B.cut(r7_3yyyyyym(), 2n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r7_3yyyyyyxxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_3yyyyyyxxe() -> {r7_3yyyyyyxxm() == B.cut(r7_3yyyyyyxm(), 0n, B.To{2n}, True{}) : +List<B.Mask>}:
  {==}

def r7_3yyyyyyxx() -> B.Tree:
  B.Starve{B.Sil{}, 0n}

def r7_3yyyyyyxx_ok() -> M.Yes(B.check(r7_3yyyyyyxx(), T.foot(), T.lamps(), r7_3yyyyyyxxm(), Nil{})):
  {==}

def r7_3yyyyyyxym() -> +List<B.Mask>:
  [B.Mask{[B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_3yyyyyyxye() -> {r7_3yyyyyyxym() == B.cut(r7_3yyyyyyxm(), 0n, B.To{2n}, False{}) : +List<B.Mask>}:
  {==}

def r7_3yyyyyyxy() -> B.Tree:
  B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Packs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Loads{}, B.Lone{3n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Sole{3n, Game.North{}, B.Sand{}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}, B.Cut{3n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Unls{}, B.Cut{3n, B.Lets{B.Coal{}}, B.Cut{3n, B.Lets{B.Sand{}}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Sole{0n, Game.South{}, B.Sand{}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{4n, Game.South{}, B.Coal{}, B.Cut{5n, B.Hubs{}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Cut{5n, B.Overs{}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{5n, Game.North{}, 1n}]}, B.Cut{5n, B.Gates{}, B.Starve{B.Sil{}, 0n}, B.Cut{5n, B.Unls{}, B.Starve{B.Sil{}, 0n}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}}}}}, B.Leak{B.Sand{}, [B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Sole{4n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Sole{4n, Game.South{}, B.Sand{}, B.Cut{5n, B.Hubs{}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Cut{5n, B.Overs{}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{5n, Game.North{}, 1n}]}, B.Cut{5n, B.Gates{}, B.Starve{B.Sil{}, 0n}, B.Cut{5n, B.Unls{}, B.Starve{B.Sil{}, 0n}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}}}}}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}}}}}, B.Tap{3n}}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Sand{}, 0n}}}}}}}}}}}}}}}}}}

def r7_3yyyyyyxy_ok() -> M.Yes(B.check(r7_3yyyyyyxy(), T.foot(), T.lamps(), r7_3yyyyyyxym(), Nil{})):
  {==}

def r7_3yyyyyyx_ok() -> M.Yes(B.check(B.Cut{0n, B.To{2n}, r7_3yyyyyyxx(), r7_3yyyyyyxy()}, T.foot(), T.lamps(), r7_3yyyyyyxm(), Nil{})):
  C.cut_ok(0n, B.To{2n}, r7_3yyyyyyxx(), r7_3yyyyyyxy(), T.foot(), T.lamps(), r7_3yyyyyyxm(), Nil{}, r7_3yyyyyyxxm(), r7_3yyyyyyxym(), r7_3yyyyyyxxe(), r7_3yyyyyyxye(), r7_3yyyyyyxx_ok(), r7_3yyyyyyxy_ok())

def r7_3yyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_3yyyyyyye() -> {r7_3yyyyyyym() == B.cut(r7_3yyyyyym(), 2n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r7_3yyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_3yyyyyyyxe() -> {r7_3yyyyyyyxm() == B.cut(r7_3yyyyyyym(), 3n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r7_3yyyyyyyxxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_3yyyyyyyxxe() -> {r7_3yyyyyyyxxm() == B.cut(r7_3yyyyyyyxm(), 2n, B.Crosses{}, True{}) : +List<B.Mask>}:
  {==}

def r7_3yyyyyyyxx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r7_3yyyyyyyxx_ok() -> M.Yes(B.check(r7_3yyyyyyyxx(), T.foot(), T.lamps(), r7_3yyyyyyyxxm(), Nil{})):
  {==}

def r7_3yyyyyyyxym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_3yyyyyyyxye() -> {r7_3yyyyyyyxym() == B.cut(r7_3yyyyyyyxm(), 2n, B.Crosses{}, False{}) : +List<B.Mask>}:
  {==}

def r7_3yyyyyyyxyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_3yyyyyyyxyxe() -> {r7_3yyyyyyyxyxm() == B.cut(r7_3yyyyyyyxym(), 2n, B.Links{}, True{}) : +List<B.Mask>}:
  {==}

def r7_3yyyyyyyxyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r7_3yyyyyyyxyx_ok() -> M.Yes(B.check(r7_3yyyyyyyxyx(), T.foot(), T.lamps(), r7_3yyyyyyyxyxm(), Nil{})):
  {==}

def r7_3yyyyyyyxyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_3yyyyyyyxyye() -> {r7_3yyyyyyyxyym() == B.cut(r7_3yyyyyyyxym(), 2n, B.Links{}, False{}) : +List<B.Mask>}:
  {==}

def r7_3yyyyyyyxyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Tray{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_3yyyyyyyxyyxe() -> {r7_3yyyyyyyxyyxm() == B.cut(r7_3yyyyyyyxyym(), 2n, B.Packs{}, True{}) : +List<B.Mask>}:
  {==}

def r7_3yyyyyyyxyyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r7_3yyyyyyyxyyx_ok() -> M.Yes(B.check(r7_3yyyyyyyxyyx(), T.foot(), T.lamps(), r7_3yyyyyyyxyyxm(), Nil{})):
  {==}

def r7_3yyyyyyyxyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_3yyyyyyyxyyye() -> {r7_3yyyyyyyxyyym() == B.cut(r7_3yyyyyyyxyym(), 2n, B.Packs{}, False{}) : +List<B.Mask>}:
  {==}

def r7_3yyyyyyyxyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_3yyyyyyyxyyyxe() -> {r7_3yyyyyyyxyyyxm() == B.cut(r7_3yyyyyyyxyyym(), 2n, B.Loads{}, True{}) : +List<B.Mask>}:
  {==}

def r7_3yyyyyyyxyyyx() -> B.Tree:
  B.Lone{2n}

def r7_3yyyyyyyxyyyx_ok() -> M.Yes(B.check(r7_3yyyyyyyxyyyx(), T.foot(), T.lamps(), r7_3yyyyyyyxyyyxm(), Nil{})):
  {==}

def r7_3yyyyyyyxyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_3yyyyyyyxyyyye() -> {r7_3yyyyyyyxyyyym() == B.cut(r7_3yyyyyyyxyyym(), 2n, B.Loads{}, False{}) : +List<B.Mask>}:
  {==}

def r7_3yyyyyyyxyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Belt{Game.East{}}, B.Arm{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_3yyyyyyyxyyyyxe() -> {r7_3yyyyyyyxyyyyxm() == B.cut(r7_3yyyyyyyxyyyym(), 2n, B.Points{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r7_3yyyyyyyxyyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r7_3yyyyyyyxyyyyx_ok() -> M.Yes(B.check(r7_3yyyyyyyxyyyyx(), T.foot(), T.lamps(), r7_3yyyyyyyxyyyyxm(), Nil{})):
  {==}

def r7_3yyyyyyyxyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.End{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_3yyyyyyyxyyyyye() -> {r7_3yyyyyyyxyyyyym() == B.cut(r7_3yyyyyyyxyyyym(), 2n, B.Points{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r7_3yyyyyyyxyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Belt{Game.North{}}, B.Arm{Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_3yyyyyyyxyyyyyxe() -> {r7_3yyyyyyyxyyyyyxm() == B.cut(r7_3yyyyyyyxyyyyym(), 2n, B.Points{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r7_3yyyyyyyxyyyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r7_3yyyyyyyxyyyyyx_ok() -> M.Yes(B.check(r7_3yyyyyyyxyyyyyx(), T.foot(), T.lamps(), r7_3yyyyyyyxyyyyyxm(), Nil{})):
  {==}

def r7_3yyyyyyyxyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_3yyyyyyyxyyyyyye() -> {r7_3yyyyyyyxyyyyyym() == B.cut(r7_3yyyyyyyxyyyyym(), 2n, B.Points{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r7_3yyyyyyyxyyyyyy() -> B.Tree:
  B.Cut{2n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{3n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Cut{2n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Belts{}, B.Starve{B.Sand{}, 0n}, B.Sole{4n, Game.South{}, B.Sand{}, B.Cut{0n, B.To{2n}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Unls{}, B.Cut{2n, B.Lets{B.Coal{}}, B.Cut{2n, B.Lets{B.Sand{}}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Cut{5n, B.Hubs{}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Cut{5n, B.Overs{}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{5n, Game.North{}, 1n}]}, B.Cut{5n, B.Gates{}, B.Starve{B.Sil{}, 0n}, B.Cut{5n, B.Unls{}, B.Starve{B.Sil{}, 0n}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}}}}}, B.Tap{2n}}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Sand{}, 0n}}}, B.Cut{0n, B.To{2n}, B.Starve{B.Sand{}, 3n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Unls{}, B.Cut{2n, B.Lets{B.Coal{}}, B.Cut{2n, B.Lets{B.Sand{}}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{4n, Game.South{}, B.Coal{}, B.Cut{5n, B.Hubs{}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Cut{5n, B.Overs{}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{5n, Game.North{}, 1n}]}, B.Cut{5n, B.Gates{}, B.Starve{B.Sil{}, 0n}, B.Cut{5n, B.Unls{}, B.Starve{B.Sil{}, 0n}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}}}}}, B.Leak{B.Sand{}, [B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}}}, B.Tap{2n}}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Sand{}, 0n}}}}}}}}}}}}}}}

def r7_3yyyyyyyxyyyyyy_ok() -> M.Yes(B.check(r7_3yyyyyyyxyyyyyy(), T.foot(), T.lamps(), r7_3yyyyyyyxyyyyyym(), Nil{})):
  {==}

def r7_3yyyyyyyxyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Points{Game.North{}}, r7_3yyyyyyyxyyyyyx(), r7_3yyyyyyyxyyyyyy()}, T.foot(), T.lamps(), r7_3yyyyyyyxyyyyym(), Nil{})):
  C.cut_ok(2n, B.Points{Game.North{}}, r7_3yyyyyyyxyyyyyx(), r7_3yyyyyyyxyyyyyy(), T.foot(), T.lamps(), r7_3yyyyyyyxyyyyym(), Nil{}, r7_3yyyyyyyxyyyyyxm(), r7_3yyyyyyyxyyyyyym(), r7_3yyyyyyyxyyyyyxe(), r7_3yyyyyyyxyyyyyye(), r7_3yyyyyyyxyyyyyx_ok(), r7_3yyyyyyyxyyyyyy_ok())

def r7_3yyyyyyyxyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Points{Game.East{}}, r7_3yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r7_3yyyyyyyxyyyyyx(), r7_3yyyyyyyxyyyyyy()}}, T.foot(), T.lamps(), r7_3yyyyyyyxyyyym(), Nil{})):
  C.cut_ok(2n, B.Points{Game.East{}}, r7_3yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r7_3yyyyyyyxyyyyyx(), r7_3yyyyyyyxyyyyyy()}, T.foot(), T.lamps(), r7_3yyyyyyyxyyyym(), Nil{}, r7_3yyyyyyyxyyyyxm(), r7_3yyyyyyyxyyyyym(), r7_3yyyyyyyxyyyyxe(), r7_3yyyyyyyxyyyyye(), r7_3yyyyyyyxyyyyx_ok(), r7_3yyyyyyyxyyyyy_ok())

def r7_3yyyyyyyxyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Loads{}, r7_3yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.East{}}, r7_3yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r7_3yyyyyyyxyyyyyx(), r7_3yyyyyyyxyyyyyy()}}}, T.foot(), T.lamps(), r7_3yyyyyyyxyyym(), Nil{})):
  C.cut_ok(2n, B.Loads{}, r7_3yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.East{}}, r7_3yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r7_3yyyyyyyxyyyyyx(), r7_3yyyyyyyxyyyyyy()}}, T.foot(), T.lamps(), r7_3yyyyyyyxyyym(), Nil{}, r7_3yyyyyyyxyyyxm(), r7_3yyyyyyyxyyyym(), r7_3yyyyyyyxyyyxe(), r7_3yyyyyyyxyyyye(), r7_3yyyyyyyxyyyx_ok(), r7_3yyyyyyyxyyyy_ok())

def r7_3yyyyyyyxyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Packs{}, r7_3yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r7_3yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.East{}}, r7_3yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r7_3yyyyyyyxyyyyyx(), r7_3yyyyyyyxyyyyyy()}}}}, T.foot(), T.lamps(), r7_3yyyyyyyxyym(), Nil{})):
  C.cut_ok(2n, B.Packs{}, r7_3yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r7_3yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.East{}}, r7_3yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r7_3yyyyyyyxyyyyyx(), r7_3yyyyyyyxyyyyyy()}}}, T.foot(), T.lamps(), r7_3yyyyyyyxyym(), Nil{}, r7_3yyyyyyyxyyxm(), r7_3yyyyyyyxyyym(), r7_3yyyyyyyxyyxe(), r7_3yyyyyyyxyyye(), r7_3yyyyyyyxyyx_ok(), r7_3yyyyyyyxyyy_ok())

def r7_3yyyyyyyxy_ok() -> M.Yes(B.check(B.Cut{2n, B.Links{}, r7_3yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r7_3yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r7_3yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.East{}}, r7_3yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r7_3yyyyyyyxyyyyyx(), r7_3yyyyyyyxyyyyyy()}}}}}, T.foot(), T.lamps(), r7_3yyyyyyyxym(), Nil{})):
  C.cut_ok(2n, B.Links{}, r7_3yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r7_3yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r7_3yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.East{}}, r7_3yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r7_3yyyyyyyxyyyyyx(), r7_3yyyyyyyxyyyyyy()}}}}, T.foot(), T.lamps(), r7_3yyyyyyyxym(), Nil{}, r7_3yyyyyyyxyxm(), r7_3yyyyyyyxyym(), r7_3yyyyyyyxyxe(), r7_3yyyyyyyxyye(), r7_3yyyyyyyxyx_ok(), r7_3yyyyyyyxyy_ok())

def r7_3yyyyyyyx_ok() -> M.Yes(B.check(B.Cut{2n, B.Crosses{}, r7_3yyyyyyyxx(), B.Cut{2n, B.Links{}, r7_3yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r7_3yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r7_3yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.East{}}, r7_3yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r7_3yyyyyyyxyyyyyx(), r7_3yyyyyyyxyyyyyy()}}}}}}, T.foot(), T.lamps(), r7_3yyyyyyyxm(), Nil{})):
  C.cut_ok(2n, B.Crosses{}, r7_3yyyyyyyxx(), B.Cut{2n, B.Links{}, r7_3yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r7_3yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r7_3yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.East{}}, r7_3yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r7_3yyyyyyyxyyyyyx(), r7_3yyyyyyyxyyyyyy()}}}}}, T.foot(), T.lamps(), r7_3yyyyyyyxm(), Nil{}, r7_3yyyyyyyxxm(), r7_3yyyyyyyxym(), r7_3yyyyyyyxxe(), r7_3yyyyyyyxye(), r7_3yyyyyyyxx_ok(), r7_3yyyyyyyxy_ok())

def r7_3yyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_3yyyyyyyye() -> {r7_3yyyyyyyym() == B.cut(r7_3yyyyyyym(), 3n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r7_3yyyyyyyy() -> B.Tree:
  B.Dark{0n}

def r7_3yyyyyyyy_ok() -> M.Yes(B.check(r7_3yyyyyyyy(), T.foot(), T.lamps(), r7_3yyyyyyyym(), Nil{})):
  {==}

def r7_3yyyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r7_3yyyyyyyxx(), B.Cut{2n, B.Links{}, r7_3yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r7_3yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r7_3yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.East{}}, r7_3yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r7_3yyyyyyyxyyyyyx(), r7_3yyyyyyyxyyyyyy()}}}}}}, r7_3yyyyyyyy()}, T.foot(), T.lamps(), r7_3yyyyyyym(), Nil{})):
  C.cut_ok(3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r7_3yyyyyyyxx(), B.Cut{2n, B.Links{}, r7_3yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r7_3yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r7_3yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.East{}}, r7_3yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r7_3yyyyyyyxyyyyyx(), r7_3yyyyyyyxyyyyyy()}}}}}}, r7_3yyyyyyyy(), T.foot(), T.lamps(), r7_3yyyyyyym(), Nil{}, r7_3yyyyyyyxm(), r7_3yyyyyyyym(), r7_3yyyyyyyxe(), r7_3yyyyyyyye(), r7_3yyyyyyyx_ok(), r7_3yyyyyyyy_ok())

def r7_3yyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r7_3yyyyyyxx(), r7_3yyyyyyxy()}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r7_3yyyyyyyxx(), B.Cut{2n, B.Links{}, r7_3yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r7_3yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r7_3yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.East{}}, r7_3yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r7_3yyyyyyyxyyyyyx(), r7_3yyyyyyyxyyyyyy()}}}}}}, r7_3yyyyyyyy()}}, T.foot(), T.lamps(), r7_3yyyyyym(), Nil{})):
  C.cut_ok(2n, B.Dead{}, B.Cut{0n, B.To{2n}, r7_3yyyyyyxx(), r7_3yyyyyyxy()}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r7_3yyyyyyyxx(), B.Cut{2n, B.Links{}, r7_3yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r7_3yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r7_3yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.East{}}, r7_3yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r7_3yyyyyyyxyyyyyx(), r7_3yyyyyyyxyyyyyy()}}}}}}, r7_3yyyyyyyy()}, T.foot(), T.lamps(), r7_3yyyyyym(), Nil{}, r7_3yyyyyyxm(), r7_3yyyyyyym(), r7_3yyyyyyxe(), r7_3yyyyyyye(), r7_3yyyyyyx_ok(), r7_3yyyyyyy_ok())

def r7_3yyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.West{}}, r7_3yyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r7_3yyyyyyxx(), r7_3yyyyyyxy()}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r7_3yyyyyyyxx(), B.Cut{2n, B.Links{}, r7_3yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r7_3yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r7_3yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.East{}}, r7_3yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r7_3yyyyyyyxyyyyyx(), r7_3yyyyyyyxyyyyyy()}}}}}}, r7_3yyyyyyyy()}}}, T.foot(), T.lamps(), r7_3yyyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.West{}}, r7_3yyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r7_3yyyyyyxx(), r7_3yyyyyyxy()}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r7_3yyyyyyyxx(), B.Cut{2n, B.Links{}, r7_3yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r7_3yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r7_3yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.East{}}, r7_3yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r7_3yyyyyyyxyyyyyx(), r7_3yyyyyyyxyyyyyy()}}}}}}, r7_3yyyyyyyy()}}, T.foot(), T.lamps(), r7_3yyyyym(), Nil{}, r7_3yyyyyxm(), r7_3yyyyyym(), r7_3yyyyyxe(), r7_3yyyyyye(), r7_3yyyyyx_ok(), r7_3yyyyyy_ok())

def r7_3yyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.North{}}, r7_3yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_3yyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r7_3yyyyyyxx(), r7_3yyyyyyxy()}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r7_3yyyyyyyxx(), B.Cut{2n, B.Links{}, r7_3yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r7_3yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r7_3yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.East{}}, r7_3yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r7_3yyyyyyyxyyyyyx(), r7_3yyyyyyyxyyyyyy()}}}}}}, r7_3yyyyyyyy()}}}}, T.foot(), T.lamps(), r7_3yyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.North{}}, r7_3yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_3yyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r7_3yyyyyyxx(), r7_3yyyyyyxy()}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r7_3yyyyyyyxx(), B.Cut{2n, B.Links{}, r7_3yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r7_3yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r7_3yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.East{}}, r7_3yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r7_3yyyyyyyxyyyyyx(), r7_3yyyyyyyxyyyyyy()}}}}}}, r7_3yyyyyyyy()}}}, T.foot(), T.lamps(), r7_3yyyym(), Nil{}, r7_3yyyyxm(), r7_3yyyyym(), r7_3yyyyxe(), r7_3yyyyye(), r7_3yyyyx_ok(), r7_3yyyyy_ok())

def r7_3yyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.East{}}, r7_3yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_3yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_3yyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r7_3yyyyyyxx(), r7_3yyyyyyxy()}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r7_3yyyyyyyxx(), B.Cut{2n, B.Links{}, r7_3yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r7_3yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r7_3yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.East{}}, r7_3yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r7_3yyyyyyyxyyyyyx(), r7_3yyyyyyyxyyyyyy()}}}}}}, r7_3yyyyyyyy()}}}}}, T.foot(), T.lamps(), r7_3yyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.East{}}, r7_3yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_3yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_3yyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r7_3yyyyyyxx(), r7_3yyyyyyxy()}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r7_3yyyyyyyxx(), B.Cut{2n, B.Links{}, r7_3yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r7_3yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r7_3yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.East{}}, r7_3yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r7_3yyyyyyyxyyyyyx(), r7_3yyyyyyyxyyyyyy()}}}}}}, r7_3yyyyyyyy()}}}}, T.foot(), T.lamps(), r7_3yyym(), Nil{}, r7_3yyyxm(), r7_3yyyym(), r7_3yyyxe(), r7_3yyyye(), r7_3yyyx_ok(), r7_3yyyy_ok())

def r7_3yy_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.South{}}, r7_3yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_3yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_3yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_3yyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r7_3yyyyyyxx(), r7_3yyyyyyxy()}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r7_3yyyyyyyxx(), B.Cut{2n, B.Links{}, r7_3yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r7_3yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r7_3yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.East{}}, r7_3yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r7_3yyyyyyyxyyyyyx(), r7_3yyyyyyyxyyyyyy()}}}}}}, r7_3yyyyyyyy()}}}}}}, T.foot(), T.lamps(), r7_3yym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.South{}}, r7_3yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_3yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_3yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_3yyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r7_3yyyyyyxx(), r7_3yyyyyyxy()}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r7_3yyyyyyyxx(), B.Cut{2n, B.Links{}, r7_3yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r7_3yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r7_3yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.East{}}, r7_3yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r7_3yyyyyyyxyyyyyx(), r7_3yyyyyyyxyyyyyy()}}}}}}, r7_3yyyyyyyy()}}}}}, T.foot(), T.lamps(), r7_3yym(), Nil{}, r7_3yyxm(), r7_3yyym(), r7_3yyxe(), r7_3yyye(), r7_3yyx_ok(), r7_3yyy_ok())

def r7_3y_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.West{}}, r7_3yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_3yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_3yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_3yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_3yyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r7_3yyyyyyxx(), r7_3yyyyyyxy()}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r7_3yyyyyyyxx(), B.Cut{2n, B.Links{}, r7_3yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r7_3yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r7_3yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.East{}}, r7_3yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r7_3yyyyyyyxyyyyyx(), r7_3yyyyyyyxyyyyyy()}}}}}}, r7_3yyyyyyyy()}}}}}}}, T.foot(), T.lamps(), r7_3ym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.West{}}, r7_3yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_3yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_3yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_3yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_3yyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r7_3yyyyyyxx(), r7_3yyyyyyxy()}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r7_3yyyyyyyxx(), B.Cut{2n, B.Links{}, r7_3yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r7_3yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r7_3yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.East{}}, r7_3yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r7_3yyyyyyyxyyyyyx(), r7_3yyyyyyyxyyyyyy()}}}}}}, r7_3yyyyyyyy()}}}}}}, T.foot(), T.lamps(), r7_3ym(), Nil{}, r7_3yxm(), r7_3yym(), r7_3yxe(), r7_3yye(), r7_3yx_ok(), r7_3yy_ok())

def r7_3_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.East{}}, r7_3x(), B.Cut{2n, B.Faces{Game.West{}}, r7_3yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_3yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_3yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_3yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_3yyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r7_3yyyyyyxx(), r7_3yyyyyyxy()}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r7_3yyyyyyyxx(), B.Cut{2n, B.Links{}, r7_3yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r7_3yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r7_3yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.East{}}, r7_3yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r7_3yyyyyyyxyyyyyx(), r7_3yyyyyyyxyyyyyy()}}}}}}, r7_3yyyyyyyy()}}}}}}}}, T.foot(), T.lamps(), r7_3m(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.East{}}, r7_3x(), B.Cut{2n, B.Faces{Game.West{}}, r7_3yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_3yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_3yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_3yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_3yyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r7_3yyyyyyxx(), r7_3yyyyyyxy()}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r7_3yyyyyyyxx(), B.Cut{2n, B.Links{}, r7_3yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r7_3yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r7_3yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.East{}}, r7_3yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r7_3yyyyyyyxyyyyyx(), r7_3yyyyyyyxyyyyyy()}}}}}}, r7_3yyyyyyyy()}}}}}}}, T.foot(), T.lamps(), r7_3m(), Nil{}, r7_3xm(), r7_3ym(), r7_3xe(), r7_3ye(), r7_3x_ok(), r7_3y_ok())

def r7_4m() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_4e() -> {r7_4m() == B.meld(T.a7(), T.b4()) : +List<B.Mask>}:
  {==}

def r7_4xm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_4xe() -> {r7_4xm() == B.cut(r7_4m(), 2n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r7_4x() -> B.Tree:
  B.Lone{2n}

def r7_4x_ok() -> M.Yes(B.check(r7_4x(), T.foot(), T.lamps(), r7_4xm(), Nil{})):
  {==}

def r7_4ym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_4ye() -> {r7_4ym() == B.cut(r7_4m(), 2n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r7_4yxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_4yxe() -> {r7_4yxm() == B.cut(r7_4ym(), 2n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r7_4yx() -> B.Tree:
  B.Lone{2n}

def r7_4yx_ok() -> M.Yes(B.check(r7_4yx(), T.foot(), T.lamps(), r7_4yxm(), Nil{})):
  {==}

def r7_4yym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_4yye() -> {r7_4yym() == B.cut(r7_4ym(), 2n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r7_4yyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_4yyxe() -> {r7_4yyxm() == B.cut(r7_4yym(), 2n, B.Faces{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r7_4yyx() -> B.Tree:
  B.Lone{2n}

def r7_4yyx_ok() -> M.Yes(B.check(r7_4yyx(), T.foot(), T.lamps(), r7_4yyxm(), Nil{})):
  {==}

def r7_4yyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_4yyye() -> {r7_4yyym() == B.cut(r7_4yym(), 2n, B.Faces{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r7_4yyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_4yyyxe() -> {r7_4yyyxm() == B.cut(r7_4yyym(), 3n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r7_4yyyx() -> B.Tree:
  B.Lone{3n}

def r7_4yyyx_ok() -> M.Yes(B.check(r7_4yyyx(), T.foot(), T.lamps(), r7_4yyyxm(), Nil{})):
  {==}

def r7_4yyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_4yyyye() -> {r7_4yyyym() == B.cut(r7_4yyym(), 3n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r7_4yyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.North{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_4yyyyxe() -> {r7_4yyyyxm() == B.cut(r7_4yyyym(), 3n, B.Faces{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r7_4yyyyx() -> B.Tree:
  B.Lone{3n}

def r7_4yyyyx_ok() -> M.Yes(B.check(r7_4yyyyx(), T.foot(), T.lamps(), r7_4yyyyxm(), Nil{})):
  {==}

def r7_4yyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_4yyyyye() -> {r7_4yyyyym() == B.cut(r7_4yyyym(), 3n, B.Faces{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r7_4yyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_4yyyyyxe() -> {r7_4yyyyyxm() == B.cut(r7_4yyyyym(), 3n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r7_4yyyyyx() -> B.Tree:
  B.Lone{3n}

def r7_4yyyyyx_ok() -> M.Yes(B.check(r7_4yyyyyx(), T.foot(), T.lamps(), r7_4yyyyyxm(), Nil{})):
  {==}

def r7_4yyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_4yyyyyye() -> {r7_4yyyyyym() == B.cut(r7_4yyyyym(), 3n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r7_4yyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_4yyyyyyxe() -> {r7_4yyyyyyxm() == B.cut(r7_4yyyyyym(), 3n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r7_4yyyyyyx() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Packs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Loads{}, B.Lone{2n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 2n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 2n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Lets{B.Coal{}}, B.Cut{2n, B.Lets{B.Sand{}}, B.Sole{0n, Game.South{}, B.Sand{}, B.Tap{2n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Tap{2n}}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}}}}

def r7_4yyyyyyx_ok() -> M.Yes(B.check(r7_4yyyyyyx(), T.foot(), T.lamps(), r7_4yyyyyyxm(), Nil{})):
  {==}

def r7_4yyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_4yyyyyyye() -> {r7_4yyyyyyym() == B.cut(r7_4yyyyyym(), 3n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r7_4yyyyyyy() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Packs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Loads{}, B.Lone{3n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Belts{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 2n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 2n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Lets{B.Coal{}}, B.Cut{3n, B.Lets{B.Sand{}}, B.Sole{0n, Game.South{}, B.Sand{}, B.Tap{3n}, B.Sole{3n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Tap{3n}}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}}}}}, B.Dark{0n}}

def r7_4yyyyyyy_ok() -> M.Yes(B.check(r7_4yyyyyyy(), T.foot(), T.lamps(), r7_4yyyyyyym(), Nil{})):
  {==}

def r7_4yyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Dead{}, r7_4yyyyyyx(), r7_4yyyyyyy()}, T.foot(), T.lamps(), r7_4yyyyyym(), Nil{})):
  C.cut_ok(3n, B.Dead{}, r7_4yyyyyyx(), r7_4yyyyyyy(), T.foot(), T.lamps(), r7_4yyyyyym(), Nil{}, r7_4yyyyyyxm(), r7_4yyyyyyym(), r7_4yyyyyyxe(), r7_4yyyyyyye(), r7_4yyyyyyx_ok(), r7_4yyyyyyy_ok())

def r7_4yyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.West{}}, r7_4yyyyyx(), B.Cut{3n, B.Dead{}, r7_4yyyyyyx(), r7_4yyyyyyy()}}, T.foot(), T.lamps(), r7_4yyyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.West{}}, r7_4yyyyyx(), B.Cut{3n, B.Dead{}, r7_4yyyyyyx(), r7_4yyyyyyy()}, T.foot(), T.lamps(), r7_4yyyyym(), Nil{}, r7_4yyyyyxm(), r7_4yyyyyym(), r7_4yyyyyxe(), r7_4yyyyyye(), r7_4yyyyyx_ok(), r7_4yyyyyy_ok())

def r7_4yyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.North{}}, r7_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_4yyyyyx(), B.Cut{3n, B.Dead{}, r7_4yyyyyyx(), r7_4yyyyyyy()}}}, T.foot(), T.lamps(), r7_4yyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.North{}}, r7_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_4yyyyyx(), B.Cut{3n, B.Dead{}, r7_4yyyyyyx(), r7_4yyyyyyy()}}, T.foot(), T.lamps(), r7_4yyyym(), Nil{}, r7_4yyyyxm(), r7_4yyyyym(), r7_4yyyyxe(), r7_4yyyyye(), r7_4yyyyx_ok(), r7_4yyyyy_ok())

def r7_4yyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.East{}}, r7_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_4yyyyyx(), B.Cut{3n, B.Dead{}, r7_4yyyyyyx(), r7_4yyyyyyy()}}}}, T.foot(), T.lamps(), r7_4yyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.East{}}, r7_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_4yyyyyx(), B.Cut{3n, B.Dead{}, r7_4yyyyyyx(), r7_4yyyyyyy()}}}, T.foot(), T.lamps(), r7_4yyym(), Nil{}, r7_4yyyxm(), r7_4yyyym(), r7_4yyyxe(), r7_4yyyye(), r7_4yyyx_ok(), r7_4yyyy_ok())

def r7_4yy_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.South{}}, r7_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_4yyyyyx(), B.Cut{3n, B.Dead{}, r7_4yyyyyyx(), r7_4yyyyyyy()}}}}}, T.foot(), T.lamps(), r7_4yym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.South{}}, r7_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_4yyyyyx(), B.Cut{3n, B.Dead{}, r7_4yyyyyyx(), r7_4yyyyyyy()}}}}, T.foot(), T.lamps(), r7_4yym(), Nil{}, r7_4yyxm(), r7_4yyym(), r7_4yyxe(), r7_4yyye(), r7_4yyx_ok(), r7_4yyy_ok())

def r7_4y_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.West{}}, r7_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_4yyyyyx(), B.Cut{3n, B.Dead{}, r7_4yyyyyyx(), r7_4yyyyyyy()}}}}}}, T.foot(), T.lamps(), r7_4ym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.West{}}, r7_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_4yyyyyx(), B.Cut{3n, B.Dead{}, r7_4yyyyyyx(), r7_4yyyyyyy()}}}}}, T.foot(), T.lamps(), r7_4ym(), Nil{}, r7_4yxm(), r7_4yym(), r7_4yxe(), r7_4yye(), r7_4yx_ok(), r7_4yy_ok())

def r7_4_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.East{}}, r7_4x(), B.Cut{2n, B.Faces{Game.West{}}, r7_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_4yyyyyx(), B.Cut{3n, B.Dead{}, r7_4yyyyyyx(), r7_4yyyyyyy()}}}}}}}, T.foot(), T.lamps(), r7_4m(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.East{}}, r7_4x(), B.Cut{2n, B.Faces{Game.West{}}, r7_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_4yyyyyx(), B.Cut{3n, B.Dead{}, r7_4yyyyyyx(), r7_4yyyyyyy()}}}}}}, T.foot(), T.lamps(), r7_4m(), Nil{}, r7_4xm(), r7_4ym(), r7_4xe(), r7_4ye(), r7_4x_ok(), r7_4y_ok())

def r7_5m() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_5e() -> {r7_5m() == B.meld(T.a7(), T.b5()) : +List<B.Mask>}:
  {==}

def r7_5xm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_5xe() -> {r7_5xm() == B.cut(r7_5m(), 2n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r7_5x() -> B.Tree:
  B.Lone{2n}

def r7_5x_ok() -> M.Yes(B.check(r7_5x(), T.foot(), T.lamps(), r7_5xm(), Nil{})):
  {==}

def r7_5ym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_5ye() -> {r7_5ym() == B.cut(r7_5m(), 2n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r7_5yxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_5yxe() -> {r7_5yxm() == B.cut(r7_5ym(), 2n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r7_5yx() -> B.Tree:
  B.Lone{2n}

def r7_5yx_ok() -> M.Yes(B.check(r7_5yx(), T.foot(), T.lamps(), r7_5yxm(), Nil{})):
  {==}

def r7_5yym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_5yye() -> {r7_5yym() == B.cut(r7_5ym(), 2n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r7_5yyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_5yyxe() -> {r7_5yyxm() == B.cut(r7_5yym(), 2n, B.Faces{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r7_5yyx() -> B.Tree:
  B.Lone{2n}

def r7_5yyx_ok() -> M.Yes(B.check(r7_5yyx(), T.foot(), T.lamps(), r7_5yyxm(), Nil{})):
  {==}

def r7_5yyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_5yyye() -> {r7_5yyym() == B.cut(r7_5yym(), 2n, B.Faces{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r7_5yyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_5yyyxe() -> {r7_5yyyxm() == B.cut(r7_5yyym(), 3n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r7_5yyyx() -> B.Tree:
  B.Lone{3n}

def r7_5yyyx_ok() -> M.Yes(B.check(r7_5yyyx(), T.foot(), T.lamps(), r7_5yyyxm(), Nil{})):
  {==}

def r7_5yyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_5yyyye() -> {r7_5yyyym() == B.cut(r7_5yyym(), 3n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r7_5yyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.North{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_5yyyyxe() -> {r7_5yyyyxm() == B.cut(r7_5yyyym(), 3n, B.Faces{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r7_5yyyyx() -> B.Tree:
  B.Lone{3n}

def r7_5yyyyx_ok() -> M.Yes(B.check(r7_5yyyyx(), T.foot(), T.lamps(), r7_5yyyyxm(), Nil{})):
  {==}

def r7_5yyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_5yyyyye() -> {r7_5yyyyym() == B.cut(r7_5yyyym(), 3n, B.Faces{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r7_5yyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_5yyyyyxe() -> {r7_5yyyyyxm() == B.cut(r7_5yyyyym(), 3n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r7_5yyyyyx() -> B.Tree:
  B.Lone{3n}

def r7_5yyyyyx_ok() -> M.Yes(B.check(r7_5yyyyyx(), T.foot(), T.lamps(), r7_5yyyyyxm(), Nil{})):
  {==}

def r7_5yyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_5yyyyyye() -> {r7_5yyyyyym() == B.cut(r7_5yyyyym(), 3n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r7_5yyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_5yyyyyyxe() -> {r7_5yyyyyyxm() == B.cut(r7_5yyyyyym(), 3n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r7_5yyyyyyx() -> B.Tree:
  B.Cut{0n, B.To{2n}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Packs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Loads{}, B.Lone{2n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Sil{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sil{}, 0n}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{2n, Game.East{}, 0n}]}}}}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}, B.Starve{B.Sil{}, 0n}}

def r7_5yyyyyyx_ok() -> M.Yes(B.check(r7_5yyyyyyx(), T.foot(), T.lamps(), r7_5yyyyyyxm(), Nil{})):
  {==}

def r7_5yyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_5yyyyyyye() -> {r7_5yyyyyyym() == B.cut(r7_5yyyyyym(), 3n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r7_5yyyyyyy() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Packs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Loads{}, B.Lone{3n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Sole{3n, Game.North{}, B.Sand{}, B.Starve{B.Sil{}, 0n}, B.Cut{5n, B.To{1n}, B.Starve{B.Coal{}, 0n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{5n, Game.North{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{3n, Game.East{}, 0n}]}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}}}}}}}}, B.Dark{0n}}

def r7_5yyyyyyy_ok() -> M.Yes(B.check(r7_5yyyyyyy(), T.foot(), T.lamps(), r7_5yyyyyyym(), Nil{})):
  {==}

def r7_5yyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Dead{}, r7_5yyyyyyx(), r7_5yyyyyyy()}, T.foot(), T.lamps(), r7_5yyyyyym(), Nil{})):
  C.cut_ok(3n, B.Dead{}, r7_5yyyyyyx(), r7_5yyyyyyy(), T.foot(), T.lamps(), r7_5yyyyyym(), Nil{}, r7_5yyyyyyxm(), r7_5yyyyyyym(), r7_5yyyyyyxe(), r7_5yyyyyyye(), r7_5yyyyyyx_ok(), r7_5yyyyyyy_ok())

def r7_5yyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.West{}}, r7_5yyyyyx(), B.Cut{3n, B.Dead{}, r7_5yyyyyyx(), r7_5yyyyyyy()}}, T.foot(), T.lamps(), r7_5yyyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.West{}}, r7_5yyyyyx(), B.Cut{3n, B.Dead{}, r7_5yyyyyyx(), r7_5yyyyyyy()}, T.foot(), T.lamps(), r7_5yyyyym(), Nil{}, r7_5yyyyyxm(), r7_5yyyyyym(), r7_5yyyyyxe(), r7_5yyyyyye(), r7_5yyyyyx_ok(), r7_5yyyyyy_ok())

def r7_5yyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.North{}}, r7_5yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_5yyyyyx(), B.Cut{3n, B.Dead{}, r7_5yyyyyyx(), r7_5yyyyyyy()}}}, T.foot(), T.lamps(), r7_5yyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.North{}}, r7_5yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_5yyyyyx(), B.Cut{3n, B.Dead{}, r7_5yyyyyyx(), r7_5yyyyyyy()}}, T.foot(), T.lamps(), r7_5yyyym(), Nil{}, r7_5yyyyxm(), r7_5yyyyym(), r7_5yyyyxe(), r7_5yyyyye(), r7_5yyyyx_ok(), r7_5yyyyy_ok())

def r7_5yyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.East{}}, r7_5yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_5yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_5yyyyyx(), B.Cut{3n, B.Dead{}, r7_5yyyyyyx(), r7_5yyyyyyy()}}}}, T.foot(), T.lamps(), r7_5yyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.East{}}, r7_5yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_5yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_5yyyyyx(), B.Cut{3n, B.Dead{}, r7_5yyyyyyx(), r7_5yyyyyyy()}}}, T.foot(), T.lamps(), r7_5yyym(), Nil{}, r7_5yyyxm(), r7_5yyyym(), r7_5yyyxe(), r7_5yyyye(), r7_5yyyx_ok(), r7_5yyyy_ok())

def r7_5yy_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.South{}}, r7_5yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_5yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_5yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_5yyyyyx(), B.Cut{3n, B.Dead{}, r7_5yyyyyyx(), r7_5yyyyyyy()}}}}}, T.foot(), T.lamps(), r7_5yym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.South{}}, r7_5yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_5yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_5yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_5yyyyyx(), B.Cut{3n, B.Dead{}, r7_5yyyyyyx(), r7_5yyyyyyy()}}}}, T.foot(), T.lamps(), r7_5yym(), Nil{}, r7_5yyxm(), r7_5yyym(), r7_5yyxe(), r7_5yyye(), r7_5yyx_ok(), r7_5yyy_ok())

def r7_5y_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.West{}}, r7_5yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_5yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_5yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_5yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_5yyyyyx(), B.Cut{3n, B.Dead{}, r7_5yyyyyyx(), r7_5yyyyyyy()}}}}}}, T.foot(), T.lamps(), r7_5ym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.West{}}, r7_5yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_5yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_5yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_5yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_5yyyyyx(), B.Cut{3n, B.Dead{}, r7_5yyyyyyx(), r7_5yyyyyyy()}}}}}, T.foot(), T.lamps(), r7_5ym(), Nil{}, r7_5yxm(), r7_5yym(), r7_5yxe(), r7_5yye(), r7_5yx_ok(), r7_5yy_ok())

def r7_5_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.East{}}, r7_5x(), B.Cut{2n, B.Faces{Game.West{}}, r7_5yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_5yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_5yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_5yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_5yyyyyx(), B.Cut{3n, B.Dead{}, r7_5yyyyyyx(), r7_5yyyyyyy()}}}}}}}, T.foot(), T.lamps(), r7_5m(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.East{}}, r7_5x(), B.Cut{2n, B.Faces{Game.West{}}, r7_5yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_5yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_5yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_5yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_5yyyyyx(), B.Cut{3n, B.Dead{}, r7_5yyyyyyx(), r7_5yyyyyyy()}}}}}}, T.foot(), T.lamps(), r7_5m(), Nil{}, r7_5xm(), r7_5ym(), r7_5xe(), r7_5ye(), r7_5x_ok(), r7_5y_ok())

def r7_6m() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{5n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_6e() -> {r7_6m() == B.meld(T.a7(), T.b6()) : +List<B.Mask>}:
  {==}

def r7_6() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Faces{Game.East{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.North{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.West{}}, B.Lone{3n}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Leak{B.Sand{}, [B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{0n, B.To{2n}, B.Starve{B.Coal{}, 3n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Leak{B.Sand{}, [B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}}}}}, B.Dark{0n}}}}}}}}}

def r7_6_ok() -> M.Yes(B.check(r7_6(), T.foot(), T.lamps(), r7_6m(), Nil{})):
  {==}

def r7_7m() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def r7_7e() -> {r7_7m() == B.meld(T.a7(), T.b7()) : +List<B.Mask>}:
  {==}

def r7_7() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Aims{Game.West{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{2n, B.Aims{Game.South{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Packs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Loads{}, B.Lone{2n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sil{}, 0n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{3n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Sole{4n, Game.South{}, B.Sand{}, B.Cut{0n, B.To{2n}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{2n, Game.East{}, 0n}]}, B.Cut{4n, B.To{0n}, B.Starve{B.Coal{}, 0n}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{2n, Game.East{}, 0n}]}}}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Cut{0n, B.To{2n}, B.Leak{B.Sand{}, [B.At{0n, Game.East{}, 0n}, B.At{2n, Game.East{}, 0n}]}, B.Cut{4n, B.To{0n}, B.Starve{B.Coal{}, 0n}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{2n, Game.East{}, 0n}]}}}}}}}}}}}}}}}}}}}}, B.Dark{0n}}}}}}}}}}}}}}

def r7_7_ok() -> M.Yes(B.check(r7_7(), T.foot(), T.lamps(), r7_7m(), Nil{})):
  {==}

def r7_8m() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_8e() -> {r7_8m() == B.meld(T.a7(), T.b8()) : +List<B.Mask>}:
  {==}

def r7_8() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Aims{Game.West{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{2n, B.Aims{Game.South{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Ends{}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Packs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Loads{}, B.Lone{2n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Lets{B.Coal{}}, B.Cut{2n, B.Lets{B.Sand{}}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Tap{2n}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}, B.Dark{0n}}}}}}}}}}}}}}

def r7_8_ok() -> M.Yes(B.check(r7_8(), T.foot(), T.lamps(), r7_8m(), Nil{})):
  {==}

def r7_9m() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r7_9e() -> {r7_9m() == B.meld(T.a7(), T.b9()) : +List<B.Mask>}:
  {==}

def r7_9() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 3n}}}}}}}}}}}}, B.Dark{0n}}}}}}

def r7_9_ok() -> M.Yes(B.check(r7_9(), T.foot(), T.lamps(), r7_9m(), Nil{})):
  {==}

def r7_10m() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def r7_10e() -> {r7_10m() == B.meld(T.a7(), T.b10()) : +List<B.Mask>}:
  {==}

def r7_10() -> B.Tree:
  B.Cut{2n, B.Faces{Game.East{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.West{}}, B.Lone{2n}, B.Cut{2n, B.Faces{Game.South{}}, B.Lone{2n}, B.Cut{3n, B.Faces{Game.East{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.North{}}, B.Lone{3n}, B.Cut{3n, B.Faces{Game.West{}}, B.Lone{3n}, B.Cut{4n, B.Links{}, B.Cut{2n, B.Dead{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Aims{Game.West{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Aims{Game.South{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Starve{B.Sand{}, 3n}, B.Dark{0n}}}}}}}}}}}, B.Cut{3n, B.Dead{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Gates{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Sand{}, 3n}}}}}}}}}}}}, B.Dark{0n}}}}}}}}}}

def r7_10_ok() -> M.Yes(B.check(r7_10(), T.foot(), T.lamps(), r7_10m(), Nil{})):
  {==}

def r7_11m() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_11e() -> {r7_11m() == B.meld(T.a7(), T.b11()) : +List<B.Mask>}:
  {==}

def r7_11xm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_11xe() -> {r7_11xm() == B.cut(r7_11m(), 2n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r7_11x() -> B.Tree:
  B.Lone{2n}

def r7_11x_ok() -> M.Yes(B.check(r7_11x(), T.foot(), T.lamps(), r7_11xm(), Nil{})):
  {==}

def r7_11ym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_11ye() -> {r7_11ym() == B.cut(r7_11m(), 2n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r7_11yxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_11yxe() -> {r7_11yxm() == B.cut(r7_11ym(), 2n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r7_11yx() -> B.Tree:
  B.Lone{2n}

def r7_11yx_ok() -> M.Yes(B.check(r7_11yx(), T.foot(), T.lamps(), r7_11yxm(), Nil{})):
  {==}

def r7_11yym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_11yye() -> {r7_11yym() == B.cut(r7_11ym(), 2n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r7_11yyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Load{Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_11yyxe() -> {r7_11yyxm() == B.cut(r7_11yym(), 2n, B.Faces{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r7_11yyx() -> B.Tree:
  B.Lone{2n}

def r7_11yyx_ok() -> M.Yes(B.check(r7_11yyx(), T.foot(), T.lamps(), r7_11yyxm(), Nil{})):
  {==}

def r7_11yyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_11yyye() -> {r7_11yyym() == B.cut(r7_11yym(), 2n, B.Faces{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r7_11yyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_11yyyxe() -> {r7_11yyyxm() == B.cut(r7_11yyym(), 3n, B.Faces{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r7_11yyyx() -> B.Tree:
  B.Lone{3n}

def r7_11yyyx_ok() -> M.Yes(B.check(r7_11yyyx(), T.foot(), T.lamps(), r7_11yyyxm(), Nil{})):
  {==}

def r7_11yyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_11yyyye() -> {r7_11yyyym() == B.cut(r7_11yyym(), 3n, B.Faces{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r7_11yyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.North{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_11yyyyxe() -> {r7_11yyyyxm() == B.cut(r7_11yyyym(), 3n, B.Faces{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r7_11yyyyx() -> B.Tree:
  B.Lone{3n}

def r7_11yyyyx_ok() -> M.Yes(B.check(r7_11yyyyx(), T.foot(), T.lamps(), r7_11yyyyxm(), Nil{})):
  {==}

def r7_11yyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_11yyyyye() -> {r7_11yyyyym() == B.cut(r7_11yyyym(), 3n, B.Faces{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r7_11yyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Load{Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_11yyyyyxe() -> {r7_11yyyyyxm() == B.cut(r7_11yyyyym(), 3n, B.Faces{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r7_11yyyyyx() -> B.Tree:
  B.Lone{3n}

def r7_11yyyyyx_ok() -> M.Yes(B.check(r7_11yyyyyx(), T.foot(), T.lamps(), r7_11yyyyyxm(), Nil{})):
  {==}

def r7_11yyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_11yyyyyye() -> {r7_11yyyyyym() == B.cut(r7_11yyyyym(), 3n, B.Faces{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r7_11yyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_11yyyyyyxe() -> {r7_11yyyyyyxm() == B.cut(r7_11yyyyyym(), 2n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r7_11yyyyyyx() -> B.Tree:
  B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Packs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Loads{}, B.Lone{3n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Cut{4n, B.Links{}, B.Starve{B.Sil{}, 0n}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}}}}

def r7_11yyyyyyx_ok() -> M.Yes(B.check(r7_11yyyyyyx(), T.foot(), T.lamps(), r7_11yyyyyyxm(), Nil{})):
  {==}

def r7_11yyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r7_11yyyyyyye() -> {r7_11yyyyyyym() == B.cut(r7_11yyyyyym(), 2n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r7_11yyyyyyy() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Packs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Loads{}, B.Lone{2n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Sole{3n, Game.North{}, B.Coal{}, B.Starve{B.Coal{}, 0n}, B.Sole{3n, Game.North{}, B.Sand{}, B.Starve{B.Sand{}, 0n}, B.Sole{2n, Game.South{}, B.Sand{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Ends{}, B.Cut{4n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{4n, B.Links{}, B.Starve{B.Sil{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Coal{}, 0n}}}}}}}, B.Sole{0n, Game.South{}, B.Coal{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Sole{2n, Game.South{}, B.Coal{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{4n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{4n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{4n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{4n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Cut{4n, B.Links{}, B.Starve{B.Sil{}, 0n}, B.Starve{B.Sand{}, 0n}}}}}}}, B.Starve{B.Coal{}, 0n}}}, B.Starve{B.Sand{}, 0n}}}}}}}}}}}}}}}}}}}, B.Dark{0n}}

def r7_11yyyyyyy_ok() -> M.Yes(B.check(r7_11yyyyyyy(), T.foot(), T.lamps(), r7_11yyyyyyym(), Nil{})):
  {==}

def r7_11yyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Dead{}, r7_11yyyyyyx(), r7_11yyyyyyy()}, T.foot(), T.lamps(), r7_11yyyyyym(), Nil{})):
  C.cut_ok(2n, B.Dead{}, r7_11yyyyyyx(), r7_11yyyyyyy(), T.foot(), T.lamps(), r7_11yyyyyym(), Nil{}, r7_11yyyyyyxm(), r7_11yyyyyyym(), r7_11yyyyyyxe(), r7_11yyyyyyye(), r7_11yyyyyyx_ok(), r7_11yyyyyyy_ok())

def r7_11yyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.West{}}, r7_11yyyyyx(), B.Cut{2n, B.Dead{}, r7_11yyyyyyx(), r7_11yyyyyyy()}}, T.foot(), T.lamps(), r7_11yyyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.West{}}, r7_11yyyyyx(), B.Cut{2n, B.Dead{}, r7_11yyyyyyx(), r7_11yyyyyyy()}, T.foot(), T.lamps(), r7_11yyyyym(), Nil{}, r7_11yyyyyxm(), r7_11yyyyyym(), r7_11yyyyyxe(), r7_11yyyyyye(), r7_11yyyyyx_ok(), r7_11yyyyyy_ok())

def r7_11yyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.North{}}, r7_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_11yyyyyx(), B.Cut{2n, B.Dead{}, r7_11yyyyyyx(), r7_11yyyyyyy()}}}, T.foot(), T.lamps(), r7_11yyyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.North{}}, r7_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_11yyyyyx(), B.Cut{2n, B.Dead{}, r7_11yyyyyyx(), r7_11yyyyyyy()}}, T.foot(), T.lamps(), r7_11yyyym(), Nil{}, r7_11yyyyxm(), r7_11yyyyym(), r7_11yyyyxe(), r7_11yyyyye(), r7_11yyyyx_ok(), r7_11yyyyy_ok())

def r7_11yyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Faces{Game.East{}}, r7_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_11yyyyyx(), B.Cut{2n, B.Dead{}, r7_11yyyyyyx(), r7_11yyyyyyy()}}}}, T.foot(), T.lamps(), r7_11yyym(), Nil{})):
  C.cut_ok(3n, B.Faces{Game.East{}}, r7_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_11yyyyyx(), B.Cut{2n, B.Dead{}, r7_11yyyyyyx(), r7_11yyyyyyy()}}}, T.foot(), T.lamps(), r7_11yyym(), Nil{}, r7_11yyyxm(), r7_11yyyym(), r7_11yyyxe(), r7_11yyyye(), r7_11yyyx_ok(), r7_11yyyy_ok())

def r7_11yy_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.South{}}, r7_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_11yyyyyx(), B.Cut{2n, B.Dead{}, r7_11yyyyyyx(), r7_11yyyyyyy()}}}}}, T.foot(), T.lamps(), r7_11yym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.South{}}, r7_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_11yyyyyx(), B.Cut{2n, B.Dead{}, r7_11yyyyyyx(), r7_11yyyyyyy()}}}}, T.foot(), T.lamps(), r7_11yym(), Nil{}, r7_11yyxm(), r7_11yyym(), r7_11yyxe(), r7_11yyye(), r7_11yyx_ok(), r7_11yyy_ok())

def r7_11y_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.West{}}, r7_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_11yyyyyx(), B.Cut{2n, B.Dead{}, r7_11yyyyyyx(), r7_11yyyyyyy()}}}}}}, T.foot(), T.lamps(), r7_11ym(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.West{}}, r7_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_11yyyyyx(), B.Cut{2n, B.Dead{}, r7_11yyyyyyx(), r7_11yyyyyyy()}}}}}, T.foot(), T.lamps(), r7_11ym(), Nil{}, r7_11yxm(), r7_11yym(), r7_11yxe(), r7_11yye(), r7_11yx_ok(), r7_11yy_ok())

def r7_11_ok() -> M.Yes(B.check(B.Cut{2n, B.Faces{Game.East{}}, r7_11x(), B.Cut{2n, B.Faces{Game.West{}}, r7_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_11yyyyyx(), B.Cut{2n, B.Dead{}, r7_11yyyyyyx(), r7_11yyyyyyy()}}}}}}}, T.foot(), T.lamps(), r7_11m(), Nil{})):
  C.cut_ok(2n, B.Faces{Game.East{}}, r7_11x(), B.Cut{2n, B.Faces{Game.West{}}, r7_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_11yyyyyx(), B.Cut{2n, B.Dead{}, r7_11yyyyyyx(), r7_11yyyyyyy()}}}}}}, T.foot(), T.lamps(), r7_11m(), Nil{}, r7_11xm(), r7_11ym(), r7_11xe(), r7_11ye(), r7_11x_ok(), r7_11y_ok())

def row7() -> +List<B.Tree>:
  [B.Cut{2n, B.Faces{Game.East{}}, r7_0x(), B.Cut{2n, B.Faces{Game.West{}}, r7_0yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_0yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_0yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_0yyyyx(), r7_0yyyyy()}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r7_1x(), B.Cut{2n, B.Faces{Game.West{}}, r7_1yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_1yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_1yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_1yyyyx(), r7_1yyyyy()}}}}}, r7_2(), B.Cut{2n, B.Faces{Game.East{}}, r7_3x(), B.Cut{2n, B.Faces{Game.West{}}, r7_3yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_3yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_3yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_3yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_3yyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r7_3yyyyyyxx(), r7_3yyyyyyxy()}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r7_3yyyyyyyxx(), B.Cut{2n, B.Links{}, r7_3yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r7_3yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r7_3yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.East{}}, r7_3yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r7_3yyyyyyyxyyyyyx(), r7_3yyyyyyyxyyyyyy()}}}}}}, r7_3yyyyyyyy()}}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r7_4x(), B.Cut{2n, B.Faces{Game.West{}}, r7_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_4yyyyyx(), B.Cut{3n, B.Dead{}, r7_4yyyyyyx(), r7_4yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r7_5x(), B.Cut{2n, B.Faces{Game.West{}}, r7_5yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_5yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_5yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_5yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_5yyyyyx(), B.Cut{3n, B.Dead{}, r7_5yyyyyyx(), r7_5yyyyyyy()}}}}}}}, r7_6(), r7_7(), r7_8(), r7_9(), r7_10(), B.Cut{2n, B.Faces{Game.East{}}, r7_11x(), B.Cut{2n, B.Faces{Game.West{}}, r7_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_11yyyyyx(), B.Cut{2n, B.Dead{}, r7_11yyyyyyx(), r7_11yyyyyyy()}}}}}}}]

def row7_is() -> {[B.Cut{2n, B.Faces{Game.East{}}, r7_0x(), B.Cut{2n, B.Faces{Game.West{}}, r7_0yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_0yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_0yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_0yyyyx(), r7_0yyyyy()}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r7_1x(), B.Cut{2n, B.Faces{Game.West{}}, r7_1yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_1yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_1yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_1yyyyx(), r7_1yyyyy()}}}}}, r7_2(), B.Cut{2n, B.Faces{Game.East{}}, r7_3x(), B.Cut{2n, B.Faces{Game.West{}}, r7_3yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_3yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_3yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_3yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_3yyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r7_3yyyyyyxx(), r7_3yyyyyyxy()}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r7_3yyyyyyyxx(), B.Cut{2n, B.Links{}, r7_3yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r7_3yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r7_3yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.East{}}, r7_3yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r7_3yyyyyyyxyyyyyx(), r7_3yyyyyyyxyyyyyy()}}}}}}, r7_3yyyyyyyy()}}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r7_4x(), B.Cut{2n, B.Faces{Game.West{}}, r7_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_4yyyyyx(), B.Cut{3n, B.Dead{}, r7_4yyyyyyx(), r7_4yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r7_5x(), B.Cut{2n, B.Faces{Game.West{}}, r7_5yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_5yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_5yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_5yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_5yyyyyx(), B.Cut{3n, B.Dead{}, r7_5yyyyyyx(), r7_5yyyyyyy()}}}}}}}, r7_6(), r7_7(), r7_8(), r7_9(), r7_10(), B.Cut{2n, B.Faces{Game.East{}}, r7_11x(), B.Cut{2n, B.Faces{Game.West{}}, r7_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_11yyyyyx(), B.Cut{2n, B.Dead{}, r7_11yyyyyyx(), r7_11yyyyyyy()}}}}}}}] == row7() : +List<B.Tree>}:
  {==}

def row7_bs() -> {[T.b0(), T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()] == T.bs() : +List<+List<B.Mask>>}:
  {==}

def row7_ok() -> M.Yes(B.row(row7(), T.foot(), T.lamps(), T.a7(), T.bs())):
  %row7_is() : M.Yes(B.row(_, T.foot(), T.lamps(), T.a7(), T.bs()))
  %row7_bs() : M.Yes(B.row([B.Cut{2n, B.Faces{Game.East{}}, r7_0x(), B.Cut{2n, B.Faces{Game.West{}}, r7_0yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_0yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_0yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_0yyyyx(), r7_0yyyyy()}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r7_1x(), B.Cut{2n, B.Faces{Game.West{}}, r7_1yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_1yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_1yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_1yyyyx(), r7_1yyyyy()}}}}}, r7_2(), B.Cut{2n, B.Faces{Game.East{}}, r7_3x(), B.Cut{2n, B.Faces{Game.West{}}, r7_3yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_3yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_3yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_3yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_3yyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r7_3yyyyyyxx(), r7_3yyyyyyxy()}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r7_3yyyyyyyxx(), B.Cut{2n, B.Links{}, r7_3yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r7_3yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r7_3yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.East{}}, r7_3yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r7_3yyyyyyyxyyyyyx(), r7_3yyyyyyyxyyyyyy()}}}}}}, r7_3yyyyyyyy()}}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r7_4x(), B.Cut{2n, B.Faces{Game.West{}}, r7_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_4yyyyyx(), B.Cut{3n, B.Dead{}, r7_4yyyyyyx(), r7_4yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r7_5x(), B.Cut{2n, B.Faces{Game.West{}}, r7_5yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_5yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_5yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_5yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_5yyyyyx(), B.Cut{3n, B.Dead{}, r7_5yyyyyyx(), r7_5yyyyyyy()}}}}}}}, r7_6(), r7_7(), r7_8(), r7_9(), r7_10(), B.Cut{2n, B.Faces{Game.East{}}, r7_11x(), B.Cut{2n, B.Faces{Game.West{}}, r7_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_11yyyyyx(), B.Cut{2n, B.Dead{}, r7_11yyyyyyx(), r7_11yyyyyyy()}}}}}}}], T.foot(), T.lamps(), T.a7(), _))
  C.row_ok(B.Cut{2n, B.Faces{Game.East{}}, r7_0x(), B.Cut{2n, B.Faces{Game.West{}}, r7_0yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_0yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_0yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_0yyyyx(), r7_0yyyyy()}}}}}, [B.Cut{2n, B.Faces{Game.East{}}, r7_1x(), B.Cut{2n, B.Faces{Game.West{}}, r7_1yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_1yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_1yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_1yyyyx(), r7_1yyyyy()}}}}}, r7_2(), B.Cut{2n, B.Faces{Game.East{}}, r7_3x(), B.Cut{2n, B.Faces{Game.West{}}, r7_3yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_3yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_3yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_3yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_3yyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r7_3yyyyyyxx(), r7_3yyyyyyxy()}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r7_3yyyyyyyxx(), B.Cut{2n, B.Links{}, r7_3yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r7_3yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r7_3yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.East{}}, r7_3yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r7_3yyyyyyyxyyyyyx(), r7_3yyyyyyyxyyyyyy()}}}}}}, r7_3yyyyyyyy()}}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r7_4x(), B.Cut{2n, B.Faces{Game.West{}}, r7_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_4yyyyyx(), B.Cut{3n, B.Dead{}, r7_4yyyyyyx(), r7_4yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r7_5x(), B.Cut{2n, B.Faces{Game.West{}}, r7_5yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_5yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_5yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_5yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_5yyyyyx(), B.Cut{3n, B.Dead{}, r7_5yyyyyyx(), r7_5yyyyyyy()}}}}}}}, r7_6(), r7_7(), r7_8(), r7_9(), r7_10(), B.Cut{2n, B.Faces{Game.East{}}, r7_11x(), B.Cut{2n, B.Faces{Game.West{}}, r7_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_11yyyyyx(), B.Cut{2n, B.Dead{}, r7_11yyyyyyx(), r7_11yyyyyyy()}}}}}}}], T.foot(), T.lamps(), T.a7(), T.b0(), [T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r7_0m(), r7_0e(), r7_0_ok(), C.row_ok(B.Cut{2n, B.Faces{Game.East{}}, r7_1x(), B.Cut{2n, B.Faces{Game.West{}}, r7_1yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_1yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_1yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_1yyyyx(), r7_1yyyyy()}}}}}, [r7_2(), B.Cut{2n, B.Faces{Game.East{}}, r7_3x(), B.Cut{2n, B.Faces{Game.West{}}, r7_3yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_3yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_3yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_3yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_3yyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r7_3yyyyyyxx(), r7_3yyyyyyxy()}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r7_3yyyyyyyxx(), B.Cut{2n, B.Links{}, r7_3yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r7_3yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r7_3yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.East{}}, r7_3yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r7_3yyyyyyyxyyyyyx(), r7_3yyyyyyyxyyyyyy()}}}}}}, r7_3yyyyyyyy()}}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r7_4x(), B.Cut{2n, B.Faces{Game.West{}}, r7_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_4yyyyyx(), B.Cut{3n, B.Dead{}, r7_4yyyyyyx(), r7_4yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r7_5x(), B.Cut{2n, B.Faces{Game.West{}}, r7_5yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_5yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_5yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_5yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_5yyyyyx(), B.Cut{3n, B.Dead{}, r7_5yyyyyyx(), r7_5yyyyyyy()}}}}}}}, r7_6(), r7_7(), r7_8(), r7_9(), r7_10(), B.Cut{2n, B.Faces{Game.East{}}, r7_11x(), B.Cut{2n, B.Faces{Game.West{}}, r7_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_11yyyyyx(), B.Cut{2n, B.Dead{}, r7_11yyyyyyx(), r7_11yyyyyyy()}}}}}}}], T.foot(), T.lamps(), T.a7(), T.b1(), [T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r7_1m(), r7_1e(), r7_1_ok(), C.row_ok(r7_2(), [B.Cut{2n, B.Faces{Game.East{}}, r7_3x(), B.Cut{2n, B.Faces{Game.West{}}, r7_3yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_3yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_3yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_3yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_3yyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r7_3yyyyyyxx(), r7_3yyyyyyxy()}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r7_3yyyyyyyxx(), B.Cut{2n, B.Links{}, r7_3yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r7_3yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r7_3yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.East{}}, r7_3yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r7_3yyyyyyyxyyyyyx(), r7_3yyyyyyyxyyyyyy()}}}}}}, r7_3yyyyyyyy()}}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r7_4x(), B.Cut{2n, B.Faces{Game.West{}}, r7_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_4yyyyyx(), B.Cut{3n, B.Dead{}, r7_4yyyyyyx(), r7_4yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r7_5x(), B.Cut{2n, B.Faces{Game.West{}}, r7_5yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_5yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_5yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_5yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_5yyyyyx(), B.Cut{3n, B.Dead{}, r7_5yyyyyyx(), r7_5yyyyyyy()}}}}}}}, r7_6(), r7_7(), r7_8(), r7_9(), r7_10(), B.Cut{2n, B.Faces{Game.East{}}, r7_11x(), B.Cut{2n, B.Faces{Game.West{}}, r7_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_11yyyyyx(), B.Cut{2n, B.Dead{}, r7_11yyyyyyx(), r7_11yyyyyyy()}}}}}}}], T.foot(), T.lamps(), T.a7(), T.b2(), [T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r7_2m(), r7_2e(), r7_2_ok(), C.row_ok(B.Cut{2n, B.Faces{Game.East{}}, r7_3x(), B.Cut{2n, B.Faces{Game.West{}}, r7_3yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_3yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_3yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_3yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_3yyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r7_3yyyyyyxx(), r7_3yyyyyyxy()}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r7_3yyyyyyyxx(), B.Cut{2n, B.Links{}, r7_3yyyyyyyxyx(), B.Cut{2n, B.Packs{}, r7_3yyyyyyyxyyx(), B.Cut{2n, B.Loads{}, r7_3yyyyyyyxyyyx(), B.Cut{2n, B.Points{Game.East{}}, r7_3yyyyyyyxyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r7_3yyyyyyyxyyyyyx(), r7_3yyyyyyyxyyyyyy()}}}}}}, r7_3yyyyyyyy()}}}}}}}}, [B.Cut{2n, B.Faces{Game.East{}}, r7_4x(), B.Cut{2n, B.Faces{Game.West{}}, r7_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_4yyyyyx(), B.Cut{3n, B.Dead{}, r7_4yyyyyyx(), r7_4yyyyyyy()}}}}}}}, B.Cut{2n, B.Faces{Game.East{}}, r7_5x(), B.Cut{2n, B.Faces{Game.West{}}, r7_5yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_5yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_5yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_5yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_5yyyyyx(), B.Cut{3n, B.Dead{}, r7_5yyyyyyx(), r7_5yyyyyyy()}}}}}}}, r7_6(), r7_7(), r7_8(), r7_9(), r7_10(), B.Cut{2n, B.Faces{Game.East{}}, r7_11x(), B.Cut{2n, B.Faces{Game.West{}}, r7_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_11yyyyyx(), B.Cut{2n, B.Dead{}, r7_11yyyyyyx(), r7_11yyyyyyy()}}}}}}}], T.foot(), T.lamps(), T.a7(), T.b3(), [T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r7_3m(), r7_3e(), r7_3_ok(), C.row_ok(B.Cut{2n, B.Faces{Game.East{}}, r7_4x(), B.Cut{2n, B.Faces{Game.West{}}, r7_4yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_4yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_4yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_4yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_4yyyyyx(), B.Cut{3n, B.Dead{}, r7_4yyyyyyx(), r7_4yyyyyyy()}}}}}}}, [B.Cut{2n, B.Faces{Game.East{}}, r7_5x(), B.Cut{2n, B.Faces{Game.West{}}, r7_5yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_5yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_5yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_5yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_5yyyyyx(), B.Cut{3n, B.Dead{}, r7_5yyyyyyx(), r7_5yyyyyyy()}}}}}}}, r7_6(), r7_7(), r7_8(), r7_9(), r7_10(), B.Cut{2n, B.Faces{Game.East{}}, r7_11x(), B.Cut{2n, B.Faces{Game.West{}}, r7_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_11yyyyyx(), B.Cut{2n, B.Dead{}, r7_11yyyyyyx(), r7_11yyyyyyy()}}}}}}}], T.foot(), T.lamps(), T.a7(), T.b4(), [T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r7_4m(), r7_4e(), r7_4_ok(), C.row_ok(B.Cut{2n, B.Faces{Game.East{}}, r7_5x(), B.Cut{2n, B.Faces{Game.West{}}, r7_5yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_5yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_5yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_5yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_5yyyyyx(), B.Cut{3n, B.Dead{}, r7_5yyyyyyx(), r7_5yyyyyyy()}}}}}}}, [r7_6(), r7_7(), r7_8(), r7_9(), r7_10(), B.Cut{2n, B.Faces{Game.East{}}, r7_11x(), B.Cut{2n, B.Faces{Game.West{}}, r7_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_11yyyyyx(), B.Cut{2n, B.Dead{}, r7_11yyyyyyx(), r7_11yyyyyyy()}}}}}}}], T.foot(), T.lamps(), T.a7(), T.b5(), [T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r7_5m(), r7_5e(), r7_5_ok(), C.row_ok(r7_6(), [r7_7(), r7_8(), r7_9(), r7_10(), B.Cut{2n, B.Faces{Game.East{}}, r7_11x(), B.Cut{2n, B.Faces{Game.West{}}, r7_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_11yyyyyx(), B.Cut{2n, B.Dead{}, r7_11yyyyyyx(), r7_11yyyyyyy()}}}}}}}], T.foot(), T.lamps(), T.a7(), T.b6(), [T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r7_6m(), r7_6e(), r7_6_ok(), C.row_ok(r7_7(), [r7_8(), r7_9(), r7_10(), B.Cut{2n, B.Faces{Game.East{}}, r7_11x(), B.Cut{2n, B.Faces{Game.West{}}, r7_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_11yyyyyx(), B.Cut{2n, B.Dead{}, r7_11yyyyyyx(), r7_11yyyyyyy()}}}}}}}], T.foot(), T.lamps(), T.a7(), T.b7(), [T.b8(), T.b9(), T.b10(), T.b11()], r7_7m(), r7_7e(), r7_7_ok(), C.row_ok(r7_8(), [r7_9(), r7_10(), B.Cut{2n, B.Faces{Game.East{}}, r7_11x(), B.Cut{2n, B.Faces{Game.West{}}, r7_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_11yyyyyx(), B.Cut{2n, B.Dead{}, r7_11yyyyyyx(), r7_11yyyyyyy()}}}}}}}], T.foot(), T.lamps(), T.a7(), T.b8(), [T.b9(), T.b10(), T.b11()], r7_8m(), r7_8e(), r7_8_ok(), C.row_ok(r7_9(), [r7_10(), B.Cut{2n, B.Faces{Game.East{}}, r7_11x(), B.Cut{2n, B.Faces{Game.West{}}, r7_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_11yyyyyx(), B.Cut{2n, B.Dead{}, r7_11yyyyyyx(), r7_11yyyyyyy()}}}}}}}], T.foot(), T.lamps(), T.a7(), T.b9(), [T.b10(), T.b11()], r7_9m(), r7_9e(), r7_9_ok(), C.row_ok(r7_10(), [B.Cut{2n, B.Faces{Game.East{}}, r7_11x(), B.Cut{2n, B.Faces{Game.West{}}, r7_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_11yyyyyx(), B.Cut{2n, B.Dead{}, r7_11yyyyyyx(), r7_11yyyyyyy()}}}}}}}], T.foot(), T.lamps(), T.a7(), T.b10(), [T.b11()], r7_10m(), r7_10e(), r7_10_ok(), C.row_ok(B.Cut{2n, B.Faces{Game.East{}}, r7_11x(), B.Cut{2n, B.Faces{Game.West{}}, r7_11yx(), B.Cut{2n, B.Faces{Game.South{}}, r7_11yyx(), B.Cut{3n, B.Faces{Game.East{}}, r7_11yyyx(), B.Cut{3n, B.Faces{Game.North{}}, r7_11yyyyx(), B.Cut{3n, B.Faces{Game.West{}}, r7_11yyyyyx(), B.Cut{2n, B.Dead{}, r7_11yyyyyyx(), r7_11yyyyyyy()}}}}}}}, [], T.foot(), T.lamps(), T.a7(), T.b11(), [], r7_11m(), r7_11e(), r7_11_ok(), {==}))))))))))))
