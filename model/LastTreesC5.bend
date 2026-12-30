import Base
import ./Game.bend as Game
import ./LastBoard.bend as B
import ./LastCheck.bend as C
import ./Machine.bend as M
import ./LastTreesC.bend as T

# The trees for one drawing of four smelters: a pair of boxes each.
# Printed by explore/columns/emit.py; the kernel checks it.

def r10_0m() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{4n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_0e() -> {r10_0m() == B.meld(T.a10(), T.b0()) : +List<B.Mask>}:
  {==}

def r10_0xm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{4n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_0xe() -> {r10_0xm() == B.cut(r10_0m(), 3n, B.To{5n}, True{}) : +List<B.Mask>}:
  {==}

def r10_0x() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 1n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}, B.Full{}}

def r10_0x_ok() -> M.Yes(B.check(r10_0x(), T.foot(), r10_0xm(), Nil{})):
  {==}

def r10_0ym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{4n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_0ye() -> {r10_0ym() == B.cut(r10_0m(), 3n, B.To{5n}, False{}) : +List<B.Mask>}:
  {==}

def r10_0yxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{4n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_0yxe() -> {r10_0yxm() == B.cut(r10_0ym(), 2n, B.Links{}, True{}) : +List<B.Mask>}:
  {==}

def r10_0yx() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, B.Cut{0n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{0n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{0n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{0n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{0n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Cut{0n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{0n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{0n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{0n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Cut{0n, B.Links{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Sand{}, 0n}}}}}}}, B.Full{}}

def r10_0yx_ok() -> M.Yes(B.check(r10_0yx(), T.foot(), r10_0yxm(), Nil{})):
  {==}

def r10_0yym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{4n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_0yye() -> {r10_0yym() == B.cut(r10_0ym(), 2n, B.Links{}, False{}) : +List<B.Mask>}:
  {==}

def r10_0yy() -> B.Tree:
  B.Cut{0n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{0n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{0n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{0n, B.Unls{}, B.Starve{B.Coal{}, 3n}, B.Cut{0n, B.Links{}, B.Cut{0n, B.To{2n}, B.Starve{B.Coal{}, 3n}, B.Cut{1n, B.Sorts{}, B.Starve{B.Coal{}, 3n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 3n}, B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, B.Cut{1n, B.Hubs{}, B.Leak{B.Sand{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{1n, B.Overs{}, B.Leak{B.Sand{}, [B.At{1n, Game.South{}, 1n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Leak{B.Sand{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}}}, B.Cut{1n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{1n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{1n, B.Ends{}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Cut{3n, B.Aims{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Aims{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Aims{Game.West{}}, B.Starve{B.Sil{}, 1n}, B.Starve{B.Coal{}, 0n}}}}, B.Starve{B.Coal{}, 0n}}}}}}}}, B.Full{}}}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}}, B.Starve{B.Sand{}, 0n}}}}}}}}, B.Starve{B.Coal{}, 3n}}}}}}

def r10_0yy_ok() -> M.Yes(B.check(r10_0yy(), T.foot(), r10_0yym(), Nil{})):
  {==}

def r10_0y_ok() -> M.Yes(B.check(B.Cut{2n, B.Links{}, r10_0yx(), r10_0yy()}, T.foot(), r10_0ym(), Nil{})):
  C.cut_ok(2n, B.Links{}, r10_0yx(), r10_0yy(), T.foot(), r10_0ym(), Nil{}, r10_0yxm(), r10_0yym(), r10_0yxe(), r10_0yye(), r10_0yx_ok(), r10_0yy_ok())

def r10_0_ok() -> M.Yes(B.check(B.Cut{3n, B.To{5n}, r10_0x(), B.Cut{2n, B.Links{}, r10_0yx(), r10_0yy()}}, T.foot(), r10_0m(), Nil{})):
  C.cut_ok(3n, B.To{5n}, r10_0x(), B.Cut{2n, B.Links{}, r10_0yx(), r10_0yy()}, T.foot(), r10_0m(), Nil{}, r10_0xm(), r10_0ym(), r10_0xe(), r10_0ye(), r10_0x_ok(), r10_0y_ok())

def r10_1m() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1e() -> {r10_1m() == B.meld(T.a10(), T.b1()) : +List<B.Mask>}:
  {==}

def r10_1xm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1xe() -> {r10_1xm() == B.cut(r10_1m(), 3n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r10_1xxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1xxe() -> {r10_1xxm() == B.cut(r10_1xm(), 0n, B.To{4n}, True{}) : +List<B.Mask>}:
  {==}

def r10_1xx() -> B.Tree:
  B.Starve{B.Sil{}, 0n}

def r10_1xx_ok() -> M.Yes(B.check(r10_1xx(), T.foot(), r10_1xxm(), Nil{})):
  {==}

def r10_1xym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1xye() -> {r10_1xym() == B.cut(r10_1xm(), 0n, B.To{4n}, False{}) : +List<B.Mask>}:
  {==}

def r10_1xyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Belt{Game.West{}}, B.Arm{Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1xyxe() -> {r10_1xyxm() == B.cut(r10_1xym(), 1n, B.Belts{}, True{}) : +List<B.Mask>}:
  {==}

def r10_1xyx() -> B.Tree:
  B.Starve{B.Sil{}, 3n}

def r10_1xyx_ok() -> M.Yes(B.check(r10_1xyx(), T.foot(), r10_1xyxm(), Nil{})):
  {==}

def r10_1xyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1xyye() -> {r10_1xyym() == B.cut(r10_1xym(), 1n, B.Belts{}, False{}) : +List<B.Mask>}:
  {==}

def r10_1xyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1xyyxe() -> {r10_1xyyxm() == B.cut(r10_1xyym(), 1n, B.Passes{B.Sil{}}, True{}) : +List<B.Mask>}:
  {==}

def r10_1xyyx() -> B.Tree:
  B.Starve{B.Sil{}, 3n}

def r10_1xyyx_ok() -> M.Yes(B.check(r10_1xyyx(), T.foot(), r10_1xyyxm(), Nil{})):
  {==}

def r10_1xyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1xyyye() -> {r10_1xyyym() == B.cut(r10_1xyym(), 1n, B.Passes{B.Sil{}}, False{}) : +List<B.Mask>}:
  {==}

def r10_1xyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1xyyyxe() -> {r10_1xyyyxm() == B.cut(r10_1xyyym(), 2n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r10_1xyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r10_1xyyyx_ok() -> M.Yes(B.check(r10_1xyyyx(), T.foot(), r10_1xyyyxm(), Nil{})):
  {==}

def r10_1xyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1xyyyye() -> {r10_1xyyyym() == B.cut(r10_1xyyym(), 2n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r10_1xyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1xyyyyxe() -> {r10_1xyyyyxm() == B.cut(r10_1xyyyym(), 2n, B.Crosses{}, True{}) : +List<B.Mask>}:
  {==}

def r10_1xyyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r10_1xyyyyx_ok() -> M.Yes(B.check(r10_1xyyyyx(), T.foot(), r10_1xyyyyxm(), Nil{})):
  {==}

def r10_1xyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1xyyyyye() -> {r10_1xyyyyym() == B.cut(r10_1xyyyym(), 2n, B.Crosses{}, False{}) : +List<B.Mask>}:
  {==}

def r10_1xyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1xyyyyyxe() -> {r10_1xyyyyyxm() == B.cut(r10_1xyyyyym(), 2n, B.Links{}, True{}) : +List<B.Mask>}:
  {==}

def r10_1xyyyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r10_1xyyyyyx_ok() -> M.Yes(B.check(r10_1xyyyyyx(), T.foot(), r10_1xyyyyyxm(), Nil{})):
  {==}

def r10_1xyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1xyyyyyye() -> {r10_1xyyyyyym() == B.cut(r10_1xyyyyym(), 2n, B.Links{}, False{}) : +List<B.Mask>}:
  {==}

def r10_1xyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Belt{Game.North{}}, B.Arm{Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1xyyyyyyxe() -> {r10_1xyyyyyyxm() == B.cut(r10_1xyyyyyym(), 2n, B.Points{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r10_1xyyyyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r10_1xyyyyyyx_ok() -> M.Yes(B.check(r10_1xyyyyyyx(), T.foot(), r10_1xyyyyyyxm(), Nil{})):
  {==}

def r10_1xyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1xyyyyyyye() -> {r10_1xyyyyyyym() == B.cut(r10_1xyyyyyym(), 2n, B.Points{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r10_1xyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Belt{Game.West{}}, B.Arm{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1xyyyyyyyxe() -> {r10_1xyyyyyyyxm() == B.cut(r10_1xyyyyyyym(), 2n, B.Points{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r10_1xyyyyyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r10_1xyyyyyyyx_ok() -> M.Yes(B.check(r10_1xyyyyyyyx(), T.foot(), r10_1xyyyyyyyxm(), Nil{})):
  {==}

def r10_1xyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1xyyyyyyyye() -> {r10_1xyyyyyyyym() == B.cut(r10_1xyyyyyyym(), 2n, B.Points{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r10_1xyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Belt{Game.South{}}, B.Arm{Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1xyyyyyyyyxe() -> {r10_1xyyyyyyyyxm() == B.cut(r10_1xyyyyyyyym(), 2n, B.Points{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r10_1xyyyyyyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r10_1xyyyyyyyyx_ok() -> M.Yes(B.check(r10_1xyyyyyyyyx(), T.foot(), r10_1xyyyyyyyyxm(), Nil{})):
  {==}

def r10_1xyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1xyyyyyyyyye() -> {r10_1xyyyyyyyyym() == B.cut(r10_1xyyyyyyyym(), 2n, B.Points{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r10_1xyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{True{}, False{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{True{}, False{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1xyyyyyyyyyxe() -> {r10_1xyyyyyyyyyxm() == B.cut(r10_1xyyyyyyyyym(), 2n, B.Passes{B.Coal{}}, True{}) : +List<B.Mask>}:
  {==}

def r10_1xyyyyyyyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r10_1xyyyyyyyyyx_ok() -> M.Yes(B.check(r10_1xyyyyyyyyyx(), T.foot(), r10_1xyyyyyyyyyxm(), Nil{})):
  {==}

def r10_1xyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1xyyyyyyyyyye() -> {r10_1xyyyyyyyyyym() == B.cut(r10_1xyyyyyyyyym(), 2n, B.Passes{B.Coal{}}, False{}) : +List<B.Mask>}:
  {==}

def r10_1xyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, True{}, False{}}, B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1xyyyyyyyyyyxe() -> {r10_1xyyyyyyyyyyxm() == B.cut(r10_1xyyyyyyyyyym(), 2n, B.Passes{B.Sand{}}, True{}) : +List<B.Mask>}:
  {==}

def r10_1xyyyyyyyyyyx() -> B.Tree:
  B.Starve{B.Sand{}, 2n}

def r10_1xyyyyyyyyyyx_ok() -> M.Yes(B.check(r10_1xyyyyyyyyyyx(), T.foot(), r10_1xyyyyyyyyyyxm(), Nil{})):
  {==}

def r10_1xyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1xyyyyyyyyyyye() -> {r10_1xyyyyyyyyyyym() == B.cut(r10_1xyyyyyyyyyym(), 2n, B.Passes{B.Sand{}}, False{}) : +List<B.Mask>}:
  {==}

def r10_1xyyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1xyyyyyyyyyyyxe() -> {r10_1xyyyyyyyyyyyxm() == B.cut(r10_1xyyyyyyyyyyym(), 5n, B.To{1n}, True{}) : +List<B.Mask>}:
  {==}

def r10_1xyyyyyyyyyyyxxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1xyyyyyyyyyyyxxe() -> {r10_1xyyyyyyyyyyyxxm() == B.cut(r10_1xyyyyyyyyyyyxm(), 0n, B.Hubs{}, True{}) : +List<B.Mask>}:
  {==}

def r10_1xyyyyyyyyyyyxx() -> B.Tree:
  B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}

def r10_1xyyyyyyyyyyyxx_ok() -> M.Yes(B.check(r10_1xyyyyyyyyyyyxx(), T.foot(), r10_1xyyyyyyyyyyyxxm(), Nil{})):
  {==}

def r10_1xyyyyyyyyyyyxym() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1xyyyyyyyyyyyxye() -> {r10_1xyyyyyyyyyyyxym() == B.cut(r10_1xyyyyyyyyyyyxm(), 0n, B.Hubs{}, False{}) : +List<B.Mask>}:
  {==}

def r10_1xyyyyyyyyyyyxyxm() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1xyyyyyyyyyyyxyxe() -> {r10_1xyyyyyyyyyyyxyxm() == B.cut(r10_1xyyyyyyyyyyyxym(), 0n, B.Overs{}, True{}) : +List<B.Mask>}:
  {==}

def r10_1xyyyyyyyyyyyxyx() -> B.Tree:
  B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{0n, Game.South{}, 1n}]}

def r10_1xyyyyyyyyyyyxyx_ok() -> M.Yes(B.check(r10_1xyyyyyyyyyyyxyx(), T.foot(), r10_1xyyyyyyyyyyyxyxm(), Nil{})):
  {==}

def r10_1xyyyyyyyyyyyxyym() -> +List<B.Mask>:
  [B.Mask{[B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1xyyyyyyyyyyyxyye() -> {r10_1xyyyyyyyyyyyxyym() == B.cut(r10_1xyyyyyyyyyyyxym(), 0n, B.Overs{}, False{}) : +List<B.Mask>}:
  {==}

def r10_1xyyyyyyyyyyyxyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Belt{Game.South{}}, B.Arm{Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1xyyyyyyyyyyyxyyxe() -> {r10_1xyyyyyyyyyyyxyyxm() == B.cut(r10_1xyyyyyyyyyyyxyym(), 0n, B.Belts{}, True{}) : +List<B.Mask>}:
  {==}

def r10_1xyyyyyyyyyyyxyyx() -> B.Tree:
  B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}

def r10_1xyyyyyyyyyyyxyyx_ok() -> M.Yes(B.check(r10_1xyyyyyyyyyyyxyyx(), T.foot(), r10_1xyyyyyyyyyyyxyyxm(), Nil{})):
  {==}

def r10_1xyyyyyyyyyyyxyyym() -> +List<B.Mask>:
  [B.Mask{[B.Tray{}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1xyyyyyyyyyyyxyyye() -> {r10_1xyyyyyyyyyyyxyyym() == B.cut(r10_1xyyyyyyyyyyyxyym(), 0n, B.Belts{}, False{}) : +List<B.Mask>}:
  {==}

def r10_1xyyyyyyyyyyyxyyy() -> B.Tree:
  B.Cut{0n, B.Trays{}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Cut{0n, B.Passes{B.Coal{}}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{0n, Game.South{}, 1n}]}, B.Cut{0n, B.Passes{B.Sand{}}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{0n, Game.South{}, 1n}]}, B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, B.Cut{0n, B.Links{}, B.Starve{B.Sil{}, 0n}, B.Cut{1n, B.Hubs{}, B.Starve{B.Sil{}, 2n}, B.Cut{1n, B.Overs{}, B.Starve{B.Sil{}, 2n}, B.Cut{1n, B.Gates{}, B.Starve{B.Sil{}, 2n}, B.Cut{1n, B.Ends{}, B.Starve{B.Sil{}, 2n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}, B.Cut{2n, B.Hubs{}, B.Starve{B.Sand{}, 2n}, B.Cut{2n, B.Overs{}, B.Starve{B.Sand{}, 2n}, B.Cut{2n, B.Gates{}, B.Starve{B.Sand{}, 2n}, B.Cut{2n, B.Belts{}, B.Starve{B.Sand{}, 2n}, B.Cut{2n, B.Trays{}, B.Starve{B.Sand{}, 2n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Cut{1n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{1n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{1n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{1n, B.Ends{}, B.Cut{0n, B.Gates{}, B.Starve{B.Sil{}, 3n}, B.Cut{0n, B.Unls{}, B.Starve{B.Sil{}, 3n}, B.Cut{2n, B.Unls{}, B.Cut{2n, B.Lets{B.Coal{}}, B.Cut{2n, B.Lets{B.Sand{}}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}]}}}, B.Starve{B.Sil{}, 1n}}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Sil{}, 1n}}}}, B.Starve{B.Sand{}, 0n}}}}}, B.Cut{1n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Ends{}, B.Cut{0n, B.Gates{}, B.Starve{B.Sil{}, 3n}, B.Cut{0n, B.Unls{}, B.Starve{B.Sil{}, 3n}, B.Cut{2n, B.Unls{}, B.Cut{2n, B.Lets{B.Coal{}}, B.Cut{2n, B.Lets{B.Sand{}}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}]}}}, B.Starve{B.Sil{}, 1n}}, B.Starve{B.Coal{}, 2n}}, B.Starve{B.Sil{}, 1n}}}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}

def r10_1xyyyyyyyyyyyxyyy_ok() -> M.Yes(B.check(r10_1xyyyyyyyyyyyxyyy(), T.foot(), r10_1xyyyyyyyyyyyxyyym(), Nil{})):
  {==}

def r10_1xyyyyyyyyyyyxyy_ok() -> M.Yes(B.check(B.Cut{0n, B.Belts{}, r10_1xyyyyyyyyyyyxyyx(), r10_1xyyyyyyyyyyyxyyy()}, T.foot(), r10_1xyyyyyyyyyyyxyym(), Nil{})):
  C.cut_ok(0n, B.Belts{}, r10_1xyyyyyyyyyyyxyyx(), r10_1xyyyyyyyyyyyxyyy(), T.foot(), r10_1xyyyyyyyyyyyxyym(), Nil{}, r10_1xyyyyyyyyyyyxyyxm(), r10_1xyyyyyyyyyyyxyyym(), r10_1xyyyyyyyyyyyxyyxe(), r10_1xyyyyyyyyyyyxyyye(), r10_1xyyyyyyyyyyyxyyx_ok(), r10_1xyyyyyyyyyyyxyyy_ok())

def r10_1xyyyyyyyyyyyxy_ok() -> M.Yes(B.check(B.Cut{0n, B.Overs{}, r10_1xyyyyyyyyyyyxyx(), B.Cut{0n, B.Belts{}, r10_1xyyyyyyyyyyyxyyx(), r10_1xyyyyyyyyyyyxyyy()}}, T.foot(), r10_1xyyyyyyyyyyyxym(), Nil{})):
  C.cut_ok(0n, B.Overs{}, r10_1xyyyyyyyyyyyxyx(), B.Cut{0n, B.Belts{}, r10_1xyyyyyyyyyyyxyyx(), r10_1xyyyyyyyyyyyxyyy()}, T.foot(), r10_1xyyyyyyyyyyyxym(), Nil{}, r10_1xyyyyyyyyyyyxyxm(), r10_1xyyyyyyyyyyyxyym(), r10_1xyyyyyyyyyyyxyxe(), r10_1xyyyyyyyyyyyxyye(), r10_1xyyyyyyyyyyyxyx_ok(), r10_1xyyyyyyyyyyyxyy_ok())

def r10_1xyyyyyyyyyyyx_ok() -> M.Yes(B.check(B.Cut{0n, B.Hubs{}, r10_1xyyyyyyyyyyyxx(), B.Cut{0n, B.Overs{}, r10_1xyyyyyyyyyyyxyx(), B.Cut{0n, B.Belts{}, r10_1xyyyyyyyyyyyxyyx(), r10_1xyyyyyyyyyyyxyyy()}}}, T.foot(), r10_1xyyyyyyyyyyyxm(), Nil{})):
  C.cut_ok(0n, B.Hubs{}, r10_1xyyyyyyyyyyyxx(), B.Cut{0n, B.Overs{}, r10_1xyyyyyyyyyyyxyx(), B.Cut{0n, B.Belts{}, r10_1xyyyyyyyyyyyxyyx(), r10_1xyyyyyyyyyyyxyyy()}}, T.foot(), r10_1xyyyyyyyyyyyxm(), Nil{}, r10_1xyyyyyyyyyyyxxm(), r10_1xyyyyyyyyyyyxym(), r10_1xyyyyyyyyyyyxxe(), r10_1xyyyyyyyyyyyxye(), r10_1xyyyyyyyyyyyxx_ok(), r10_1xyyyyyyyyyyyxy_ok())

def r10_1xyyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1xyyyyyyyyyyyye() -> {r10_1xyyyyyyyyyyyym() == B.cut(r10_1xyyyyyyyyyyym(), 5n, B.To{1n}, False{}) : +List<B.Mask>}:
  {==}

def r10_1xyyyyyyyyyyyy() -> B.Tree:
  B.Starve{B.Sil{}, 3n}

def r10_1xyyyyyyyyyyyy_ok() -> M.Yes(B.check(r10_1xyyyyyyyyyyyy(), T.foot(), r10_1xyyyyyyyyyyyym(), Nil{})):
  {==}

def r10_1xyyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{5n, B.To{1n}, B.Cut{0n, B.Hubs{}, r10_1xyyyyyyyyyyyxx(), B.Cut{0n, B.Overs{}, r10_1xyyyyyyyyyyyxyx(), B.Cut{0n, B.Belts{}, r10_1xyyyyyyyyyyyxyyx(), r10_1xyyyyyyyyyyyxyyy()}}}, r10_1xyyyyyyyyyyyy()}, T.foot(), r10_1xyyyyyyyyyyym(), Nil{})):
  C.cut_ok(5n, B.To{1n}, B.Cut{0n, B.Hubs{}, r10_1xyyyyyyyyyyyxx(), B.Cut{0n, B.Overs{}, r10_1xyyyyyyyyyyyxyx(), B.Cut{0n, B.Belts{}, r10_1xyyyyyyyyyyyxyyx(), r10_1xyyyyyyyyyyyxyyy()}}}, r10_1xyyyyyyyyyyyy(), T.foot(), r10_1xyyyyyyyyyyym(), Nil{}, r10_1xyyyyyyyyyyyxm(), r10_1xyyyyyyyyyyyym(), r10_1xyyyyyyyyyyyxe(), r10_1xyyyyyyyyyyyye(), r10_1xyyyyyyyyyyyx_ok(), r10_1xyyyyyyyyyyyy_ok())

def r10_1xyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Passes{B.Sand{}}, r10_1xyyyyyyyyyyx(), B.Cut{5n, B.To{1n}, B.Cut{0n, B.Hubs{}, r10_1xyyyyyyyyyyyxx(), B.Cut{0n, B.Overs{}, r10_1xyyyyyyyyyyyxyx(), B.Cut{0n, B.Belts{}, r10_1xyyyyyyyyyyyxyyx(), r10_1xyyyyyyyyyyyxyyy()}}}, r10_1xyyyyyyyyyyyy()}}, T.foot(), r10_1xyyyyyyyyyym(), Nil{})):
  C.cut_ok(2n, B.Passes{B.Sand{}}, r10_1xyyyyyyyyyyx(), B.Cut{5n, B.To{1n}, B.Cut{0n, B.Hubs{}, r10_1xyyyyyyyyyyyxx(), B.Cut{0n, B.Overs{}, r10_1xyyyyyyyyyyyxyx(), B.Cut{0n, B.Belts{}, r10_1xyyyyyyyyyyyxyyx(), r10_1xyyyyyyyyyyyxyyy()}}}, r10_1xyyyyyyyyyyyy()}, T.foot(), r10_1xyyyyyyyyyym(), Nil{}, r10_1xyyyyyyyyyyxm(), r10_1xyyyyyyyyyyym(), r10_1xyyyyyyyyyyxe(), r10_1xyyyyyyyyyyye(), r10_1xyyyyyyyyyyx_ok(), r10_1xyyyyyyyyyyy_ok())

def r10_1xyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Passes{B.Coal{}}, r10_1xyyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r10_1xyyyyyyyyyyx(), B.Cut{5n, B.To{1n}, B.Cut{0n, B.Hubs{}, r10_1xyyyyyyyyyyyxx(), B.Cut{0n, B.Overs{}, r10_1xyyyyyyyyyyyxyx(), B.Cut{0n, B.Belts{}, r10_1xyyyyyyyyyyyxyyx(), r10_1xyyyyyyyyyyyxyyy()}}}, r10_1xyyyyyyyyyyyy()}}}, T.foot(), r10_1xyyyyyyyyym(), Nil{})):
  C.cut_ok(2n, B.Passes{B.Coal{}}, r10_1xyyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r10_1xyyyyyyyyyyx(), B.Cut{5n, B.To{1n}, B.Cut{0n, B.Hubs{}, r10_1xyyyyyyyyyyyxx(), B.Cut{0n, B.Overs{}, r10_1xyyyyyyyyyyyxyx(), B.Cut{0n, B.Belts{}, r10_1xyyyyyyyyyyyxyyx(), r10_1xyyyyyyyyyyyxyyy()}}}, r10_1xyyyyyyyyyyyy()}}, T.foot(), r10_1xyyyyyyyyym(), Nil{}, r10_1xyyyyyyyyyxm(), r10_1xyyyyyyyyyym(), r10_1xyyyyyyyyyxe(), r10_1xyyyyyyyyyye(), r10_1xyyyyyyyyyx_ok(), r10_1xyyyyyyyyyy_ok())

def r10_1xyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Points{Game.South{}}, r10_1xyyyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r10_1xyyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r10_1xyyyyyyyyyyx(), B.Cut{5n, B.To{1n}, B.Cut{0n, B.Hubs{}, r10_1xyyyyyyyyyyyxx(), B.Cut{0n, B.Overs{}, r10_1xyyyyyyyyyyyxyx(), B.Cut{0n, B.Belts{}, r10_1xyyyyyyyyyyyxyyx(), r10_1xyyyyyyyyyyyxyyy()}}}, r10_1xyyyyyyyyyyyy()}}}}, T.foot(), r10_1xyyyyyyyym(), Nil{})):
  C.cut_ok(2n, B.Points{Game.South{}}, r10_1xyyyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r10_1xyyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r10_1xyyyyyyyyyyx(), B.Cut{5n, B.To{1n}, B.Cut{0n, B.Hubs{}, r10_1xyyyyyyyyyyyxx(), B.Cut{0n, B.Overs{}, r10_1xyyyyyyyyyyyxyx(), B.Cut{0n, B.Belts{}, r10_1xyyyyyyyyyyyxyyx(), r10_1xyyyyyyyyyyyxyyy()}}}, r10_1xyyyyyyyyyyyy()}}}, T.foot(), r10_1xyyyyyyyym(), Nil{}, r10_1xyyyyyyyyxm(), r10_1xyyyyyyyyym(), r10_1xyyyyyyyyxe(), r10_1xyyyyyyyyye(), r10_1xyyyyyyyyx_ok(), r10_1xyyyyyyyyy_ok())

def r10_1xyyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Points{Game.West{}}, r10_1xyyyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r10_1xyyyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r10_1xyyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r10_1xyyyyyyyyyyx(), B.Cut{5n, B.To{1n}, B.Cut{0n, B.Hubs{}, r10_1xyyyyyyyyyyyxx(), B.Cut{0n, B.Overs{}, r10_1xyyyyyyyyyyyxyx(), B.Cut{0n, B.Belts{}, r10_1xyyyyyyyyyyyxyyx(), r10_1xyyyyyyyyyyyxyyy()}}}, r10_1xyyyyyyyyyyyy()}}}}}, T.foot(), r10_1xyyyyyyym(), Nil{})):
  C.cut_ok(2n, B.Points{Game.West{}}, r10_1xyyyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r10_1xyyyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r10_1xyyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r10_1xyyyyyyyyyyx(), B.Cut{5n, B.To{1n}, B.Cut{0n, B.Hubs{}, r10_1xyyyyyyyyyyyxx(), B.Cut{0n, B.Overs{}, r10_1xyyyyyyyyyyyxyx(), B.Cut{0n, B.Belts{}, r10_1xyyyyyyyyyyyxyyx(), r10_1xyyyyyyyyyyyxyyy()}}}, r10_1xyyyyyyyyyyyy()}}}}, T.foot(), r10_1xyyyyyyym(), Nil{}, r10_1xyyyyyyyxm(), r10_1xyyyyyyyym(), r10_1xyyyyyyyxe(), r10_1xyyyyyyyye(), r10_1xyyyyyyyx_ok(), r10_1xyyyyyyyy_ok())

def r10_1xyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Points{Game.North{}}, r10_1xyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r10_1xyyyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r10_1xyyyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r10_1xyyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r10_1xyyyyyyyyyyx(), B.Cut{5n, B.To{1n}, B.Cut{0n, B.Hubs{}, r10_1xyyyyyyyyyyyxx(), B.Cut{0n, B.Overs{}, r10_1xyyyyyyyyyyyxyx(), B.Cut{0n, B.Belts{}, r10_1xyyyyyyyyyyyxyyx(), r10_1xyyyyyyyyyyyxyyy()}}}, r10_1xyyyyyyyyyyyy()}}}}}}, T.foot(), r10_1xyyyyyym(), Nil{})):
  C.cut_ok(2n, B.Points{Game.North{}}, r10_1xyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r10_1xyyyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r10_1xyyyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r10_1xyyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r10_1xyyyyyyyyyyx(), B.Cut{5n, B.To{1n}, B.Cut{0n, B.Hubs{}, r10_1xyyyyyyyyyyyxx(), B.Cut{0n, B.Overs{}, r10_1xyyyyyyyyyyyxyx(), B.Cut{0n, B.Belts{}, r10_1xyyyyyyyyyyyxyyx(), r10_1xyyyyyyyyyyyxyyy()}}}, r10_1xyyyyyyyyyyyy()}}}}}, T.foot(), r10_1xyyyyyym(), Nil{}, r10_1xyyyyyyxm(), r10_1xyyyyyyym(), r10_1xyyyyyyxe(), r10_1xyyyyyyye(), r10_1xyyyyyyx_ok(), r10_1xyyyyyyy_ok())

def r10_1xyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Links{}, r10_1xyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r10_1xyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r10_1xyyyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r10_1xyyyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r10_1xyyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r10_1xyyyyyyyyyyx(), B.Cut{5n, B.To{1n}, B.Cut{0n, B.Hubs{}, r10_1xyyyyyyyyyyyxx(), B.Cut{0n, B.Overs{}, r10_1xyyyyyyyyyyyxyx(), B.Cut{0n, B.Belts{}, r10_1xyyyyyyyyyyyxyyx(), r10_1xyyyyyyyyyyyxyyy()}}}, r10_1xyyyyyyyyyyyy()}}}}}}}, T.foot(), r10_1xyyyyym(), Nil{})):
  C.cut_ok(2n, B.Links{}, r10_1xyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r10_1xyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r10_1xyyyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r10_1xyyyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r10_1xyyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r10_1xyyyyyyyyyyx(), B.Cut{5n, B.To{1n}, B.Cut{0n, B.Hubs{}, r10_1xyyyyyyyyyyyxx(), B.Cut{0n, B.Overs{}, r10_1xyyyyyyyyyyyxyx(), B.Cut{0n, B.Belts{}, r10_1xyyyyyyyyyyyxyyx(), r10_1xyyyyyyyyyyyxyyy()}}}, r10_1xyyyyyyyyyyyy()}}}}}}, T.foot(), r10_1xyyyyym(), Nil{}, r10_1xyyyyyxm(), r10_1xyyyyyym(), r10_1xyyyyyxe(), r10_1xyyyyyye(), r10_1xyyyyyx_ok(), r10_1xyyyyyy_ok())

def r10_1xyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Crosses{}, r10_1xyyyyx(), B.Cut{2n, B.Links{}, r10_1xyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r10_1xyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r10_1xyyyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r10_1xyyyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r10_1xyyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r10_1xyyyyyyyyyyx(), B.Cut{5n, B.To{1n}, B.Cut{0n, B.Hubs{}, r10_1xyyyyyyyyyyyxx(), B.Cut{0n, B.Overs{}, r10_1xyyyyyyyyyyyxyx(), B.Cut{0n, B.Belts{}, r10_1xyyyyyyyyyyyxyyx(), r10_1xyyyyyyyyyyyxyyy()}}}, r10_1xyyyyyyyyyyyy()}}}}}}}}, T.foot(), r10_1xyyyym(), Nil{})):
  C.cut_ok(2n, B.Crosses{}, r10_1xyyyyx(), B.Cut{2n, B.Links{}, r10_1xyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r10_1xyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r10_1xyyyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r10_1xyyyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r10_1xyyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r10_1xyyyyyyyyyyx(), B.Cut{5n, B.To{1n}, B.Cut{0n, B.Hubs{}, r10_1xyyyyyyyyyyyxx(), B.Cut{0n, B.Overs{}, r10_1xyyyyyyyyyyyxyx(), B.Cut{0n, B.Belts{}, r10_1xyyyyyyyyyyyxyyx(), r10_1xyyyyyyyyyyyxyyy()}}}, r10_1xyyyyyyyyyyyy()}}}}}}}, T.foot(), r10_1xyyyym(), Nil{}, r10_1xyyyyxm(), r10_1xyyyyym(), r10_1xyyyyxe(), r10_1xyyyyye(), r10_1xyyyyx_ok(), r10_1xyyyyy_ok())

def r10_1xyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Dead{}, r10_1xyyyx(), B.Cut{2n, B.Crosses{}, r10_1xyyyyx(), B.Cut{2n, B.Links{}, r10_1xyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r10_1xyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r10_1xyyyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r10_1xyyyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r10_1xyyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r10_1xyyyyyyyyyyx(), B.Cut{5n, B.To{1n}, B.Cut{0n, B.Hubs{}, r10_1xyyyyyyyyyyyxx(), B.Cut{0n, B.Overs{}, r10_1xyyyyyyyyyyyxyx(), B.Cut{0n, B.Belts{}, r10_1xyyyyyyyyyyyxyyx(), r10_1xyyyyyyyyyyyxyyy()}}}, r10_1xyyyyyyyyyyyy()}}}}}}}}}, T.foot(), r10_1xyyym(), Nil{})):
  C.cut_ok(2n, B.Dead{}, r10_1xyyyx(), B.Cut{2n, B.Crosses{}, r10_1xyyyyx(), B.Cut{2n, B.Links{}, r10_1xyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r10_1xyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r10_1xyyyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r10_1xyyyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r10_1xyyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r10_1xyyyyyyyyyyx(), B.Cut{5n, B.To{1n}, B.Cut{0n, B.Hubs{}, r10_1xyyyyyyyyyyyxx(), B.Cut{0n, B.Overs{}, r10_1xyyyyyyyyyyyxyx(), B.Cut{0n, B.Belts{}, r10_1xyyyyyyyyyyyxyyx(), r10_1xyyyyyyyyyyyxyyy()}}}, r10_1xyyyyyyyyyyyy()}}}}}}}}, T.foot(), r10_1xyyym(), Nil{}, r10_1xyyyxm(), r10_1xyyyym(), r10_1xyyyxe(), r10_1xyyyye(), r10_1xyyyx_ok(), r10_1xyyyy_ok())

def r10_1xyy_ok() -> M.Yes(B.check(B.Cut{1n, B.Passes{B.Sil{}}, r10_1xyyx(), B.Cut{2n, B.Dead{}, r10_1xyyyx(), B.Cut{2n, B.Crosses{}, r10_1xyyyyx(), B.Cut{2n, B.Links{}, r10_1xyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r10_1xyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r10_1xyyyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r10_1xyyyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r10_1xyyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r10_1xyyyyyyyyyyx(), B.Cut{5n, B.To{1n}, B.Cut{0n, B.Hubs{}, r10_1xyyyyyyyyyyyxx(), B.Cut{0n, B.Overs{}, r10_1xyyyyyyyyyyyxyx(), B.Cut{0n, B.Belts{}, r10_1xyyyyyyyyyyyxyyx(), r10_1xyyyyyyyyyyyxyyy()}}}, r10_1xyyyyyyyyyyyy()}}}}}}}}}}, T.foot(), r10_1xyym(), Nil{})):
  C.cut_ok(1n, B.Passes{B.Sil{}}, r10_1xyyx(), B.Cut{2n, B.Dead{}, r10_1xyyyx(), B.Cut{2n, B.Crosses{}, r10_1xyyyyx(), B.Cut{2n, B.Links{}, r10_1xyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r10_1xyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r10_1xyyyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r10_1xyyyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r10_1xyyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r10_1xyyyyyyyyyyx(), B.Cut{5n, B.To{1n}, B.Cut{0n, B.Hubs{}, r10_1xyyyyyyyyyyyxx(), B.Cut{0n, B.Overs{}, r10_1xyyyyyyyyyyyxyx(), B.Cut{0n, B.Belts{}, r10_1xyyyyyyyyyyyxyyx(), r10_1xyyyyyyyyyyyxyyy()}}}, r10_1xyyyyyyyyyyyy()}}}}}}}}}, T.foot(), r10_1xyym(), Nil{}, r10_1xyyxm(), r10_1xyyym(), r10_1xyyxe(), r10_1xyyye(), r10_1xyyx_ok(), r10_1xyyy_ok())

def r10_1xy_ok() -> M.Yes(B.check(B.Cut{1n, B.Belts{}, r10_1xyx(), B.Cut{1n, B.Passes{B.Sil{}}, r10_1xyyx(), B.Cut{2n, B.Dead{}, r10_1xyyyx(), B.Cut{2n, B.Crosses{}, r10_1xyyyyx(), B.Cut{2n, B.Links{}, r10_1xyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r10_1xyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r10_1xyyyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r10_1xyyyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r10_1xyyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r10_1xyyyyyyyyyyx(), B.Cut{5n, B.To{1n}, B.Cut{0n, B.Hubs{}, r10_1xyyyyyyyyyyyxx(), B.Cut{0n, B.Overs{}, r10_1xyyyyyyyyyyyxyx(), B.Cut{0n, B.Belts{}, r10_1xyyyyyyyyyyyxyyx(), r10_1xyyyyyyyyyyyxyyy()}}}, r10_1xyyyyyyyyyyyy()}}}}}}}}}}}, T.foot(), r10_1xym(), Nil{})):
  C.cut_ok(1n, B.Belts{}, r10_1xyx(), B.Cut{1n, B.Passes{B.Sil{}}, r10_1xyyx(), B.Cut{2n, B.Dead{}, r10_1xyyyx(), B.Cut{2n, B.Crosses{}, r10_1xyyyyx(), B.Cut{2n, B.Links{}, r10_1xyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r10_1xyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r10_1xyyyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r10_1xyyyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r10_1xyyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r10_1xyyyyyyyyyyx(), B.Cut{5n, B.To{1n}, B.Cut{0n, B.Hubs{}, r10_1xyyyyyyyyyyyxx(), B.Cut{0n, B.Overs{}, r10_1xyyyyyyyyyyyxyx(), B.Cut{0n, B.Belts{}, r10_1xyyyyyyyyyyyxyyx(), r10_1xyyyyyyyyyyyxyyy()}}}, r10_1xyyyyyyyyyyyy()}}}}}}}}}}, T.foot(), r10_1xym(), Nil{}, r10_1xyxm(), r10_1xyym(), r10_1xyxe(), r10_1xyye(), r10_1xyx_ok(), r10_1xyy_ok())

def r10_1x_ok() -> M.Yes(B.check(B.Cut{0n, B.To{4n}, r10_1xx(), B.Cut{1n, B.Belts{}, r10_1xyx(), B.Cut{1n, B.Passes{B.Sil{}}, r10_1xyyx(), B.Cut{2n, B.Dead{}, r10_1xyyyx(), B.Cut{2n, B.Crosses{}, r10_1xyyyyx(), B.Cut{2n, B.Links{}, r10_1xyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r10_1xyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r10_1xyyyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r10_1xyyyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r10_1xyyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r10_1xyyyyyyyyyyx(), B.Cut{5n, B.To{1n}, B.Cut{0n, B.Hubs{}, r10_1xyyyyyyyyyyyxx(), B.Cut{0n, B.Overs{}, r10_1xyyyyyyyyyyyxyx(), B.Cut{0n, B.Belts{}, r10_1xyyyyyyyyyyyxyyx(), r10_1xyyyyyyyyyyyxyyy()}}}, r10_1xyyyyyyyyyyyy()}}}}}}}}}}}}, T.foot(), r10_1xm(), Nil{})):
  C.cut_ok(0n, B.To{4n}, r10_1xx(), B.Cut{1n, B.Belts{}, r10_1xyx(), B.Cut{1n, B.Passes{B.Sil{}}, r10_1xyyx(), B.Cut{2n, B.Dead{}, r10_1xyyyx(), B.Cut{2n, B.Crosses{}, r10_1xyyyyx(), B.Cut{2n, B.Links{}, r10_1xyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r10_1xyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r10_1xyyyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r10_1xyyyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r10_1xyyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r10_1xyyyyyyyyyyx(), B.Cut{5n, B.To{1n}, B.Cut{0n, B.Hubs{}, r10_1xyyyyyyyyyyyxx(), B.Cut{0n, B.Overs{}, r10_1xyyyyyyyyyyyxyx(), B.Cut{0n, B.Belts{}, r10_1xyyyyyyyyyyyxyyx(), r10_1xyyyyyyyyyyyxyyy()}}}, r10_1xyyyyyyyyyyyy()}}}}}}}}}}}, T.foot(), r10_1xm(), Nil{}, r10_1xxm(), r10_1xym(), r10_1xxe(), r10_1xye(), r10_1xx_ok(), r10_1xy_ok())

def r10_1ym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1ye() -> {r10_1ym() == B.cut(r10_1m(), 3n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r10_1yxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1yxe() -> {r10_1yxm() == B.cut(r10_1ym(), 2n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r10_1yxxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1yxxe() -> {r10_1yxxm() == B.cut(r10_1yxm(), 0n, B.To{2n}, True{}) : +List<B.Mask>}:
  {==}

def r10_1yxx() -> B.Tree:
  B.Starve{B.Sil{}, 0n}

def r10_1yxx_ok() -> M.Yes(B.check(r10_1yxx(), T.foot(), r10_1yxxm(), Nil{})):
  {==}

def r10_1yxym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1yxye() -> {r10_1yxym() == B.cut(r10_1yxm(), 0n, B.To{2n}, False{}) : +List<B.Mask>}:
  {==}

def r10_1yxyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Cross{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1yxyxe() -> {r10_1yxyxm() == B.cut(r10_1yxym(), 3n, B.Crosses{}, True{}) : +List<B.Mask>}:
  {==}

def r10_1yxyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r10_1yxyx_ok() -> M.Yes(B.check(r10_1yxyx(), T.foot(), r10_1yxyxm(), Nil{})):
  {==}

def r10_1yxyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1yxyye() -> {r10_1yxyym() == B.cut(r10_1yxym(), 3n, B.Crosses{}, False{}) : +List<B.Mask>}:
  {==}

def r10_1yxyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1yxyyxe() -> {r10_1yxyyxm() == B.cut(r10_1yxyym(), 3n, B.Links{}, True{}) : +List<B.Mask>}:
  {==}

def r10_1yxyyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r10_1yxyyx_ok() -> M.Yes(B.check(r10_1yxyyx(), T.foot(), r10_1yxyyxm(), Nil{})):
  {==}

def r10_1yxyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1yxyyye() -> {r10_1yxyyym() == B.cut(r10_1yxyym(), 3n, B.Links{}, False{}) : +List<B.Mask>}:
  {==}

def r10_1yxyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Belt{Game.North{}}, B.Arm{Game.North{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1yxyyyxe() -> {r10_1yxyyyxm() == B.cut(r10_1yxyyym(), 3n, B.Points{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r10_1yxyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r10_1yxyyyx_ok() -> M.Yes(B.check(r10_1yxyyyx(), T.foot(), r10_1yxyyyxm(), Nil{})):
  {==}

def r10_1yxyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1yxyyyye() -> {r10_1yxyyyym() == B.cut(r10_1yxyyym(), 3n, B.Points{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r10_1yxyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Belt{Game.West{}}, B.Arm{Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1yxyyyyxe() -> {r10_1yxyyyyxm() == B.cut(r10_1yxyyyym(), 3n, B.Points{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r10_1yxyyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r10_1yxyyyyx_ok() -> M.Yes(B.check(r10_1yxyyyyx(), T.foot(), r10_1yxyyyyxm(), Nil{})):
  {==}

def r10_1yxyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1yxyyyyye() -> {r10_1yxyyyyym() == B.cut(r10_1yxyyyym(), 3n, B.Points{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r10_1yxyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Belt{Game.South{}}, B.Arm{Game.South{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1yxyyyyyxe() -> {r10_1yxyyyyyxm() == B.cut(r10_1yxyyyyym(), 3n, B.Points{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r10_1yxyyyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r10_1yxyyyyyx_ok() -> M.Yes(B.check(r10_1yxyyyyyx(), T.foot(), r10_1yxyyyyyxm(), Nil{})):
  {==}

def r10_1yxyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1yxyyyyyye() -> {r10_1yxyyyyyym() == B.cut(r10_1yxyyyyym(), 3n, B.Points{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r10_1yxyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Sort{True{}, False{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{True{}, False{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1yxyyyyyyxe() -> {r10_1yxyyyyyyxm() == B.cut(r10_1yxyyyyyym(), 3n, B.Passes{B.Coal{}}, True{}) : +List<B.Mask>}:
  {==}

def r10_1yxyyyyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 2n}

def r10_1yxyyyyyyx_ok() -> M.Yes(B.check(r10_1yxyyyyyyx(), T.foot(), r10_1yxyyyyyyxm(), Nil{})):
  {==}

def r10_1yxyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1yxyyyyyyye() -> {r10_1yxyyyyyyym() == B.cut(r10_1yxyyyyyym(), 3n, B.Passes{B.Coal{}}, False{}) : +List<B.Mask>}:
  {==}

def r10_1yxyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Sort{False{}, True{}, False{}}, B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1yxyyyyyyyxe() -> {r10_1yxyyyyyyyxm() == B.cut(r10_1yxyyyyyyym(), 3n, B.Passes{B.Sand{}}, True{}) : +List<B.Mask>}:
  {==}

def r10_1yxyyyyyyyx() -> B.Tree:
  B.Starve{B.Sand{}, 2n}

def r10_1yxyyyyyyyx_ok() -> M.Yes(B.check(r10_1yxyyyyyyyx(), T.foot(), r10_1yxyyyyyyyxm(), Nil{})):
  {==}

def r10_1yxyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1yxyyyyyyyye() -> {r10_1yxyyyyyyyym() == B.cut(r10_1yxyyyyyyym(), 3n, B.Passes{B.Sand{}}, False{}) : +List<B.Mask>}:
  {==}

def r10_1yxyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1yxyyyyyyyyxe() -> {r10_1yxyyyyyyyyxm() == B.gap(r10_1yxyyyyyyyym(), 3n, Game.North{}, B.Of{B.Sand{}}, True{}) : +List<B.Mask>}:
  {==}

def r10_1yxyyyyyyyyx() -> B.Tree:
  B.Cut{0n, B.Links{}, B.Starve{B.Sil{}, 0n}, B.Cut{1n, B.Belts{}, B.Starve{B.Sil{}, 2n}, B.Cut{1n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Trays{}, B.Starve{B.Coal{}, 2n}, B.Cut{5n, B.To{1n}, B.Cut{0n, B.Hubs{}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Cut{0n, B.Overs{}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{0n, Game.South{}, 1n}]}, B.Cut{0n, B.Belts{}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Cut{0n, B.Trays{}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Cut{0n, B.Passes{B.Coal{}}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{0n, Game.South{}, 1n}]}, B.Cut{0n, B.Passes{B.Sand{}}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{0n, Game.South{}, 1n}]}, B.Cut{1n, B.Hubs{}, B.Starve{B.Sil{}, 2n}, B.Cut{1n, B.Overs{}, B.Starve{B.Sil{}, 2n}, B.Cut{1n, B.Gates{}, B.Starve{B.Sil{}, 2n}, B.Cut{1n, B.Ends{}, B.Starve{B.Sil{}, 2n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}, B.Starve{B.Sil{}, 2n}}}}}}}}}}

def r10_1yxyyyyyyyyx_ok() -> M.Yes(B.check(r10_1yxyyyyyyyyx(), T.foot(), r10_1yxyyyyyyyyxm(), Nil{})):
  {==}

def r10_1yxyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1yxyyyyyyyyye() -> {r10_1yxyyyyyyyyym() == B.gap(r10_1yxyyyyyyyym(), 3n, Game.North{}, B.Of{B.Sand{}}, False{}) : +List<B.Mask>}:
  {==}

def r10_1yxyyyyyyyyy() -> B.Tree:
  B.Cut{3n, B.Hubs{}, B.Starve{B.Sand{}, 2n}, B.Cut{3n, B.Overs{}, B.Starve{B.Sand{}, 2n}, B.Cut{3n, B.Gates{}, B.Starve{B.Sand{}, 2n}, B.Cut{3n, B.Belts{}, B.Starve{B.Sand{}, 2n}, B.Cut{3n, B.Trays{}, B.Starve{B.Sand{}, 2n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Cut{1n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{1n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{1n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{1n, B.Ends{}, B.Cut{0n, B.Hubs{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Cut{0n, B.Overs{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.South{}, 1n}]}, B.Cut{0n, B.Belts{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Cut{0n, B.Trays{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Cut{0n, B.Passes{B.Coal{}}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.South{}, 1n}]}, B.Cut{5n, B.To{1n}, B.Cut{0n, B.Gates{}, B.Starve{B.Sil{}, 3n}, B.Cut{0n, B.Unls{}, B.Starve{B.Sil{}, 3n}, B.Starve{B.Sil{}, 0n}}}, B.Starve{B.Sand{}, 0n}}}}}}}, B.Starve{B.Sand{}, 0n}}}}}, B.Cut{1n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Ends{}, B.Cut{5n, B.To{1n}, B.Cut{0n, B.Hubs{}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Cut{0n, B.Overs{}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{0n, Game.South{}, 1n}]}, B.Cut{0n, B.Gates{}, B.Starve{B.Sil{}, 3n}, B.Cut{0n, B.Unls{}, B.Starve{B.Sil{}, 3n}, B.Cut{0n, B.Links{}, B.Starve{B.Sil{}, 0n}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}}}}}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}

def r10_1yxyyyyyyyyy_ok() -> M.Yes(B.check(r10_1yxyyyyyyyyy(), T.foot(), r10_1yxyyyyyyyyym(), Nil{})):
  {==}

def r10_1yxyyyyyyyy_ok() -> M.Yes(B.check(B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r10_1yxyyyyyyyyx(), r10_1yxyyyyyyyyy()}, T.foot(), r10_1yxyyyyyyyym(), Nil{})):
  C.gap_ok(3n, Game.North{}, B.Of{B.Sand{}}, r10_1yxyyyyyyyyx(), r10_1yxyyyyyyyyy(), T.foot(), r10_1yxyyyyyyyym(), Nil{}, r10_1yxyyyyyyyyxm(), r10_1yxyyyyyyyyym(), r10_1yxyyyyyyyyxe(), r10_1yxyyyyyyyyye(), r10_1yxyyyyyyyyx_ok(), r10_1yxyyyyyyyyy_ok())

def r10_1yxyyyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Passes{B.Sand{}}, r10_1yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r10_1yxyyyyyyyyx(), r10_1yxyyyyyyyyy()}}, T.foot(), r10_1yxyyyyyyym(), Nil{})):
  C.cut_ok(3n, B.Passes{B.Sand{}}, r10_1yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r10_1yxyyyyyyyyx(), r10_1yxyyyyyyyyy()}, T.foot(), r10_1yxyyyyyyym(), Nil{}, r10_1yxyyyyyyyxm(), r10_1yxyyyyyyyym(), r10_1yxyyyyyyyxe(), r10_1yxyyyyyyyye(), r10_1yxyyyyyyyx_ok(), r10_1yxyyyyyyyy_ok())

def r10_1yxyyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Passes{B.Coal{}}, r10_1yxyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r10_1yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r10_1yxyyyyyyyyx(), r10_1yxyyyyyyyyy()}}}, T.foot(), r10_1yxyyyyyym(), Nil{})):
  C.cut_ok(3n, B.Passes{B.Coal{}}, r10_1yxyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r10_1yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r10_1yxyyyyyyyyx(), r10_1yxyyyyyyyyy()}}, T.foot(), r10_1yxyyyyyym(), Nil{}, r10_1yxyyyyyyxm(), r10_1yxyyyyyyym(), r10_1yxyyyyyyxe(), r10_1yxyyyyyyye(), r10_1yxyyyyyyx_ok(), r10_1yxyyyyyyy_ok())

def r10_1yxyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Points{Game.South{}}, r10_1yxyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r10_1yxyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r10_1yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r10_1yxyyyyyyyyx(), r10_1yxyyyyyyyyy()}}}}, T.foot(), r10_1yxyyyyym(), Nil{})):
  C.cut_ok(3n, B.Points{Game.South{}}, r10_1yxyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r10_1yxyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r10_1yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r10_1yxyyyyyyyyx(), r10_1yxyyyyyyyyy()}}}, T.foot(), r10_1yxyyyyym(), Nil{}, r10_1yxyyyyyxm(), r10_1yxyyyyyym(), r10_1yxyyyyyxe(), r10_1yxyyyyyye(), r10_1yxyyyyyx_ok(), r10_1yxyyyyyy_ok())

def r10_1yxyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Points{Game.West{}}, r10_1yxyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r10_1yxyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r10_1yxyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r10_1yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r10_1yxyyyyyyyyx(), r10_1yxyyyyyyyyy()}}}}}, T.foot(), r10_1yxyyyym(), Nil{})):
  C.cut_ok(3n, B.Points{Game.West{}}, r10_1yxyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r10_1yxyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r10_1yxyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r10_1yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r10_1yxyyyyyyyyx(), r10_1yxyyyyyyyyy()}}}}, T.foot(), r10_1yxyyyym(), Nil{}, r10_1yxyyyyxm(), r10_1yxyyyyym(), r10_1yxyyyyxe(), r10_1yxyyyyye(), r10_1yxyyyyx_ok(), r10_1yxyyyyy_ok())

def r10_1yxyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Points{Game.North{}}, r10_1yxyyyx(), B.Cut{3n, B.Points{Game.West{}}, r10_1yxyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r10_1yxyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r10_1yxyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r10_1yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r10_1yxyyyyyyyyx(), r10_1yxyyyyyyyyy()}}}}}}, T.foot(), r10_1yxyyym(), Nil{})):
  C.cut_ok(3n, B.Points{Game.North{}}, r10_1yxyyyx(), B.Cut{3n, B.Points{Game.West{}}, r10_1yxyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r10_1yxyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r10_1yxyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r10_1yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r10_1yxyyyyyyyyx(), r10_1yxyyyyyyyyy()}}}}}, T.foot(), r10_1yxyyym(), Nil{}, r10_1yxyyyxm(), r10_1yxyyyym(), r10_1yxyyyxe(), r10_1yxyyyye(), r10_1yxyyyx_ok(), r10_1yxyyyy_ok())

def r10_1yxyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Links{}, r10_1yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r10_1yxyyyx(), B.Cut{3n, B.Points{Game.West{}}, r10_1yxyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r10_1yxyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r10_1yxyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r10_1yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r10_1yxyyyyyyyyx(), r10_1yxyyyyyyyyy()}}}}}}}, T.foot(), r10_1yxyym(), Nil{})):
  C.cut_ok(3n, B.Links{}, r10_1yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r10_1yxyyyx(), B.Cut{3n, B.Points{Game.West{}}, r10_1yxyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r10_1yxyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r10_1yxyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r10_1yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r10_1yxyyyyyyyyx(), r10_1yxyyyyyyyyy()}}}}}}, T.foot(), r10_1yxyym(), Nil{}, r10_1yxyyxm(), r10_1yxyyym(), r10_1yxyyxe(), r10_1yxyyye(), r10_1yxyyx_ok(), r10_1yxyyy_ok())

def r10_1yxy_ok() -> M.Yes(B.check(B.Cut{3n, B.Crosses{}, r10_1yxyx(), B.Cut{3n, B.Links{}, r10_1yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r10_1yxyyyx(), B.Cut{3n, B.Points{Game.West{}}, r10_1yxyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r10_1yxyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r10_1yxyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r10_1yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r10_1yxyyyyyyyyx(), r10_1yxyyyyyyyyy()}}}}}}}}, T.foot(), r10_1yxym(), Nil{})):
  C.cut_ok(3n, B.Crosses{}, r10_1yxyx(), B.Cut{3n, B.Links{}, r10_1yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r10_1yxyyyx(), B.Cut{3n, B.Points{Game.West{}}, r10_1yxyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r10_1yxyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r10_1yxyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r10_1yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r10_1yxyyyyyyyyx(), r10_1yxyyyyyyyyy()}}}}}}}, T.foot(), r10_1yxym(), Nil{}, r10_1yxyxm(), r10_1yxyym(), r10_1yxyxe(), r10_1yxyye(), r10_1yxyx_ok(), r10_1yxyy_ok())

def r10_1yx_ok() -> M.Yes(B.check(B.Cut{0n, B.To{2n}, r10_1yxx(), B.Cut{3n, B.Crosses{}, r10_1yxyx(), B.Cut{3n, B.Links{}, r10_1yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r10_1yxyyyx(), B.Cut{3n, B.Points{Game.West{}}, r10_1yxyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r10_1yxyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r10_1yxyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r10_1yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r10_1yxyyyyyyyyx(), r10_1yxyyyyyyyyy()}}}}}}}}}, T.foot(), r10_1yxm(), Nil{})):
  C.cut_ok(0n, B.To{2n}, r10_1yxx(), B.Cut{3n, B.Crosses{}, r10_1yxyx(), B.Cut{3n, B.Links{}, r10_1yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r10_1yxyyyx(), B.Cut{3n, B.Points{Game.West{}}, r10_1yxyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r10_1yxyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r10_1yxyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r10_1yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r10_1yxyyyyyyyyx(), r10_1yxyyyyyyyyy()}}}}}}}}, T.foot(), r10_1yxm(), Nil{}, r10_1yxxm(), r10_1yxym(), r10_1yxxe(), r10_1yxye(), r10_1yxx_ok(), r10_1yxy_ok())

def r10_1yym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_1yye() -> {r10_1yym() == B.cut(r10_1ym(), 2n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r10_1yy() -> B.Tree:
  B.Full{}

def r10_1yy_ok() -> M.Yes(B.check(r10_1yy(), T.foot(), r10_1yym(), Nil{})):
  {==}

def r10_1y_ok() -> M.Yes(B.check(B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_1yxx(), B.Cut{3n, B.Crosses{}, r10_1yxyx(), B.Cut{3n, B.Links{}, r10_1yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r10_1yxyyyx(), B.Cut{3n, B.Points{Game.West{}}, r10_1yxyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r10_1yxyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r10_1yxyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r10_1yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r10_1yxyyyyyyyyx(), r10_1yxyyyyyyyyy()}}}}}}}}}, r10_1yy()}, T.foot(), r10_1ym(), Nil{})):
  C.cut_ok(2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_1yxx(), B.Cut{3n, B.Crosses{}, r10_1yxyx(), B.Cut{3n, B.Links{}, r10_1yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r10_1yxyyyx(), B.Cut{3n, B.Points{Game.West{}}, r10_1yxyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r10_1yxyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r10_1yxyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r10_1yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r10_1yxyyyyyyyyx(), r10_1yxyyyyyyyyy()}}}}}}}}}, r10_1yy(), T.foot(), r10_1ym(), Nil{}, r10_1yxm(), r10_1yym(), r10_1yxe(), r10_1yye(), r10_1yx_ok(), r10_1yy_ok())

def r10_1_ok() -> M.Yes(B.check(B.Cut{3n, B.Dead{}, B.Cut{0n, B.To{4n}, r10_1xx(), B.Cut{1n, B.Belts{}, r10_1xyx(), B.Cut{1n, B.Passes{B.Sil{}}, r10_1xyyx(), B.Cut{2n, B.Dead{}, r10_1xyyyx(), B.Cut{2n, B.Crosses{}, r10_1xyyyyx(), B.Cut{2n, B.Links{}, r10_1xyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r10_1xyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r10_1xyyyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r10_1xyyyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r10_1xyyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r10_1xyyyyyyyyyyx(), B.Cut{5n, B.To{1n}, B.Cut{0n, B.Hubs{}, r10_1xyyyyyyyyyyyxx(), B.Cut{0n, B.Overs{}, r10_1xyyyyyyyyyyyxyx(), B.Cut{0n, B.Belts{}, r10_1xyyyyyyyyyyyxyyx(), r10_1xyyyyyyyyyyyxyyy()}}}, r10_1xyyyyyyyyyyyy()}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_1yxx(), B.Cut{3n, B.Crosses{}, r10_1yxyx(), B.Cut{3n, B.Links{}, r10_1yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r10_1yxyyyx(), B.Cut{3n, B.Points{Game.West{}}, r10_1yxyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r10_1yxyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r10_1yxyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r10_1yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r10_1yxyyyyyyyyx(), r10_1yxyyyyyyyyy()}}}}}}}}}, r10_1yy()}}, T.foot(), r10_1m(), Nil{})):
  C.cut_ok(3n, B.Dead{}, B.Cut{0n, B.To{4n}, r10_1xx(), B.Cut{1n, B.Belts{}, r10_1xyx(), B.Cut{1n, B.Passes{B.Sil{}}, r10_1xyyx(), B.Cut{2n, B.Dead{}, r10_1xyyyx(), B.Cut{2n, B.Crosses{}, r10_1xyyyyx(), B.Cut{2n, B.Links{}, r10_1xyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r10_1xyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r10_1xyyyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r10_1xyyyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r10_1xyyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r10_1xyyyyyyyyyyx(), B.Cut{5n, B.To{1n}, B.Cut{0n, B.Hubs{}, r10_1xyyyyyyyyyyyxx(), B.Cut{0n, B.Overs{}, r10_1xyyyyyyyyyyyxyx(), B.Cut{0n, B.Belts{}, r10_1xyyyyyyyyyyyxyyx(), r10_1xyyyyyyyyyyyxyyy()}}}, r10_1xyyyyyyyyyyyy()}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_1yxx(), B.Cut{3n, B.Crosses{}, r10_1yxyx(), B.Cut{3n, B.Links{}, r10_1yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r10_1yxyyyx(), B.Cut{3n, B.Points{Game.West{}}, r10_1yxyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r10_1yxyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r10_1yxyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r10_1yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r10_1yxyyyyyyyyx(), r10_1yxyyyyyyyyy()}}}}}}}}}, r10_1yy()}, T.foot(), r10_1m(), Nil{}, r10_1xm(), r10_1ym(), r10_1xe(), r10_1ye(), r10_1x_ok(), r10_1y_ok())

def r10_2m() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_2e() -> {r10_2m() == B.meld(T.a10(), T.b2()) : +List<B.Mask>}:
  {==}

def r10_2xm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_2xe() -> {r10_2xm() == B.cut(r10_2m(), 3n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r10_2xxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Belt{Game.West{}}, B.Arm{Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_2xxe() -> {r10_2xxm() == B.cut(r10_2xm(), 1n, B.Belts{}, True{}) : +List<B.Mask>}:
  {==}

def r10_2xx() -> B.Tree:
  B.Starve{B.Sil{}, 3n}

def r10_2xx_ok() -> M.Yes(B.check(r10_2xx(), T.foot(), r10_2xxm(), Nil{})):
  {==}

def r10_2xym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_2xye() -> {r10_2xym() == B.cut(r10_2xm(), 1n, B.Belts{}, False{}) : +List<B.Mask>}:
  {==}

def r10_2xyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_2xyxe() -> {r10_2xyxm() == B.cut(r10_2xym(), 1n, B.Passes{B.Sil{}}, True{}) : +List<B.Mask>}:
  {==}

def r10_2xyx() -> B.Tree:
  B.Starve{B.Sil{}, 3n}

def r10_2xyx_ok() -> M.Yes(B.check(r10_2xyx(), T.foot(), r10_2xyxm(), Nil{})):
  {==}

def r10_2xyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_2xyye() -> {r10_2xyym() == B.cut(r10_2xym(), 1n, B.Passes{B.Sil{}}, False{}) : +List<B.Mask>}:
  {==}

def r10_2xyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_2xyyxe() -> {r10_2xyyxm() == B.cut(r10_2xyym(), 2n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r10_2xyyx() -> B.Tree:
  B.Starve{B.Sil{}, 2n}

def r10_2xyyx_ok() -> M.Yes(B.check(r10_2xyyx(), T.foot(), r10_2xyyxm(), Nil{})):
  {==}

def r10_2xyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_2xyyye() -> {r10_2xyyym() == B.cut(r10_2xyym(), 2n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r10_2xyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_2xyyyxe() -> {r10_2xyyyxm() == B.cut(r10_2xyyym(), 2n, B.Crosses{}, True{}) : +List<B.Mask>}:
  {==}

def r10_2xyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 2n}

def r10_2xyyyx_ok() -> M.Yes(B.check(r10_2xyyyx(), T.foot(), r10_2xyyyxm(), Nil{})):
  {==}

def r10_2xyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_2xyyyye() -> {r10_2xyyyym() == B.cut(r10_2xyyym(), 2n, B.Crosses{}, False{}) : +List<B.Mask>}:
  {==}

def r10_2xyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_2xyyyyxe() -> {r10_2xyyyyxm() == B.cut(r10_2xyyyym(), 2n, B.Ends{}, True{}) : +List<B.Mask>}:
  {==}

def r10_2xyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 2n}

def r10_2xyyyyx_ok() -> M.Yes(B.check(r10_2xyyyyx(), T.foot(), r10_2xyyyyxm(), Nil{})):
  {==}

def r10_2xyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_2xyyyyye() -> {r10_2xyyyyym() == B.cut(r10_2xyyyym(), 2n, B.Ends{}, False{}) : +List<B.Mask>}:
  {==}

def r10_2xyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Belt{Game.East{}}, B.Arm{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_2xyyyyyxe() -> {r10_2xyyyyyxm() == B.cut(r10_2xyyyyym(), 2n, B.Points{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r10_2xyyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 2n}

def r10_2xyyyyyx_ok() -> M.Yes(B.check(r10_2xyyyyyx(), T.foot(), r10_2xyyyyyxm(), Nil{})):
  {==}

def r10_2xyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_2xyyyyyye() -> {r10_2xyyyyyym() == B.cut(r10_2xyyyyym(), 2n, B.Points{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r10_2xyyyyyy() -> B.Tree:
  B.Cut{2n, B.Points{Game.North{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Aims{Game.North{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Aims{Game.South{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.To{2n}, B.Starve{B.Sil{}, 2n}, B.Cut{5n, B.To{1n}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{0n, B.Hubs{}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Cut{0n, B.Overs{}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{0n, Game.South{}, 1n}]}, B.Cut{0n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{0n, B.Unls{}, B.Starve{B.Coal{}, 3n}, B.Cut{0n, B.Links{}, B.Cut{0n, B.To{2n}, B.Starve{B.Coal{}, 3n}, B.Starve{B.Sil{}, 0n}}, B.Leak{B.Sand{}, [B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}}}}}}, B.Cut{0n, B.Hubs{}, B.Starve{B.Sand{}, 3n}, B.Cut{0n, B.Overs{}, B.Starve{B.Sand{}, 3n}, B.Cut{0n, B.Gates{}, B.Starve{B.Sand{}, 3n}, B.Cut{0n, B.Unls{}, B.Starve{B.Sand{}, 3n}, B.Cut{0n, B.Links{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sand{}, 3n}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Leak{B.Sand{}, [B.At{5n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, B.Cut{1n, B.Hubs{}, B.Leak{B.Sand{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{1n, B.Overs{}, B.Leak{B.Sand{}, [B.At{1n, Game.South{}, 1n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{1n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Leak{B.Sand{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}}}}, B.Cut{1n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{1n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{1n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{1n, B.Ends{}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Sil{}, 1n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}}, B.Starve{B.Sand{}, 0n}}}}}}}}}}}, B.Starve{B.Sand{}, 3n}}}}}}}, B.Starve{B.Sil{}, 3n}}}}}}}}}

def r10_2xyyyyyy_ok() -> M.Yes(B.check(r10_2xyyyyyy(), T.foot(), r10_2xyyyyyym(), Nil{})):
  {==}

def r10_2xyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Points{Game.East{}}, r10_2xyyyyyx(), r10_2xyyyyyy()}, T.foot(), r10_2xyyyyym(), Nil{})):
  C.cut_ok(2n, B.Points{Game.East{}}, r10_2xyyyyyx(), r10_2xyyyyyy(), T.foot(), r10_2xyyyyym(), Nil{}, r10_2xyyyyyxm(), r10_2xyyyyyym(), r10_2xyyyyyxe(), r10_2xyyyyyye(), r10_2xyyyyyx_ok(), r10_2xyyyyyy_ok())

def r10_2xyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Ends{}, r10_2xyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_2xyyyyyx(), r10_2xyyyyyy()}}, T.foot(), r10_2xyyyym(), Nil{})):
  C.cut_ok(2n, B.Ends{}, r10_2xyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_2xyyyyyx(), r10_2xyyyyyy()}, T.foot(), r10_2xyyyym(), Nil{}, r10_2xyyyyxm(), r10_2xyyyyym(), r10_2xyyyyxe(), r10_2xyyyyye(), r10_2xyyyyx_ok(), r10_2xyyyyy_ok())

def r10_2xyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Crosses{}, r10_2xyyyx(), B.Cut{2n, B.Ends{}, r10_2xyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_2xyyyyyx(), r10_2xyyyyyy()}}}, T.foot(), r10_2xyyym(), Nil{})):
  C.cut_ok(2n, B.Crosses{}, r10_2xyyyx(), B.Cut{2n, B.Ends{}, r10_2xyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_2xyyyyyx(), r10_2xyyyyyy()}}, T.foot(), r10_2xyyym(), Nil{}, r10_2xyyyxm(), r10_2xyyyym(), r10_2xyyyxe(), r10_2xyyyye(), r10_2xyyyx_ok(), r10_2xyyyy_ok())

def r10_2xyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Dead{}, r10_2xyyx(), B.Cut{2n, B.Crosses{}, r10_2xyyyx(), B.Cut{2n, B.Ends{}, r10_2xyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_2xyyyyyx(), r10_2xyyyyyy()}}}}, T.foot(), r10_2xyym(), Nil{})):
  C.cut_ok(2n, B.Dead{}, r10_2xyyx(), B.Cut{2n, B.Crosses{}, r10_2xyyyx(), B.Cut{2n, B.Ends{}, r10_2xyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_2xyyyyyx(), r10_2xyyyyyy()}}}, T.foot(), r10_2xyym(), Nil{}, r10_2xyyxm(), r10_2xyyym(), r10_2xyyxe(), r10_2xyyye(), r10_2xyyx_ok(), r10_2xyyy_ok())

def r10_2xy_ok() -> M.Yes(B.check(B.Cut{1n, B.Passes{B.Sil{}}, r10_2xyx(), B.Cut{2n, B.Dead{}, r10_2xyyx(), B.Cut{2n, B.Crosses{}, r10_2xyyyx(), B.Cut{2n, B.Ends{}, r10_2xyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_2xyyyyyx(), r10_2xyyyyyy()}}}}}, T.foot(), r10_2xym(), Nil{})):
  C.cut_ok(1n, B.Passes{B.Sil{}}, r10_2xyx(), B.Cut{2n, B.Dead{}, r10_2xyyx(), B.Cut{2n, B.Crosses{}, r10_2xyyyx(), B.Cut{2n, B.Ends{}, r10_2xyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_2xyyyyyx(), r10_2xyyyyyy()}}}}, T.foot(), r10_2xym(), Nil{}, r10_2xyxm(), r10_2xyym(), r10_2xyxe(), r10_2xyye(), r10_2xyx_ok(), r10_2xyy_ok())

def r10_2x_ok() -> M.Yes(B.check(B.Cut{1n, B.Belts{}, r10_2xx(), B.Cut{1n, B.Passes{B.Sil{}}, r10_2xyx(), B.Cut{2n, B.Dead{}, r10_2xyyx(), B.Cut{2n, B.Crosses{}, r10_2xyyyx(), B.Cut{2n, B.Ends{}, r10_2xyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_2xyyyyyx(), r10_2xyyyyyy()}}}}}}, T.foot(), r10_2xm(), Nil{})):
  C.cut_ok(1n, B.Belts{}, r10_2xx(), B.Cut{1n, B.Passes{B.Sil{}}, r10_2xyx(), B.Cut{2n, B.Dead{}, r10_2xyyx(), B.Cut{2n, B.Crosses{}, r10_2xyyyx(), B.Cut{2n, B.Ends{}, r10_2xyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_2xyyyyyx(), r10_2xyyyyyy()}}}}}, T.foot(), r10_2xm(), Nil{}, r10_2xxm(), r10_2xym(), r10_2xxe(), r10_2xye(), r10_2xx_ok(), r10_2xy_ok())

def r10_2ym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_2ye() -> {r10_2ym() == B.cut(r10_2m(), 3n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r10_2yxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_2yxe() -> {r10_2yxm() == B.cut(r10_2ym(), 2n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r10_2yxxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_2yxxe() -> {r10_2yxxm() == B.cut(r10_2yxm(), 0n, B.To{2n}, True{}) : +List<B.Mask>}:
  {==}

def r10_2yxx() -> B.Tree:
  B.Starve{B.Sil{}, 0n}

def r10_2yxx_ok() -> M.Yes(B.check(r10_2yxx(), T.foot(), r10_2yxxm(), Nil{})):
  {==}

def r10_2yxym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_2yxye() -> {r10_2yxym() == B.cut(r10_2yxm(), 0n, B.To{2n}, False{}) : +List<B.Mask>}:
  {==}

def r10_2yxyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Cross{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_2yxyxe() -> {r10_2yxyxm() == B.cut(r10_2yxym(), 3n, B.Crosses{}, True{}) : +List<B.Mask>}:
  {==}

def r10_2yxyx() -> B.Tree:
  B.Starve{B.Sil{}, 2n}

def r10_2yxyx_ok() -> M.Yes(B.check(r10_2yxyx(), T.foot(), r10_2yxyxm(), Nil{})):
  {==}

def r10_2yxyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_2yxyye() -> {r10_2yxyym() == B.cut(r10_2yxym(), 3n, B.Crosses{}, False{}) : +List<B.Mask>}:
  {==}

def r10_2yxyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_2yxyyxe() -> {r10_2yxyyxm() == B.cut(r10_2yxyym(), 3n, B.Ends{}, True{}) : +List<B.Mask>}:
  {==}

def r10_2yxyyx() -> B.Tree:
  B.Starve{B.Sil{}, 2n}

def r10_2yxyyx_ok() -> M.Yes(B.check(r10_2yxyyx(), T.foot(), r10_2yxyyxm(), Nil{})):
  {==}

def r10_2yxyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_2yxyyye() -> {r10_2yxyyym() == B.cut(r10_2yxyym(), 3n, B.Ends{}, False{}) : +List<B.Mask>}:
  {==}

def r10_2yxyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Belt{Game.East{}}, B.Arm{Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_2yxyyyxe() -> {r10_2yxyyyxm() == B.cut(r10_2yxyyym(), 3n, B.Points{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r10_2yxyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 2n}

def r10_2yxyyyx_ok() -> M.Yes(B.check(r10_2yxyyyx(), T.foot(), r10_2yxyyyxm(), Nil{})):
  {==}

def r10_2yxyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_2yxyyyye() -> {r10_2yxyyyym() == B.cut(r10_2yxyyym(), 3n, B.Points{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r10_2yxyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Belt{Game.West{}}, B.Arm{Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_2yxyyyyxe() -> {r10_2yxyyyyxm() == B.cut(r10_2yxyyyym(), 3n, B.Points{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r10_2yxyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 2n}

def r10_2yxyyyyx_ok() -> M.Yes(B.check(r10_2yxyyyyx(), T.foot(), r10_2yxyyyyxm(), Nil{})):
  {==}

def r10_2yxyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_2yxyyyyye() -> {r10_2yxyyyyym() == B.cut(r10_2yxyyyym(), 3n, B.Points{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r10_2yxyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Belt{Game.South{}}, B.Arm{Game.South{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_2yxyyyyyxe() -> {r10_2yxyyyyyxm() == B.cut(r10_2yxyyyyym(), 3n, B.Points{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r10_2yxyyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 2n}

def r10_2yxyyyyyx_ok() -> M.Yes(B.check(r10_2yxyyyyyx(), T.foot(), r10_2yxyyyyyxm(), Nil{})):
  {==}

def r10_2yxyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_2yxyyyyyye() -> {r10_2yxyyyyyym() == B.cut(r10_2yxyyyyym(), 3n, B.Points{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r10_2yxyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_2yxyyyyyyxe() -> {r10_2yxyyyyyyxm() == B.cut(r10_2yxyyyyyym(), 3n, B.Passes{B.Sil{}}, True{}) : +List<B.Mask>}:
  {==}

def r10_2yxyyyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 2n}

def r10_2yxyyyyyyx_ok() -> M.Yes(B.check(r10_2yxyyyyyyx(), T.foot(), r10_2yxyyyyyyxm(), Nil{})):
  {==}

def r10_2yxyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_2yxyyyyyyye() -> {r10_2yxyyyyyyym() == B.cut(r10_2yxyyyyyym(), 3n, B.Passes{B.Sil{}}, False{}) : +List<B.Mask>}:
  {==}

def r10_2yxyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_2yxyyyyyyyxe() -> {r10_2yxyyyyyyyxm() == B.cut(r10_2yxyyyyyyym(), 3n, B.Aims{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r10_2yxyyyyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 2n}

def r10_2yxyyyyyyyx_ok() -> M.Yes(B.check(r10_2yxyyyyyyyx(), T.foot(), r10_2yxyyyyyyyxm(), Nil{})):
  {==}

def r10_2yxyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_2yxyyyyyyyye() -> {r10_2yxyyyyyyyym() == B.cut(r10_2yxyyyyyyym(), 3n, B.Aims{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r10_2yxyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.North{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_2yxyyyyyyyyxe() -> {r10_2yxyyyyyyyyxm() == B.cut(r10_2yxyyyyyyyym(), 3n, B.Aims{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r10_2yxyyyyyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 2n}

def r10_2yxyyyyyyyyx_ok() -> M.Yes(B.check(r10_2yxyyyyyyyyx(), T.foot(), r10_2yxyyyyyyyyxm(), Nil{})):
  {==}

def r10_2yxyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_2yxyyyyyyyyye() -> {r10_2yxyyyyyyyyym() == B.cut(r10_2yxyyyyyyyym(), 3n, B.Aims{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r10_2yxyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{2n, Game.South{}}, B.Link{3n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_2yxyyyyyyyyyxe() -> {r10_2yxyyyyyyyyyxm() == B.cut(r10_2yxyyyyyyyyym(), 3n, B.Aims{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r10_2yxyyyyyyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 2n}

def r10_2yxyyyyyyyyyx_ok() -> M.Yes(B.check(r10_2yxyyyyyyyyyx(), T.foot(), r10_2yxyyyyyyyyyxm(), Nil{})):
  {==}

def r10_2yxyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_2yxyyyyyyyyyye() -> {r10_2yxyyyyyyyyyym() == B.cut(r10_2yxyyyyyyyyym(), 3n, B.Aims{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r10_2yxyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_2yxyyyyyyyyyyxe() -> {r10_2yxyyyyyyyyyyxm() == B.cut(r10_2yxyyyyyyyyyym(), 3n, B.To{3n}, True{}) : +List<B.Mask>}:
  {==}

def r10_2yxyyyyyyyyyyx() -> B.Tree:
  B.Starve{B.Sil{}, 2n}

def r10_2yxyyyyyyyyyyx_ok() -> M.Yes(B.check(r10_2yxyyyyyyyyyyx(), T.foot(), r10_2yxyyyyyyyyyyxm(), Nil{})):
  {==}

def r10_2yxyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_2yxyyyyyyyyyyye() -> {r10_2yxyyyyyyyyyyym() == B.cut(r10_2yxyyyyyyyyyym(), 3n, B.To{3n}, False{}) : +List<B.Mask>}:
  {==}

def r10_2yxyyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_2yxyyyyyyyyyyyxe() -> {r10_2yxyyyyyyyyyyyxm() == B.gap(r10_2yxyyyyyyyyyyym(), 4n, Game.South{}, B.Of{B.Sand{}}, True{}) : +List<B.Mask>}:
  {==}

def r10_2yxyyyyyyyyyyyx() -> B.Tree:
  B.Cut{0n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{0n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{0n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{0n, B.Unls{}, B.Starve{B.Coal{}, 3n}, B.Cut{0n, B.Links{}, B.Cut{1n, B.Sorts{}, B.Starve{B.Coal{}, 3n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Links{}, B.Starve{B.Sil{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Lets{B.Coal{}}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}]}, B.Cut{3n, B.Lets{B.Sand{}}, B.Leak{B.Sand{}, [B.At{3n, Game.East{}, 0n}]}, B.Cut{5n, B.To{1n}, B.Starve{B.Sil{}, 0n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}, B.Starve{B.Coal{}, 3n}}}}}}

def r10_2yxyyyyyyyyyyyx_ok() -> M.Yes(B.check(r10_2yxyyyyyyyyyyyx(), T.foot(), r10_2yxyyyyyyyyyyyxm(), Nil{})):
  {==}

def r10_2yxyyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_2yxyyyyyyyyyyyye() -> {r10_2yxyyyyyyyyyyyym() == B.gap(r10_2yxyyyyyyyyyyym(), 4n, Game.South{}, B.Of{B.Sand{}}, False{}) : +List<B.Mask>}:
  {==}

def r10_2yxyyyyyyyyyyyy() -> B.Tree:
  B.Cut{0n, B.Hubs{}, B.Starve{B.Sand{}, 3n}, B.Cut{0n, B.Overs{}, B.Starve{B.Sand{}, 3n}, B.Cut{0n, B.Gates{}, B.Starve{B.Sand{}, 3n}, B.Cut{0n, B.Unls{}, B.Starve{B.Sand{}, 3n}, B.Cut{0n, B.Links{}, B.Cut{1n, B.Sorts{}, B.Starve{B.Sand{}, 3n}, B.Cut{1n, B.Belts{}, B.Starve{B.Sand{}, 3n}, B.Gap{3n, Game.North{}, B.Outs{}, B.Cut{3n, B.Lets{B.Coal{}}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}]}, B.Cut{3n, B.Lets{B.Sand{}}, B.Leak{B.Sand{}, [B.At{3n, Game.East{}, 0n}]}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Cut{1n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{1n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{1n, B.Ends{}, B.Cut{3n, B.Links{}, B.Starve{B.Sil{}, 1n}, B.Gap{4n, Game.South{}, B.Outs{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{5n, B.To{1n}, B.Starve{B.Sil{}, 0n}, B.Starve{B.Sand{}, 0n}}}}, B.Starve{B.Sand{}, 0n}}}}, B.Cut{1n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Ends{}, B.Cut{3n, B.Links{}, B.Starve{B.Sil{}, 1n}, B.Cut{5n, B.To{1n}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Starve{B.Coal{}, 0n}}}, B.Leak{B.Sand{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}}}}, B.Starve{B.Coal{}, 0n}}}, B.Starve{B.Coal{}, 0n}}}}}}}, B.Cut{3n, B.Hubs{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Overs{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Gates{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Unls{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Links{}, B.Cut{1n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}, B.Starve{B.Sil{}, 2n}}}}}}}}}, B.Starve{B.Sand{}, 3n}}}}}}

def r10_2yxyyyyyyyyyyyy_ok() -> M.Yes(B.check(r10_2yxyyyyyyyyyyyy(), T.foot(), r10_2yxyyyyyyyyyyyym(), Nil{})):
  {==}

def r10_2yxyyyyyyyyyyy_ok() -> M.Yes(B.check(B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r10_2yxyyyyyyyyyyyx(), r10_2yxyyyyyyyyyyyy()}, T.foot(), r10_2yxyyyyyyyyyyym(), Nil{})):
  C.gap_ok(4n, Game.South{}, B.Of{B.Sand{}}, r10_2yxyyyyyyyyyyyx(), r10_2yxyyyyyyyyyyyy(), T.foot(), r10_2yxyyyyyyyyyyym(), Nil{}, r10_2yxyyyyyyyyyyyxm(), r10_2yxyyyyyyyyyyyym(), r10_2yxyyyyyyyyyyyxe(), r10_2yxyyyyyyyyyyyye(), r10_2yxyyyyyyyyyyyx_ok(), r10_2yxyyyyyyyyyyyy_ok())

def r10_2yxyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.To{3n}, r10_2yxyyyyyyyyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r10_2yxyyyyyyyyyyyx(), r10_2yxyyyyyyyyyyyy()}}, T.foot(), r10_2yxyyyyyyyyyym(), Nil{})):
  C.cut_ok(3n, B.To{3n}, r10_2yxyyyyyyyyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r10_2yxyyyyyyyyyyyx(), r10_2yxyyyyyyyyyyyy()}, T.foot(), r10_2yxyyyyyyyyyym(), Nil{}, r10_2yxyyyyyyyyyyxm(), r10_2yxyyyyyyyyyyym(), r10_2yxyyyyyyyyyyxe(), r10_2yxyyyyyyyyyyye(), r10_2yxyyyyyyyyyyx_ok(), r10_2yxyyyyyyyyyyy_ok())

def r10_2yxyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Aims{Game.South{}}, r10_2yxyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r10_2yxyyyyyyyyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r10_2yxyyyyyyyyyyyx(), r10_2yxyyyyyyyyyyyy()}}}, T.foot(), r10_2yxyyyyyyyyym(), Nil{})):
  C.cut_ok(3n, B.Aims{Game.South{}}, r10_2yxyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r10_2yxyyyyyyyyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r10_2yxyyyyyyyyyyyx(), r10_2yxyyyyyyyyyyyy()}}, T.foot(), r10_2yxyyyyyyyyym(), Nil{}, r10_2yxyyyyyyyyyxm(), r10_2yxyyyyyyyyyym(), r10_2yxyyyyyyyyyxe(), r10_2yxyyyyyyyyyye(), r10_2yxyyyyyyyyyx_ok(), r10_2yxyyyyyyyyyy_ok())

def r10_2yxyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Aims{Game.North{}}, r10_2yxyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r10_2yxyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r10_2yxyyyyyyyyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r10_2yxyyyyyyyyyyyx(), r10_2yxyyyyyyyyyyyy()}}}}, T.foot(), r10_2yxyyyyyyyym(), Nil{})):
  C.cut_ok(3n, B.Aims{Game.North{}}, r10_2yxyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r10_2yxyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r10_2yxyyyyyyyyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r10_2yxyyyyyyyyyyyx(), r10_2yxyyyyyyyyyyyy()}}}, T.foot(), r10_2yxyyyyyyyym(), Nil{}, r10_2yxyyyyyyyyxm(), r10_2yxyyyyyyyyym(), r10_2yxyyyyyyyyxe(), r10_2yxyyyyyyyyye(), r10_2yxyyyyyyyyx_ok(), r10_2yxyyyyyyyyy_ok())

def r10_2yxyyyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Aims{Game.East{}}, r10_2yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r10_2yxyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r10_2yxyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r10_2yxyyyyyyyyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r10_2yxyyyyyyyyyyyx(), r10_2yxyyyyyyyyyyyy()}}}}}, T.foot(), r10_2yxyyyyyyym(), Nil{})):
  C.cut_ok(3n, B.Aims{Game.East{}}, r10_2yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r10_2yxyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r10_2yxyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r10_2yxyyyyyyyyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r10_2yxyyyyyyyyyyyx(), r10_2yxyyyyyyyyyyyy()}}}}, T.foot(), r10_2yxyyyyyyym(), Nil{}, r10_2yxyyyyyyyxm(), r10_2yxyyyyyyyym(), r10_2yxyyyyyyyxe(), r10_2yxyyyyyyyye(), r10_2yxyyyyyyyx_ok(), r10_2yxyyyyyyyy_ok())

def r10_2yxyyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Passes{B.Sil{}}, r10_2yxyyyyyyx(), B.Cut{3n, B.Aims{Game.East{}}, r10_2yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r10_2yxyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r10_2yxyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r10_2yxyyyyyyyyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r10_2yxyyyyyyyyyyyx(), r10_2yxyyyyyyyyyyyy()}}}}}}, T.foot(), r10_2yxyyyyyym(), Nil{})):
  C.cut_ok(3n, B.Passes{B.Sil{}}, r10_2yxyyyyyyx(), B.Cut{3n, B.Aims{Game.East{}}, r10_2yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r10_2yxyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r10_2yxyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r10_2yxyyyyyyyyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r10_2yxyyyyyyyyyyyx(), r10_2yxyyyyyyyyyyyy()}}}}}, T.foot(), r10_2yxyyyyyym(), Nil{}, r10_2yxyyyyyyxm(), r10_2yxyyyyyyym(), r10_2yxyyyyyyxe(), r10_2yxyyyyyyye(), r10_2yxyyyyyyx_ok(), r10_2yxyyyyyyy_ok())

def r10_2yxyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Points{Game.South{}}, r10_2yxyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r10_2yxyyyyyyx(), B.Cut{3n, B.Aims{Game.East{}}, r10_2yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r10_2yxyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r10_2yxyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r10_2yxyyyyyyyyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r10_2yxyyyyyyyyyyyx(), r10_2yxyyyyyyyyyyyy()}}}}}}}, T.foot(), r10_2yxyyyyym(), Nil{})):
  C.cut_ok(3n, B.Points{Game.South{}}, r10_2yxyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r10_2yxyyyyyyx(), B.Cut{3n, B.Aims{Game.East{}}, r10_2yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r10_2yxyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r10_2yxyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r10_2yxyyyyyyyyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r10_2yxyyyyyyyyyyyx(), r10_2yxyyyyyyyyyyyy()}}}}}}, T.foot(), r10_2yxyyyyym(), Nil{}, r10_2yxyyyyyxm(), r10_2yxyyyyyym(), r10_2yxyyyyyxe(), r10_2yxyyyyyye(), r10_2yxyyyyyx_ok(), r10_2yxyyyyyy_ok())

def r10_2yxyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Points{Game.West{}}, r10_2yxyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r10_2yxyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r10_2yxyyyyyyx(), B.Cut{3n, B.Aims{Game.East{}}, r10_2yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r10_2yxyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r10_2yxyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r10_2yxyyyyyyyyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r10_2yxyyyyyyyyyyyx(), r10_2yxyyyyyyyyyyyy()}}}}}}}}, T.foot(), r10_2yxyyyym(), Nil{})):
  C.cut_ok(3n, B.Points{Game.West{}}, r10_2yxyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r10_2yxyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r10_2yxyyyyyyx(), B.Cut{3n, B.Aims{Game.East{}}, r10_2yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r10_2yxyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r10_2yxyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r10_2yxyyyyyyyyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r10_2yxyyyyyyyyyyyx(), r10_2yxyyyyyyyyyyyy()}}}}}}}, T.foot(), r10_2yxyyyym(), Nil{}, r10_2yxyyyyxm(), r10_2yxyyyyym(), r10_2yxyyyyxe(), r10_2yxyyyyye(), r10_2yxyyyyx_ok(), r10_2yxyyyyy_ok())

def r10_2yxyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Points{Game.East{}}, r10_2yxyyyx(), B.Cut{3n, B.Points{Game.West{}}, r10_2yxyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r10_2yxyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r10_2yxyyyyyyx(), B.Cut{3n, B.Aims{Game.East{}}, r10_2yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r10_2yxyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r10_2yxyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r10_2yxyyyyyyyyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r10_2yxyyyyyyyyyyyx(), r10_2yxyyyyyyyyyyyy()}}}}}}}}}, T.foot(), r10_2yxyyym(), Nil{})):
  C.cut_ok(3n, B.Points{Game.East{}}, r10_2yxyyyx(), B.Cut{3n, B.Points{Game.West{}}, r10_2yxyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r10_2yxyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r10_2yxyyyyyyx(), B.Cut{3n, B.Aims{Game.East{}}, r10_2yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r10_2yxyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r10_2yxyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r10_2yxyyyyyyyyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r10_2yxyyyyyyyyyyyx(), r10_2yxyyyyyyyyyyyy()}}}}}}}}, T.foot(), r10_2yxyyym(), Nil{}, r10_2yxyyyxm(), r10_2yxyyyym(), r10_2yxyyyxe(), r10_2yxyyyye(), r10_2yxyyyx_ok(), r10_2yxyyyy_ok())

def r10_2yxyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Ends{}, r10_2yxyyx(), B.Cut{3n, B.Points{Game.East{}}, r10_2yxyyyx(), B.Cut{3n, B.Points{Game.West{}}, r10_2yxyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r10_2yxyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r10_2yxyyyyyyx(), B.Cut{3n, B.Aims{Game.East{}}, r10_2yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r10_2yxyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r10_2yxyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r10_2yxyyyyyyyyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r10_2yxyyyyyyyyyyyx(), r10_2yxyyyyyyyyyyyy()}}}}}}}}}}, T.foot(), r10_2yxyym(), Nil{})):
  C.cut_ok(3n, B.Ends{}, r10_2yxyyx(), B.Cut{3n, B.Points{Game.East{}}, r10_2yxyyyx(), B.Cut{3n, B.Points{Game.West{}}, r10_2yxyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r10_2yxyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r10_2yxyyyyyyx(), B.Cut{3n, B.Aims{Game.East{}}, r10_2yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r10_2yxyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r10_2yxyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r10_2yxyyyyyyyyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r10_2yxyyyyyyyyyyyx(), r10_2yxyyyyyyyyyyyy()}}}}}}}}}, T.foot(), r10_2yxyym(), Nil{}, r10_2yxyyxm(), r10_2yxyyym(), r10_2yxyyxe(), r10_2yxyyye(), r10_2yxyyx_ok(), r10_2yxyyy_ok())

def r10_2yxy_ok() -> M.Yes(B.check(B.Cut{3n, B.Crosses{}, r10_2yxyx(), B.Cut{3n, B.Ends{}, r10_2yxyyx(), B.Cut{3n, B.Points{Game.East{}}, r10_2yxyyyx(), B.Cut{3n, B.Points{Game.West{}}, r10_2yxyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r10_2yxyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r10_2yxyyyyyyx(), B.Cut{3n, B.Aims{Game.East{}}, r10_2yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r10_2yxyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r10_2yxyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r10_2yxyyyyyyyyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r10_2yxyyyyyyyyyyyx(), r10_2yxyyyyyyyyyyyy()}}}}}}}}}}}, T.foot(), r10_2yxym(), Nil{})):
  C.cut_ok(3n, B.Crosses{}, r10_2yxyx(), B.Cut{3n, B.Ends{}, r10_2yxyyx(), B.Cut{3n, B.Points{Game.East{}}, r10_2yxyyyx(), B.Cut{3n, B.Points{Game.West{}}, r10_2yxyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r10_2yxyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r10_2yxyyyyyyx(), B.Cut{3n, B.Aims{Game.East{}}, r10_2yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r10_2yxyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r10_2yxyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r10_2yxyyyyyyyyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r10_2yxyyyyyyyyyyyx(), r10_2yxyyyyyyyyyyyy()}}}}}}}}}}, T.foot(), r10_2yxym(), Nil{}, r10_2yxyxm(), r10_2yxyym(), r10_2yxyxe(), r10_2yxyye(), r10_2yxyx_ok(), r10_2yxyy_ok())

def r10_2yx_ok() -> M.Yes(B.check(B.Cut{0n, B.To{2n}, r10_2yxx(), B.Cut{3n, B.Crosses{}, r10_2yxyx(), B.Cut{3n, B.Ends{}, r10_2yxyyx(), B.Cut{3n, B.Points{Game.East{}}, r10_2yxyyyx(), B.Cut{3n, B.Points{Game.West{}}, r10_2yxyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r10_2yxyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r10_2yxyyyyyyx(), B.Cut{3n, B.Aims{Game.East{}}, r10_2yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r10_2yxyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r10_2yxyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r10_2yxyyyyyyyyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r10_2yxyyyyyyyyyyyx(), r10_2yxyyyyyyyyyyyy()}}}}}}}}}}}}, T.foot(), r10_2yxm(), Nil{})):
  C.cut_ok(0n, B.To{2n}, r10_2yxx(), B.Cut{3n, B.Crosses{}, r10_2yxyx(), B.Cut{3n, B.Ends{}, r10_2yxyyx(), B.Cut{3n, B.Points{Game.East{}}, r10_2yxyyyx(), B.Cut{3n, B.Points{Game.West{}}, r10_2yxyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r10_2yxyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r10_2yxyyyyyyx(), B.Cut{3n, B.Aims{Game.East{}}, r10_2yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r10_2yxyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r10_2yxyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r10_2yxyyyyyyyyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r10_2yxyyyyyyyyyyyx(), r10_2yxyyyyyyyyyyyy()}}}}}}}}}}}, T.foot(), r10_2yxm(), Nil{}, r10_2yxxm(), r10_2yxym(), r10_2yxxe(), r10_2yxye(), r10_2yxx_ok(), r10_2yxy_ok())

def r10_2yym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_2yye() -> {r10_2yym() == B.cut(r10_2ym(), 2n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r10_2yy() -> B.Tree:
  B.Full{}

def r10_2yy_ok() -> M.Yes(B.check(r10_2yy(), T.foot(), r10_2yym(), Nil{})):
  {==}

def r10_2y_ok() -> M.Yes(B.check(B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_2yxx(), B.Cut{3n, B.Crosses{}, r10_2yxyx(), B.Cut{3n, B.Ends{}, r10_2yxyyx(), B.Cut{3n, B.Points{Game.East{}}, r10_2yxyyyx(), B.Cut{3n, B.Points{Game.West{}}, r10_2yxyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r10_2yxyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r10_2yxyyyyyyx(), B.Cut{3n, B.Aims{Game.East{}}, r10_2yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r10_2yxyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r10_2yxyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r10_2yxyyyyyyyyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r10_2yxyyyyyyyyyyyx(), r10_2yxyyyyyyyyyyyy()}}}}}}}}}}}}, r10_2yy()}, T.foot(), r10_2ym(), Nil{})):
  C.cut_ok(2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_2yxx(), B.Cut{3n, B.Crosses{}, r10_2yxyx(), B.Cut{3n, B.Ends{}, r10_2yxyyx(), B.Cut{3n, B.Points{Game.East{}}, r10_2yxyyyx(), B.Cut{3n, B.Points{Game.West{}}, r10_2yxyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r10_2yxyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r10_2yxyyyyyyx(), B.Cut{3n, B.Aims{Game.East{}}, r10_2yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r10_2yxyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r10_2yxyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r10_2yxyyyyyyyyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r10_2yxyyyyyyyyyyyx(), r10_2yxyyyyyyyyyyyy()}}}}}}}}}}}}, r10_2yy(), T.foot(), r10_2ym(), Nil{}, r10_2yxm(), r10_2yym(), r10_2yxe(), r10_2yye(), r10_2yx_ok(), r10_2yy_ok())

def r10_2_ok() -> M.Yes(B.check(B.Cut{3n, B.Dead{}, B.Cut{1n, B.Belts{}, r10_2xx(), B.Cut{1n, B.Passes{B.Sil{}}, r10_2xyx(), B.Cut{2n, B.Dead{}, r10_2xyyx(), B.Cut{2n, B.Crosses{}, r10_2xyyyx(), B.Cut{2n, B.Ends{}, r10_2xyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_2xyyyyyx(), r10_2xyyyyyy()}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_2yxx(), B.Cut{3n, B.Crosses{}, r10_2yxyx(), B.Cut{3n, B.Ends{}, r10_2yxyyx(), B.Cut{3n, B.Points{Game.East{}}, r10_2yxyyyx(), B.Cut{3n, B.Points{Game.West{}}, r10_2yxyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r10_2yxyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r10_2yxyyyyyyx(), B.Cut{3n, B.Aims{Game.East{}}, r10_2yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r10_2yxyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r10_2yxyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r10_2yxyyyyyyyyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r10_2yxyyyyyyyyyyyx(), r10_2yxyyyyyyyyyyyy()}}}}}}}}}}}}, r10_2yy()}}, T.foot(), r10_2m(), Nil{})):
  C.cut_ok(3n, B.Dead{}, B.Cut{1n, B.Belts{}, r10_2xx(), B.Cut{1n, B.Passes{B.Sil{}}, r10_2xyx(), B.Cut{2n, B.Dead{}, r10_2xyyx(), B.Cut{2n, B.Crosses{}, r10_2xyyyx(), B.Cut{2n, B.Ends{}, r10_2xyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_2xyyyyyx(), r10_2xyyyyyy()}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_2yxx(), B.Cut{3n, B.Crosses{}, r10_2yxyx(), B.Cut{3n, B.Ends{}, r10_2yxyyx(), B.Cut{3n, B.Points{Game.East{}}, r10_2yxyyyx(), B.Cut{3n, B.Points{Game.West{}}, r10_2yxyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r10_2yxyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r10_2yxyyyyyyx(), B.Cut{3n, B.Aims{Game.East{}}, r10_2yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r10_2yxyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r10_2yxyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r10_2yxyyyyyyyyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r10_2yxyyyyyyyyyyyx(), r10_2yxyyyyyyyyyyyy()}}}}}}}}}}}}, r10_2yy()}, T.foot(), r10_2m(), Nil{}, r10_2xm(), r10_2ym(), r10_2xe(), r10_2ye(), r10_2x_ok(), r10_2y_ok())

def r10_3m() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{5n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_3e() -> {r10_3m() == B.meld(T.a10(), T.b3()) : +List<B.Mask>}:
  {==}

def r10_3xm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{5n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_3xe() -> {r10_3xm() == B.cut(r10_3m(), 3n, B.To{5n}, True{}) : +List<B.Mask>}:
  {==}

def r10_3x() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 1n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}, B.Full{}}

def r10_3x_ok() -> M.Yes(B.check(r10_3x(), T.foot(), r10_3xm(), Nil{})):
  {==}

def r10_3ym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{5n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_3ye() -> {r10_3ym() == B.cut(r10_3m(), 3n, B.To{5n}, False{}) : +List<B.Mask>}:
  {==}

def r10_3yxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{5n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_3yxe() -> {r10_3yxm() == B.cut(r10_3ym(), 2n, B.Links{}, True{}) : +List<B.Mask>}:
  {==}

def r10_3yx() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, B.Cut{0n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{0n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{0n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{0n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{0n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Cut{0n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{0n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{0n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{0n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Cut{0n, B.Links{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Sand{}, 0n}}}}}}}, B.Full{}}

def r10_3yx_ok() -> M.Yes(B.check(r10_3yx(), T.foot(), r10_3yxm(), Nil{})):
  {==}

def r10_3yym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{5n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_3yye() -> {r10_3yym() == B.cut(r10_3ym(), 2n, B.Links{}, False{}) : +List<B.Mask>}:
  {==}

def r10_3yy() -> B.Tree:
  B.Cut{0n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{0n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{0n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{0n, B.Unls{}, B.Starve{B.Coal{}, 3n}, B.Cut{0n, B.Links{}, B.Cut{0n, B.To{2n}, B.Starve{B.Coal{}, 3n}, B.Cut{1n, B.Sorts{}, B.Starve{B.Coal{}, 3n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 3n}, B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, B.Cut{1n, B.Hubs{}, B.Leak{B.Sand{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Cut{1n, B.Overs{}, B.Leak{B.Sand{}, [B.At{1n, Game.South{}, 1n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Leak{B.Sand{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}}}, B.Cut{1n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{1n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{1n, B.Ends{}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Dead{}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Cut{3n, B.Aims{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Aims{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Aims{Game.West{}}, B.Starve{B.Sil{}, 1n}, B.Starve{B.Coal{}, 0n}}}}, B.Starve{B.Coal{}, 0n}}}}}}}}, B.Full{}}}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}}, B.Starve{B.Sand{}, 0n}}}}}}}}, B.Starve{B.Coal{}, 3n}}}}}}

def r10_3yy_ok() -> M.Yes(B.check(r10_3yy(), T.foot(), r10_3yym(), Nil{})):
  {==}

def r10_3y_ok() -> M.Yes(B.check(B.Cut{2n, B.Links{}, r10_3yx(), r10_3yy()}, T.foot(), r10_3ym(), Nil{})):
  C.cut_ok(2n, B.Links{}, r10_3yx(), r10_3yy(), T.foot(), r10_3ym(), Nil{}, r10_3yxm(), r10_3yym(), r10_3yxe(), r10_3yye(), r10_3yx_ok(), r10_3yy_ok())

def r10_3_ok() -> M.Yes(B.check(B.Cut{3n, B.To{5n}, r10_3x(), B.Cut{2n, B.Links{}, r10_3yx(), r10_3yy()}}, T.foot(), r10_3m(), Nil{})):
  C.cut_ok(3n, B.To{5n}, r10_3x(), B.Cut{2n, B.Links{}, r10_3yx(), r10_3yy()}, T.foot(), r10_3m(), Nil{}, r10_3xm(), r10_3ym(), r10_3xe(), r10_3ye(), r10_3x_ok(), r10_3y_ok())

def r10_4m() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_4e() -> {r10_4m() == B.meld(T.a10(), T.b4()) : +List<B.Mask>}:
  {==}

def r10_4xm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_4xe() -> {r10_4xm() == B.cut(r10_4m(), 3n, B.Frees{}, True{}) : +List<B.Mask>}:
  {==}

def r10_4x() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}, B.Full{}}

def r10_4x_ok() -> M.Yes(B.check(r10_4x(), T.foot(), r10_4xm(), Nil{})):
  {==}

def r10_4ym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_4ye() -> {r10_4ym() == B.cut(r10_4m(), 3n, B.Frees{}, False{}) : +List<B.Mask>}:
  {==}

def r10_4yxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Unl{False{}, True{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_4yxe() -> {r10_4yxm() == B.cut(r10_4ym(), 3n, B.Lets{B.Sand{}}, True{}) : +List<B.Mask>}:
  {==}

def r10_4yx() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 1n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}, B.Full{}}

def r10_4yx_ok() -> M.Yes(B.check(r10_4yx(), T.foot(), r10_4yxm(), Nil{})):
  {==}

def r10_4yym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_4yye() -> {r10_4yym() == B.cut(r10_4ym(), 3n, B.Lets{B.Sand{}}, False{}) : +List<B.Mask>}:
  {==}

def r10_4yyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Unl{True{}, False{}, False{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_4yyxe() -> {r10_4yyxm() == B.cut(r10_4yym(), 3n, B.Lets{B.Coal{}}, True{}) : +List<B.Mask>}:
  {==}

def r10_4yyx() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{1n, B.Belts{}, B.Starve{B.Sand{}, 1n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}, B.Full{}}

def r10_4yyx_ok() -> M.Yes(B.check(r10_4yyx(), T.foot(), r10_4yyxm(), Nil{})):
  {==}

def r10_4yyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{False{}, False{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_4yyye() -> {r10_4yyym() == B.cut(r10_4yym(), 3n, B.Lets{B.Coal{}}, False{}) : +List<B.Mask>}:
  {==}

def r10_4yyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Tray{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_4yyyxe() -> {r10_4yyyxm() == B.cut(r10_4yyym(), 3n, B.Trays{}, True{}) : +List<B.Mask>}:
  {==}

def r10_4yyyx() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}, B.Full{}}

def r10_4yyyx_ok() -> M.Yes(B.check(r10_4yyyx(), T.foot(), r10_4yyyxm(), Nil{})):
  {==}

def r10_4yyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{False{}, False{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_4yyyye() -> {r10_4yyyym() == B.cut(r10_4yyym(), 3n, B.Trays{}, False{}) : +List<B.Mask>}:
  {==}

def r10_4yyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_4yyyyxe() -> {r10_4yyyyxm() == B.cut(r10_4yyyym(), 3n, B.Ends{}, True{}) : +List<B.Mask>}:
  {==}

def r10_4yyyyx() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}, B.Full{}}

def r10_4yyyyx_ok() -> M.Yes(B.check(r10_4yyyyx(), T.foot(), r10_4yyyyxm(), Nil{})):
  {==}

def r10_4yyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{False{}, False{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_4yyyyye() -> {r10_4yyyyym() == B.cut(r10_4yyyym(), 3n, B.Ends{}, False{}) : +List<B.Mask>}:
  {==}

def r10_4yyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_4yyyyyxe() -> {r10_4yyyyyxm() == B.cut(r10_4yyyyym(), 3n, B.Overs{}, True{}) : +List<B.Mask>}:
  {==}

def r10_4yyyyyx() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}, B.Full{}}

def r10_4yyyyyx_ok() -> M.Yes(B.check(r10_4yyyyyx(), T.foot(), r10_4yyyyyxm(), Nil{})):
  {==}

def r10_4yyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{False{}, False{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_4yyyyyye() -> {r10_4yyyyyym() == B.cut(r10_4yyyyym(), 3n, B.Overs{}, False{}) : +List<B.Mask>}:
  {==}

def r10_4yyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_4yyyyyyxe() -> {r10_4yyyyyyxm() == B.cut(r10_4yyyyyym(), 3n, B.To{5n}, True{}) : +List<B.Mask>}:
  {==}

def r10_4yyyyyyx() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 1n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}, B.Full{}}

def r10_4yyyyyyx_ok() -> M.Yes(B.check(r10_4yyyyyyx(), T.foot(), r10_4yyyyyyxm(), Nil{})):
  {==}

def r10_4yyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{False{}, False{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_4yyyyyyye() -> {r10_4yyyyyyym() == B.cut(r10_4yyyyyym(), 3n, B.To{5n}, False{}) : +List<B.Mask>}:
  {==}

def r10_4yyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{2n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_4yyyyyyyxe() -> {r10_4yyyyyyyxm() == B.cut(r10_4yyyyyyym(), 3n, B.To{2n}, True{}) : +List<B.Mask>}:
  {==}

def r10_4yyyyyyyx() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 1n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}, B.Full{}}

def r10_4yyyyyyyx_ok() -> M.Yes(B.check(r10_4yyyyyyyx(), T.foot(), r10_4yyyyyyyxm(), Nil{})):
  {==}

def r10_4yyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{False{}, False{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_4yyyyyyyye() -> {r10_4yyyyyyyym() == B.cut(r10_4yyyyyyym(), 3n, B.To{2n}, False{}) : +List<B.Mask>}:
  {==}

def r10_4yyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_4yyyyyyyyxe() -> {r10_4yyyyyyyyxm() == B.cut(r10_4yyyyyyyym(), 3n, B.To{1n}, True{}) : +List<B.Mask>}:
  {==}

def r10_4yyyyyyyyxxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_4yyyyyyyyxxe() -> {r10_4yyyyyyyyxxm() == B.cut(r10_4yyyyyyyyxm(), 2n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r10_4yyyyyyyyxxxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_4yyyyyyyyxxxe() -> {r10_4yyyyyyyyxxxm() == B.cut(r10_4yyyyyyyyxxm(), 0n, B.To{2n}, True{}) : +List<B.Mask>}:
  {==}

def r10_4yyyyyyyyxxx() -> B.Tree:
  B.Starve{B.Sil{}, 0n}

def r10_4yyyyyyyyxxx_ok() -> M.Yes(B.check(r10_4yyyyyyyyxxx(), T.foot(), r10_4yyyyyyyyxxxm(), Nil{})):
  {==}

def r10_4yyyyyyyyxxym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_4yyyyyyyyxxye() -> {r10_4yyyyyyyyxxym() == B.cut(r10_4yyyyyyyyxxm(), 0n, B.To{2n}, False{}) : +List<B.Mask>}:
  {==}

def r10_4yyyyyyyyxxyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Belt{Game.West{}}, B.Arm{Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_4yyyyyyyyxxyxe() -> {r10_4yyyyyyyyxxyxm() == B.cut(r10_4yyyyyyyyxxym(), 1n, B.Belts{}, True{}) : +List<B.Mask>}:
  {==}

def r10_4yyyyyyyyxxyx() -> B.Tree:
  B.Starve{B.Coal{}, 1n}

def r10_4yyyyyyyyxxyx_ok() -> M.Yes(B.check(r10_4yyyyyyyyxxyx(), T.foot(), r10_4yyyyyyyyxxyxm(), Nil{})):
  {==}

def r10_4yyyyyyyyxxyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_4yyyyyyyyxxyye() -> {r10_4yyyyyyyyxxyym() == B.cut(r10_4yyyyyyyyxxym(), 1n, B.Belts{}, False{}) : +List<B.Mask>}:
  {==}

def r10_4yyyyyyyyxxyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_4yyyyyyyyxxyyxe() -> {r10_4yyyyyyyyxxyyxm() == B.gap(r10_4yyyyyyyyxxyym(), 1n, Game.North{}, B.Of{B.Sand{}}, True{}) : +List<B.Mask>}:
  {==}

def r10_4yyyyyyyyxxyyx() -> B.Tree:
  B.Cut{1n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{0n, B.Hubs{}, B.Leak{B.Sand{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Cut{0n, B.Overs{}, B.Leak{B.Sand{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.South{}, 1n}]}, B.Cut{0n, B.Belts{}, B.Leak{B.Sand{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Cut{0n, B.Trays{}, B.Leak{B.Sand{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Cut{0n, B.Passes{B.Sand{}}, B.Leak{B.Sand{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.South{}, 1n}]}, B.Cut{1n, B.Ends{}, B.Cut{0n, B.Links{}, B.Starve{B.Sil{}, 1n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Cut{0n, B.Passes{B.Coal{}}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{0n, Game.South{}, 1n}]}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 2n}}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 2n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{5n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 2n}}}}}}, B.Starve{B.Sand{}, 2n}}}}}}, B.Starve{B.Coal{}, 0n}}}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}

def r10_4yyyyyyyyxxyyx_ok() -> M.Yes(B.check(r10_4yyyyyyyyxxyyx(), T.foot(), r10_4yyyyyyyyxxyyxm(), Nil{})):
  {==}

def r10_4yyyyyyyyxxyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_4yyyyyyyyxxyyye() -> {r10_4yyyyyyyyxxyyym() == B.gap(r10_4yyyyyyyyxxyym(), 1n, Game.North{}, B.Of{B.Sand{}}, False{}) : +List<B.Mask>}:
  {==}

def r10_4yyyyyyyyxxyyy() -> B.Tree:
  B.Cut{1n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{1n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{1n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{1n, B.Ends{}, B.Cut{0n, B.Links{}, B.Starve{B.Sil{}, 1n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Cut{0n, B.Hubs{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Cut{0n, B.Overs{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.South{}, 1n}]}, B.Cut{0n, B.Belts{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Cut{0n, B.Trays{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}]}, B.Cut{0n, B.Passes{B.Coal{}}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.South{}, 1n}]}, B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, B.Cut{0n, B.Passes{B.Sand{}}, B.Leak{B.Sand{}, [B.At{3n, Game.East{}, 0n}, B.At{1n, Game.East{}, 0n}, B.At{0n, Game.South{}, 1n}]}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 2n}}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 2n}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{5n, B.Unls{}, B.Starve{B.Coal{}, 2n}, B.Cut{5n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{5n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 2n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 2n}}}}}}, B.Starve{B.Sand{}, 2n}}}}}}, B.Starve{B.Sand{}, 0n}}}}}}}}}}}, B.Starve{B.Sand{}, 0n}}}}}

def r10_4yyyyyyyyxxyyy_ok() -> M.Yes(B.check(r10_4yyyyyyyyxxyyy(), T.foot(), r10_4yyyyyyyyxxyyym(), Nil{})):
  {==}

def r10_4yyyyyyyyxxyy_ok() -> M.Yes(B.check(B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_4yyyyyyyyxxyyx(), r10_4yyyyyyyyxxyyy()}, T.foot(), r10_4yyyyyyyyxxyym(), Nil{})):
  C.gap_ok(1n, Game.North{}, B.Of{B.Sand{}}, r10_4yyyyyyyyxxyyx(), r10_4yyyyyyyyxxyyy(), T.foot(), r10_4yyyyyyyyxxyym(), Nil{}, r10_4yyyyyyyyxxyyxm(), r10_4yyyyyyyyxxyyym(), r10_4yyyyyyyyxxyyxe(), r10_4yyyyyyyyxxyyye(), r10_4yyyyyyyyxxyyx_ok(), r10_4yyyyyyyyxxyyy_ok())

def r10_4yyyyyyyyxxy_ok() -> M.Yes(B.check(B.Cut{1n, B.Belts{}, r10_4yyyyyyyyxxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_4yyyyyyyyxxyyx(), r10_4yyyyyyyyxxyyy()}}, T.foot(), r10_4yyyyyyyyxxym(), Nil{})):
  C.cut_ok(1n, B.Belts{}, r10_4yyyyyyyyxxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_4yyyyyyyyxxyyx(), r10_4yyyyyyyyxxyyy()}, T.foot(), r10_4yyyyyyyyxxym(), Nil{}, r10_4yyyyyyyyxxyxm(), r10_4yyyyyyyyxxyym(), r10_4yyyyyyyyxxyxe(), r10_4yyyyyyyyxxyye(), r10_4yyyyyyyyxxyx_ok(), r10_4yyyyyyyyxxyy_ok())

def r10_4yyyyyyyyxx_ok() -> M.Yes(B.check(B.Cut{0n, B.To{2n}, r10_4yyyyyyyyxxx(), B.Cut{1n, B.Belts{}, r10_4yyyyyyyyxxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_4yyyyyyyyxxyyx(), r10_4yyyyyyyyxxyyy()}}}, T.foot(), r10_4yyyyyyyyxxm(), Nil{})):
  C.cut_ok(0n, B.To{2n}, r10_4yyyyyyyyxxx(), B.Cut{1n, B.Belts{}, r10_4yyyyyyyyxxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_4yyyyyyyyxxyyx(), r10_4yyyyyyyyxxyyy()}}, T.foot(), r10_4yyyyyyyyxxm(), Nil{}, r10_4yyyyyyyyxxxm(), r10_4yyyyyyyyxxym(), r10_4yyyyyyyyxxxe(), r10_4yyyyyyyyxxye(), r10_4yyyyyyyyxxx_ok(), r10_4yyyyyyyyxxy_ok())

def r10_4yyyyyyyyxym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_4yyyyyyyyxye() -> {r10_4yyyyyyyyxym() == B.cut(r10_4yyyyyyyyxm(), 2n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r10_4yyyyyyyyxy() -> B.Tree:
  B.Full{}

def r10_4yyyyyyyyxy_ok() -> M.Yes(B.check(r10_4yyyyyyyyxy(), T.foot(), r10_4yyyyyyyyxym(), Nil{})):
  {==}

def r10_4yyyyyyyyx_ok() -> M.Yes(B.check(B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_4yyyyyyyyxxx(), B.Cut{1n, B.Belts{}, r10_4yyyyyyyyxxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_4yyyyyyyyxxyyx(), r10_4yyyyyyyyxxyyy()}}}, r10_4yyyyyyyyxy()}, T.foot(), r10_4yyyyyyyyxm(), Nil{})):
  C.cut_ok(2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_4yyyyyyyyxxx(), B.Cut{1n, B.Belts{}, r10_4yyyyyyyyxxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_4yyyyyyyyxxyyx(), r10_4yyyyyyyyxxyyy()}}}, r10_4yyyyyyyyxy(), T.foot(), r10_4yyyyyyyyxm(), Nil{}, r10_4yyyyyyyyxxm(), r10_4yyyyyyyyxym(), r10_4yyyyyyyyxxe(), r10_4yyyyyyyyxye(), r10_4yyyyyyyyxx_ok(), r10_4yyyyyyyyxy_ok())

def r10_4yyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{False{}, False{}, True{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_4yyyyyyyyye() -> {r10_4yyyyyyyyym() == B.cut(r10_4yyyyyyyym(), 3n, B.To{1n}, False{}) : +List<B.Mask>}:
  {==}

def r10_4yyyyyyyyy() -> B.Tree:
  B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, B.Cut{0n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{0n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{0n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{0n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{0n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Cut{0n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{0n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{0n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{0n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Cut{0n, B.Links{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Sand{}, 0n}}}}}}}

def r10_4yyyyyyyyy_ok() -> M.Yes(B.check(r10_4yyyyyyyyy(), T.foot(), r10_4yyyyyyyyym(), Nil{})):
  {==}

def r10_4yyyyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.To{1n}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_4yyyyyyyyxxx(), B.Cut{1n, B.Belts{}, r10_4yyyyyyyyxxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_4yyyyyyyyxxyyx(), r10_4yyyyyyyyxxyyy()}}}, r10_4yyyyyyyyxy()}, r10_4yyyyyyyyy()}, T.foot(), r10_4yyyyyyyym(), Nil{})):
  C.cut_ok(3n, B.To{1n}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_4yyyyyyyyxxx(), B.Cut{1n, B.Belts{}, r10_4yyyyyyyyxxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_4yyyyyyyyxxyyx(), r10_4yyyyyyyyxxyyy()}}}, r10_4yyyyyyyyxy()}, r10_4yyyyyyyyy(), T.foot(), r10_4yyyyyyyym(), Nil{}, r10_4yyyyyyyyxm(), r10_4yyyyyyyyym(), r10_4yyyyyyyyxe(), r10_4yyyyyyyyye(), r10_4yyyyyyyyx_ok(), r10_4yyyyyyyyy_ok())

def r10_4yyyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.To{2n}, r10_4yyyyyyyx(), B.Cut{3n, B.To{1n}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_4yyyyyyyyxxx(), B.Cut{1n, B.Belts{}, r10_4yyyyyyyyxxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_4yyyyyyyyxxyyx(), r10_4yyyyyyyyxxyyy()}}}, r10_4yyyyyyyyxy()}, r10_4yyyyyyyyy()}}, T.foot(), r10_4yyyyyyym(), Nil{})):
  C.cut_ok(3n, B.To{2n}, r10_4yyyyyyyx(), B.Cut{3n, B.To{1n}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_4yyyyyyyyxxx(), B.Cut{1n, B.Belts{}, r10_4yyyyyyyyxxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_4yyyyyyyyxxyyx(), r10_4yyyyyyyyxxyyy()}}}, r10_4yyyyyyyyxy()}, r10_4yyyyyyyyy()}, T.foot(), r10_4yyyyyyym(), Nil{}, r10_4yyyyyyyxm(), r10_4yyyyyyyym(), r10_4yyyyyyyxe(), r10_4yyyyyyyye(), r10_4yyyyyyyx_ok(), r10_4yyyyyyyy_ok())

def r10_4yyyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.To{5n}, r10_4yyyyyyx(), B.Cut{3n, B.To{2n}, r10_4yyyyyyyx(), B.Cut{3n, B.To{1n}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_4yyyyyyyyxxx(), B.Cut{1n, B.Belts{}, r10_4yyyyyyyyxxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_4yyyyyyyyxxyyx(), r10_4yyyyyyyyxxyyy()}}}, r10_4yyyyyyyyxy()}, r10_4yyyyyyyyy()}}}, T.foot(), r10_4yyyyyym(), Nil{})):
  C.cut_ok(3n, B.To{5n}, r10_4yyyyyyx(), B.Cut{3n, B.To{2n}, r10_4yyyyyyyx(), B.Cut{3n, B.To{1n}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_4yyyyyyyyxxx(), B.Cut{1n, B.Belts{}, r10_4yyyyyyyyxxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_4yyyyyyyyxxyyx(), r10_4yyyyyyyyxxyyy()}}}, r10_4yyyyyyyyxy()}, r10_4yyyyyyyyy()}}, T.foot(), r10_4yyyyyym(), Nil{}, r10_4yyyyyyxm(), r10_4yyyyyyym(), r10_4yyyyyyxe(), r10_4yyyyyyye(), r10_4yyyyyyx_ok(), r10_4yyyyyyy_ok())

def r10_4yyyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Overs{}, r10_4yyyyyx(), B.Cut{3n, B.To{5n}, r10_4yyyyyyx(), B.Cut{3n, B.To{2n}, r10_4yyyyyyyx(), B.Cut{3n, B.To{1n}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_4yyyyyyyyxxx(), B.Cut{1n, B.Belts{}, r10_4yyyyyyyyxxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_4yyyyyyyyxxyyx(), r10_4yyyyyyyyxxyyy()}}}, r10_4yyyyyyyyxy()}, r10_4yyyyyyyyy()}}}}, T.foot(), r10_4yyyyym(), Nil{})):
  C.cut_ok(3n, B.Overs{}, r10_4yyyyyx(), B.Cut{3n, B.To{5n}, r10_4yyyyyyx(), B.Cut{3n, B.To{2n}, r10_4yyyyyyyx(), B.Cut{3n, B.To{1n}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_4yyyyyyyyxxx(), B.Cut{1n, B.Belts{}, r10_4yyyyyyyyxxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_4yyyyyyyyxxyyx(), r10_4yyyyyyyyxxyyy()}}}, r10_4yyyyyyyyxy()}, r10_4yyyyyyyyy()}}}, T.foot(), r10_4yyyyym(), Nil{}, r10_4yyyyyxm(), r10_4yyyyyym(), r10_4yyyyyxe(), r10_4yyyyyye(), r10_4yyyyyx_ok(), r10_4yyyyyy_ok())

def r10_4yyyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Ends{}, r10_4yyyyx(), B.Cut{3n, B.Overs{}, r10_4yyyyyx(), B.Cut{3n, B.To{5n}, r10_4yyyyyyx(), B.Cut{3n, B.To{2n}, r10_4yyyyyyyx(), B.Cut{3n, B.To{1n}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_4yyyyyyyyxxx(), B.Cut{1n, B.Belts{}, r10_4yyyyyyyyxxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_4yyyyyyyyxxyyx(), r10_4yyyyyyyyxxyyy()}}}, r10_4yyyyyyyyxy()}, r10_4yyyyyyyyy()}}}}}, T.foot(), r10_4yyyym(), Nil{})):
  C.cut_ok(3n, B.Ends{}, r10_4yyyyx(), B.Cut{3n, B.Overs{}, r10_4yyyyyx(), B.Cut{3n, B.To{5n}, r10_4yyyyyyx(), B.Cut{3n, B.To{2n}, r10_4yyyyyyyx(), B.Cut{3n, B.To{1n}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_4yyyyyyyyxxx(), B.Cut{1n, B.Belts{}, r10_4yyyyyyyyxxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_4yyyyyyyyxxyyx(), r10_4yyyyyyyyxxyyy()}}}, r10_4yyyyyyyyxy()}, r10_4yyyyyyyyy()}}}}, T.foot(), r10_4yyyym(), Nil{}, r10_4yyyyxm(), r10_4yyyyym(), r10_4yyyyxe(), r10_4yyyyye(), r10_4yyyyx_ok(), r10_4yyyyy_ok())

def r10_4yyy_ok() -> M.Yes(B.check(B.Cut{3n, B.Trays{}, r10_4yyyx(), B.Cut{3n, B.Ends{}, r10_4yyyyx(), B.Cut{3n, B.Overs{}, r10_4yyyyyx(), B.Cut{3n, B.To{5n}, r10_4yyyyyyx(), B.Cut{3n, B.To{2n}, r10_4yyyyyyyx(), B.Cut{3n, B.To{1n}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_4yyyyyyyyxxx(), B.Cut{1n, B.Belts{}, r10_4yyyyyyyyxxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_4yyyyyyyyxxyyx(), r10_4yyyyyyyyxxyyy()}}}, r10_4yyyyyyyyxy()}, r10_4yyyyyyyyy()}}}}}}, T.foot(), r10_4yyym(), Nil{})):
  C.cut_ok(3n, B.Trays{}, r10_4yyyx(), B.Cut{3n, B.Ends{}, r10_4yyyyx(), B.Cut{3n, B.Overs{}, r10_4yyyyyx(), B.Cut{3n, B.To{5n}, r10_4yyyyyyx(), B.Cut{3n, B.To{2n}, r10_4yyyyyyyx(), B.Cut{3n, B.To{1n}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_4yyyyyyyyxxx(), B.Cut{1n, B.Belts{}, r10_4yyyyyyyyxxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_4yyyyyyyyxxyyx(), r10_4yyyyyyyyxxyyy()}}}, r10_4yyyyyyyyxy()}, r10_4yyyyyyyyy()}}}}}, T.foot(), r10_4yyym(), Nil{}, r10_4yyyxm(), r10_4yyyym(), r10_4yyyxe(), r10_4yyyye(), r10_4yyyx_ok(), r10_4yyyy_ok())

def r10_4yy_ok() -> M.Yes(B.check(B.Cut{3n, B.Lets{B.Coal{}}, r10_4yyx(), B.Cut{3n, B.Trays{}, r10_4yyyx(), B.Cut{3n, B.Ends{}, r10_4yyyyx(), B.Cut{3n, B.Overs{}, r10_4yyyyyx(), B.Cut{3n, B.To{5n}, r10_4yyyyyyx(), B.Cut{3n, B.To{2n}, r10_4yyyyyyyx(), B.Cut{3n, B.To{1n}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_4yyyyyyyyxxx(), B.Cut{1n, B.Belts{}, r10_4yyyyyyyyxxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_4yyyyyyyyxxyyx(), r10_4yyyyyyyyxxyyy()}}}, r10_4yyyyyyyyxy()}, r10_4yyyyyyyyy()}}}}}}}, T.foot(), r10_4yym(), Nil{})):
  C.cut_ok(3n, B.Lets{B.Coal{}}, r10_4yyx(), B.Cut{3n, B.Trays{}, r10_4yyyx(), B.Cut{3n, B.Ends{}, r10_4yyyyx(), B.Cut{3n, B.Overs{}, r10_4yyyyyx(), B.Cut{3n, B.To{5n}, r10_4yyyyyyx(), B.Cut{3n, B.To{2n}, r10_4yyyyyyyx(), B.Cut{3n, B.To{1n}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_4yyyyyyyyxxx(), B.Cut{1n, B.Belts{}, r10_4yyyyyyyyxxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_4yyyyyyyyxxyyx(), r10_4yyyyyyyyxxyyy()}}}, r10_4yyyyyyyyxy()}, r10_4yyyyyyyyy()}}}}}}, T.foot(), r10_4yym(), Nil{}, r10_4yyxm(), r10_4yyym(), r10_4yyxe(), r10_4yyye(), r10_4yyx_ok(), r10_4yyy_ok())

def r10_4y_ok() -> M.Yes(B.check(B.Cut{3n, B.Lets{B.Sand{}}, r10_4yx(), B.Cut{3n, B.Lets{B.Coal{}}, r10_4yyx(), B.Cut{3n, B.Trays{}, r10_4yyyx(), B.Cut{3n, B.Ends{}, r10_4yyyyx(), B.Cut{3n, B.Overs{}, r10_4yyyyyx(), B.Cut{3n, B.To{5n}, r10_4yyyyyyx(), B.Cut{3n, B.To{2n}, r10_4yyyyyyyx(), B.Cut{3n, B.To{1n}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_4yyyyyyyyxxx(), B.Cut{1n, B.Belts{}, r10_4yyyyyyyyxxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_4yyyyyyyyxxyyx(), r10_4yyyyyyyyxxyyy()}}}, r10_4yyyyyyyyxy()}, r10_4yyyyyyyyy()}}}}}}}}, T.foot(), r10_4ym(), Nil{})):
  C.cut_ok(3n, B.Lets{B.Sand{}}, r10_4yx(), B.Cut{3n, B.Lets{B.Coal{}}, r10_4yyx(), B.Cut{3n, B.Trays{}, r10_4yyyx(), B.Cut{3n, B.Ends{}, r10_4yyyyx(), B.Cut{3n, B.Overs{}, r10_4yyyyyx(), B.Cut{3n, B.To{5n}, r10_4yyyyyyx(), B.Cut{3n, B.To{2n}, r10_4yyyyyyyx(), B.Cut{3n, B.To{1n}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_4yyyyyyyyxxx(), B.Cut{1n, B.Belts{}, r10_4yyyyyyyyxxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_4yyyyyyyyxxyyx(), r10_4yyyyyyyyxxyyy()}}}, r10_4yyyyyyyyxy()}, r10_4yyyyyyyyy()}}}}}}}, T.foot(), r10_4ym(), Nil{}, r10_4yxm(), r10_4yym(), r10_4yxe(), r10_4yye(), r10_4yx_ok(), r10_4yy_ok())

def r10_4_ok() -> M.Yes(B.check(B.Cut{3n, B.Frees{}, r10_4x(), B.Cut{3n, B.Lets{B.Sand{}}, r10_4yx(), B.Cut{3n, B.Lets{B.Coal{}}, r10_4yyx(), B.Cut{3n, B.Trays{}, r10_4yyyx(), B.Cut{3n, B.Ends{}, r10_4yyyyx(), B.Cut{3n, B.Overs{}, r10_4yyyyyx(), B.Cut{3n, B.To{5n}, r10_4yyyyyyx(), B.Cut{3n, B.To{2n}, r10_4yyyyyyyx(), B.Cut{3n, B.To{1n}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_4yyyyyyyyxxx(), B.Cut{1n, B.Belts{}, r10_4yyyyyyyyxxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_4yyyyyyyyxxyyx(), r10_4yyyyyyyyxxyyy()}}}, r10_4yyyyyyyyxy()}, r10_4yyyyyyyyy()}}}}}}}}}, T.foot(), r10_4m(), Nil{})):
  C.cut_ok(3n, B.Frees{}, r10_4x(), B.Cut{3n, B.Lets{B.Sand{}}, r10_4yx(), B.Cut{3n, B.Lets{B.Coal{}}, r10_4yyx(), B.Cut{3n, B.Trays{}, r10_4yyyx(), B.Cut{3n, B.Ends{}, r10_4yyyyx(), B.Cut{3n, B.Overs{}, r10_4yyyyyx(), B.Cut{3n, B.To{5n}, r10_4yyyyyyx(), B.Cut{3n, B.To{2n}, r10_4yyyyyyyx(), B.Cut{3n, B.To{1n}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_4yyyyyyyyxxx(), B.Cut{1n, B.Belts{}, r10_4yyyyyyyyxxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_4yyyyyyyyxxyyx(), r10_4yyyyyyyyxxyyy()}}}, r10_4yyyyyyyyxy()}, r10_4yyyyyyyyy()}}}}}}}}, T.foot(), r10_4m(), Nil{}, r10_4xm(), r10_4ym(), r10_4xe(), r10_4ye(), r10_4x_ok(), r10_4y_ok())

def r10_5m() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_5e() -> {r10_5m() == B.meld(T.a10(), T.b5()) : +List<B.Mask>}:
  {==}

def r10_5() -> B.Tree:
  B.Cut{0n, B.To{4n}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.Links{}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}, B.Full{}}}}

def r10_5_ok() -> M.Yes(B.check(r10_5(), T.foot(), r10_5m(), Nil{})):
  {==}

def r10_6m() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_6e() -> {r10_6m() == B.meld(T.a10(), T.b6()) : +List<B.Mask>}:
  {==}

def r10_6() -> B.Tree:
  B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.Links{}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Links{}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 1n}, B.Cut{3n, B.Aims{Game.East{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Coal{}, 2n}}}, B.Starve{B.Coal{}, 3n}}}}}}}}}, B.Full{}}}, B.Cut{3n, B.Dead{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.Links{}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Sand{}, 2n}, B.Cut{3n, B.Overs{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Gates{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Unls{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Links{}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 1n}, B.Cut{3n, B.Aims{Game.East{}}, B.Starve{B.Sil{}, 2n}, B.Starve{B.Sand{}, 2n}}}, B.Starve{B.Sand{}, 3n}}}}}}}}}, B.Full{}}}}

def r10_6_ok() -> M.Yes(B.check(r10_6(), T.foot(), r10_6m(), Nil{})):
  {==}

def r10_7m() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_7e() -> {r10_7m() == B.meld(T.a10(), T.b7()) : +List<B.Mask>}:
  {==}

def r10_7() -> B.Tree:
  B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Links{}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 1n}, B.Cut{3n, B.Aims{Game.East{}}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Starve{B.Coal{}, 2n}}}, B.Starve{B.Coal{}, 3n}}}}}}}}}, B.Full{}}}, B.Cut{3n, B.Dead{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Sand{}, 2n}, B.Cut{3n, B.Overs{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Gates{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Unls{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Links{}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 1n}, B.Cut{3n, B.Aims{Game.East{}}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Starve{B.Sand{}, 2n}}}, B.Starve{B.Sand{}, 3n}}}}}}}}}, B.Full{}}}}

def r10_7_ok() -> M.Yes(B.check(r10_7(), T.foot(), r10_7m(), Nil{})):
  {==}

def r10_8m() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r10_8e() -> {r10_8m() == B.meld(T.a10(), T.b8()) : +List<B.Mask>}:
  {==}

def r10_8() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}, B.Full{}}}

def r10_8_ok() -> M.Yes(B.check(r10_8(), T.foot(), r10_8m(), Nil{})):
  {==}

def r10_9m() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_9e() -> {r10_9m() == B.meld(T.a10(), T.b9()) : +List<B.Mask>}:
  {==}

def r10_9xm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{2n, Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_9xe() -> {r10_9xm() == B.cut(r10_9m(), 2n, B.Aims{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r10_9x() -> B.Tree:
  B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Cut{0n, B.Hubs{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Overs{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Gates{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Unls{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Links{}, B.Cut{1n, B.Sorts{}, B.Starve{B.Coal{}, 2n}, B.Cut{1n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 1n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Coal{}, 2n}}}}}}, B.Full{}}}

def r10_9x_ok() -> M.Yes(B.check(r10_9x(), T.foot(), r10_9xm(), Nil{})):
  {==}

def r10_9ym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_9ye() -> {r10_9ym() == B.cut(r10_9m(), 2n, B.Aims{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r10_9yxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Arm{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_9yxe() -> {r10_9yxm() == B.cut(r10_9ym(), 2n, B.Armed{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r10_9yx() -> B.Tree:
  B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Cut{0n, B.Hubs{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Overs{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Gates{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Unls{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Links{}, B.Cut{1n, B.Sorts{}, B.Starve{B.Coal{}, 2n}, B.Cut{1n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{1n, B.Belts{}, B.Starve{B.Sil{}, 1n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Coal{}, 2n}}}}}}, B.Full{}}}

def r10_9yx_ok() -> M.Yes(B.check(r10_9yx(), T.foot(), r10_9yxm(), Nil{})):
  {==}

def r10_9yym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_9yye() -> {r10_9yym() == B.cut(r10_9ym(), 2n, B.Armed{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r10_9yyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Arm{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_9yyxe() -> {r10_9yyxm() == B.cut(r10_9yym(), 2n, B.Armed{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r10_9yyx() -> B.Tree:
  B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Cut{4n, B.To{2n}, B.Starve{B.Sil{}, 2n}, B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, B.Cut{0n, B.Hubs{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Overs{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Gates{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Unls{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Links{}, B.Cut{1n, B.Sorts{}, B.Starve{B.Coal{}, 2n}, B.Cut{1n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 1n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Coal{}, 2n}}}}}}, B.Cut{0n, B.Hubs{}, B.Starve{B.Sand{}, 2n}, B.Cut{0n, B.Overs{}, B.Starve{B.Sand{}, 2n}, B.Cut{0n, B.Gates{}, B.Starve{B.Sand{}, 2n}, B.Cut{0n, B.Unls{}, B.Starve{B.Sand{}, 2n}, B.Cut{0n, B.Links{}, B.Cut{1n, B.Sorts{}, B.Starve{B.Sand{}, 2n}, B.Cut{1n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 1n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Sand{}, 2n}}}}}}}}, B.Full{}}}

def r10_9yyx_ok() -> M.Yes(B.check(r10_9yyx(), T.foot(), r10_9yyxm(), Nil{})):
  {==}

def r10_9yyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_9yyye() -> {r10_9yyym() == B.cut(r10_9yym(), 2n, B.Armed{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r10_9yyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Belt{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_9yyyxe() -> {r10_9yyyxm() == B.cut(r10_9yyym(), 2n, B.Points{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r10_9yyyx() -> B.Tree:
  B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Cut{0n, B.Hubs{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Overs{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Gates{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Unls{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Links{}, B.Cut{1n, B.Sorts{}, B.Starve{B.Coal{}, 2n}, B.Cut{1n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{1n, B.Belts{}, B.Starve{B.Sil{}, 1n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Coal{}, 2n}}}}}}, B.Full{}}}

def r10_9yyyx_ok() -> M.Yes(B.check(r10_9yyyx(), T.foot(), r10_9yyyxm(), Nil{})):
  {==}

def r10_9yyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_9yyyye() -> {r10_9yyyym() == B.cut(r10_9yyym(), 2n, B.Points{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r10_9yyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Belt{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_9yyyyxe() -> {r10_9yyyyxm() == B.cut(r10_9yyyym(), 2n, B.Points{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r10_9yyyyx() -> B.Tree:
  B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Cut{4n, B.To{2n}, B.Starve{B.Sil{}, 2n}, B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, B.Cut{0n, B.Hubs{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Overs{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Gates{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Unls{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Links{}, B.Cut{1n, B.Sorts{}, B.Starve{B.Coal{}, 2n}, B.Cut{1n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 1n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Coal{}, 2n}}}}}}, B.Cut{0n, B.Hubs{}, B.Starve{B.Sand{}, 2n}, B.Cut{0n, B.Overs{}, B.Starve{B.Sand{}, 2n}, B.Cut{0n, B.Gates{}, B.Starve{B.Sand{}, 2n}, B.Cut{0n, B.Unls{}, B.Starve{B.Sand{}, 2n}, B.Cut{0n, B.Links{}, B.Cut{1n, B.Sorts{}, B.Starve{B.Sand{}, 2n}, B.Cut{1n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 1n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Sand{}, 2n}}}}}}}}, B.Full{}}}

def r10_9yyyyx_ok() -> M.Yes(B.check(r10_9yyyyx(), T.foot(), r10_9yyyyxm(), Nil{})):
  {==}

def r10_9yyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_9yyyyye() -> {r10_9yyyyym() == B.cut(r10_9yyyym(), 2n, B.Points{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r10_9yyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_9yyyyyxe() -> {r10_9yyyyyxm() == B.cut(r10_9yyyyym(), 2n, B.Crosses{}, True{}) : +List<B.Mask>}:
  {==}

def r10_9yyyyyx() -> B.Tree:
  B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Cut{0n, B.Hubs{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Overs{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Gates{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Unls{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Links{}, B.Cut{1n, B.Sorts{}, B.Starve{B.Coal{}, 2n}, B.Cut{1n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 1n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Coal{}, 2n}}}}}}, B.Full{}}}

def r10_9yyyyyx_ok() -> M.Yes(B.check(r10_9yyyyyx(), T.foot(), r10_9yyyyyxm(), Nil{})):
  {==}

def r10_9yyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_9yyyyyye() -> {r10_9yyyyyym() == B.cut(r10_9yyyyym(), 2n, B.Crosses{}, False{}) : +List<B.Mask>}:
  {==}

def r10_9yyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_9yyyyyyxe() -> {r10_9yyyyyyxm() == B.cut(r10_9yyyyyym(), 2n, B.Passes{B.Sil{}}, True{}) : +List<B.Mask>}:
  {==}

def r10_9yyyyyyx() -> B.Tree:
  B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Cut{4n, B.To{2n}, B.Starve{B.Sil{}, 2n}, B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, B.Cut{0n, B.Hubs{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Overs{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Gates{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Unls{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Links{}, B.Cut{1n, B.Sorts{}, B.Starve{B.Coal{}, 2n}, B.Cut{1n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 1n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Coal{}, 2n}}}}}}, B.Cut{0n, B.Hubs{}, B.Starve{B.Sand{}, 2n}, B.Cut{0n, B.Overs{}, B.Starve{B.Sand{}, 2n}, B.Cut{0n, B.Gates{}, B.Starve{B.Sand{}, 2n}, B.Cut{0n, B.Unls{}, B.Starve{B.Sand{}, 2n}, B.Cut{0n, B.Links{}, B.Cut{1n, B.Sorts{}, B.Starve{B.Sand{}, 2n}, B.Cut{1n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{1n, B.Belts{}, B.Starve{B.Sand{}, 1n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Sand{}, 2n}}}}}}}}, B.Full{}}}

def r10_9yyyyyyx_ok() -> M.Yes(B.check(r10_9yyyyyyx(), T.foot(), r10_9yyyyyyxm(), Nil{})):
  {==}

def r10_9yyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_9yyyyyyye() -> {r10_9yyyyyyym() == B.cut(r10_9yyyyyym(), 2n, B.Passes{B.Sil{}}, False{}) : +List<B.Mask>}:
  {==}

def r10_9yyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_9yyyyyyyxe() -> {r10_9yyyyyyyxm() == B.cut(r10_9yyyyyyym(), 2n, B.Frees{}, True{}) : +List<B.Mask>}:
  {==}

def r10_9yyyyyyyx() -> B.Tree:
  B.Gap{2n, Game.South{}, B.Outs{}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}]}, B.Cut{3n, B.Dead{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 1n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}, B.Full{}}}

def r10_9yyyyyyyx_ok() -> M.Yes(B.check(r10_9yyyyyyyx(), T.foot(), r10_9yyyyyyyxm(), Nil{})):
  {==}

def r10_9yyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_9yyyyyyyye() -> {r10_9yyyyyyyym() == B.cut(r10_9yyyyyyym(), 2n, B.Frees{}, False{}) : +List<B.Mask>}:
  {==}

def r10_9yyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_9yyyyyyyyxe() -> {r10_9yyyyyyyyxm() == B.cut(r10_9yyyyyyyym(), 2n, B.To{4n}, True{}) : +List<B.Mask>}:
  {==}

def r10_9yyyyyyyyx() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Cut{4n, B.Gates{}, B.Starve{B.Coal{}, 2n}, B.Cut{4n, B.Unls{}, B.Starve{B.Coal{}, 2n}, B.Starve{B.Coal{}, 2n}}}, B.Full{}}

def r10_9yyyyyyyyx_ok() -> M.Yes(B.check(r10_9yyyyyyyyx(), T.foot(), r10_9yyyyyyyyxm(), Nil{})):
  {==}

def r10_9yyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{3n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_9yyyyyyyyye() -> {r10_9yyyyyyyyym() == B.cut(r10_9yyyyyyyym(), 2n, B.To{4n}, False{}) : +List<B.Mask>}:
  {==}

def r10_9yyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{2n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_9yyyyyyyyyxe() -> {r10_9yyyyyyyyyxm() == B.cut(r10_9yyyyyyyyym(), 2n, B.Aims{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r10_9yyyyyyyyyx() -> B.Tree:
  B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Cut{0n, B.Hubs{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Overs{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Gates{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Unls{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Links{}, B.Cut{1n, B.Sorts{}, B.Starve{B.Coal{}, 2n}, B.Cut{1n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 1n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Coal{}, 2n}}}}}}, B.Full{}}}

def r10_9yyyyyyyyyx_ok() -> M.Yes(B.check(r10_9yyyyyyyyyx(), T.foot(), r10_9yyyyyyyyyxm(), Nil{})):
  {==}

def r10_9yyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{3n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_9yyyyyyyyyye() -> {r10_9yyyyyyyyyym() == B.cut(r10_9yyyyyyyyym(), 2n, B.Aims{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r10_9yyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_9yyyyyyyyyyxe() -> {r10_9yyyyyyyyyyxm() == B.cut(r10_9yyyyyyyyyym(), 2n, B.To{2n}, True{}) : +List<B.Mask>}:
  {==}

def r10_9yyyyyyyyyyx() -> B.Tree:
  B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Cut{0n, B.Hubs{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Overs{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Gates{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Unls{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Links{}, B.Cut{1n, B.Sorts{}, B.Starve{B.Coal{}, 2n}, B.Cut{1n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 1n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Coal{}, 2n}}}}}}, B.Full{}}}

def r10_9yyyyyyyyyyx_ok() -> M.Yes(B.check(r10_9yyyyyyyyyyx(), T.foot(), r10_9yyyyyyyyyyxm(), Nil{})):
  {==}

def r10_9yyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{3n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_9yyyyyyyyyyye() -> {r10_9yyyyyyyyyyym() == B.cut(r10_9yyyyyyyyyym(), 2n, B.To{2n}, False{}) : +List<B.Mask>}:
  {==}

def r10_9yyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_9yyyyyyyyyyyxe() -> {r10_9yyyyyyyyyyyxm() == B.cut(r10_9yyyyyyyyyyym(), 2n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r10_9yyyyyyyyyyyxxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_9yyyyyyyyyyyxxe() -> {r10_9yyyyyyyyyyyxxm() == B.cut(r10_9yyyyyyyyyyyxm(), 0n, B.To{2n}, True{}) : +List<B.Mask>}:
  {==}

def r10_9yyyyyyyyyyyxx() -> B.Tree:
  B.Starve{B.Sil{}, 0n}

def r10_9yyyyyyyyyyyxx_ok() -> M.Yes(B.check(r10_9yyyyyyyyyyyxx(), T.foot(), r10_9yyyyyyyyyyyxxm(), Nil{})):
  {==}

def r10_9yyyyyyyyyyyxym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_9yyyyyyyyyyyxye() -> {r10_9yyyyyyyyyyyxym() == B.cut(r10_9yyyyyyyyyyyxm(), 0n, B.To{2n}, False{}) : +List<B.Mask>}:
  {==}

def r10_9yyyyyyyyyyyxyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_9yyyyyyyyyyyxyxe() -> {r10_9yyyyyyyyyyyxyxm() == B.cut(r10_9yyyyyyyyyyyxym(), 4n, B.To{2n}, True{}) : +List<B.Mask>}:
  {==}

def r10_9yyyyyyyyyyyxyx() -> B.Tree:
  B.Starve{B.Sil{}, 3n}

def r10_9yyyyyyyyyyyxyx_ok() -> M.Yes(B.check(r10_9yyyyyyyyyyyxyx(), T.foot(), r10_9yyyyyyyyyyyxyxm(), Nil{})):
  {==}

def r10_9yyyyyyyyyyyxyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_9yyyyyyyyyyyxyye() -> {r10_9yyyyyyyyyyyxyym() == B.cut(r10_9yyyyyyyyyyyxym(), 4n, B.To{2n}, False{}) : +List<B.Mask>}:
  {==}

def r10_9yyyyyyyyyyyxyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_9yyyyyyyyyyyxyyxe() -> {r10_9yyyyyyyyyyyxyyxm() == B.gap(r10_9yyyyyyyyyyyxyym(), 1n, Game.North{}, B.Of{B.Sand{}}, True{}) : +List<B.Mask>}:
  {==}

def r10_9yyyyyyyyyyyxyyx() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.West{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Aims{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Aims{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Aims{Game.South{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.To{3n}, B.Starve{B.Coal{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Cut{0n, B.Hubs{}, B.Starve{B.Sand{}, 2n}, B.Cut{0n, B.Overs{}, B.Starve{B.Sand{}, 2n}, B.Cut{0n, B.Gates{}, B.Starve{B.Sand{}, 2n}, B.Cut{0n, B.Unls{}, B.Starve{B.Sand{}, 2n}, B.Cut{0n, B.Links{}, B.Cut{1n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{1n, B.Ends{}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Sil{}, 1n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Coal{}, 0n}}}}}, B.Starve{B.Sand{}, 2n}}}}}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}

def r10_9yyyyyyyyyyyxyyx_ok() -> M.Yes(B.check(r10_9yyyyyyyyyyyxyyx(), T.foot(), r10_9yyyyyyyyyyyxyyxm(), Nil{})):
  {==}

def r10_9yyyyyyyyyyyxyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_9yyyyyyyyyyyxyyye() -> {r10_9yyyyyyyyyyyxyyym() == B.gap(r10_9yyyyyyyyyyyxyym(), 1n, Game.North{}, B.Of{B.Sand{}}, False{}) : +List<B.Mask>}:
  {==}

def r10_9yyyyyyyyyyyxyyy() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Points{Game.North{}}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Points{Game.West{}}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Points{Game.South{}}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Aims{Game.East{}}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Aims{Game.North{}}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Aims{Game.South{}}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.To{3n}, B.Starve{B.Sand{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Cut{0n, B.Hubs{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Overs{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Gates{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Unls{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Links{}, B.Cut{1n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{1n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{1n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{1n, B.Ends{}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Sil{}, 1n}, B.Starve{B.Sand{}, 0n}}}}}}}, B.Starve{B.Sand{}, 0n}}}}}, B.Starve{B.Coal{}, 2n}}}}}}}}}}}}}}}}}}}

def r10_9yyyyyyyyyyyxyyy_ok() -> M.Yes(B.check(r10_9yyyyyyyyyyyxyyy(), T.foot(), r10_9yyyyyyyyyyyxyyym(), Nil{})):
  {==}

def r10_9yyyyyyyyyyyxyy_ok() -> M.Yes(B.check(B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_9yyyyyyyyyyyxyyx(), r10_9yyyyyyyyyyyxyyy()}, T.foot(), r10_9yyyyyyyyyyyxyym(), Nil{})):
  C.gap_ok(1n, Game.North{}, B.Of{B.Sand{}}, r10_9yyyyyyyyyyyxyyx(), r10_9yyyyyyyyyyyxyyy(), T.foot(), r10_9yyyyyyyyyyyxyym(), Nil{}, r10_9yyyyyyyyyyyxyyxm(), r10_9yyyyyyyyyyyxyyym(), r10_9yyyyyyyyyyyxyyxe(), r10_9yyyyyyyyyyyxyyye(), r10_9yyyyyyyyyyyxyyx_ok(), r10_9yyyyyyyyyyyxyyy_ok())

def r10_9yyyyyyyyyyyxy_ok() -> M.Yes(B.check(B.Cut{4n, B.To{2n}, r10_9yyyyyyyyyyyxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_9yyyyyyyyyyyxyyx(), r10_9yyyyyyyyyyyxyyy()}}, T.foot(), r10_9yyyyyyyyyyyxym(), Nil{})):
  C.cut_ok(4n, B.To{2n}, r10_9yyyyyyyyyyyxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_9yyyyyyyyyyyxyyx(), r10_9yyyyyyyyyyyxyyy()}, T.foot(), r10_9yyyyyyyyyyyxym(), Nil{}, r10_9yyyyyyyyyyyxyxm(), r10_9yyyyyyyyyyyxyym(), r10_9yyyyyyyyyyyxyxe(), r10_9yyyyyyyyyyyxyye(), r10_9yyyyyyyyyyyxyx_ok(), r10_9yyyyyyyyyyyxyy_ok())

def r10_9yyyyyyyyyyyx_ok() -> M.Yes(B.check(B.Cut{0n, B.To{2n}, r10_9yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_9yyyyyyyyyyyxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_9yyyyyyyyyyyxyyx(), r10_9yyyyyyyyyyyxyyy()}}}, T.foot(), r10_9yyyyyyyyyyyxm(), Nil{})):
  C.cut_ok(0n, B.To{2n}, r10_9yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_9yyyyyyyyyyyxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_9yyyyyyyyyyyxyyx(), r10_9yyyyyyyyyyyxyyy()}}, T.foot(), r10_9yyyyyyyyyyyxm(), Nil{}, r10_9yyyyyyyyyyyxxm(), r10_9yyyyyyyyyyyxym(), r10_9yyyyyyyyyyyxxe(), r10_9yyyyyyyyyyyxye(), r10_9yyyyyyyyyyyxx_ok(), r10_9yyyyyyyyyyyxy_ok())

def r10_9yyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{3n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_9yyyyyyyyyyyye() -> {r10_9yyyyyyyyyyyym() == B.cut(r10_9yyyyyyyyyyym(), 2n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r10_9yyyyyyyyyyyy() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, B.Cut{0n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{0n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{0n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{0n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{0n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Cut{0n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{0n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{0n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{0n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Cut{0n, B.Links{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Sand{}, 0n}}}}}}}, B.Full{}}

def r10_9yyyyyyyyyyyy_ok() -> M.Yes(B.check(r10_9yyyyyyyyyyyy(), T.foot(), r10_9yyyyyyyyyyyym(), Nil{})):
  {==}

def r10_9yyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_9yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_9yyyyyyyyyyyxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_9yyyyyyyyyyyxyyx(), r10_9yyyyyyyyyyyxyyy()}}}, r10_9yyyyyyyyyyyy()}, T.foot(), r10_9yyyyyyyyyyym(), Nil{})):
  C.cut_ok(2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_9yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_9yyyyyyyyyyyxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_9yyyyyyyyyyyxyyx(), r10_9yyyyyyyyyyyxyyy()}}}, r10_9yyyyyyyyyyyy(), T.foot(), r10_9yyyyyyyyyyym(), Nil{}, r10_9yyyyyyyyyyyxm(), r10_9yyyyyyyyyyyym(), r10_9yyyyyyyyyyyxe(), r10_9yyyyyyyyyyyye(), r10_9yyyyyyyyyyyx_ok(), r10_9yyyyyyyyyyyy_ok())

def r10_9yyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.To{2n}, r10_9yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_9yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_9yyyyyyyyyyyxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_9yyyyyyyyyyyxyyx(), r10_9yyyyyyyyyyyxyyy()}}}, r10_9yyyyyyyyyyyy()}}, T.foot(), r10_9yyyyyyyyyym(), Nil{})):
  C.cut_ok(2n, B.To{2n}, r10_9yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_9yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_9yyyyyyyyyyyxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_9yyyyyyyyyyyxyyx(), r10_9yyyyyyyyyyyxyyy()}}}, r10_9yyyyyyyyyyyy()}, T.foot(), r10_9yyyyyyyyyym(), Nil{}, r10_9yyyyyyyyyyxm(), r10_9yyyyyyyyyyym(), r10_9yyyyyyyyyyxe(), r10_9yyyyyyyyyyye(), r10_9yyyyyyyyyyx_ok(), r10_9yyyyyyyyyyy_ok())

def r10_9yyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Aims{Game.East{}}, r10_9yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_9yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_9yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_9yyyyyyyyyyyxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_9yyyyyyyyyyyxyyx(), r10_9yyyyyyyyyyyxyyy()}}}, r10_9yyyyyyyyyyyy()}}}, T.foot(), r10_9yyyyyyyyym(), Nil{})):
  C.cut_ok(2n, B.Aims{Game.East{}}, r10_9yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_9yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_9yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_9yyyyyyyyyyyxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_9yyyyyyyyyyyxyyx(), r10_9yyyyyyyyyyyxyyy()}}}, r10_9yyyyyyyyyyyy()}}, T.foot(), r10_9yyyyyyyyym(), Nil{}, r10_9yyyyyyyyyxm(), r10_9yyyyyyyyyym(), r10_9yyyyyyyyyxe(), r10_9yyyyyyyyyye(), r10_9yyyyyyyyyx_ok(), r10_9yyyyyyyyyy_ok())

def r10_9yyyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.To{4n}, r10_9yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_9yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_9yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_9yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_9yyyyyyyyyyyxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_9yyyyyyyyyyyxyyx(), r10_9yyyyyyyyyyyxyyy()}}}, r10_9yyyyyyyyyyyy()}}}}, T.foot(), r10_9yyyyyyyym(), Nil{})):
  C.cut_ok(2n, B.To{4n}, r10_9yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_9yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_9yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_9yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_9yyyyyyyyyyyxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_9yyyyyyyyyyyxyyx(), r10_9yyyyyyyyyyyxyyy()}}}, r10_9yyyyyyyyyyyy()}}}, T.foot(), r10_9yyyyyyyym(), Nil{}, r10_9yyyyyyyyxm(), r10_9yyyyyyyyym(), r10_9yyyyyyyyxe(), r10_9yyyyyyyyye(), r10_9yyyyyyyyx_ok(), r10_9yyyyyyyyy_ok())

def r10_9yyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Frees{}, r10_9yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_9yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_9yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_9yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_9yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_9yyyyyyyyyyyxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_9yyyyyyyyyyyxyyx(), r10_9yyyyyyyyyyyxyyy()}}}, r10_9yyyyyyyyyyyy()}}}}}, T.foot(), r10_9yyyyyyym(), Nil{})):
  C.cut_ok(2n, B.Frees{}, r10_9yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_9yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_9yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_9yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_9yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_9yyyyyyyyyyyxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_9yyyyyyyyyyyxyyx(), r10_9yyyyyyyyyyyxyyy()}}}, r10_9yyyyyyyyyyyy()}}}}, T.foot(), r10_9yyyyyyym(), Nil{}, r10_9yyyyyyyxm(), r10_9yyyyyyyym(), r10_9yyyyyyyxe(), r10_9yyyyyyyye(), r10_9yyyyyyyx_ok(), r10_9yyyyyyyy_ok())

def r10_9yyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Passes{B.Sil{}}, r10_9yyyyyyx(), B.Cut{2n, B.Frees{}, r10_9yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_9yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_9yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_9yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_9yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_9yyyyyyyyyyyxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_9yyyyyyyyyyyxyyx(), r10_9yyyyyyyyyyyxyyy()}}}, r10_9yyyyyyyyyyyy()}}}}}}, T.foot(), r10_9yyyyyym(), Nil{})):
  C.cut_ok(2n, B.Passes{B.Sil{}}, r10_9yyyyyyx(), B.Cut{2n, B.Frees{}, r10_9yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_9yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_9yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_9yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_9yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_9yyyyyyyyyyyxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_9yyyyyyyyyyyxyyx(), r10_9yyyyyyyyyyyxyyy()}}}, r10_9yyyyyyyyyyyy()}}}}}, T.foot(), r10_9yyyyyym(), Nil{}, r10_9yyyyyyxm(), r10_9yyyyyyym(), r10_9yyyyyyxe(), r10_9yyyyyyye(), r10_9yyyyyyx_ok(), r10_9yyyyyyy_ok())

def r10_9yyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Crosses{}, r10_9yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_9yyyyyyx(), B.Cut{2n, B.Frees{}, r10_9yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_9yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_9yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_9yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_9yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_9yyyyyyyyyyyxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_9yyyyyyyyyyyxyyx(), r10_9yyyyyyyyyyyxyyy()}}}, r10_9yyyyyyyyyyyy()}}}}}}}, T.foot(), r10_9yyyyym(), Nil{})):
  C.cut_ok(2n, B.Crosses{}, r10_9yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_9yyyyyyx(), B.Cut{2n, B.Frees{}, r10_9yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_9yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_9yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_9yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_9yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_9yyyyyyyyyyyxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_9yyyyyyyyyyyxyyx(), r10_9yyyyyyyyyyyxyyy()}}}, r10_9yyyyyyyyyyyy()}}}}}}, T.foot(), r10_9yyyyym(), Nil{}, r10_9yyyyyxm(), r10_9yyyyyym(), r10_9yyyyyxe(), r10_9yyyyyye(), r10_9yyyyyx_ok(), r10_9yyyyyy_ok())

def r10_9yyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Points{Game.East{}}, r10_9yyyyx(), B.Cut{2n, B.Crosses{}, r10_9yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_9yyyyyyx(), B.Cut{2n, B.Frees{}, r10_9yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_9yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_9yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_9yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_9yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_9yyyyyyyyyyyxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_9yyyyyyyyyyyxyyx(), r10_9yyyyyyyyyyyxyyy()}}}, r10_9yyyyyyyyyyyy()}}}}}}}}, T.foot(), r10_9yyyym(), Nil{})):
  C.cut_ok(2n, B.Points{Game.East{}}, r10_9yyyyx(), B.Cut{2n, B.Crosses{}, r10_9yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_9yyyyyyx(), B.Cut{2n, B.Frees{}, r10_9yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_9yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_9yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_9yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_9yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_9yyyyyyyyyyyxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_9yyyyyyyyyyyxyyx(), r10_9yyyyyyyyyyyxyyy()}}}, r10_9yyyyyyyyyyyy()}}}}}}}, T.foot(), r10_9yyyym(), Nil{}, r10_9yyyyxm(), r10_9yyyyym(), r10_9yyyyxe(), r10_9yyyyye(), r10_9yyyyx_ok(), r10_9yyyyy_ok())

def r10_9yyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Points{Game.West{}}, r10_9yyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_9yyyyx(), B.Cut{2n, B.Crosses{}, r10_9yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_9yyyyyyx(), B.Cut{2n, B.Frees{}, r10_9yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_9yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_9yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_9yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_9yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_9yyyyyyyyyyyxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_9yyyyyyyyyyyxyyx(), r10_9yyyyyyyyyyyxyyy()}}}, r10_9yyyyyyyyyyyy()}}}}}}}}}, T.foot(), r10_9yyym(), Nil{})):
  C.cut_ok(2n, B.Points{Game.West{}}, r10_9yyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_9yyyyx(), B.Cut{2n, B.Crosses{}, r10_9yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_9yyyyyyx(), B.Cut{2n, B.Frees{}, r10_9yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_9yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_9yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_9yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_9yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_9yyyyyyyyyyyxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_9yyyyyyyyyyyxyyx(), r10_9yyyyyyyyyyyxyyy()}}}, r10_9yyyyyyyyyyyy()}}}}}}}}, T.foot(), r10_9yyym(), Nil{}, r10_9yyyxm(), r10_9yyyym(), r10_9yyyxe(), r10_9yyyye(), r10_9yyyx_ok(), r10_9yyyy_ok())

def r10_9yy_ok() -> M.Yes(B.check(B.Cut{2n, B.Armed{Game.East{}}, r10_9yyx(), B.Cut{2n, B.Points{Game.West{}}, r10_9yyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_9yyyyx(), B.Cut{2n, B.Crosses{}, r10_9yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_9yyyyyyx(), B.Cut{2n, B.Frees{}, r10_9yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_9yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_9yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_9yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_9yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_9yyyyyyyyyyyxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_9yyyyyyyyyyyxyyx(), r10_9yyyyyyyyyyyxyyy()}}}, r10_9yyyyyyyyyyyy()}}}}}}}}}}, T.foot(), r10_9yym(), Nil{})):
  C.cut_ok(2n, B.Armed{Game.East{}}, r10_9yyx(), B.Cut{2n, B.Points{Game.West{}}, r10_9yyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_9yyyyx(), B.Cut{2n, B.Crosses{}, r10_9yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_9yyyyyyx(), B.Cut{2n, B.Frees{}, r10_9yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_9yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_9yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_9yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_9yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_9yyyyyyyyyyyxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_9yyyyyyyyyyyxyyx(), r10_9yyyyyyyyyyyxyyy()}}}, r10_9yyyyyyyyyyyy()}}}}}}}}}, T.foot(), r10_9yym(), Nil{}, r10_9yyxm(), r10_9yyym(), r10_9yyxe(), r10_9yyye(), r10_9yyx_ok(), r10_9yyy_ok())

def r10_9y_ok() -> M.Yes(B.check(B.Cut{2n, B.Armed{Game.West{}}, r10_9yx(), B.Cut{2n, B.Armed{Game.East{}}, r10_9yyx(), B.Cut{2n, B.Points{Game.West{}}, r10_9yyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_9yyyyx(), B.Cut{2n, B.Crosses{}, r10_9yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_9yyyyyyx(), B.Cut{2n, B.Frees{}, r10_9yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_9yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_9yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_9yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_9yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_9yyyyyyyyyyyxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_9yyyyyyyyyyyxyyx(), r10_9yyyyyyyyyyyxyyy()}}}, r10_9yyyyyyyyyyyy()}}}}}}}}}}}, T.foot(), r10_9ym(), Nil{})):
  C.cut_ok(2n, B.Armed{Game.West{}}, r10_9yx(), B.Cut{2n, B.Armed{Game.East{}}, r10_9yyx(), B.Cut{2n, B.Points{Game.West{}}, r10_9yyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_9yyyyx(), B.Cut{2n, B.Crosses{}, r10_9yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_9yyyyyyx(), B.Cut{2n, B.Frees{}, r10_9yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_9yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_9yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_9yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_9yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_9yyyyyyyyyyyxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_9yyyyyyyyyyyxyyx(), r10_9yyyyyyyyyyyxyyy()}}}, r10_9yyyyyyyyyyyy()}}}}}}}}}}, T.foot(), r10_9ym(), Nil{}, r10_9yxm(), r10_9yym(), r10_9yxe(), r10_9yye(), r10_9yx_ok(), r10_9yy_ok())

def r10_9_ok() -> M.Yes(B.check(B.Cut{2n, B.Aims{Game.South{}}, r10_9x(), B.Cut{2n, B.Armed{Game.West{}}, r10_9yx(), B.Cut{2n, B.Armed{Game.East{}}, r10_9yyx(), B.Cut{2n, B.Points{Game.West{}}, r10_9yyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_9yyyyx(), B.Cut{2n, B.Crosses{}, r10_9yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_9yyyyyyx(), B.Cut{2n, B.Frees{}, r10_9yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_9yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_9yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_9yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_9yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_9yyyyyyyyyyyxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_9yyyyyyyyyyyxyyx(), r10_9yyyyyyyyyyyxyyy()}}}, r10_9yyyyyyyyyyyy()}}}}}}}}}}}}, T.foot(), r10_9m(), Nil{})):
  C.cut_ok(2n, B.Aims{Game.South{}}, r10_9x(), B.Cut{2n, B.Armed{Game.West{}}, r10_9yx(), B.Cut{2n, B.Armed{Game.East{}}, r10_9yyx(), B.Cut{2n, B.Points{Game.West{}}, r10_9yyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_9yyyyx(), B.Cut{2n, B.Crosses{}, r10_9yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_9yyyyyyx(), B.Cut{2n, B.Frees{}, r10_9yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_9yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_9yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_9yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_9yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_9yyyyyyyyyyyxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_9yyyyyyyyyyyxyyx(), r10_9yyyyyyyyyyyxyyy()}}}, r10_9yyyyyyyyyyyy()}}}}}}}}}}}, T.foot(), r10_9m(), Nil{}, r10_9xm(), r10_9ym(), r10_9xe(), r10_9ye(), r10_9x_ok(), r10_9y_ok())

def r10_10m() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_10e() -> {r10_10m() == B.meld(T.a10(), T.b10()) : +List<B.Mask>}:
  {==}

def r10_10xm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{2n, Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_10xe() -> {r10_10xm() == B.cut(r10_10m(), 2n, B.Aims{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r10_10x() -> B.Tree:
  B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Cut{4n, B.To{2n}, B.Starve{B.Sil{}, 2n}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Cut{0n, B.Hubs{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Overs{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Gates{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Unls{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Links{}, B.Cut{1n, B.Sorts{}, B.Starve{B.Coal{}, 2n}, B.Cut{1n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 1n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Coal{}, 2n}}}}}}, B.Cut{0n, B.Hubs{}, B.Starve{B.Sand{}, 2n}, B.Cut{0n, B.Overs{}, B.Starve{B.Sand{}, 2n}, B.Cut{0n, B.Gates{}, B.Starve{B.Sand{}, 2n}, B.Cut{0n, B.Unls{}, B.Starve{B.Sand{}, 2n}, B.Cut{0n, B.Links{}, B.Cut{1n, B.Sorts{}, B.Starve{B.Sand{}, 2n}, B.Cut{1n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 1n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Sand{}, 2n}}}}}}}}, B.Full{}}}

def r10_10x_ok() -> M.Yes(B.check(r10_10x(), T.foot(), r10_10xm(), Nil{})):
  {==}

def r10_10ym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_10ye() -> {r10_10ym() == B.cut(r10_10m(), 2n, B.Aims{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r10_10yxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Arm{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_10yxe() -> {r10_10yxm() == B.cut(r10_10ym(), 2n, B.Armed{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r10_10yx() -> B.Tree:
  B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Cut{4n, B.To{2n}, B.Starve{B.Sil{}, 2n}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Cut{0n, B.Hubs{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Overs{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Gates{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Unls{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Links{}, B.Cut{1n, B.Sorts{}, B.Starve{B.Coal{}, 2n}, B.Cut{1n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{1n, B.Belts{}, B.Starve{B.Sil{}, 1n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Coal{}, 2n}}}}}}, B.Cut{0n, B.Hubs{}, B.Starve{B.Sand{}, 2n}, B.Cut{0n, B.Overs{}, B.Starve{B.Sand{}, 2n}, B.Cut{0n, B.Gates{}, B.Starve{B.Sand{}, 2n}, B.Cut{0n, B.Unls{}, B.Starve{B.Sand{}, 2n}, B.Cut{0n, B.Links{}, B.Cut{1n, B.Sorts{}, B.Starve{B.Sand{}, 2n}, B.Cut{1n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{1n, B.Belts{}, B.Starve{B.Sil{}, 1n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Sand{}, 2n}}}}}}}}, B.Full{}}}

def r10_10yx_ok() -> M.Yes(B.check(r10_10yx(), T.foot(), r10_10yxm(), Nil{})):
  {==}

def r10_10yym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_10yye() -> {r10_10yym() == B.cut(r10_10ym(), 2n, B.Armed{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r10_10yyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Arm{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_10yyxe() -> {r10_10yyxm() == B.cut(r10_10yym(), 2n, B.Armed{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r10_10yyx() -> B.Tree:
  B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Cut{4n, B.To{2n}, B.Starve{B.Sil{}, 2n}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Cut{0n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{0n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{0n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{0n, B.Unls{}, B.Starve{B.Coal{}, 3n}, B.Cut{0n, B.Links{}, B.Cut{1n, B.Sorts{}, B.Starve{B.Coal{}, 3n}, B.Cut{1n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 1n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Coal{}, 3n}}}}}}, B.Cut{0n, B.Hubs{}, B.Starve{B.Sand{}, 3n}, B.Cut{0n, B.Overs{}, B.Starve{B.Sand{}, 3n}, B.Cut{0n, B.Gates{}, B.Starve{B.Sand{}, 3n}, B.Cut{0n, B.Unls{}, B.Starve{B.Sand{}, 3n}, B.Cut{0n, B.Links{}, B.Cut{1n, B.Sorts{}, B.Starve{B.Sand{}, 3n}, B.Cut{1n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 1n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Sand{}, 3n}}}}}}}}, B.Full{}}}

def r10_10yyx_ok() -> M.Yes(B.check(r10_10yyx(), T.foot(), r10_10yyxm(), Nil{})):
  {==}

def r10_10yyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_10yyye() -> {r10_10yyym() == B.cut(r10_10yym(), 2n, B.Armed{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r10_10yyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Belt{Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_10yyyxe() -> {r10_10yyyxm() == B.cut(r10_10yyym(), 2n, B.Points{Game.West{}}, True{}) : +List<B.Mask>}:
  {==}

def r10_10yyyx() -> B.Tree:
  B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Cut{4n, B.To{2n}, B.Starve{B.Sil{}, 2n}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Cut{0n, B.Hubs{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Overs{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Gates{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Unls{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Links{}, B.Cut{1n, B.Sorts{}, B.Starve{B.Coal{}, 2n}, B.Cut{1n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{1n, B.Belts{}, B.Starve{B.Sil{}, 1n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Coal{}, 2n}}}}}}, B.Cut{0n, B.Hubs{}, B.Starve{B.Sand{}, 2n}, B.Cut{0n, B.Overs{}, B.Starve{B.Sand{}, 2n}, B.Cut{0n, B.Gates{}, B.Starve{B.Sand{}, 2n}, B.Cut{0n, B.Unls{}, B.Starve{B.Sand{}, 2n}, B.Cut{0n, B.Links{}, B.Cut{1n, B.Sorts{}, B.Starve{B.Sand{}, 2n}, B.Cut{1n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{1n, B.Belts{}, B.Starve{B.Sil{}, 1n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Sand{}, 2n}}}}}}}}, B.Full{}}}

def r10_10yyyx_ok() -> M.Yes(B.check(r10_10yyyx(), T.foot(), r10_10yyyxm(), Nil{})):
  {==}

def r10_10yyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_10yyyye() -> {r10_10yyyym() == B.cut(r10_10yyym(), 2n, B.Points{Game.West{}}, False{}) : +List<B.Mask>}:
  {==}

def r10_10yyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Belt{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_10yyyyxe() -> {r10_10yyyyxm() == B.cut(r10_10yyyym(), 2n, B.Points{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r10_10yyyyx() -> B.Tree:
  B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Cut{4n, B.To{2n}, B.Starve{B.Sil{}, 2n}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Cut{0n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{0n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{0n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{0n, B.Unls{}, B.Starve{B.Coal{}, 3n}, B.Cut{0n, B.Links{}, B.Cut{1n, B.Sorts{}, B.Starve{B.Coal{}, 3n}, B.Cut{1n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 1n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Coal{}, 3n}}}}}}, B.Cut{0n, B.Hubs{}, B.Starve{B.Sand{}, 3n}, B.Cut{0n, B.Overs{}, B.Starve{B.Sand{}, 3n}, B.Cut{0n, B.Gates{}, B.Starve{B.Sand{}, 3n}, B.Cut{0n, B.Unls{}, B.Starve{B.Sand{}, 3n}, B.Cut{0n, B.Links{}, B.Cut{1n, B.Sorts{}, B.Starve{B.Sand{}, 3n}, B.Cut{1n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 1n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Sand{}, 3n}}}}}}}}, B.Full{}}}

def r10_10yyyyx_ok() -> M.Yes(B.check(r10_10yyyyx(), T.foot(), r10_10yyyyxm(), Nil{})):
  {==}

def r10_10yyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_10yyyyye() -> {r10_10yyyyym() == B.cut(r10_10yyyym(), 2n, B.Points{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r10_10yyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_10yyyyyxe() -> {r10_10yyyyyxm() == B.cut(r10_10yyyyym(), 2n, B.Crosses{}, True{}) : +List<B.Mask>}:
  {==}

def r10_10yyyyyx() -> B.Tree:
  B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Cut{4n, B.To{2n}, B.Starve{B.Sil{}, 2n}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Cut{0n, B.Hubs{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Overs{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Gates{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Unls{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Links{}, B.Cut{1n, B.Sorts{}, B.Starve{B.Coal{}, 2n}, B.Cut{1n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 1n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Coal{}, 2n}}}}}}, B.Cut{0n, B.Hubs{}, B.Starve{B.Sand{}, 2n}, B.Cut{0n, B.Overs{}, B.Starve{B.Sand{}, 2n}, B.Cut{0n, B.Gates{}, B.Starve{B.Sand{}, 2n}, B.Cut{0n, B.Unls{}, B.Starve{B.Sand{}, 2n}, B.Cut{0n, B.Links{}, B.Cut{1n, B.Sorts{}, B.Starve{B.Sand{}, 2n}, B.Cut{1n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 1n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Sand{}, 2n}}}}}}}}, B.Full{}}}

def r10_10yyyyyx_ok() -> M.Yes(B.check(r10_10yyyyyx(), T.foot(), r10_10yyyyyxm(), Nil{})):
  {==}

def r10_10yyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_10yyyyyye() -> {r10_10yyyyyym() == B.cut(r10_10yyyyym(), 2n, B.Crosses{}, False{}) : +List<B.Mask>}:
  {==}

def r10_10yyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_10yyyyyyxe() -> {r10_10yyyyyyxm() == B.cut(r10_10yyyyyym(), 2n, B.Passes{B.Sil{}}, True{}) : +List<B.Mask>}:
  {==}

def r10_10yyyyyyx() -> B.Tree:
  B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Cut{4n, B.To{2n}, B.Starve{B.Sil{}, 2n}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Cut{0n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{0n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{0n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{0n, B.Unls{}, B.Starve{B.Coal{}, 3n}, B.Cut{0n, B.Links{}, B.Cut{1n, B.Sorts{}, B.Starve{B.Coal{}, 3n}, B.Cut{1n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{1n, B.Belts{}, B.Starve{B.Sil{}, 1n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Coal{}, 3n}}}}}}, B.Cut{0n, B.Hubs{}, B.Starve{B.Sand{}, 3n}, B.Cut{0n, B.Overs{}, B.Starve{B.Sand{}, 3n}, B.Cut{0n, B.Gates{}, B.Starve{B.Sand{}, 3n}, B.Cut{0n, B.Unls{}, B.Starve{B.Sand{}, 3n}, B.Cut{0n, B.Links{}, B.Cut{1n, B.Sorts{}, B.Starve{B.Sand{}, 3n}, B.Cut{1n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{1n, B.Belts{}, B.Starve{B.Sil{}, 1n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Sand{}, 3n}}}}}}}}, B.Full{}}}

def r10_10yyyyyyx_ok() -> M.Yes(B.check(r10_10yyyyyyx(), T.foot(), r10_10yyyyyyxm(), Nil{})):
  {==}

def r10_10yyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_10yyyyyyye() -> {r10_10yyyyyyym() == B.cut(r10_10yyyyyym(), 2n, B.Passes{B.Sil{}}, False{}) : +List<B.Mask>}:
  {==}

def r10_10yyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_10yyyyyyyxe() -> {r10_10yyyyyyyxm() == B.cut(r10_10yyyyyyym(), 2n, B.Frees{}, True{}) : +List<B.Mask>}:
  {==}

def r10_10yyyyyyyx() -> B.Tree:
  B.Gap{2n, Game.South{}, B.Outs{}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}]}, B.Cut{3n, B.Dead{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{4n, B.To{2n}, B.Starve{B.Sil{}, 2n}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Cut{0n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{0n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{0n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{0n, B.Unls{}, B.Starve{B.Coal{}, 3n}, B.Cut{0n, B.Links{}, B.Cut{1n, B.Sorts{}, B.Starve{B.Coal{}, 3n}, B.Cut{1n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 1n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Coal{}, 3n}}}}}}, B.Cut{0n, B.Hubs{}, B.Starve{B.Sand{}, 3n}, B.Cut{0n, B.Overs{}, B.Starve{B.Sand{}, 3n}, B.Cut{0n, B.Gates{}, B.Starve{B.Sand{}, 3n}, B.Cut{0n, B.Unls{}, B.Starve{B.Sand{}, 3n}, B.Cut{0n, B.Links{}, B.Cut{1n, B.Sorts{}, B.Starve{B.Sand{}, 3n}, B.Cut{1n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{1n, B.Belts{}, B.Starve{B.Sand{}, 1n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Sand{}, 3n}}}}}}}}}, B.Full{}}}

def r10_10yyyyyyyx_ok() -> M.Yes(B.check(r10_10yyyyyyyx(), T.foot(), r10_10yyyyyyyxm(), Nil{})):
  {==}

def r10_10yyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_10yyyyyyyye() -> {r10_10yyyyyyyym() == B.cut(r10_10yyyyyyym(), 2n, B.Frees{}, False{}) : +List<B.Mask>}:
  {==}

def r10_10yyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_10yyyyyyyyxe() -> {r10_10yyyyyyyyxm() == B.cut(r10_10yyyyyyyym(), 2n, B.To{4n}, True{}) : +List<B.Mask>}:
  {==}

def r10_10yyyyyyyyx() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Cut{4n, B.To{2n}, B.Starve{B.Sil{}, 2n}, B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, B.Cut{0n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{0n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{0n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{0n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{0n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Cut{0n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{0n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{0n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{0n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Cut{0n, B.Links{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Sand{}, 0n}}}}}}}}, B.Full{}}

def r10_10yyyyyyyyx_ok() -> M.Yes(B.check(r10_10yyyyyyyyx(), T.foot(), r10_10yyyyyyyyxm(), Nil{})):
  {==}

def r10_10yyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{3n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_10yyyyyyyyye() -> {r10_10yyyyyyyyym() == B.cut(r10_10yyyyyyyym(), 2n, B.To{4n}, False{}) : +List<B.Mask>}:
  {==}

def r10_10yyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{2n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_10yyyyyyyyyxe() -> {r10_10yyyyyyyyyxm() == B.cut(r10_10yyyyyyyyym(), 2n, B.Aims{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r10_10yyyyyyyyyx() -> B.Tree:
  B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Cut{4n, B.To{2n}, B.Starve{B.Sil{}, 2n}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Cut{0n, B.Hubs{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Overs{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Gates{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Unls{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Links{}, B.Cut{1n, B.Sorts{}, B.Starve{B.Coal{}, 2n}, B.Cut{1n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 1n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Coal{}, 2n}}}}}}, B.Cut{0n, B.Hubs{}, B.Starve{B.Sand{}, 2n}, B.Cut{0n, B.Overs{}, B.Starve{B.Sand{}, 2n}, B.Cut{0n, B.Gates{}, B.Starve{B.Sand{}, 2n}, B.Cut{0n, B.Unls{}, B.Starve{B.Sand{}, 2n}, B.Cut{0n, B.Links{}, B.Cut{1n, B.Sorts{}, B.Starve{B.Sand{}, 2n}, B.Cut{1n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 1n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Sand{}, 2n}}}}}}}}, B.Full{}}}

def r10_10yyyyyyyyyx_ok() -> M.Yes(B.check(r10_10yyyyyyyyyx(), T.foot(), r10_10yyyyyyyyyxm(), Nil{})):
  {==}

def r10_10yyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{3n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_10yyyyyyyyyye() -> {r10_10yyyyyyyyyym() == B.cut(r10_10yyyyyyyyym(), 2n, B.Aims{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r10_10yyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_10yyyyyyyyyyxe() -> {r10_10yyyyyyyyyyxm() == B.cut(r10_10yyyyyyyyyym(), 2n, B.To{2n}, True{}) : +List<B.Mask>}:
  {==}

def r10_10yyyyyyyyyyx() -> B.Tree:
  B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Cut{4n, B.To{2n}, B.Starve{B.Sil{}, 2n}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Cut{0n, B.Hubs{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Overs{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Gates{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Unls{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Links{}, B.Cut{1n, B.Sorts{}, B.Starve{B.Coal{}, 2n}, B.Cut{1n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 1n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Coal{}, 2n}}}}}}, B.Cut{0n, B.Hubs{}, B.Starve{B.Sand{}, 2n}, B.Cut{0n, B.Overs{}, B.Starve{B.Sand{}, 2n}, B.Cut{0n, B.Gates{}, B.Starve{B.Sand{}, 2n}, B.Cut{0n, B.Unls{}, B.Starve{B.Sand{}, 2n}, B.Cut{0n, B.Links{}, B.Cut{1n, B.Sorts{}, B.Starve{B.Sand{}, 2n}, B.Cut{1n, B.Ends{}, B.Starve{B.Sil{}, 1n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 1n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Sand{}, 2n}}}}}}}}, B.Full{}}}

def r10_10yyyyyyyyyyx_ok() -> M.Yes(B.check(r10_10yyyyyyyyyyx(), T.foot(), r10_10yyyyyyyyyyxm(), Nil{})):
  {==}

def r10_10yyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{3n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_10yyyyyyyyyyye() -> {r10_10yyyyyyyyyyym() == B.cut(r10_10yyyyyyyyyym(), 2n, B.To{2n}, False{}) : +List<B.Mask>}:
  {==}

def r10_10yyyyyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_10yyyyyyyyyyyxe() -> {r10_10yyyyyyyyyyyxm() == B.cut(r10_10yyyyyyyyyyym(), 2n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r10_10yyyyyyyyyyyxxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_10yyyyyyyyyyyxxe() -> {r10_10yyyyyyyyyyyxxm() == B.cut(r10_10yyyyyyyyyyyxm(), 0n, B.To{2n}, True{}) : +List<B.Mask>}:
  {==}

def r10_10yyyyyyyyyyyxx() -> B.Tree:
  B.Starve{B.Sil{}, 0n}

def r10_10yyyyyyyyyyyxx_ok() -> M.Yes(B.check(r10_10yyyyyyyyyyyxx(), T.foot(), r10_10yyyyyyyyyyyxxm(), Nil{})):
  {==}

def r10_10yyyyyyyyyyyxym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_10yyyyyyyyyyyxye() -> {r10_10yyyyyyyyyyyxym() == B.cut(r10_10yyyyyyyyyyyxm(), 0n, B.To{2n}, False{}) : +List<B.Mask>}:
  {==}

def r10_10yyyyyyyyyyyxyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_10yyyyyyyyyyyxyxe() -> {r10_10yyyyyyyyyyyxyxm() == B.cut(r10_10yyyyyyyyyyyxym(), 4n, B.To{2n}, True{}) : +List<B.Mask>}:
  {==}

def r10_10yyyyyyyyyyyxyx() -> B.Tree:
  B.Starve{B.Sil{}, 3n}

def r10_10yyyyyyyyyyyxyx_ok() -> M.Yes(B.check(r10_10yyyyyyyyyyyxyx(), T.foot(), r10_10yyyyyyyyyyyxyxm(), Nil{})):
  {==}

def r10_10yyyyyyyyyyyxyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_10yyyyyyyyyyyxyye() -> {r10_10yyyyyyyyyyyxyym() == B.cut(r10_10yyyyyyyyyyyxym(), 4n, B.To{2n}, False{}) : +List<B.Mask>}:
  {==}

def r10_10yyyyyyyyyyyxyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_10yyyyyyyyyyyxyyxe() -> {r10_10yyyyyyyyyyyxyyxm() == B.gap(r10_10yyyyyyyyyyyxyym(), 3n, Game.North{}, B.Outs{}, True{}) : +List<B.Mask>}:
  {==}

def r10_10yyyyyyyyyyyxyyx() -> B.Tree:
  B.Cut{3n, B.Lets{B.Coal{}}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}]}, B.Cut{3n, B.Lets{B.Sand{}}, B.Leak{B.Sand{}, [B.At{3n, Game.East{}, 0n}]}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Cut{0n, B.Hubs{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Overs{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Gates{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Unls{}, B.Starve{B.Coal{}, 2n}, B.Cut{0n, B.Links{}, B.Cut{1n, B.Sorts{}, B.Starve{B.Coal{}, 2n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 1n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}, B.Starve{B.Coal{}, 2n}}}}}}, B.Cut{0n, B.Hubs{}, B.Starve{B.Sand{}, 2n}, B.Cut{0n, B.Overs{}, B.Starve{B.Sand{}, 2n}, B.Cut{0n, B.Gates{}, B.Starve{B.Sand{}, 2n}, B.Cut{0n, B.Unls{}, B.Starve{B.Sand{}, 2n}, B.Cut{0n, B.Links{}, B.Cut{1n, B.Sorts{}, B.Starve{B.Sand{}, 2n}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 1n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}, B.Starve{B.Sand{}, 2n}}}}}}}}}

def r10_10yyyyyyyyyyyxyyx_ok() -> M.Yes(B.check(r10_10yyyyyyyyyyyxyyx(), T.foot(), r10_10yyyyyyyyyyyxyyxm(), Nil{})):
  {==}

def r10_10yyyyyyyyyyyxyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_10yyyyyyyyyyyxyyye() -> {r10_10yyyyyyyyyyyxyyym() == B.gap(r10_10yyyyyyyyyyyxyym(), 3n, Game.North{}, B.Outs{}, False{}) : +List<B.Mask>}:
  {==}

def r10_10yyyyyyyyyyyxyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_10yyyyyyyyyyyxyyyxe() -> {r10_10yyyyyyyyyyyxyyyxm() == B.cut(r10_10yyyyyyyyyyyxyyym(), 4n, B.Links{}, True{}) : +List<B.Mask>}:
  {==}

def r10_10yyyyyyyyyyyxyyyx() -> B.Tree:
  B.Cut{0n, B.Links{}, B.Starve{B.Sil{}, 0n}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Links{}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 1n}, B.Cut{3n, B.Aims{Game.East{}}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Starve{B.Coal{}, 2n}}}, B.Starve{B.Coal{}, 3n}}}}}}}}}, B.Cut{3n, B.Dead{}, B.Starve{B.Sand{}, 2n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Sand{}, 2n}, B.Cut{3n, B.Overs{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Gates{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Unls{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Links{}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 1n}, B.Cut{3n, B.Aims{Game.East{}}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Starve{B.Sand{}, 2n}}}, B.Starve{B.Sand{}, 3n}}}}}}}}}}}

def r10_10yyyyyyyyyyyxyyyx_ok() -> M.Yes(B.check(r10_10yyyyyyyyyyyxyyyx(), T.foot(), r10_10yyyyyyyyyyyxyyyxm(), Nil{})):
  {==}

def r10_10yyyyyyyyyyyxyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_10yyyyyyyyyyyxyyyye() -> {r10_10yyyyyyyyyyyxyyyym() == B.cut(r10_10yyyyyyyyyyyxyyym(), 4n, B.Links{}, False{}) : +List<B.Mask>}:
  {==}

def r10_10yyyyyyyyyyyxyyyy() -> B.Tree:
  B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Links{}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 1n}, B.Cut{3n, B.Aims{Game.East{}}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Starve{B.Coal{}, 2n}}}, B.Starve{B.Coal{}, 3n}}}}}}}}}, B.Cut{3n, B.Dead{}, B.Starve{B.Sand{}, 2n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Sand{}, 2n}, B.Cut{3n, B.Overs{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Gates{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Unls{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Links{}, B.Cut{1n, B.Belts{}, B.Starve{B.Coal{}, 1n}, B.Cut{3n, B.Aims{Game.East{}}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}, B.Starve{B.Sand{}, 2n}}}, B.Starve{B.Sand{}, 3n}}}}}}}}}}

def r10_10yyyyyyyyyyyxyyyy_ok() -> M.Yes(B.check(r10_10yyyyyyyyyyyxyyyy(), T.foot(), r10_10yyyyyyyyyyyxyyyym(), Nil{})):
  {==}

def r10_10yyyyyyyyyyyxyyy_ok() -> M.Yes(B.check(B.Cut{4n, B.Links{}, r10_10yyyyyyyyyyyxyyyx(), r10_10yyyyyyyyyyyxyyyy()}, T.foot(), r10_10yyyyyyyyyyyxyyym(), Nil{})):
  C.cut_ok(4n, B.Links{}, r10_10yyyyyyyyyyyxyyyx(), r10_10yyyyyyyyyyyxyyyy(), T.foot(), r10_10yyyyyyyyyyyxyyym(), Nil{}, r10_10yyyyyyyyyyyxyyyxm(), r10_10yyyyyyyyyyyxyyyym(), r10_10yyyyyyyyyyyxyyyxe(), r10_10yyyyyyyyyyyxyyyye(), r10_10yyyyyyyyyyyxyyyx_ok(), r10_10yyyyyyyyyyyxyyyy_ok())

def r10_10yyyyyyyyyyyxyy_ok() -> M.Yes(B.check(B.Gap{3n, Game.North{}, B.Outs{}, r10_10yyyyyyyyyyyxyyx(), B.Cut{4n, B.Links{}, r10_10yyyyyyyyyyyxyyyx(), r10_10yyyyyyyyyyyxyyyy()}}, T.foot(), r10_10yyyyyyyyyyyxyym(), Nil{})):
  C.gap_ok(3n, Game.North{}, B.Outs{}, r10_10yyyyyyyyyyyxyyx(), B.Cut{4n, B.Links{}, r10_10yyyyyyyyyyyxyyyx(), r10_10yyyyyyyyyyyxyyyy()}, T.foot(), r10_10yyyyyyyyyyyxyym(), Nil{}, r10_10yyyyyyyyyyyxyyxm(), r10_10yyyyyyyyyyyxyyym(), r10_10yyyyyyyyyyyxyyxe(), r10_10yyyyyyyyyyyxyyye(), r10_10yyyyyyyyyyyxyyx_ok(), r10_10yyyyyyyyyyyxyyy_ok())

def r10_10yyyyyyyyyyyxy_ok() -> M.Yes(B.check(B.Cut{4n, B.To{2n}, r10_10yyyyyyyyyyyxyx(), B.Gap{3n, Game.North{}, B.Outs{}, r10_10yyyyyyyyyyyxyyx(), B.Cut{4n, B.Links{}, r10_10yyyyyyyyyyyxyyyx(), r10_10yyyyyyyyyyyxyyyy()}}}, T.foot(), r10_10yyyyyyyyyyyxym(), Nil{})):
  C.cut_ok(4n, B.To{2n}, r10_10yyyyyyyyyyyxyx(), B.Gap{3n, Game.North{}, B.Outs{}, r10_10yyyyyyyyyyyxyyx(), B.Cut{4n, B.Links{}, r10_10yyyyyyyyyyyxyyyx(), r10_10yyyyyyyyyyyxyyyy()}}, T.foot(), r10_10yyyyyyyyyyyxym(), Nil{}, r10_10yyyyyyyyyyyxyxm(), r10_10yyyyyyyyyyyxyym(), r10_10yyyyyyyyyyyxyxe(), r10_10yyyyyyyyyyyxyye(), r10_10yyyyyyyyyyyxyx_ok(), r10_10yyyyyyyyyyyxyy_ok())

def r10_10yyyyyyyyyyyx_ok() -> M.Yes(B.check(B.Cut{0n, B.To{2n}, r10_10yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_10yyyyyyyyyyyxyx(), B.Gap{3n, Game.North{}, B.Outs{}, r10_10yyyyyyyyyyyxyyx(), B.Cut{4n, B.Links{}, r10_10yyyyyyyyyyyxyyyx(), r10_10yyyyyyyyyyyxyyyy()}}}}, T.foot(), r10_10yyyyyyyyyyyxm(), Nil{})):
  C.cut_ok(0n, B.To{2n}, r10_10yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_10yyyyyyyyyyyxyx(), B.Gap{3n, Game.North{}, B.Outs{}, r10_10yyyyyyyyyyyxyyx(), B.Cut{4n, B.Links{}, r10_10yyyyyyyyyyyxyyyx(), r10_10yyyyyyyyyyyxyyyy()}}}, T.foot(), r10_10yyyyyyyyyyyxm(), Nil{}, r10_10yyyyyyyyyyyxxm(), r10_10yyyyyyyyyyyxym(), r10_10yyyyyyyyyyyxxe(), r10_10yyyyyyyyyyyxye(), r10_10yyyyyyyyyyyxx_ok(), r10_10yyyyyyyyyyyxy_ok())

def r10_10yyyyyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{3n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_10yyyyyyyyyyyye() -> {r10_10yyyyyyyyyyyym() == B.cut(r10_10yyyyyyyyyyym(), 2n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r10_10yyyyyyyyyyyy() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Cut{0n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{0n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{0n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{0n, B.Unls{}, B.Starve{B.Coal{}, 3n}, B.Cut{0n, B.Links{}, B.Cut{0n, B.To{2n}, B.Starve{B.Coal{}, 3n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}, B.Starve{B.Coal{}, 3n}}}}}}, B.Cut{0n, B.Hubs{}, B.Starve{B.Sand{}, 3n}, B.Cut{0n, B.Overs{}, B.Starve{B.Sand{}, 3n}, B.Cut{0n, B.Gates{}, B.Starve{B.Sand{}, 3n}, B.Cut{0n, B.Unls{}, B.Starve{B.Sand{}, 3n}, B.Cut{0n, B.Links{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sand{}, 3n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}, B.Starve{B.Sand{}, 3n}}}}}}}, B.Full{}}

def r10_10yyyyyyyyyyyy_ok() -> M.Yes(B.check(r10_10yyyyyyyyyyyy(), T.foot(), r10_10yyyyyyyyyyyym(), Nil{})):
  {==}

def r10_10yyyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_10yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_10yyyyyyyyyyyxyx(), B.Gap{3n, Game.North{}, B.Outs{}, r10_10yyyyyyyyyyyxyyx(), B.Cut{4n, B.Links{}, r10_10yyyyyyyyyyyxyyyx(), r10_10yyyyyyyyyyyxyyyy()}}}}, r10_10yyyyyyyyyyyy()}, T.foot(), r10_10yyyyyyyyyyym(), Nil{})):
  C.cut_ok(2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_10yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_10yyyyyyyyyyyxyx(), B.Gap{3n, Game.North{}, B.Outs{}, r10_10yyyyyyyyyyyxyyx(), B.Cut{4n, B.Links{}, r10_10yyyyyyyyyyyxyyyx(), r10_10yyyyyyyyyyyxyyyy()}}}}, r10_10yyyyyyyyyyyy(), T.foot(), r10_10yyyyyyyyyyym(), Nil{}, r10_10yyyyyyyyyyyxm(), r10_10yyyyyyyyyyyym(), r10_10yyyyyyyyyyyxe(), r10_10yyyyyyyyyyyye(), r10_10yyyyyyyyyyyx_ok(), r10_10yyyyyyyyyyyy_ok())

def r10_10yyyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.To{2n}, r10_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_10yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_10yyyyyyyyyyyxyx(), B.Gap{3n, Game.North{}, B.Outs{}, r10_10yyyyyyyyyyyxyyx(), B.Cut{4n, B.Links{}, r10_10yyyyyyyyyyyxyyyx(), r10_10yyyyyyyyyyyxyyyy()}}}}, r10_10yyyyyyyyyyyy()}}, T.foot(), r10_10yyyyyyyyyym(), Nil{})):
  C.cut_ok(2n, B.To{2n}, r10_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_10yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_10yyyyyyyyyyyxyx(), B.Gap{3n, Game.North{}, B.Outs{}, r10_10yyyyyyyyyyyxyyx(), B.Cut{4n, B.Links{}, r10_10yyyyyyyyyyyxyyyx(), r10_10yyyyyyyyyyyxyyyy()}}}}, r10_10yyyyyyyyyyyy()}, T.foot(), r10_10yyyyyyyyyym(), Nil{}, r10_10yyyyyyyyyyxm(), r10_10yyyyyyyyyyym(), r10_10yyyyyyyyyyxe(), r10_10yyyyyyyyyyye(), r10_10yyyyyyyyyyx_ok(), r10_10yyyyyyyyyyy_ok())

def r10_10yyyyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Aims{Game.East{}}, r10_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_10yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_10yyyyyyyyyyyxyx(), B.Gap{3n, Game.North{}, B.Outs{}, r10_10yyyyyyyyyyyxyyx(), B.Cut{4n, B.Links{}, r10_10yyyyyyyyyyyxyyyx(), r10_10yyyyyyyyyyyxyyyy()}}}}, r10_10yyyyyyyyyyyy()}}}, T.foot(), r10_10yyyyyyyyym(), Nil{})):
  C.cut_ok(2n, B.Aims{Game.East{}}, r10_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_10yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_10yyyyyyyyyyyxyx(), B.Gap{3n, Game.North{}, B.Outs{}, r10_10yyyyyyyyyyyxyyx(), B.Cut{4n, B.Links{}, r10_10yyyyyyyyyyyxyyyx(), r10_10yyyyyyyyyyyxyyyy()}}}}, r10_10yyyyyyyyyyyy()}}, T.foot(), r10_10yyyyyyyyym(), Nil{}, r10_10yyyyyyyyyxm(), r10_10yyyyyyyyyym(), r10_10yyyyyyyyyxe(), r10_10yyyyyyyyyye(), r10_10yyyyyyyyyx_ok(), r10_10yyyyyyyyyy_ok())

def r10_10yyyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.To{4n}, r10_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_10yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_10yyyyyyyyyyyxyx(), B.Gap{3n, Game.North{}, B.Outs{}, r10_10yyyyyyyyyyyxyyx(), B.Cut{4n, B.Links{}, r10_10yyyyyyyyyyyxyyyx(), r10_10yyyyyyyyyyyxyyyy()}}}}, r10_10yyyyyyyyyyyy()}}}}, T.foot(), r10_10yyyyyyyym(), Nil{})):
  C.cut_ok(2n, B.To{4n}, r10_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_10yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_10yyyyyyyyyyyxyx(), B.Gap{3n, Game.North{}, B.Outs{}, r10_10yyyyyyyyyyyxyyx(), B.Cut{4n, B.Links{}, r10_10yyyyyyyyyyyxyyyx(), r10_10yyyyyyyyyyyxyyyy()}}}}, r10_10yyyyyyyyyyyy()}}}, T.foot(), r10_10yyyyyyyym(), Nil{}, r10_10yyyyyyyyxm(), r10_10yyyyyyyyym(), r10_10yyyyyyyyxe(), r10_10yyyyyyyyye(), r10_10yyyyyyyyx_ok(), r10_10yyyyyyyyy_ok())

def r10_10yyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Frees{}, r10_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_10yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_10yyyyyyyyyyyxyx(), B.Gap{3n, Game.North{}, B.Outs{}, r10_10yyyyyyyyyyyxyyx(), B.Cut{4n, B.Links{}, r10_10yyyyyyyyyyyxyyyx(), r10_10yyyyyyyyyyyxyyyy()}}}}, r10_10yyyyyyyyyyyy()}}}}}, T.foot(), r10_10yyyyyyym(), Nil{})):
  C.cut_ok(2n, B.Frees{}, r10_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_10yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_10yyyyyyyyyyyxyx(), B.Gap{3n, Game.North{}, B.Outs{}, r10_10yyyyyyyyyyyxyyx(), B.Cut{4n, B.Links{}, r10_10yyyyyyyyyyyxyyyx(), r10_10yyyyyyyyyyyxyyyy()}}}}, r10_10yyyyyyyyyyyy()}}}}, T.foot(), r10_10yyyyyyym(), Nil{}, r10_10yyyyyyyxm(), r10_10yyyyyyyym(), r10_10yyyyyyyxe(), r10_10yyyyyyyye(), r10_10yyyyyyyx_ok(), r10_10yyyyyyyy_ok())

def r10_10yyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Passes{B.Sil{}}, r10_10yyyyyyx(), B.Cut{2n, B.Frees{}, r10_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_10yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_10yyyyyyyyyyyxyx(), B.Gap{3n, Game.North{}, B.Outs{}, r10_10yyyyyyyyyyyxyyx(), B.Cut{4n, B.Links{}, r10_10yyyyyyyyyyyxyyyx(), r10_10yyyyyyyyyyyxyyyy()}}}}, r10_10yyyyyyyyyyyy()}}}}}}, T.foot(), r10_10yyyyyym(), Nil{})):
  C.cut_ok(2n, B.Passes{B.Sil{}}, r10_10yyyyyyx(), B.Cut{2n, B.Frees{}, r10_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_10yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_10yyyyyyyyyyyxyx(), B.Gap{3n, Game.North{}, B.Outs{}, r10_10yyyyyyyyyyyxyyx(), B.Cut{4n, B.Links{}, r10_10yyyyyyyyyyyxyyyx(), r10_10yyyyyyyyyyyxyyyy()}}}}, r10_10yyyyyyyyyyyy()}}}}}, T.foot(), r10_10yyyyyym(), Nil{}, r10_10yyyyyyxm(), r10_10yyyyyyym(), r10_10yyyyyyxe(), r10_10yyyyyyye(), r10_10yyyyyyx_ok(), r10_10yyyyyyy_ok())

def r10_10yyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Crosses{}, r10_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_10yyyyyyx(), B.Cut{2n, B.Frees{}, r10_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_10yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_10yyyyyyyyyyyxyx(), B.Gap{3n, Game.North{}, B.Outs{}, r10_10yyyyyyyyyyyxyyx(), B.Cut{4n, B.Links{}, r10_10yyyyyyyyyyyxyyyx(), r10_10yyyyyyyyyyyxyyyy()}}}}, r10_10yyyyyyyyyyyy()}}}}}}}, T.foot(), r10_10yyyyym(), Nil{})):
  C.cut_ok(2n, B.Crosses{}, r10_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_10yyyyyyx(), B.Cut{2n, B.Frees{}, r10_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_10yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_10yyyyyyyyyyyxyx(), B.Gap{3n, Game.North{}, B.Outs{}, r10_10yyyyyyyyyyyxyyx(), B.Cut{4n, B.Links{}, r10_10yyyyyyyyyyyxyyyx(), r10_10yyyyyyyyyyyxyyyy()}}}}, r10_10yyyyyyyyyyyy()}}}}}}, T.foot(), r10_10yyyyym(), Nil{}, r10_10yyyyyxm(), r10_10yyyyyym(), r10_10yyyyyxe(), r10_10yyyyyye(), r10_10yyyyyx_ok(), r10_10yyyyyy_ok())

def r10_10yyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Points{Game.East{}}, r10_10yyyyx(), B.Cut{2n, B.Crosses{}, r10_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_10yyyyyyx(), B.Cut{2n, B.Frees{}, r10_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_10yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_10yyyyyyyyyyyxyx(), B.Gap{3n, Game.North{}, B.Outs{}, r10_10yyyyyyyyyyyxyyx(), B.Cut{4n, B.Links{}, r10_10yyyyyyyyyyyxyyyx(), r10_10yyyyyyyyyyyxyyyy()}}}}, r10_10yyyyyyyyyyyy()}}}}}}}}, T.foot(), r10_10yyyym(), Nil{})):
  C.cut_ok(2n, B.Points{Game.East{}}, r10_10yyyyx(), B.Cut{2n, B.Crosses{}, r10_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_10yyyyyyx(), B.Cut{2n, B.Frees{}, r10_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_10yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_10yyyyyyyyyyyxyx(), B.Gap{3n, Game.North{}, B.Outs{}, r10_10yyyyyyyyyyyxyyx(), B.Cut{4n, B.Links{}, r10_10yyyyyyyyyyyxyyyx(), r10_10yyyyyyyyyyyxyyyy()}}}}, r10_10yyyyyyyyyyyy()}}}}}}}, T.foot(), r10_10yyyym(), Nil{}, r10_10yyyyxm(), r10_10yyyyym(), r10_10yyyyxe(), r10_10yyyyye(), r10_10yyyyx_ok(), r10_10yyyyy_ok())

def r10_10yyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Points{Game.West{}}, r10_10yyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_10yyyyx(), B.Cut{2n, B.Crosses{}, r10_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_10yyyyyyx(), B.Cut{2n, B.Frees{}, r10_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_10yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_10yyyyyyyyyyyxyx(), B.Gap{3n, Game.North{}, B.Outs{}, r10_10yyyyyyyyyyyxyyx(), B.Cut{4n, B.Links{}, r10_10yyyyyyyyyyyxyyyx(), r10_10yyyyyyyyyyyxyyyy()}}}}, r10_10yyyyyyyyyyyy()}}}}}}}}}, T.foot(), r10_10yyym(), Nil{})):
  C.cut_ok(2n, B.Points{Game.West{}}, r10_10yyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_10yyyyx(), B.Cut{2n, B.Crosses{}, r10_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_10yyyyyyx(), B.Cut{2n, B.Frees{}, r10_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_10yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_10yyyyyyyyyyyxyx(), B.Gap{3n, Game.North{}, B.Outs{}, r10_10yyyyyyyyyyyxyyx(), B.Cut{4n, B.Links{}, r10_10yyyyyyyyyyyxyyyx(), r10_10yyyyyyyyyyyxyyyy()}}}}, r10_10yyyyyyyyyyyy()}}}}}}}}, T.foot(), r10_10yyym(), Nil{}, r10_10yyyxm(), r10_10yyyym(), r10_10yyyxe(), r10_10yyyye(), r10_10yyyx_ok(), r10_10yyyy_ok())

def r10_10yy_ok() -> M.Yes(B.check(B.Cut{2n, B.Armed{Game.East{}}, r10_10yyx(), B.Cut{2n, B.Points{Game.West{}}, r10_10yyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_10yyyyx(), B.Cut{2n, B.Crosses{}, r10_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_10yyyyyyx(), B.Cut{2n, B.Frees{}, r10_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_10yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_10yyyyyyyyyyyxyx(), B.Gap{3n, Game.North{}, B.Outs{}, r10_10yyyyyyyyyyyxyyx(), B.Cut{4n, B.Links{}, r10_10yyyyyyyyyyyxyyyx(), r10_10yyyyyyyyyyyxyyyy()}}}}, r10_10yyyyyyyyyyyy()}}}}}}}}}}, T.foot(), r10_10yym(), Nil{})):
  C.cut_ok(2n, B.Armed{Game.East{}}, r10_10yyx(), B.Cut{2n, B.Points{Game.West{}}, r10_10yyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_10yyyyx(), B.Cut{2n, B.Crosses{}, r10_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_10yyyyyyx(), B.Cut{2n, B.Frees{}, r10_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_10yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_10yyyyyyyyyyyxyx(), B.Gap{3n, Game.North{}, B.Outs{}, r10_10yyyyyyyyyyyxyyx(), B.Cut{4n, B.Links{}, r10_10yyyyyyyyyyyxyyyx(), r10_10yyyyyyyyyyyxyyyy()}}}}, r10_10yyyyyyyyyyyy()}}}}}}}}}, T.foot(), r10_10yym(), Nil{}, r10_10yyxm(), r10_10yyym(), r10_10yyxe(), r10_10yyye(), r10_10yyx_ok(), r10_10yyy_ok())

def r10_10y_ok() -> M.Yes(B.check(B.Cut{2n, B.Armed{Game.West{}}, r10_10yx(), B.Cut{2n, B.Armed{Game.East{}}, r10_10yyx(), B.Cut{2n, B.Points{Game.West{}}, r10_10yyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_10yyyyx(), B.Cut{2n, B.Crosses{}, r10_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_10yyyyyyx(), B.Cut{2n, B.Frees{}, r10_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_10yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_10yyyyyyyyyyyxyx(), B.Gap{3n, Game.North{}, B.Outs{}, r10_10yyyyyyyyyyyxyyx(), B.Cut{4n, B.Links{}, r10_10yyyyyyyyyyyxyyyx(), r10_10yyyyyyyyyyyxyyyy()}}}}, r10_10yyyyyyyyyyyy()}}}}}}}}}}}, T.foot(), r10_10ym(), Nil{})):
  C.cut_ok(2n, B.Armed{Game.West{}}, r10_10yx(), B.Cut{2n, B.Armed{Game.East{}}, r10_10yyx(), B.Cut{2n, B.Points{Game.West{}}, r10_10yyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_10yyyyx(), B.Cut{2n, B.Crosses{}, r10_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_10yyyyyyx(), B.Cut{2n, B.Frees{}, r10_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_10yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_10yyyyyyyyyyyxyx(), B.Gap{3n, Game.North{}, B.Outs{}, r10_10yyyyyyyyyyyxyyx(), B.Cut{4n, B.Links{}, r10_10yyyyyyyyyyyxyyyx(), r10_10yyyyyyyyyyyxyyyy()}}}}, r10_10yyyyyyyyyyyy()}}}}}}}}}}, T.foot(), r10_10ym(), Nil{}, r10_10yxm(), r10_10yym(), r10_10yxe(), r10_10yye(), r10_10yx_ok(), r10_10yy_ok())

def r10_10_ok() -> M.Yes(B.check(B.Cut{2n, B.Aims{Game.South{}}, r10_10x(), B.Cut{2n, B.Armed{Game.West{}}, r10_10yx(), B.Cut{2n, B.Armed{Game.East{}}, r10_10yyx(), B.Cut{2n, B.Points{Game.West{}}, r10_10yyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_10yyyyx(), B.Cut{2n, B.Crosses{}, r10_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_10yyyyyyx(), B.Cut{2n, B.Frees{}, r10_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_10yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_10yyyyyyyyyyyxyx(), B.Gap{3n, Game.North{}, B.Outs{}, r10_10yyyyyyyyyyyxyyx(), B.Cut{4n, B.Links{}, r10_10yyyyyyyyyyyxyyyx(), r10_10yyyyyyyyyyyxyyyy()}}}}, r10_10yyyyyyyyyyyy()}}}}}}}}}}}}, T.foot(), r10_10m(), Nil{})):
  C.cut_ok(2n, B.Aims{Game.South{}}, r10_10x(), B.Cut{2n, B.Armed{Game.West{}}, r10_10yx(), B.Cut{2n, B.Armed{Game.East{}}, r10_10yyx(), B.Cut{2n, B.Points{Game.West{}}, r10_10yyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_10yyyyx(), B.Cut{2n, B.Crosses{}, r10_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_10yyyyyyx(), B.Cut{2n, B.Frees{}, r10_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_10yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_10yyyyyyyyyyyxyx(), B.Gap{3n, Game.North{}, B.Outs{}, r10_10yyyyyyyyyyyxyyx(), B.Cut{4n, B.Links{}, r10_10yyyyyyyyyyyxyyyx(), r10_10yyyyyyyyyyyxyyyy()}}}}, r10_10yyyyyyyyyyyy()}}}}}}}}}}}, T.foot(), r10_10m(), Nil{}, r10_10xm(), r10_10ym(), r10_10xe(), r10_10ye(), r10_10x_ok(), r10_10y_ok())

def r10_11m() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r10_11e() -> {r10_11m() == B.meld(T.a10(), T.b11()) : +List<B.Mask>}:
  {==}

def r10_11() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Cut{0n, B.Links{}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Gap{1n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{1n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Points{Game.West{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 2n}, B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, B.Cut{0n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{0n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{0n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{0n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{0n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}, B.Cut{0n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{0n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{0n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{0n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Cut{0n, B.Links{}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Sand{}, 0n}}}}}}}}}}}}}}, B.Full{}}}

def r10_11_ok() -> M.Yes(B.check(r10_11(), T.foot(), r10_11m(), Nil{})):
  {==}

def row10() -> +List<B.Tree>:
  [B.Cut{3n, B.To{5n}, r10_0x(), B.Cut{2n, B.Links{}, r10_0yx(), r10_0yy()}}, B.Cut{3n, B.Dead{}, B.Cut{0n, B.To{4n}, r10_1xx(), B.Cut{1n, B.Belts{}, r10_1xyx(), B.Cut{1n, B.Passes{B.Sil{}}, r10_1xyyx(), B.Cut{2n, B.Dead{}, r10_1xyyyx(), B.Cut{2n, B.Crosses{}, r10_1xyyyyx(), B.Cut{2n, B.Links{}, r10_1xyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r10_1xyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r10_1xyyyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r10_1xyyyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r10_1xyyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r10_1xyyyyyyyyyyx(), B.Cut{5n, B.To{1n}, B.Cut{0n, B.Hubs{}, r10_1xyyyyyyyyyyyxx(), B.Cut{0n, B.Overs{}, r10_1xyyyyyyyyyyyxyx(), B.Cut{0n, B.Belts{}, r10_1xyyyyyyyyyyyxyyx(), r10_1xyyyyyyyyyyyxyyy()}}}, r10_1xyyyyyyyyyyyy()}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_1yxx(), B.Cut{3n, B.Crosses{}, r10_1yxyx(), B.Cut{3n, B.Links{}, r10_1yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r10_1yxyyyx(), B.Cut{3n, B.Points{Game.West{}}, r10_1yxyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r10_1yxyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r10_1yxyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r10_1yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r10_1yxyyyyyyyyx(), r10_1yxyyyyyyyyy()}}}}}}}}}, r10_1yy()}}, B.Cut{3n, B.Dead{}, B.Cut{1n, B.Belts{}, r10_2xx(), B.Cut{1n, B.Passes{B.Sil{}}, r10_2xyx(), B.Cut{2n, B.Dead{}, r10_2xyyx(), B.Cut{2n, B.Crosses{}, r10_2xyyyx(), B.Cut{2n, B.Ends{}, r10_2xyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_2xyyyyyx(), r10_2xyyyyyy()}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_2yxx(), B.Cut{3n, B.Crosses{}, r10_2yxyx(), B.Cut{3n, B.Ends{}, r10_2yxyyx(), B.Cut{3n, B.Points{Game.East{}}, r10_2yxyyyx(), B.Cut{3n, B.Points{Game.West{}}, r10_2yxyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r10_2yxyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r10_2yxyyyyyyx(), B.Cut{3n, B.Aims{Game.East{}}, r10_2yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r10_2yxyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r10_2yxyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r10_2yxyyyyyyyyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r10_2yxyyyyyyyyyyyx(), r10_2yxyyyyyyyyyyyy()}}}}}}}}}}}}, r10_2yy()}}, B.Cut{3n, B.To{5n}, r10_3x(), B.Cut{2n, B.Links{}, r10_3yx(), r10_3yy()}}, B.Cut{3n, B.Frees{}, r10_4x(), B.Cut{3n, B.Lets{B.Sand{}}, r10_4yx(), B.Cut{3n, B.Lets{B.Coal{}}, r10_4yyx(), B.Cut{3n, B.Trays{}, r10_4yyyx(), B.Cut{3n, B.Ends{}, r10_4yyyyx(), B.Cut{3n, B.Overs{}, r10_4yyyyyx(), B.Cut{3n, B.To{5n}, r10_4yyyyyyx(), B.Cut{3n, B.To{2n}, r10_4yyyyyyyx(), B.Cut{3n, B.To{1n}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_4yyyyyyyyxxx(), B.Cut{1n, B.Belts{}, r10_4yyyyyyyyxxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_4yyyyyyyyxxyyx(), r10_4yyyyyyyyxxyyy()}}}, r10_4yyyyyyyyxy()}, r10_4yyyyyyyyy()}}}}}}}}}, r10_5(), r10_6(), r10_7(), r10_8(), B.Cut{2n, B.Aims{Game.South{}}, r10_9x(), B.Cut{2n, B.Armed{Game.West{}}, r10_9yx(), B.Cut{2n, B.Armed{Game.East{}}, r10_9yyx(), B.Cut{2n, B.Points{Game.West{}}, r10_9yyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_9yyyyx(), B.Cut{2n, B.Crosses{}, r10_9yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_9yyyyyyx(), B.Cut{2n, B.Frees{}, r10_9yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_9yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_9yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_9yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_9yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_9yyyyyyyyyyyxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_9yyyyyyyyyyyxyyx(), r10_9yyyyyyyyyyyxyyy()}}}, r10_9yyyyyyyyyyyy()}}}}}}}}}}}}, B.Cut{2n, B.Aims{Game.South{}}, r10_10x(), B.Cut{2n, B.Armed{Game.West{}}, r10_10yx(), B.Cut{2n, B.Armed{Game.East{}}, r10_10yyx(), B.Cut{2n, B.Points{Game.West{}}, r10_10yyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_10yyyyx(), B.Cut{2n, B.Crosses{}, r10_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_10yyyyyyx(), B.Cut{2n, B.Frees{}, r10_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_10yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_10yyyyyyyyyyyxyx(), B.Gap{3n, Game.North{}, B.Outs{}, r10_10yyyyyyyyyyyxyyx(), B.Cut{4n, B.Links{}, r10_10yyyyyyyyyyyxyyyx(), r10_10yyyyyyyyyyyxyyyy()}}}}, r10_10yyyyyyyyyyyy()}}}}}}}}}}}}, r10_11()]

def row10_is() -> {[B.Cut{3n, B.To{5n}, r10_0x(), B.Cut{2n, B.Links{}, r10_0yx(), r10_0yy()}}, B.Cut{3n, B.Dead{}, B.Cut{0n, B.To{4n}, r10_1xx(), B.Cut{1n, B.Belts{}, r10_1xyx(), B.Cut{1n, B.Passes{B.Sil{}}, r10_1xyyx(), B.Cut{2n, B.Dead{}, r10_1xyyyx(), B.Cut{2n, B.Crosses{}, r10_1xyyyyx(), B.Cut{2n, B.Links{}, r10_1xyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r10_1xyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r10_1xyyyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r10_1xyyyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r10_1xyyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r10_1xyyyyyyyyyyx(), B.Cut{5n, B.To{1n}, B.Cut{0n, B.Hubs{}, r10_1xyyyyyyyyyyyxx(), B.Cut{0n, B.Overs{}, r10_1xyyyyyyyyyyyxyx(), B.Cut{0n, B.Belts{}, r10_1xyyyyyyyyyyyxyyx(), r10_1xyyyyyyyyyyyxyyy()}}}, r10_1xyyyyyyyyyyyy()}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_1yxx(), B.Cut{3n, B.Crosses{}, r10_1yxyx(), B.Cut{3n, B.Links{}, r10_1yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r10_1yxyyyx(), B.Cut{3n, B.Points{Game.West{}}, r10_1yxyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r10_1yxyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r10_1yxyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r10_1yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r10_1yxyyyyyyyyx(), r10_1yxyyyyyyyyy()}}}}}}}}}, r10_1yy()}}, B.Cut{3n, B.Dead{}, B.Cut{1n, B.Belts{}, r10_2xx(), B.Cut{1n, B.Passes{B.Sil{}}, r10_2xyx(), B.Cut{2n, B.Dead{}, r10_2xyyx(), B.Cut{2n, B.Crosses{}, r10_2xyyyx(), B.Cut{2n, B.Ends{}, r10_2xyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_2xyyyyyx(), r10_2xyyyyyy()}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_2yxx(), B.Cut{3n, B.Crosses{}, r10_2yxyx(), B.Cut{3n, B.Ends{}, r10_2yxyyx(), B.Cut{3n, B.Points{Game.East{}}, r10_2yxyyyx(), B.Cut{3n, B.Points{Game.West{}}, r10_2yxyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r10_2yxyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r10_2yxyyyyyyx(), B.Cut{3n, B.Aims{Game.East{}}, r10_2yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r10_2yxyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r10_2yxyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r10_2yxyyyyyyyyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r10_2yxyyyyyyyyyyyx(), r10_2yxyyyyyyyyyyyy()}}}}}}}}}}}}, r10_2yy()}}, B.Cut{3n, B.To{5n}, r10_3x(), B.Cut{2n, B.Links{}, r10_3yx(), r10_3yy()}}, B.Cut{3n, B.Frees{}, r10_4x(), B.Cut{3n, B.Lets{B.Sand{}}, r10_4yx(), B.Cut{3n, B.Lets{B.Coal{}}, r10_4yyx(), B.Cut{3n, B.Trays{}, r10_4yyyx(), B.Cut{3n, B.Ends{}, r10_4yyyyx(), B.Cut{3n, B.Overs{}, r10_4yyyyyx(), B.Cut{3n, B.To{5n}, r10_4yyyyyyx(), B.Cut{3n, B.To{2n}, r10_4yyyyyyyx(), B.Cut{3n, B.To{1n}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_4yyyyyyyyxxx(), B.Cut{1n, B.Belts{}, r10_4yyyyyyyyxxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_4yyyyyyyyxxyyx(), r10_4yyyyyyyyxxyyy()}}}, r10_4yyyyyyyyxy()}, r10_4yyyyyyyyy()}}}}}}}}}, r10_5(), r10_6(), r10_7(), r10_8(), B.Cut{2n, B.Aims{Game.South{}}, r10_9x(), B.Cut{2n, B.Armed{Game.West{}}, r10_9yx(), B.Cut{2n, B.Armed{Game.East{}}, r10_9yyx(), B.Cut{2n, B.Points{Game.West{}}, r10_9yyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_9yyyyx(), B.Cut{2n, B.Crosses{}, r10_9yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_9yyyyyyx(), B.Cut{2n, B.Frees{}, r10_9yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_9yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_9yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_9yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_9yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_9yyyyyyyyyyyxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_9yyyyyyyyyyyxyyx(), r10_9yyyyyyyyyyyxyyy()}}}, r10_9yyyyyyyyyyyy()}}}}}}}}}}}}, B.Cut{2n, B.Aims{Game.South{}}, r10_10x(), B.Cut{2n, B.Armed{Game.West{}}, r10_10yx(), B.Cut{2n, B.Armed{Game.East{}}, r10_10yyx(), B.Cut{2n, B.Points{Game.West{}}, r10_10yyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_10yyyyx(), B.Cut{2n, B.Crosses{}, r10_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_10yyyyyyx(), B.Cut{2n, B.Frees{}, r10_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_10yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_10yyyyyyyyyyyxyx(), B.Gap{3n, Game.North{}, B.Outs{}, r10_10yyyyyyyyyyyxyyx(), B.Cut{4n, B.Links{}, r10_10yyyyyyyyyyyxyyyx(), r10_10yyyyyyyyyyyxyyyy()}}}}, r10_10yyyyyyyyyyyy()}}}}}}}}}}}}, r10_11()] == row10() : +List<B.Tree>}:
  {==}

def row10_bs() -> {[T.b0(), T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()] == T.bs() : +List<+List<B.Mask>>}:
  {==}

def row10_ok() -> M.Yes(B.row(row10(), T.foot(), T.a10(), T.bs())):
  %row10_is() : M.Yes(B.row(_, T.foot(), T.a10(), T.bs()))
  %row10_bs() : M.Yes(B.row([B.Cut{3n, B.To{5n}, r10_0x(), B.Cut{2n, B.Links{}, r10_0yx(), r10_0yy()}}, B.Cut{3n, B.Dead{}, B.Cut{0n, B.To{4n}, r10_1xx(), B.Cut{1n, B.Belts{}, r10_1xyx(), B.Cut{1n, B.Passes{B.Sil{}}, r10_1xyyx(), B.Cut{2n, B.Dead{}, r10_1xyyyx(), B.Cut{2n, B.Crosses{}, r10_1xyyyyx(), B.Cut{2n, B.Links{}, r10_1xyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r10_1xyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r10_1xyyyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r10_1xyyyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r10_1xyyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r10_1xyyyyyyyyyyx(), B.Cut{5n, B.To{1n}, B.Cut{0n, B.Hubs{}, r10_1xyyyyyyyyyyyxx(), B.Cut{0n, B.Overs{}, r10_1xyyyyyyyyyyyxyx(), B.Cut{0n, B.Belts{}, r10_1xyyyyyyyyyyyxyyx(), r10_1xyyyyyyyyyyyxyyy()}}}, r10_1xyyyyyyyyyyyy()}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_1yxx(), B.Cut{3n, B.Crosses{}, r10_1yxyx(), B.Cut{3n, B.Links{}, r10_1yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r10_1yxyyyx(), B.Cut{3n, B.Points{Game.West{}}, r10_1yxyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r10_1yxyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r10_1yxyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r10_1yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r10_1yxyyyyyyyyx(), r10_1yxyyyyyyyyy()}}}}}}}}}, r10_1yy()}}, B.Cut{3n, B.Dead{}, B.Cut{1n, B.Belts{}, r10_2xx(), B.Cut{1n, B.Passes{B.Sil{}}, r10_2xyx(), B.Cut{2n, B.Dead{}, r10_2xyyx(), B.Cut{2n, B.Crosses{}, r10_2xyyyx(), B.Cut{2n, B.Ends{}, r10_2xyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_2xyyyyyx(), r10_2xyyyyyy()}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_2yxx(), B.Cut{3n, B.Crosses{}, r10_2yxyx(), B.Cut{3n, B.Ends{}, r10_2yxyyx(), B.Cut{3n, B.Points{Game.East{}}, r10_2yxyyyx(), B.Cut{3n, B.Points{Game.West{}}, r10_2yxyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r10_2yxyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r10_2yxyyyyyyx(), B.Cut{3n, B.Aims{Game.East{}}, r10_2yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r10_2yxyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r10_2yxyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r10_2yxyyyyyyyyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r10_2yxyyyyyyyyyyyx(), r10_2yxyyyyyyyyyyyy()}}}}}}}}}}}}, r10_2yy()}}, B.Cut{3n, B.To{5n}, r10_3x(), B.Cut{2n, B.Links{}, r10_3yx(), r10_3yy()}}, B.Cut{3n, B.Frees{}, r10_4x(), B.Cut{3n, B.Lets{B.Sand{}}, r10_4yx(), B.Cut{3n, B.Lets{B.Coal{}}, r10_4yyx(), B.Cut{3n, B.Trays{}, r10_4yyyx(), B.Cut{3n, B.Ends{}, r10_4yyyyx(), B.Cut{3n, B.Overs{}, r10_4yyyyyx(), B.Cut{3n, B.To{5n}, r10_4yyyyyyx(), B.Cut{3n, B.To{2n}, r10_4yyyyyyyx(), B.Cut{3n, B.To{1n}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_4yyyyyyyyxxx(), B.Cut{1n, B.Belts{}, r10_4yyyyyyyyxxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_4yyyyyyyyxxyyx(), r10_4yyyyyyyyxxyyy()}}}, r10_4yyyyyyyyxy()}, r10_4yyyyyyyyy()}}}}}}}}}, r10_5(), r10_6(), r10_7(), r10_8(), B.Cut{2n, B.Aims{Game.South{}}, r10_9x(), B.Cut{2n, B.Armed{Game.West{}}, r10_9yx(), B.Cut{2n, B.Armed{Game.East{}}, r10_9yyx(), B.Cut{2n, B.Points{Game.West{}}, r10_9yyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_9yyyyx(), B.Cut{2n, B.Crosses{}, r10_9yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_9yyyyyyx(), B.Cut{2n, B.Frees{}, r10_9yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_9yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_9yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_9yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_9yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_9yyyyyyyyyyyxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_9yyyyyyyyyyyxyyx(), r10_9yyyyyyyyyyyxyyy()}}}, r10_9yyyyyyyyyyyy()}}}}}}}}}}}}, B.Cut{2n, B.Aims{Game.South{}}, r10_10x(), B.Cut{2n, B.Armed{Game.West{}}, r10_10yx(), B.Cut{2n, B.Armed{Game.East{}}, r10_10yyx(), B.Cut{2n, B.Points{Game.West{}}, r10_10yyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_10yyyyx(), B.Cut{2n, B.Crosses{}, r10_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_10yyyyyyx(), B.Cut{2n, B.Frees{}, r10_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_10yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_10yyyyyyyyyyyxyx(), B.Gap{3n, Game.North{}, B.Outs{}, r10_10yyyyyyyyyyyxyyx(), B.Cut{4n, B.Links{}, r10_10yyyyyyyyyyyxyyyx(), r10_10yyyyyyyyyyyxyyyy()}}}}, r10_10yyyyyyyyyyyy()}}}}}}}}}}}}, r10_11()], T.foot(), T.a10(), _))
  C.row_ok(B.Cut{3n, B.To{5n}, r10_0x(), B.Cut{2n, B.Links{}, r10_0yx(), r10_0yy()}}, [B.Cut{3n, B.Dead{}, B.Cut{0n, B.To{4n}, r10_1xx(), B.Cut{1n, B.Belts{}, r10_1xyx(), B.Cut{1n, B.Passes{B.Sil{}}, r10_1xyyx(), B.Cut{2n, B.Dead{}, r10_1xyyyx(), B.Cut{2n, B.Crosses{}, r10_1xyyyyx(), B.Cut{2n, B.Links{}, r10_1xyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r10_1xyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r10_1xyyyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r10_1xyyyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r10_1xyyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r10_1xyyyyyyyyyyx(), B.Cut{5n, B.To{1n}, B.Cut{0n, B.Hubs{}, r10_1xyyyyyyyyyyyxx(), B.Cut{0n, B.Overs{}, r10_1xyyyyyyyyyyyxyx(), B.Cut{0n, B.Belts{}, r10_1xyyyyyyyyyyyxyyx(), r10_1xyyyyyyyyyyyxyyy()}}}, r10_1xyyyyyyyyyyyy()}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_1yxx(), B.Cut{3n, B.Crosses{}, r10_1yxyx(), B.Cut{3n, B.Links{}, r10_1yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r10_1yxyyyx(), B.Cut{3n, B.Points{Game.West{}}, r10_1yxyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r10_1yxyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r10_1yxyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r10_1yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r10_1yxyyyyyyyyx(), r10_1yxyyyyyyyyy()}}}}}}}}}, r10_1yy()}}, B.Cut{3n, B.Dead{}, B.Cut{1n, B.Belts{}, r10_2xx(), B.Cut{1n, B.Passes{B.Sil{}}, r10_2xyx(), B.Cut{2n, B.Dead{}, r10_2xyyx(), B.Cut{2n, B.Crosses{}, r10_2xyyyx(), B.Cut{2n, B.Ends{}, r10_2xyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_2xyyyyyx(), r10_2xyyyyyy()}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_2yxx(), B.Cut{3n, B.Crosses{}, r10_2yxyx(), B.Cut{3n, B.Ends{}, r10_2yxyyx(), B.Cut{3n, B.Points{Game.East{}}, r10_2yxyyyx(), B.Cut{3n, B.Points{Game.West{}}, r10_2yxyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r10_2yxyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r10_2yxyyyyyyx(), B.Cut{3n, B.Aims{Game.East{}}, r10_2yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r10_2yxyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r10_2yxyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r10_2yxyyyyyyyyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r10_2yxyyyyyyyyyyyx(), r10_2yxyyyyyyyyyyyy()}}}}}}}}}}}}, r10_2yy()}}, B.Cut{3n, B.To{5n}, r10_3x(), B.Cut{2n, B.Links{}, r10_3yx(), r10_3yy()}}, B.Cut{3n, B.Frees{}, r10_4x(), B.Cut{3n, B.Lets{B.Sand{}}, r10_4yx(), B.Cut{3n, B.Lets{B.Coal{}}, r10_4yyx(), B.Cut{3n, B.Trays{}, r10_4yyyx(), B.Cut{3n, B.Ends{}, r10_4yyyyx(), B.Cut{3n, B.Overs{}, r10_4yyyyyx(), B.Cut{3n, B.To{5n}, r10_4yyyyyyx(), B.Cut{3n, B.To{2n}, r10_4yyyyyyyx(), B.Cut{3n, B.To{1n}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_4yyyyyyyyxxx(), B.Cut{1n, B.Belts{}, r10_4yyyyyyyyxxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_4yyyyyyyyxxyyx(), r10_4yyyyyyyyxxyyy()}}}, r10_4yyyyyyyyxy()}, r10_4yyyyyyyyy()}}}}}}}}}, r10_5(), r10_6(), r10_7(), r10_8(), B.Cut{2n, B.Aims{Game.South{}}, r10_9x(), B.Cut{2n, B.Armed{Game.West{}}, r10_9yx(), B.Cut{2n, B.Armed{Game.East{}}, r10_9yyx(), B.Cut{2n, B.Points{Game.West{}}, r10_9yyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_9yyyyx(), B.Cut{2n, B.Crosses{}, r10_9yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_9yyyyyyx(), B.Cut{2n, B.Frees{}, r10_9yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_9yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_9yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_9yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_9yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_9yyyyyyyyyyyxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_9yyyyyyyyyyyxyyx(), r10_9yyyyyyyyyyyxyyy()}}}, r10_9yyyyyyyyyyyy()}}}}}}}}}}}}, B.Cut{2n, B.Aims{Game.South{}}, r10_10x(), B.Cut{2n, B.Armed{Game.West{}}, r10_10yx(), B.Cut{2n, B.Armed{Game.East{}}, r10_10yyx(), B.Cut{2n, B.Points{Game.West{}}, r10_10yyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_10yyyyx(), B.Cut{2n, B.Crosses{}, r10_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_10yyyyyyx(), B.Cut{2n, B.Frees{}, r10_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_10yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_10yyyyyyyyyyyxyx(), B.Gap{3n, Game.North{}, B.Outs{}, r10_10yyyyyyyyyyyxyyx(), B.Cut{4n, B.Links{}, r10_10yyyyyyyyyyyxyyyx(), r10_10yyyyyyyyyyyxyyyy()}}}}, r10_10yyyyyyyyyyyy()}}}}}}}}}}}}, r10_11()], T.foot(), T.a10(), T.b0(), [T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r10_0m(), r10_0e(), r10_0_ok(), C.row_ok(B.Cut{3n, B.Dead{}, B.Cut{0n, B.To{4n}, r10_1xx(), B.Cut{1n, B.Belts{}, r10_1xyx(), B.Cut{1n, B.Passes{B.Sil{}}, r10_1xyyx(), B.Cut{2n, B.Dead{}, r10_1xyyyx(), B.Cut{2n, B.Crosses{}, r10_1xyyyyx(), B.Cut{2n, B.Links{}, r10_1xyyyyyx(), B.Cut{2n, B.Points{Game.North{}}, r10_1xyyyyyyx(), B.Cut{2n, B.Points{Game.West{}}, r10_1xyyyyyyyx(), B.Cut{2n, B.Points{Game.South{}}, r10_1xyyyyyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r10_1xyyyyyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r10_1xyyyyyyyyyyx(), B.Cut{5n, B.To{1n}, B.Cut{0n, B.Hubs{}, r10_1xyyyyyyyyyyyxx(), B.Cut{0n, B.Overs{}, r10_1xyyyyyyyyyyyxyx(), B.Cut{0n, B.Belts{}, r10_1xyyyyyyyyyyyxyyx(), r10_1xyyyyyyyyyyyxyyy()}}}, r10_1xyyyyyyyyyyyy()}}}}}}}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_1yxx(), B.Cut{3n, B.Crosses{}, r10_1yxyx(), B.Cut{3n, B.Links{}, r10_1yxyyx(), B.Cut{3n, B.Points{Game.North{}}, r10_1yxyyyx(), B.Cut{3n, B.Points{Game.West{}}, r10_1yxyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r10_1yxyyyyyx(), B.Cut{3n, B.Passes{B.Coal{}}, r10_1yxyyyyyyx(), B.Cut{3n, B.Passes{B.Sand{}}, r10_1yxyyyyyyyx(), B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, r10_1yxyyyyyyyyx(), r10_1yxyyyyyyyyy()}}}}}}}}}, r10_1yy()}}, [B.Cut{3n, B.Dead{}, B.Cut{1n, B.Belts{}, r10_2xx(), B.Cut{1n, B.Passes{B.Sil{}}, r10_2xyx(), B.Cut{2n, B.Dead{}, r10_2xyyx(), B.Cut{2n, B.Crosses{}, r10_2xyyyx(), B.Cut{2n, B.Ends{}, r10_2xyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_2xyyyyyx(), r10_2xyyyyyy()}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_2yxx(), B.Cut{3n, B.Crosses{}, r10_2yxyx(), B.Cut{3n, B.Ends{}, r10_2yxyyx(), B.Cut{3n, B.Points{Game.East{}}, r10_2yxyyyx(), B.Cut{3n, B.Points{Game.West{}}, r10_2yxyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r10_2yxyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r10_2yxyyyyyyx(), B.Cut{3n, B.Aims{Game.East{}}, r10_2yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r10_2yxyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r10_2yxyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r10_2yxyyyyyyyyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r10_2yxyyyyyyyyyyyx(), r10_2yxyyyyyyyyyyyy()}}}}}}}}}}}}, r10_2yy()}}, B.Cut{3n, B.To{5n}, r10_3x(), B.Cut{2n, B.Links{}, r10_3yx(), r10_3yy()}}, B.Cut{3n, B.Frees{}, r10_4x(), B.Cut{3n, B.Lets{B.Sand{}}, r10_4yx(), B.Cut{3n, B.Lets{B.Coal{}}, r10_4yyx(), B.Cut{3n, B.Trays{}, r10_4yyyx(), B.Cut{3n, B.Ends{}, r10_4yyyyx(), B.Cut{3n, B.Overs{}, r10_4yyyyyx(), B.Cut{3n, B.To{5n}, r10_4yyyyyyx(), B.Cut{3n, B.To{2n}, r10_4yyyyyyyx(), B.Cut{3n, B.To{1n}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_4yyyyyyyyxxx(), B.Cut{1n, B.Belts{}, r10_4yyyyyyyyxxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_4yyyyyyyyxxyyx(), r10_4yyyyyyyyxxyyy()}}}, r10_4yyyyyyyyxy()}, r10_4yyyyyyyyy()}}}}}}}}}, r10_5(), r10_6(), r10_7(), r10_8(), B.Cut{2n, B.Aims{Game.South{}}, r10_9x(), B.Cut{2n, B.Armed{Game.West{}}, r10_9yx(), B.Cut{2n, B.Armed{Game.East{}}, r10_9yyx(), B.Cut{2n, B.Points{Game.West{}}, r10_9yyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_9yyyyx(), B.Cut{2n, B.Crosses{}, r10_9yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_9yyyyyyx(), B.Cut{2n, B.Frees{}, r10_9yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_9yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_9yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_9yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_9yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_9yyyyyyyyyyyxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_9yyyyyyyyyyyxyyx(), r10_9yyyyyyyyyyyxyyy()}}}, r10_9yyyyyyyyyyyy()}}}}}}}}}}}}, B.Cut{2n, B.Aims{Game.South{}}, r10_10x(), B.Cut{2n, B.Armed{Game.West{}}, r10_10yx(), B.Cut{2n, B.Armed{Game.East{}}, r10_10yyx(), B.Cut{2n, B.Points{Game.West{}}, r10_10yyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_10yyyyx(), B.Cut{2n, B.Crosses{}, r10_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_10yyyyyyx(), B.Cut{2n, B.Frees{}, r10_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_10yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_10yyyyyyyyyyyxyx(), B.Gap{3n, Game.North{}, B.Outs{}, r10_10yyyyyyyyyyyxyyx(), B.Cut{4n, B.Links{}, r10_10yyyyyyyyyyyxyyyx(), r10_10yyyyyyyyyyyxyyyy()}}}}, r10_10yyyyyyyyyyyy()}}}}}}}}}}}}, r10_11()], T.foot(), T.a10(), T.b1(), [T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r10_1m(), r10_1e(), r10_1_ok(), C.row_ok(B.Cut{3n, B.Dead{}, B.Cut{1n, B.Belts{}, r10_2xx(), B.Cut{1n, B.Passes{B.Sil{}}, r10_2xyx(), B.Cut{2n, B.Dead{}, r10_2xyyx(), B.Cut{2n, B.Crosses{}, r10_2xyyyx(), B.Cut{2n, B.Ends{}, r10_2xyyyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_2xyyyyyx(), r10_2xyyyyyy()}}}}}}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_2yxx(), B.Cut{3n, B.Crosses{}, r10_2yxyx(), B.Cut{3n, B.Ends{}, r10_2yxyyx(), B.Cut{3n, B.Points{Game.East{}}, r10_2yxyyyx(), B.Cut{3n, B.Points{Game.West{}}, r10_2yxyyyyx(), B.Cut{3n, B.Points{Game.South{}}, r10_2yxyyyyyx(), B.Cut{3n, B.Passes{B.Sil{}}, r10_2yxyyyyyyx(), B.Cut{3n, B.Aims{Game.East{}}, r10_2yxyyyyyyyx(), B.Cut{3n, B.Aims{Game.North{}}, r10_2yxyyyyyyyyx(), B.Cut{3n, B.Aims{Game.South{}}, r10_2yxyyyyyyyyyx(), B.Cut{3n, B.To{3n}, r10_2yxyyyyyyyyyyx(), B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, r10_2yxyyyyyyyyyyyx(), r10_2yxyyyyyyyyyyyy()}}}}}}}}}}}}, r10_2yy()}}, [B.Cut{3n, B.To{5n}, r10_3x(), B.Cut{2n, B.Links{}, r10_3yx(), r10_3yy()}}, B.Cut{3n, B.Frees{}, r10_4x(), B.Cut{3n, B.Lets{B.Sand{}}, r10_4yx(), B.Cut{3n, B.Lets{B.Coal{}}, r10_4yyx(), B.Cut{3n, B.Trays{}, r10_4yyyx(), B.Cut{3n, B.Ends{}, r10_4yyyyx(), B.Cut{3n, B.Overs{}, r10_4yyyyyx(), B.Cut{3n, B.To{5n}, r10_4yyyyyyx(), B.Cut{3n, B.To{2n}, r10_4yyyyyyyx(), B.Cut{3n, B.To{1n}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_4yyyyyyyyxxx(), B.Cut{1n, B.Belts{}, r10_4yyyyyyyyxxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_4yyyyyyyyxxyyx(), r10_4yyyyyyyyxxyyy()}}}, r10_4yyyyyyyyxy()}, r10_4yyyyyyyyy()}}}}}}}}}, r10_5(), r10_6(), r10_7(), r10_8(), B.Cut{2n, B.Aims{Game.South{}}, r10_9x(), B.Cut{2n, B.Armed{Game.West{}}, r10_9yx(), B.Cut{2n, B.Armed{Game.East{}}, r10_9yyx(), B.Cut{2n, B.Points{Game.West{}}, r10_9yyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_9yyyyx(), B.Cut{2n, B.Crosses{}, r10_9yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_9yyyyyyx(), B.Cut{2n, B.Frees{}, r10_9yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_9yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_9yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_9yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_9yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_9yyyyyyyyyyyxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_9yyyyyyyyyyyxyyx(), r10_9yyyyyyyyyyyxyyy()}}}, r10_9yyyyyyyyyyyy()}}}}}}}}}}}}, B.Cut{2n, B.Aims{Game.South{}}, r10_10x(), B.Cut{2n, B.Armed{Game.West{}}, r10_10yx(), B.Cut{2n, B.Armed{Game.East{}}, r10_10yyx(), B.Cut{2n, B.Points{Game.West{}}, r10_10yyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_10yyyyx(), B.Cut{2n, B.Crosses{}, r10_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_10yyyyyyx(), B.Cut{2n, B.Frees{}, r10_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_10yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_10yyyyyyyyyyyxyx(), B.Gap{3n, Game.North{}, B.Outs{}, r10_10yyyyyyyyyyyxyyx(), B.Cut{4n, B.Links{}, r10_10yyyyyyyyyyyxyyyx(), r10_10yyyyyyyyyyyxyyyy()}}}}, r10_10yyyyyyyyyyyy()}}}}}}}}}}}}, r10_11()], T.foot(), T.a10(), T.b2(), [T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r10_2m(), r10_2e(), r10_2_ok(), C.row_ok(B.Cut{3n, B.To{5n}, r10_3x(), B.Cut{2n, B.Links{}, r10_3yx(), r10_3yy()}}, [B.Cut{3n, B.Frees{}, r10_4x(), B.Cut{3n, B.Lets{B.Sand{}}, r10_4yx(), B.Cut{3n, B.Lets{B.Coal{}}, r10_4yyx(), B.Cut{3n, B.Trays{}, r10_4yyyx(), B.Cut{3n, B.Ends{}, r10_4yyyyx(), B.Cut{3n, B.Overs{}, r10_4yyyyyx(), B.Cut{3n, B.To{5n}, r10_4yyyyyyx(), B.Cut{3n, B.To{2n}, r10_4yyyyyyyx(), B.Cut{3n, B.To{1n}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_4yyyyyyyyxxx(), B.Cut{1n, B.Belts{}, r10_4yyyyyyyyxxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_4yyyyyyyyxxyyx(), r10_4yyyyyyyyxxyyy()}}}, r10_4yyyyyyyyxy()}, r10_4yyyyyyyyy()}}}}}}}}}, r10_5(), r10_6(), r10_7(), r10_8(), B.Cut{2n, B.Aims{Game.South{}}, r10_9x(), B.Cut{2n, B.Armed{Game.West{}}, r10_9yx(), B.Cut{2n, B.Armed{Game.East{}}, r10_9yyx(), B.Cut{2n, B.Points{Game.West{}}, r10_9yyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_9yyyyx(), B.Cut{2n, B.Crosses{}, r10_9yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_9yyyyyyx(), B.Cut{2n, B.Frees{}, r10_9yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_9yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_9yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_9yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_9yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_9yyyyyyyyyyyxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_9yyyyyyyyyyyxyyx(), r10_9yyyyyyyyyyyxyyy()}}}, r10_9yyyyyyyyyyyy()}}}}}}}}}}}}, B.Cut{2n, B.Aims{Game.South{}}, r10_10x(), B.Cut{2n, B.Armed{Game.West{}}, r10_10yx(), B.Cut{2n, B.Armed{Game.East{}}, r10_10yyx(), B.Cut{2n, B.Points{Game.West{}}, r10_10yyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_10yyyyx(), B.Cut{2n, B.Crosses{}, r10_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_10yyyyyyx(), B.Cut{2n, B.Frees{}, r10_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_10yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_10yyyyyyyyyyyxyx(), B.Gap{3n, Game.North{}, B.Outs{}, r10_10yyyyyyyyyyyxyyx(), B.Cut{4n, B.Links{}, r10_10yyyyyyyyyyyxyyyx(), r10_10yyyyyyyyyyyxyyyy()}}}}, r10_10yyyyyyyyyyyy()}}}}}}}}}}}}, r10_11()], T.foot(), T.a10(), T.b3(), [T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r10_3m(), r10_3e(), r10_3_ok(), C.row_ok(B.Cut{3n, B.Frees{}, r10_4x(), B.Cut{3n, B.Lets{B.Sand{}}, r10_4yx(), B.Cut{3n, B.Lets{B.Coal{}}, r10_4yyx(), B.Cut{3n, B.Trays{}, r10_4yyyx(), B.Cut{3n, B.Ends{}, r10_4yyyyx(), B.Cut{3n, B.Overs{}, r10_4yyyyyx(), B.Cut{3n, B.To{5n}, r10_4yyyyyyx(), B.Cut{3n, B.To{2n}, r10_4yyyyyyyx(), B.Cut{3n, B.To{1n}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_4yyyyyyyyxxx(), B.Cut{1n, B.Belts{}, r10_4yyyyyyyyxxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_4yyyyyyyyxxyyx(), r10_4yyyyyyyyxxyyy()}}}, r10_4yyyyyyyyxy()}, r10_4yyyyyyyyy()}}}}}}}}}, [r10_5(), r10_6(), r10_7(), r10_8(), B.Cut{2n, B.Aims{Game.South{}}, r10_9x(), B.Cut{2n, B.Armed{Game.West{}}, r10_9yx(), B.Cut{2n, B.Armed{Game.East{}}, r10_9yyx(), B.Cut{2n, B.Points{Game.West{}}, r10_9yyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_9yyyyx(), B.Cut{2n, B.Crosses{}, r10_9yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_9yyyyyyx(), B.Cut{2n, B.Frees{}, r10_9yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_9yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_9yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_9yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_9yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_9yyyyyyyyyyyxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_9yyyyyyyyyyyxyyx(), r10_9yyyyyyyyyyyxyyy()}}}, r10_9yyyyyyyyyyyy()}}}}}}}}}}}}, B.Cut{2n, B.Aims{Game.South{}}, r10_10x(), B.Cut{2n, B.Armed{Game.West{}}, r10_10yx(), B.Cut{2n, B.Armed{Game.East{}}, r10_10yyx(), B.Cut{2n, B.Points{Game.West{}}, r10_10yyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_10yyyyx(), B.Cut{2n, B.Crosses{}, r10_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_10yyyyyyx(), B.Cut{2n, B.Frees{}, r10_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_10yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_10yyyyyyyyyyyxyx(), B.Gap{3n, Game.North{}, B.Outs{}, r10_10yyyyyyyyyyyxyyx(), B.Cut{4n, B.Links{}, r10_10yyyyyyyyyyyxyyyx(), r10_10yyyyyyyyyyyxyyyy()}}}}, r10_10yyyyyyyyyyyy()}}}}}}}}}}}}, r10_11()], T.foot(), T.a10(), T.b4(), [T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r10_4m(), r10_4e(), r10_4_ok(), C.row_ok(r10_5(), [r10_6(), r10_7(), r10_8(), B.Cut{2n, B.Aims{Game.South{}}, r10_9x(), B.Cut{2n, B.Armed{Game.West{}}, r10_9yx(), B.Cut{2n, B.Armed{Game.East{}}, r10_9yyx(), B.Cut{2n, B.Points{Game.West{}}, r10_9yyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_9yyyyx(), B.Cut{2n, B.Crosses{}, r10_9yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_9yyyyyyx(), B.Cut{2n, B.Frees{}, r10_9yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_9yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_9yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_9yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_9yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_9yyyyyyyyyyyxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_9yyyyyyyyyyyxyyx(), r10_9yyyyyyyyyyyxyyy()}}}, r10_9yyyyyyyyyyyy()}}}}}}}}}}}}, B.Cut{2n, B.Aims{Game.South{}}, r10_10x(), B.Cut{2n, B.Armed{Game.West{}}, r10_10yx(), B.Cut{2n, B.Armed{Game.East{}}, r10_10yyx(), B.Cut{2n, B.Points{Game.West{}}, r10_10yyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_10yyyyx(), B.Cut{2n, B.Crosses{}, r10_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_10yyyyyyx(), B.Cut{2n, B.Frees{}, r10_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_10yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_10yyyyyyyyyyyxyx(), B.Gap{3n, Game.North{}, B.Outs{}, r10_10yyyyyyyyyyyxyyx(), B.Cut{4n, B.Links{}, r10_10yyyyyyyyyyyxyyyx(), r10_10yyyyyyyyyyyxyyyy()}}}}, r10_10yyyyyyyyyyyy()}}}}}}}}}}}}, r10_11()], T.foot(), T.a10(), T.b5(), [T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r10_5m(), r10_5e(), r10_5_ok(), C.row_ok(r10_6(), [r10_7(), r10_8(), B.Cut{2n, B.Aims{Game.South{}}, r10_9x(), B.Cut{2n, B.Armed{Game.West{}}, r10_9yx(), B.Cut{2n, B.Armed{Game.East{}}, r10_9yyx(), B.Cut{2n, B.Points{Game.West{}}, r10_9yyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_9yyyyx(), B.Cut{2n, B.Crosses{}, r10_9yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_9yyyyyyx(), B.Cut{2n, B.Frees{}, r10_9yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_9yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_9yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_9yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_9yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_9yyyyyyyyyyyxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_9yyyyyyyyyyyxyyx(), r10_9yyyyyyyyyyyxyyy()}}}, r10_9yyyyyyyyyyyy()}}}}}}}}}}}}, B.Cut{2n, B.Aims{Game.South{}}, r10_10x(), B.Cut{2n, B.Armed{Game.West{}}, r10_10yx(), B.Cut{2n, B.Armed{Game.East{}}, r10_10yyx(), B.Cut{2n, B.Points{Game.West{}}, r10_10yyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_10yyyyx(), B.Cut{2n, B.Crosses{}, r10_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_10yyyyyyx(), B.Cut{2n, B.Frees{}, r10_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_10yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_10yyyyyyyyyyyxyx(), B.Gap{3n, Game.North{}, B.Outs{}, r10_10yyyyyyyyyyyxyyx(), B.Cut{4n, B.Links{}, r10_10yyyyyyyyyyyxyyyx(), r10_10yyyyyyyyyyyxyyyy()}}}}, r10_10yyyyyyyyyyyy()}}}}}}}}}}}}, r10_11()], T.foot(), T.a10(), T.b6(), [T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r10_6m(), r10_6e(), r10_6_ok(), C.row_ok(r10_7(), [r10_8(), B.Cut{2n, B.Aims{Game.South{}}, r10_9x(), B.Cut{2n, B.Armed{Game.West{}}, r10_9yx(), B.Cut{2n, B.Armed{Game.East{}}, r10_9yyx(), B.Cut{2n, B.Points{Game.West{}}, r10_9yyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_9yyyyx(), B.Cut{2n, B.Crosses{}, r10_9yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_9yyyyyyx(), B.Cut{2n, B.Frees{}, r10_9yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_9yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_9yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_9yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_9yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_9yyyyyyyyyyyxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_9yyyyyyyyyyyxyyx(), r10_9yyyyyyyyyyyxyyy()}}}, r10_9yyyyyyyyyyyy()}}}}}}}}}}}}, B.Cut{2n, B.Aims{Game.South{}}, r10_10x(), B.Cut{2n, B.Armed{Game.West{}}, r10_10yx(), B.Cut{2n, B.Armed{Game.East{}}, r10_10yyx(), B.Cut{2n, B.Points{Game.West{}}, r10_10yyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_10yyyyx(), B.Cut{2n, B.Crosses{}, r10_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_10yyyyyyx(), B.Cut{2n, B.Frees{}, r10_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_10yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_10yyyyyyyyyyyxyx(), B.Gap{3n, Game.North{}, B.Outs{}, r10_10yyyyyyyyyyyxyyx(), B.Cut{4n, B.Links{}, r10_10yyyyyyyyyyyxyyyx(), r10_10yyyyyyyyyyyxyyyy()}}}}, r10_10yyyyyyyyyyyy()}}}}}}}}}}}}, r10_11()], T.foot(), T.a10(), T.b7(), [T.b8(), T.b9(), T.b10(), T.b11()], r10_7m(), r10_7e(), r10_7_ok(), C.row_ok(r10_8(), [B.Cut{2n, B.Aims{Game.South{}}, r10_9x(), B.Cut{2n, B.Armed{Game.West{}}, r10_9yx(), B.Cut{2n, B.Armed{Game.East{}}, r10_9yyx(), B.Cut{2n, B.Points{Game.West{}}, r10_9yyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_9yyyyx(), B.Cut{2n, B.Crosses{}, r10_9yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_9yyyyyyx(), B.Cut{2n, B.Frees{}, r10_9yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_9yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_9yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_9yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_9yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_9yyyyyyyyyyyxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_9yyyyyyyyyyyxyyx(), r10_9yyyyyyyyyyyxyyy()}}}, r10_9yyyyyyyyyyyy()}}}}}}}}}}}}, B.Cut{2n, B.Aims{Game.South{}}, r10_10x(), B.Cut{2n, B.Armed{Game.West{}}, r10_10yx(), B.Cut{2n, B.Armed{Game.East{}}, r10_10yyx(), B.Cut{2n, B.Points{Game.West{}}, r10_10yyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_10yyyyx(), B.Cut{2n, B.Crosses{}, r10_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_10yyyyyyx(), B.Cut{2n, B.Frees{}, r10_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_10yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_10yyyyyyyyyyyxyx(), B.Gap{3n, Game.North{}, B.Outs{}, r10_10yyyyyyyyyyyxyyx(), B.Cut{4n, B.Links{}, r10_10yyyyyyyyyyyxyyyx(), r10_10yyyyyyyyyyyxyyyy()}}}}, r10_10yyyyyyyyyyyy()}}}}}}}}}}}}, r10_11()], T.foot(), T.a10(), T.b8(), [T.b9(), T.b10(), T.b11()], r10_8m(), r10_8e(), r10_8_ok(), C.row_ok(B.Cut{2n, B.Aims{Game.South{}}, r10_9x(), B.Cut{2n, B.Armed{Game.West{}}, r10_9yx(), B.Cut{2n, B.Armed{Game.East{}}, r10_9yyx(), B.Cut{2n, B.Points{Game.West{}}, r10_9yyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_9yyyyx(), B.Cut{2n, B.Crosses{}, r10_9yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_9yyyyyyx(), B.Cut{2n, B.Frees{}, r10_9yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_9yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_9yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_9yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_9yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_9yyyyyyyyyyyxyx(), B.Gap{1n, Game.North{}, B.Of{B.Sand{}}, r10_9yyyyyyyyyyyxyyx(), r10_9yyyyyyyyyyyxyyy()}}}, r10_9yyyyyyyyyyyy()}}}}}}}}}}}}, [B.Cut{2n, B.Aims{Game.South{}}, r10_10x(), B.Cut{2n, B.Armed{Game.West{}}, r10_10yx(), B.Cut{2n, B.Armed{Game.East{}}, r10_10yyx(), B.Cut{2n, B.Points{Game.West{}}, r10_10yyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_10yyyyx(), B.Cut{2n, B.Crosses{}, r10_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_10yyyyyyx(), B.Cut{2n, B.Frees{}, r10_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_10yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_10yyyyyyyyyyyxyx(), B.Gap{3n, Game.North{}, B.Outs{}, r10_10yyyyyyyyyyyxyyx(), B.Cut{4n, B.Links{}, r10_10yyyyyyyyyyyxyyyx(), r10_10yyyyyyyyyyyxyyyy()}}}}, r10_10yyyyyyyyyyyy()}}}}}}}}}}}}, r10_11()], T.foot(), T.a10(), T.b9(), [T.b10(), T.b11()], r10_9m(), r10_9e(), r10_9_ok(), C.row_ok(B.Cut{2n, B.Aims{Game.South{}}, r10_10x(), B.Cut{2n, B.Armed{Game.West{}}, r10_10yx(), B.Cut{2n, B.Armed{Game.East{}}, r10_10yyx(), B.Cut{2n, B.Points{Game.West{}}, r10_10yyyx(), B.Cut{2n, B.Points{Game.East{}}, r10_10yyyyx(), B.Cut{2n, B.Crosses{}, r10_10yyyyyx(), B.Cut{2n, B.Passes{B.Sil{}}, r10_10yyyyyyx(), B.Cut{2n, B.Frees{}, r10_10yyyyyyyx(), B.Cut{2n, B.To{4n}, r10_10yyyyyyyyx(), B.Cut{2n, B.Aims{Game.East{}}, r10_10yyyyyyyyyx(), B.Cut{2n, B.To{2n}, r10_10yyyyyyyyyyx(), B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, r10_10yyyyyyyyyyyxx(), B.Cut{4n, B.To{2n}, r10_10yyyyyyyyyyyxyx(), B.Gap{3n, Game.North{}, B.Outs{}, r10_10yyyyyyyyyyyxyyx(), B.Cut{4n, B.Links{}, r10_10yyyyyyyyyyyxyyyx(), r10_10yyyyyyyyyyyxyyyy()}}}}, r10_10yyyyyyyyyyyy()}}}}}}}}}}}}, [r10_11()], T.foot(), T.a10(), T.b10(), [T.b11()], r10_10m(), r10_10e(), r10_10_ok(), C.row_ok(r10_11(), [], T.foot(), T.a10(), T.b11(), [], r10_11m(), r10_11e(), r10_11_ok(), {==}))))))))))))

def r11_0m() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{4n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r11_0e() -> {r11_0m() == B.meld(T.a11(), T.b0()) : +List<B.Mask>}:
  {==}

def r11_0() -> B.Tree:
  B.Cut{0n, B.To{2n}, B.Cut{2n, B.Dead{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Aims{Game.West{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Aims{Game.South{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Aims{Game.East{}}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{2n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 3n}, B.Full{}}}}}}}}}}}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}}

def r11_0_ok() -> M.Yes(B.check(r11_0(), T.foot(), r11_0m(), Nil{})):
  {==}

def r11_1m() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r11_1e() -> {r11_1m() == B.meld(T.a11(), T.b1()) : +List<B.Mask>}:
  {==}

def r11_1() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Cut{0n, B.To{2n}, B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, B.Starve{B.Sil{}, 0n}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{2n, Game.East{}, 0n}]}}, B.Starve{B.Coal{}, 0n}}}}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}, B.Starve{B.Sil{}, 0n}}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, B.Starve{B.Sil{}, 0n}, B.Cut{5n, B.To{1n}, B.Starve{B.Coal{}, 0n}, B.Leak{B.Coal{}, [B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}, B.At{3n, Game.East{}, 0n}]}}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}, B.Full{}}}

def r11_1_ok() -> M.Yes(B.check(r11_1(), T.foot(), r11_1m(), Nil{})):
  {==}

def r11_2m() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r11_2e() -> {r11_2m() == B.meld(T.a11(), T.b2()) : +List<B.Mask>}:
  {==}

def r11_2xm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r11_2xe() -> {r11_2xm() == B.cut(r11_2m(), 3n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r11_2x() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 2n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 2n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Cut{2n, B.Lets{B.Coal{}}, B.Cut{2n, B.Lets{B.Sand{}}, B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, B.Starve{B.Sil{}, 2n}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}]}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}}

def r11_2x_ok() -> M.Yes(B.check(r11_2x(), T.foot(), r11_2xm(), Nil{})):
  {==}

def r11_2ym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r11_2ye() -> {r11_2ym() == B.cut(r11_2m(), 3n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r11_2y() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Belts{}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 2n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 2n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 2n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Cut{3n, B.Lets{B.Coal{}}, B.Cut{3n, B.Lets{B.Sand{}}, B.Gap{3n, Game.North{}, B.Of{B.Sand{}}, B.Starve{B.Sil{}, 2n}, B.Leak{B.Coal{}, [B.At{3n, Game.East{}, 0n}]}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}}}}}}, B.Full{}}

def r11_2y_ok() -> M.Yes(B.check(r11_2y(), T.foot(), r11_2ym(), Nil{})):
  {==}

def r11_2_ok() -> M.Yes(B.check(B.Cut{3n, B.Dead{}, r11_2x(), r11_2y()}, T.foot(), r11_2m(), Nil{})):
  C.cut_ok(3n, B.Dead{}, r11_2x(), r11_2y(), T.foot(), r11_2m(), Nil{}, r11_2xm(), r11_2ym(), r11_2xe(), r11_2ye(), r11_2x_ok(), r11_2y_ok())

def r11_3m() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{5n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r11_3e() -> {r11_3m() == B.meld(T.a11(), T.b3()) : +List<B.Mask>}:
  {==}

def r11_3() -> B.Tree:
  B.Cut{0n, B.To{2n}, B.Cut{2n, B.Dead{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Aims{Game.West{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Aims{Game.South{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Aims{Game.East{}}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{2n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 3n}, B.Full{}}}}}}}}}}}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}}

def r11_3_ok() -> M.Yes(B.check(r11_3(), T.foot(), r11_3m(), Nil{})):
  {==}

def r11_4m() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r11_4e() -> {r11_4m() == B.meld(T.a11(), T.b4()) : +List<B.Mask>}:
  {==}

def r11_4xm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r11_4xe() -> {r11_4xm() == B.cut(r11_4m(), 2n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r11_4x() -> B.Tree:
  B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{4n, Game.South{}, B.Outs{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{5n, B.Sorts{}, B.Starve{B.Sil{}, 0n}, B.Cut{5n, B.Unls{}, B.Starve{B.Sil{}, 0n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Starve{B.Sil{}, 0n}, B.Cut{5n, B.Hubs{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Cut{5n, B.Overs{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{5n, Game.North{}, 1n}]}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}}}}}}}}}}}}}}}}}}

def r11_4x_ok() -> M.Yes(B.check(r11_4x(), T.foot(), r11_4xm(), Nil{})):
  {==}

def r11_4ym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r11_4ye() -> {r11_4ym() == B.cut(r11_4m(), 2n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r11_4yxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r11_4yxe() -> {r11_4yxm() == B.cut(r11_4ym(), 3n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r11_4yxxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r11_4yxxe() -> {r11_4yxxm() == B.cut(r11_4yxm(), 2n, B.Crosses{}, True{}) : +List<B.Mask>}:
  {==}

def r11_4yxx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r11_4yxx_ok() -> M.Yes(B.check(r11_4yxx(), T.foot(), r11_4yxxm(), Nil{})):
  {==}

def r11_4yxym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r11_4yxye() -> {r11_4yxym() == B.cut(r11_4yxm(), 2n, B.Crosses{}, False{}) : +List<B.Mask>}:
  {==}

def r11_4yxyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r11_4yxyxe() -> {r11_4yxyxm() == B.cut(r11_4yxym(), 2n, B.Links{}, True{}) : +List<B.Mask>}:
  {==}

def r11_4yxyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r11_4yxyx_ok() -> M.Yes(B.check(r11_4yxyx(), T.foot(), r11_4yxyxm(), Nil{})):
  {==}

def r11_4yxyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r11_4yxyye() -> {r11_4yxyym() == B.cut(r11_4yxym(), 2n, B.Links{}, False{}) : +List<B.Mask>}:
  {==}

def r11_4yxyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Belt{Game.East{}}, B.Arm{Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r11_4yxyyxe() -> {r11_4yxyyxm() == B.cut(r11_4yxyym(), 2n, B.Points{Game.East{}}, True{}) : +List<B.Mask>}:
  {==}

def r11_4yxyyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r11_4yxyyx_ok() -> M.Yes(B.check(r11_4yxyyx(), T.foot(), r11_4yxyyxm(), Nil{})):
  {==}

def r11_4yxyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r11_4yxyyye() -> {r11_4yxyyym() == B.cut(r11_4yxyym(), 2n, B.Points{Game.East{}}, False{}) : +List<B.Mask>}:
  {==}

def r11_4yxyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Belt{Game.North{}}, B.Arm{Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r11_4yxyyyxe() -> {r11_4yxyyyxm() == B.cut(r11_4yxyyym(), 2n, B.Points{Game.North{}}, True{}) : +List<B.Mask>}:
  {==}

def r11_4yxyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r11_4yxyyyx_ok() -> M.Yes(B.check(r11_4yxyyyx(), T.foot(), r11_4yxyyyxm(), Nil{})):
  {==}

def r11_4yxyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r11_4yxyyyye() -> {r11_4yxyyyym() == B.cut(r11_4yxyyym(), 2n, B.Points{Game.North{}}, False{}) : +List<B.Mask>}:
  {==}

def r11_4yxyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Belt{Game.South{}}, B.Arm{Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r11_4yxyyyyxe() -> {r11_4yxyyyyxm() == B.cut(r11_4yxyyyym(), 2n, B.Points{Game.South{}}, True{}) : +List<B.Mask>}:
  {==}

def r11_4yxyyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r11_4yxyyyyx_ok() -> M.Yes(B.check(r11_4yxyyyyx(), T.foot(), r11_4yxyyyyxm(), Nil{})):
  {==}

def r11_4yxyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r11_4yxyyyyye() -> {r11_4yxyyyyym() == B.cut(r11_4yxyyyym(), 2n, B.Points{Game.South{}}, False{}) : +List<B.Mask>}:
  {==}

def r11_4yxyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{True{}, False{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{True{}, False{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r11_4yxyyyyyxe() -> {r11_4yxyyyyyxm() == B.cut(r11_4yxyyyyym(), 2n, B.Passes{B.Coal{}}, True{}) : +List<B.Mask>}:
  {==}

def r11_4yxyyyyyx() -> B.Tree:
  B.Starve{B.Coal{}, 0n}

def r11_4yxyyyyyx_ok() -> M.Yes(B.check(r11_4yxyyyyyx(), T.foot(), r11_4yxyyyyyxm(), Nil{})):
  {==}

def r11_4yxyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r11_4yxyyyyyye() -> {r11_4yxyyyyyym() == B.cut(r11_4yxyyyyym(), 2n, B.Passes{B.Coal{}}, False{}) : +List<B.Mask>}:
  {==}

def r11_4yxyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, True{}, False{}}, B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r11_4yxyyyyyyxe() -> {r11_4yxyyyyyyxm() == B.cut(r11_4yxyyyyyym(), 2n, B.Passes{B.Sand{}}, True{}) : +List<B.Mask>}:
  {==}

def r11_4yxyyyyyyx() -> B.Tree:
  B.Starve{B.Sand{}, 0n}

def r11_4yxyyyyyyx_ok() -> M.Yes(B.check(r11_4yxyyyyyyx(), T.foot(), r11_4yxyyyyyyxm(), Nil{})):
  {==}

def r11_4yxyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r11_4yxyyyyyyye() -> {r11_4yxyyyyyyym() == B.cut(r11_4yxyyyyyym(), 2n, B.Passes{B.Sand{}}, False{}) : +List<B.Mask>}:
  {==}

def r11_4yxyyyyyyyxm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r11_4yxyyyyyyyxe() -> {r11_4yxyyyyyyyxm() == B.gap(r11_4yxyyyyyyym(), 2n, Game.South{}, B.Of{B.Sand{}}, True{}) : +List<B.Mask>}:
  {==}

def r11_4yxyyyyyyyx() -> B.Tree:
  B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Cut{2n, B.Lets{B.Coal{}}, B.Cut{2n, B.Lets{B.Sand{}}, B.Gap{4n, Game.South{}, B.Outs{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{5n, B.Sorts{}, B.Starve{B.Sil{}, 0n}, B.Cut{5n, B.Unls{}, B.Starve{B.Sil{}, 0n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Starve{B.Sil{}, 0n}, B.Cut{5n, B.Hubs{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Cut{5n, B.Overs{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{5n, Game.North{}, 1n}]}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}}}}}}}}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}

def r11_4yxyyyyyyyx_ok() -> M.Yes(B.check(r11_4yxyyyyyyyx(), T.foot(), r11_4yxyyyyyyyxm(), Nil{})):
  {==}

def r11_4yxyyyyyyyym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r11_4yxyyyyyyyye() -> {r11_4yxyyyyyyyym() == B.gap(r11_4yxyyyyyyym(), 2n, Game.South{}, B.Of{B.Sand{}}, False{}) : +List<B.Mask>}:
  {==}

def r11_4yxyyyyyyyy() -> B.Tree:
  B.Cut{2n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Belts{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Trays{}, B.Starve{B.Sand{}, 0n}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 3n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 3n}, B.Cut{0n, B.To{2n}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Unls{}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Cut{2n, B.Lets{B.Coal{}}, B.Cut{2n, B.Lets{B.Sand{}}, B.Gap{2n, Game.South{}, B.Outs{}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}]}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Starve{B.Sil{}, 0n}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}, B.Starve{B.Sand{}, 0n}}}}}, B.Gap{5n, Game.North{}, B.Ins{}, B.Gap{4n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 3n}, B.Gap{4n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 3n}, B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Starve{B.Sil{}, 3n}, B.Cut{0n, B.To{2n}, B.Starve{B.Sand{}, 3n}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}}}}}, B.Cut{0n, B.To{2n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{2n, Game.East{}, 0n}]}}}, B.Cut{2n, B.Unls{}, B.Cut{2n, B.Lets{B.Coal{}}, B.Cut{2n, B.Lets{B.Sand{}}, B.Gap{2n, Game.South{}, B.Outs{}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}]}, B.Gap{4n, Game.South{}, B.Outs{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{5n, B.Sorts{}, B.Starve{B.Sil{}, 0n}, B.Cut{5n, B.Unls{}, B.Starve{B.Sil{}, 0n}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Cut{5n, B.Hubs{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}, B.Cut{5n, B.Overs{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{5n, Game.North{}, 1n}]}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{5n, Game.East{}, 0n}]}}}}}}}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Sand{}, 0n}}}}}}}}}}

def r11_4yxyyyyyyyy_ok() -> M.Yes(B.check(r11_4yxyyyyyyyy(), T.foot(), r11_4yxyyyyyyyym(), Nil{})):
  {==}

def r11_4yxyyyyyyy_ok() -> M.Yes(B.check(B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r11_4yxyyyyyyyx(), r11_4yxyyyyyyyy()}, T.foot(), r11_4yxyyyyyyym(), Nil{})):
  C.gap_ok(2n, Game.South{}, B.Of{B.Sand{}}, r11_4yxyyyyyyyx(), r11_4yxyyyyyyyy(), T.foot(), r11_4yxyyyyyyym(), Nil{}, r11_4yxyyyyyyyxm(), r11_4yxyyyyyyyym(), r11_4yxyyyyyyyxe(), r11_4yxyyyyyyyye(), r11_4yxyyyyyyyx_ok(), r11_4yxyyyyyyyy_ok())

def r11_4yxyyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Passes{B.Sand{}}, r11_4yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r11_4yxyyyyyyyx(), r11_4yxyyyyyyyy()}}, T.foot(), r11_4yxyyyyyym(), Nil{})):
  C.cut_ok(2n, B.Passes{B.Sand{}}, r11_4yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r11_4yxyyyyyyyx(), r11_4yxyyyyyyyy()}, T.foot(), r11_4yxyyyyyym(), Nil{}, r11_4yxyyyyyyxm(), r11_4yxyyyyyyym(), r11_4yxyyyyyyxe(), r11_4yxyyyyyyye(), r11_4yxyyyyyyx_ok(), r11_4yxyyyyyyy_ok())

def r11_4yxyyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Passes{B.Coal{}}, r11_4yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r11_4yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r11_4yxyyyyyyyx(), r11_4yxyyyyyyyy()}}}, T.foot(), r11_4yxyyyyym(), Nil{})):
  C.cut_ok(2n, B.Passes{B.Coal{}}, r11_4yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r11_4yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r11_4yxyyyyyyyx(), r11_4yxyyyyyyyy()}}, T.foot(), r11_4yxyyyyym(), Nil{}, r11_4yxyyyyyxm(), r11_4yxyyyyyym(), r11_4yxyyyyyxe(), r11_4yxyyyyyye(), r11_4yxyyyyyx_ok(), r11_4yxyyyyyy_ok())

def r11_4yxyyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Points{Game.South{}}, r11_4yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r11_4yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r11_4yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r11_4yxyyyyyyyx(), r11_4yxyyyyyyyy()}}}}, T.foot(), r11_4yxyyyym(), Nil{})):
  C.cut_ok(2n, B.Points{Game.South{}}, r11_4yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r11_4yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r11_4yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r11_4yxyyyyyyyx(), r11_4yxyyyyyyyy()}}}, T.foot(), r11_4yxyyyym(), Nil{}, r11_4yxyyyyxm(), r11_4yxyyyyym(), r11_4yxyyyyxe(), r11_4yxyyyyye(), r11_4yxyyyyx_ok(), r11_4yxyyyyy_ok())

def r11_4yxyyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Points{Game.North{}}, r11_4yxyyyx(), B.Cut{2n, B.Points{Game.South{}}, r11_4yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r11_4yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r11_4yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r11_4yxyyyyyyyx(), r11_4yxyyyyyyyy()}}}}}, T.foot(), r11_4yxyyym(), Nil{})):
  C.cut_ok(2n, B.Points{Game.North{}}, r11_4yxyyyx(), B.Cut{2n, B.Points{Game.South{}}, r11_4yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r11_4yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r11_4yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r11_4yxyyyyyyyx(), r11_4yxyyyyyyyy()}}}}, T.foot(), r11_4yxyyym(), Nil{}, r11_4yxyyyxm(), r11_4yxyyyym(), r11_4yxyyyxe(), r11_4yxyyyye(), r11_4yxyyyx_ok(), r11_4yxyyyy_ok())

def r11_4yxyy_ok() -> M.Yes(B.check(B.Cut{2n, B.Points{Game.East{}}, r11_4yxyyx(), B.Cut{2n, B.Points{Game.North{}}, r11_4yxyyyx(), B.Cut{2n, B.Points{Game.South{}}, r11_4yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r11_4yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r11_4yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r11_4yxyyyyyyyx(), r11_4yxyyyyyyyy()}}}}}}, T.foot(), r11_4yxyym(), Nil{})):
  C.cut_ok(2n, B.Points{Game.East{}}, r11_4yxyyx(), B.Cut{2n, B.Points{Game.North{}}, r11_4yxyyyx(), B.Cut{2n, B.Points{Game.South{}}, r11_4yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r11_4yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r11_4yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r11_4yxyyyyyyyx(), r11_4yxyyyyyyyy()}}}}}, T.foot(), r11_4yxyym(), Nil{}, r11_4yxyyxm(), r11_4yxyyym(), r11_4yxyyxe(), r11_4yxyyye(), r11_4yxyyx_ok(), r11_4yxyyy_ok())

def r11_4yxy_ok() -> M.Yes(B.check(B.Cut{2n, B.Links{}, r11_4yxyx(), B.Cut{2n, B.Points{Game.East{}}, r11_4yxyyx(), B.Cut{2n, B.Points{Game.North{}}, r11_4yxyyyx(), B.Cut{2n, B.Points{Game.South{}}, r11_4yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r11_4yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r11_4yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r11_4yxyyyyyyyx(), r11_4yxyyyyyyyy()}}}}}}}, T.foot(), r11_4yxym(), Nil{})):
  C.cut_ok(2n, B.Links{}, r11_4yxyx(), B.Cut{2n, B.Points{Game.East{}}, r11_4yxyyx(), B.Cut{2n, B.Points{Game.North{}}, r11_4yxyyyx(), B.Cut{2n, B.Points{Game.South{}}, r11_4yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r11_4yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r11_4yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r11_4yxyyyyyyyx(), r11_4yxyyyyyyyy()}}}}}}, T.foot(), r11_4yxym(), Nil{}, r11_4yxyxm(), r11_4yxyym(), r11_4yxyxe(), r11_4yxyye(), r11_4yxyx_ok(), r11_4yxyy_ok())

def r11_4yx_ok() -> M.Yes(B.check(B.Cut{2n, B.Crosses{}, r11_4yxx(), B.Cut{2n, B.Links{}, r11_4yxyx(), B.Cut{2n, B.Points{Game.East{}}, r11_4yxyyx(), B.Cut{2n, B.Points{Game.North{}}, r11_4yxyyyx(), B.Cut{2n, B.Points{Game.South{}}, r11_4yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r11_4yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r11_4yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r11_4yxyyyyyyyx(), r11_4yxyyyyyyyy()}}}}}}}}, T.foot(), r11_4yxm(), Nil{})):
  C.cut_ok(2n, B.Crosses{}, r11_4yxx(), B.Cut{2n, B.Links{}, r11_4yxyx(), B.Cut{2n, B.Points{Game.East{}}, r11_4yxyyx(), B.Cut{2n, B.Points{Game.North{}}, r11_4yxyyyx(), B.Cut{2n, B.Points{Game.South{}}, r11_4yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r11_4yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r11_4yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r11_4yxyyyyyyyx(), r11_4yxyyyyyyyy()}}}}}}}, T.foot(), r11_4yxm(), Nil{}, r11_4yxxm(), r11_4yxym(), r11_4yxxe(), r11_4yxye(), r11_4yxx_ok(), r11_4yxy_ok())

def r11_4yym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r11_4yye() -> {r11_4yym() == B.cut(r11_4ym(), 3n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r11_4yy() -> B.Tree:
  B.Full{}

def r11_4yy_ok() -> M.Yes(B.check(r11_4yy(), T.foot(), r11_4yym(), Nil{})):
  {==}

def r11_4y_ok() -> M.Yes(B.check(B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r11_4yxx(), B.Cut{2n, B.Links{}, r11_4yxyx(), B.Cut{2n, B.Points{Game.East{}}, r11_4yxyyx(), B.Cut{2n, B.Points{Game.North{}}, r11_4yxyyyx(), B.Cut{2n, B.Points{Game.South{}}, r11_4yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r11_4yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r11_4yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r11_4yxyyyyyyyx(), r11_4yxyyyyyyyy()}}}}}}}}, r11_4yy()}, T.foot(), r11_4ym(), Nil{})):
  C.cut_ok(3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r11_4yxx(), B.Cut{2n, B.Links{}, r11_4yxyx(), B.Cut{2n, B.Points{Game.East{}}, r11_4yxyyx(), B.Cut{2n, B.Points{Game.North{}}, r11_4yxyyyx(), B.Cut{2n, B.Points{Game.South{}}, r11_4yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r11_4yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r11_4yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r11_4yxyyyyyyyx(), r11_4yxyyyyyyyy()}}}}}}}}, r11_4yy(), T.foot(), r11_4ym(), Nil{}, r11_4yxm(), r11_4yym(), r11_4yxe(), r11_4yye(), r11_4yx_ok(), r11_4yy_ok())

def r11_4_ok() -> M.Yes(B.check(B.Cut{2n, B.Dead{}, r11_4x(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r11_4yxx(), B.Cut{2n, B.Links{}, r11_4yxyx(), B.Cut{2n, B.Points{Game.East{}}, r11_4yxyyx(), B.Cut{2n, B.Points{Game.North{}}, r11_4yxyyyx(), B.Cut{2n, B.Points{Game.South{}}, r11_4yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r11_4yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r11_4yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r11_4yxyyyyyyyx(), r11_4yxyyyyyyyy()}}}}}}}}, r11_4yy()}}, T.foot(), r11_4m(), Nil{})):
  C.cut_ok(2n, B.Dead{}, r11_4x(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r11_4yxx(), B.Cut{2n, B.Links{}, r11_4yxyx(), B.Cut{2n, B.Points{Game.East{}}, r11_4yxyyx(), B.Cut{2n, B.Points{Game.North{}}, r11_4yxyyyx(), B.Cut{2n, B.Points{Game.South{}}, r11_4yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r11_4yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r11_4yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r11_4yxyyyyyyyx(), r11_4yxyyyyyyyy()}}}}}}}}, r11_4yy()}, T.foot(), r11_4m(), Nil{}, r11_4xm(), r11_4ym(), r11_4xe(), r11_4ye(), r11_4x_ok(), r11_4y_ok())

def r11_5m() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r11_5e() -> {r11_5m() == B.meld(T.a11(), T.b5()) : +List<B.Mask>}:
  {==}

def r11_5() -> B.Tree:
  B.Cut{0n, B.To{2n}, B.Cut{2n, B.Dead{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Aims{Game.West{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Aims{Game.South{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, B.Starve{B.Sil{}, 0n}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{2n, Game.East{}, 0n}]}}, B.Starve{B.Coal{}, 0n}}}}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}, B.Full{}}}}}}}}}}}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}}

def r11_5_ok() -> M.Yes(B.check(r11_5(), T.foot(), r11_5m(), Nil{})):
  {==}

def r11_6m() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r11_6e() -> {r11_6m() == B.meld(T.a11(), T.b6()) : +List<B.Mask>}:
  {==}

def r11_6() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Aims{Game.West{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Aims{Game.South{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Ends{}, B.Starve{B.Sil{}, 2n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Cut{2n, B.Lets{B.Coal{}}, B.Cut{2n, B.Lets{B.Sand{}}, B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, B.Starve{B.Sil{}, 0n}, B.Leak{B.Coal{}, [B.At{2n, Game.East{}, 0n}]}}, B.Starve{B.Sand{}, 0n}}, B.Starve{B.Coal{}, 0n}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}, B.Full{}}}}}}}}}}}

def r11_6_ok() -> M.Yes(B.check(r11_6(), T.foot(), r11_6m(), Nil{})):
  {==}

def r11_7m() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r11_7e() -> {r11_7m() == B.meld(T.a11(), T.b7()) : +List<B.Mask>}:
  {==}

def r11_7() -> B.Tree:
  B.Gap{4n, Game.South{}, B.Of{B.Sand{}}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 3n}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Coal{}, 3n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Coal{}, 3n}}}}}}}}}, B.Full{}}}, B.Cut{3n, B.Dead{}, B.Starve{B.Sand{}, 3n}, B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Hubs{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Overs{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Gates{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Cut{3n, B.Ends{}, B.Starve{B.Sand{}, 3n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Starve{B.Sand{}, 3n}}}}}}}}}, B.Full{}}}}

def r11_7_ok() -> M.Yes(B.check(r11_7(), T.foot(), r11_7m(), Nil{})):
  {==}

def r11_8m() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r11_8e() -> {r11_8m() == B.meld(T.a11(), T.b8()) : +List<B.Mask>}:
  {==}

def r11_8() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{3n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{3n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Belts{}, B.Starve{B.Coal{}, 2n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Starve{B.Coal{}, 0n}}, B.Cut{0n, B.To{2n}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Ends{}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{2n, Game.East{}, 0n}]}}}, B.Starve{B.Sand{}, 0n}}}}}}}, B.Starve{B.Sand{}, 0n}}}}}}}}}}, B.Full{}}}

def r11_8_ok() -> M.Yes(B.check(r11_8(), T.foot(), r11_8m(), Nil{})):
  {==}

def r11_9m() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r11_9e() -> {r11_9m() == B.meld(T.a11(), T.b9()) : +List<B.Mask>}:
  {==}

def r11_9xm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r11_9xe() -> {r11_9xm() == B.cut(r11_9m(), 2n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r11_9x() -> B.Tree:
  B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Cut{4n, B.Gates{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Unls{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Starve{B.Sil{}, 0n}}}}}}}}}}}}

def r11_9x_ok() -> M.Yes(B.check(r11_9x(), T.foot(), r11_9xm(), Nil{})):
  {==}

def r11_9ym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r11_9ye() -> {r11_9ym() == B.cut(r11_9m(), 2n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r11_9y() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Ends{}, B.Cut{4n, B.Gates{}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Unls{}, B.Leak{B.Coal{}, [B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Starve{B.Sil{}, 0n}}}, B.Starve{B.Coal{}, 0n}}}}}}, B.Starve{B.Coal{}, 0n}}}}, B.Gap{0n, Game.South{}, B.Shuts{}, B.Starve{B.Sand{}, 0n}, B.Gap{0n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Sand{}, 0n}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Coal{}, 0n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{4n, B.Gates{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Unls{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Starve{B.Sil{}, 0n}}}}, B.Starve{B.Coal{}, 0n}}}, B.Starve{B.Sand{}, 0n}}}}}}}}}}}}}}}}, B.Full{}}

def r11_9y_ok() -> M.Yes(B.check(r11_9y(), T.foot(), r11_9ym(), Nil{})):
  {==}

def r11_9_ok() -> M.Yes(B.check(B.Cut{2n, B.Dead{}, r11_9x(), r11_9y()}, T.foot(), r11_9m(), Nil{})):
  C.cut_ok(2n, B.Dead{}, r11_9x(), r11_9y(), T.foot(), r11_9m(), Nil{}, r11_9xm(), r11_9ym(), r11_9xe(), r11_9ye(), r11_9x_ok(), r11_9y_ok())

def r11_10m() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r11_10e() -> {r11_10m() == B.meld(T.a11(), T.b10()) : +List<B.Mask>}:
  {==}

def r11_10xm() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r11_10xe() -> {r11_10xm() == B.cut(r11_10m(), 2n, B.Dead{}, True{}) : +List<B.Mask>}:
  {==}

def r11_10x() -> B.Tree:
  B.Cut{0n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{3n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Cut{4n, B.Hubs{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Overs{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Unls{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Links{}, B.Starve{B.Sil{}, 0n}, B.Cut{4n, B.Gates{}, B.Cut{4n, B.Passes{B.Coal{}}, B.Cut{4n, B.Passes{B.Sand{}}, B.Gap{5n, Game.North{}, B.Shuts{}, B.Starve{B.Coal{}, 3n}, B.Gap{5n, Game.North{}, B.Of{B.Coal{}}, B.Starve{B.Sand{}, 3n}, B.Starve{B.Coal{}, 3n}}}, B.Leak{B.Sand{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}}}}}}}}}}}}}}}

def r11_10x_ok() -> M.Yes(B.check(r11_10x(), T.foot(), r11_10xm(), Nil{})):
  {==}

def r11_10ym() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r11_10ye() -> {r11_10ym() == B.cut(r11_10m(), 2n, B.Dead{}, False{}) : +List<B.Mask>}:
  {==}

def r11_10y() -> B.Tree:
  B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.North{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Points{Game.South{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{5n, Game.North{}, B.Of{B.Sand{}}, B.Cut{0n, B.To{2n}, B.Starve{B.Coal{}, 3n}, B.Cut{4n, B.Hubs{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Overs{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Gates{}, B.Starve{B.Coal{}, 3n}, B.Cut{4n, B.Unls{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Links{}, B.Starve{B.Coal{}, 3n}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}}}}}}}, B.Cut{0n, B.To{2n}, B.Starve{B.Sand{}, 3n}, B.Cut{4n, B.Hubs{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Overs{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Gates{}, B.Starve{B.Sand{}, 3n}, B.Cut{4n, B.Unls{}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}, B.Cut{4n, B.Links{}, B.Starve{B.Sand{}, 3n}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}]}}}}}}}}}}}}}}}, B.Full{}}

def r11_10y_ok() -> M.Yes(B.check(r11_10y(), T.foot(), r11_10ym(), Nil{})):
  {==}

def r11_10_ok() -> M.Yes(B.check(B.Cut{2n, B.Dead{}, r11_10x(), r11_10y()}, T.foot(), r11_10m(), Nil{})):
  C.cut_ok(2n, B.Dead{}, r11_10x(), r11_10y(), T.foot(), r11_10m(), Nil{}, r11_10xm(), r11_10ym(), r11_10xe(), r11_10ye(), r11_10x_ok(), r11_10y_ok())

def r11_11m() -> +List<B.Mask>:
  [B.Mask{[B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def r11_11e() -> {r11_11m() == B.meld(T.a11(), T.b11()) : +List<B.Mask>}:
  {==}

def r11_11() -> B.Tree:
  B.Cut{2n, B.Dead{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Crosses{}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Points{Game.East{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Points{Game.West{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Passes{B.Sil{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Aims{Game.East{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Aims{Game.West{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Aims{Game.South{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.To{2n}, B.Starve{B.Sil{}, 0n}, B.Cut{3n, B.Dead{}, B.Cut{2n, B.Unls{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Links{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Belts{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Coal{}}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Passes{B.Sand{}}, B.Starve{B.Sand{}, 0n}, B.Gap{2n, Game.South{}, B.Shuts{}, B.Starve{B.Sil{}, 0n}, B.Gap{2n, Game.South{}, B.Of{B.Coal{}}, B.Starve{B.Sil{}, 0n}, B.Cut{2n, B.Hubs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Overs{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Gates{}, B.Starve{B.Coal{}, 0n}, B.Cut{2n, B.Ends{}, B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, B.Starve{B.Sil{}, 0n}, B.Cut{0n, B.To{2n}, B.Leak{B.Coal{}, [B.At{1n, Game.East{}, 0n}, B.At{0n, Game.East{}, 0n}, B.At{2n, Game.East{}, 0n}]}, B.Cut{4n, B.To{0n}, B.Starve{B.Coal{}, 0n}, B.Leak{B.Coal{}, [B.At{5n, Game.East{}, 0n}, B.At{4n, Game.East{}, 0n}, B.At{2n, Game.East{}, 0n}]}}}}, B.Starve{B.Coal{}, 0n}}}}}}}}}}}}, B.Full{}}}}}}}}}}}

def r11_11_ok() -> M.Yes(B.check(r11_11(), T.foot(), r11_11m(), Nil{})):
  {==}

def row11() -> +List<B.Tree>:
  [r11_0(), r11_1(), B.Cut{3n, B.Dead{}, r11_2x(), r11_2y()}, r11_3(), B.Cut{2n, B.Dead{}, r11_4x(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r11_4yxx(), B.Cut{2n, B.Links{}, r11_4yxyx(), B.Cut{2n, B.Points{Game.East{}}, r11_4yxyyx(), B.Cut{2n, B.Points{Game.North{}}, r11_4yxyyyx(), B.Cut{2n, B.Points{Game.South{}}, r11_4yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r11_4yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r11_4yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r11_4yxyyyyyyyx(), r11_4yxyyyyyyyy()}}}}}}}}, r11_4yy()}}, r11_5(), r11_6(), r11_7(), r11_8(), B.Cut{2n, B.Dead{}, r11_9x(), r11_9y()}, B.Cut{2n, B.Dead{}, r11_10x(), r11_10y()}, r11_11()]

def row11_is() -> {[r11_0(), r11_1(), B.Cut{3n, B.Dead{}, r11_2x(), r11_2y()}, r11_3(), B.Cut{2n, B.Dead{}, r11_4x(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r11_4yxx(), B.Cut{2n, B.Links{}, r11_4yxyx(), B.Cut{2n, B.Points{Game.East{}}, r11_4yxyyx(), B.Cut{2n, B.Points{Game.North{}}, r11_4yxyyyx(), B.Cut{2n, B.Points{Game.South{}}, r11_4yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r11_4yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r11_4yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r11_4yxyyyyyyyx(), r11_4yxyyyyyyyy()}}}}}}}}, r11_4yy()}}, r11_5(), r11_6(), r11_7(), r11_8(), B.Cut{2n, B.Dead{}, r11_9x(), r11_9y()}, B.Cut{2n, B.Dead{}, r11_10x(), r11_10y()}, r11_11()] == row11() : +List<B.Tree>}:
  {==}

def row11_bs() -> {[T.b0(), T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()] == T.bs() : +List<+List<B.Mask>>}:
  {==}

def row11_ok() -> M.Yes(B.row(row11(), T.foot(), T.a11(), T.bs())):
  %row11_is() : M.Yes(B.row(_, T.foot(), T.a11(), T.bs()))
  %row11_bs() : M.Yes(B.row([r11_0(), r11_1(), B.Cut{3n, B.Dead{}, r11_2x(), r11_2y()}, r11_3(), B.Cut{2n, B.Dead{}, r11_4x(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r11_4yxx(), B.Cut{2n, B.Links{}, r11_4yxyx(), B.Cut{2n, B.Points{Game.East{}}, r11_4yxyyx(), B.Cut{2n, B.Points{Game.North{}}, r11_4yxyyyx(), B.Cut{2n, B.Points{Game.South{}}, r11_4yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r11_4yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r11_4yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r11_4yxyyyyyyyx(), r11_4yxyyyyyyyy()}}}}}}}}, r11_4yy()}}, r11_5(), r11_6(), r11_7(), r11_8(), B.Cut{2n, B.Dead{}, r11_9x(), r11_9y()}, B.Cut{2n, B.Dead{}, r11_10x(), r11_10y()}, r11_11()], T.foot(), T.a11(), _))
  C.row_ok(r11_0(), [r11_1(), B.Cut{3n, B.Dead{}, r11_2x(), r11_2y()}, r11_3(), B.Cut{2n, B.Dead{}, r11_4x(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r11_4yxx(), B.Cut{2n, B.Links{}, r11_4yxyx(), B.Cut{2n, B.Points{Game.East{}}, r11_4yxyyx(), B.Cut{2n, B.Points{Game.North{}}, r11_4yxyyyx(), B.Cut{2n, B.Points{Game.South{}}, r11_4yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r11_4yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r11_4yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r11_4yxyyyyyyyx(), r11_4yxyyyyyyyy()}}}}}}}}, r11_4yy()}}, r11_5(), r11_6(), r11_7(), r11_8(), B.Cut{2n, B.Dead{}, r11_9x(), r11_9y()}, B.Cut{2n, B.Dead{}, r11_10x(), r11_10y()}, r11_11()], T.foot(), T.a11(), T.b0(), [T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r11_0m(), r11_0e(), r11_0_ok(), C.row_ok(r11_1(), [B.Cut{3n, B.Dead{}, r11_2x(), r11_2y()}, r11_3(), B.Cut{2n, B.Dead{}, r11_4x(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r11_4yxx(), B.Cut{2n, B.Links{}, r11_4yxyx(), B.Cut{2n, B.Points{Game.East{}}, r11_4yxyyx(), B.Cut{2n, B.Points{Game.North{}}, r11_4yxyyyx(), B.Cut{2n, B.Points{Game.South{}}, r11_4yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r11_4yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r11_4yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r11_4yxyyyyyyyx(), r11_4yxyyyyyyyy()}}}}}}}}, r11_4yy()}}, r11_5(), r11_6(), r11_7(), r11_8(), B.Cut{2n, B.Dead{}, r11_9x(), r11_9y()}, B.Cut{2n, B.Dead{}, r11_10x(), r11_10y()}, r11_11()], T.foot(), T.a11(), T.b1(), [T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r11_1m(), r11_1e(), r11_1_ok(), C.row_ok(B.Cut{3n, B.Dead{}, r11_2x(), r11_2y()}, [r11_3(), B.Cut{2n, B.Dead{}, r11_4x(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r11_4yxx(), B.Cut{2n, B.Links{}, r11_4yxyx(), B.Cut{2n, B.Points{Game.East{}}, r11_4yxyyx(), B.Cut{2n, B.Points{Game.North{}}, r11_4yxyyyx(), B.Cut{2n, B.Points{Game.South{}}, r11_4yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r11_4yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r11_4yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r11_4yxyyyyyyyx(), r11_4yxyyyyyyyy()}}}}}}}}, r11_4yy()}}, r11_5(), r11_6(), r11_7(), r11_8(), B.Cut{2n, B.Dead{}, r11_9x(), r11_9y()}, B.Cut{2n, B.Dead{}, r11_10x(), r11_10y()}, r11_11()], T.foot(), T.a11(), T.b2(), [T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r11_2m(), r11_2e(), r11_2_ok(), C.row_ok(r11_3(), [B.Cut{2n, B.Dead{}, r11_4x(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r11_4yxx(), B.Cut{2n, B.Links{}, r11_4yxyx(), B.Cut{2n, B.Points{Game.East{}}, r11_4yxyyx(), B.Cut{2n, B.Points{Game.North{}}, r11_4yxyyyx(), B.Cut{2n, B.Points{Game.South{}}, r11_4yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r11_4yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r11_4yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r11_4yxyyyyyyyx(), r11_4yxyyyyyyyy()}}}}}}}}, r11_4yy()}}, r11_5(), r11_6(), r11_7(), r11_8(), B.Cut{2n, B.Dead{}, r11_9x(), r11_9y()}, B.Cut{2n, B.Dead{}, r11_10x(), r11_10y()}, r11_11()], T.foot(), T.a11(), T.b3(), [T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r11_3m(), r11_3e(), r11_3_ok(), C.row_ok(B.Cut{2n, B.Dead{}, r11_4x(), B.Cut{3n, B.Dead{}, B.Cut{2n, B.Crosses{}, r11_4yxx(), B.Cut{2n, B.Links{}, r11_4yxyx(), B.Cut{2n, B.Points{Game.East{}}, r11_4yxyyx(), B.Cut{2n, B.Points{Game.North{}}, r11_4yxyyyx(), B.Cut{2n, B.Points{Game.South{}}, r11_4yxyyyyx(), B.Cut{2n, B.Passes{B.Coal{}}, r11_4yxyyyyyx(), B.Cut{2n, B.Passes{B.Sand{}}, r11_4yxyyyyyyx(), B.Gap{2n, Game.South{}, B.Of{B.Sand{}}, r11_4yxyyyyyyyx(), r11_4yxyyyyyyyy()}}}}}}}}, r11_4yy()}}, [r11_5(), r11_6(), r11_7(), r11_8(), B.Cut{2n, B.Dead{}, r11_9x(), r11_9y()}, B.Cut{2n, B.Dead{}, r11_10x(), r11_10y()}, r11_11()], T.foot(), T.a11(), T.b4(), [T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r11_4m(), r11_4e(), r11_4_ok(), C.row_ok(r11_5(), [r11_6(), r11_7(), r11_8(), B.Cut{2n, B.Dead{}, r11_9x(), r11_9y()}, B.Cut{2n, B.Dead{}, r11_10x(), r11_10y()}, r11_11()], T.foot(), T.a11(), T.b5(), [T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r11_5m(), r11_5e(), r11_5_ok(), C.row_ok(r11_6(), [r11_7(), r11_8(), B.Cut{2n, B.Dead{}, r11_9x(), r11_9y()}, B.Cut{2n, B.Dead{}, r11_10x(), r11_10y()}, r11_11()], T.foot(), T.a11(), T.b6(), [T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r11_6m(), r11_6e(), r11_6_ok(), C.row_ok(r11_7(), [r11_8(), B.Cut{2n, B.Dead{}, r11_9x(), r11_9y()}, B.Cut{2n, B.Dead{}, r11_10x(), r11_10y()}, r11_11()], T.foot(), T.a11(), T.b7(), [T.b8(), T.b9(), T.b10(), T.b11()], r11_7m(), r11_7e(), r11_7_ok(), C.row_ok(r11_8(), [B.Cut{2n, B.Dead{}, r11_9x(), r11_9y()}, B.Cut{2n, B.Dead{}, r11_10x(), r11_10y()}, r11_11()], T.foot(), T.a11(), T.b8(), [T.b9(), T.b10(), T.b11()], r11_8m(), r11_8e(), r11_8_ok(), C.row_ok(B.Cut{2n, B.Dead{}, r11_9x(), r11_9y()}, [B.Cut{2n, B.Dead{}, r11_10x(), r11_10y()}, r11_11()], T.foot(), T.a11(), T.b9(), [T.b10(), T.b11()], r11_9m(), r11_9e(), r11_9_ok(), C.row_ok(B.Cut{2n, B.Dead{}, r11_10x(), r11_10y()}, [r11_11()], T.foot(), T.a11(), T.b10(), [T.b11()], r11_10m(), r11_10e(), r11_10_ok(), C.row_ok(r11_11(), [], T.foot(), T.a11(), T.b11(), [], r11_11m(), r11_11e(), r11_11_ok(), {==}))))))))))))
