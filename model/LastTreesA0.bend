import Base
import ./Game.bend as Game
import ./LastBoard.bend as B
import ./LastCheck.bend as C
import ./Machine.bend as M
import ./LastTreesA.bend as T

# The trees for one drawing of four smelters: a pair of boxes each.
# Printed by explore/columns/emit.py; the kernel checks it.

def r0_0m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r0_0e() -> {r0_0m() == B.meld(T.a0(), T.b0()) : +List<B.Mask>}:
  {==}

def r0_0() -> B.Tree:
  B.Dark{0n}

def r0_0_ok() -> M.Yes(B.check(r0_0(), T.foot(), T.lamps(), r0_0m(), Nil{})):
  {==}

def r0_1m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}, B.Tray{}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r0_1e() -> {r0_1m() == B.meld(T.a0(), T.b1()) : +List<B.Mask>}:
  {==}

def r0_1() -> B.Tree:
  B.Dark{0n}

def r0_1_ok() -> M.Yes(B.check(r0_1(), T.foot(), T.lamps(), r0_1m(), Nil{})):
  {==}

def r0_2m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r0_2e() -> {r0_2m() == B.meld(T.a0(), T.b2()) : +List<B.Mask>}:
  {==}

def r0_2() -> B.Tree:
  B.Dark{0n}

def r0_2_ok() -> M.Yes(B.check(r0_2(), T.foot(), T.lamps(), r0_2m(), Nil{})):
  {==}

def r0_3m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{2n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r0_3e() -> {r0_3m() == B.meld(T.a0(), T.b3()) : +List<B.Mask>}:
  {==}

def r0_3() -> B.Tree:
  B.Dark{0n}

def r0_3_ok() -> M.Yes(B.check(r0_3(), T.foot(), T.lamps(), r0_3m(), Nil{})):
  {==}

def r0_4m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r0_4e() -> {r0_4m() == B.meld(T.a0(), T.b4()) : +List<B.Mask>}:
  {==}

def r0_4() -> B.Tree:
  B.Dark{0n}

def r0_4_ok() -> M.Yes(B.check(r0_4(), T.foot(), T.lamps(), r0_4m(), Nil{})):
  {==}

def r0_5m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r0_5e() -> {r0_5m() == B.meld(T.a0(), T.b5()) : +List<B.Mask>}:
  {==}

def r0_5() -> B.Tree:
  B.Dark{0n}

def r0_5_ok() -> M.Yes(B.check(r0_5(), T.foot(), T.lamps(), r0_5m(), Nil{})):
  {==}

def r0_6m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r0_6e() -> {r0_6m() == B.meld(T.a0(), T.b6()) : +List<B.Mask>}:
  {==}

def r0_6() -> B.Tree:
  B.Dark{0n}

def r0_6_ok() -> M.Yes(B.check(r0_6(), T.foot(), T.lamps(), r0_6m(), Nil{})):
  {==}

def r0_7m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r0_7e() -> {r0_7m() == B.meld(T.a0(), T.b7()) : +List<B.Mask>}:
  {==}

def r0_7() -> B.Tree:
  B.Dark{0n}

def r0_7_ok() -> M.Yes(B.check(r0_7(), T.foot(), T.lamps(), r0_7m(), Nil{})):
  {==}

def r0_8m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r0_8e() -> {r0_8m() == B.meld(T.a0(), T.b8()) : +List<B.Mask>}:
  {==}

def r0_8() -> B.Tree:
  B.Dark{0n}

def r0_8_ok() -> M.Yes(B.check(r0_8(), T.foot(), T.lamps(), r0_8m(), Nil{})):
  {==}

def r0_9m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r0_9e() -> {r0_9m() == B.meld(T.a0(), T.b9()) : +List<B.Mask>}:
  {==}

def r0_9() -> B.Tree:
  B.Dark{0n}

def r0_9_ok() -> M.Yes(B.check(r0_9(), T.foot(), T.lamps(), r0_9m(), Nil{})):
  {==}

def r0_10m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r0_10e() -> {r0_10m() == B.meld(T.a0(), T.b10()) : +List<B.Mask>}:
  {==}

def r0_10() -> B.Tree:
  B.Dark{0n}

def r0_10_ok() -> M.Yes(B.check(r0_10(), T.foot(), T.lamps(), r0_10m(), Nil{})):
  {==}

def r0_11m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r0_11e() -> {r0_11m() == B.meld(T.a0(), T.b11()) : +List<B.Mask>}:
  {==}

def r0_11() -> B.Tree:
  B.Dark{0n}

def r0_11_ok() -> M.Yes(B.check(r0_11(), T.foot(), T.lamps(), r0_11m(), Nil{})):
  {==}

def row0() -> +List<B.Tree>:
  [r0_0(), r0_1(), r0_2(), r0_3(), r0_4(), r0_5(), r0_6(), r0_7(), r0_8(), r0_9(), r0_10(), r0_11()]

def row0_is() -> {[r0_0(), r0_1(), r0_2(), r0_3(), r0_4(), r0_5(), r0_6(), r0_7(), r0_8(), r0_9(), r0_10(), r0_11()] == row0() : +List<B.Tree>}:
  {==}

def row0_bs() -> {[T.b0(), T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()] == T.bs() : +List<+List<B.Mask>>}:
  {==}

def row0_ok() -> M.Yes(B.row(row0(), T.foot(), T.lamps(), T.a0(), T.bs())):
  %row0_is() : M.Yes(B.row(_, T.foot(), T.lamps(), T.a0(), T.bs()))
  %row0_bs() : M.Yes(B.row([r0_0(), r0_1(), r0_2(), r0_3(), r0_4(), r0_5(), r0_6(), r0_7(), r0_8(), r0_9(), r0_10(), r0_11()], T.foot(), T.lamps(), T.a0(), _))
  C.row_ok(r0_0(), [r0_1(), r0_2(), r0_3(), r0_4(), r0_5(), r0_6(), r0_7(), r0_8(), r0_9(), r0_10(), r0_11()], T.foot(), T.lamps(), T.a0(), T.b0(), [T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r0_0m(), r0_0e(), r0_0_ok(), C.row_ok(r0_1(), [r0_2(), r0_3(), r0_4(), r0_5(), r0_6(), r0_7(), r0_8(), r0_9(), r0_10(), r0_11()], T.foot(), T.lamps(), T.a0(), T.b1(), [T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r0_1m(), r0_1e(), r0_1_ok(), C.row_ok(r0_2(), [r0_3(), r0_4(), r0_5(), r0_6(), r0_7(), r0_8(), r0_9(), r0_10(), r0_11()], T.foot(), T.lamps(), T.a0(), T.b2(), [T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r0_2m(), r0_2e(), r0_2_ok(), C.row_ok(r0_3(), [r0_4(), r0_5(), r0_6(), r0_7(), r0_8(), r0_9(), r0_10(), r0_11()], T.foot(), T.lamps(), T.a0(), T.b3(), [T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r0_3m(), r0_3e(), r0_3_ok(), C.row_ok(r0_4(), [r0_5(), r0_6(), r0_7(), r0_8(), r0_9(), r0_10(), r0_11()], T.foot(), T.lamps(), T.a0(), T.b4(), [T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r0_4m(), r0_4e(), r0_4_ok(), C.row_ok(r0_5(), [r0_6(), r0_7(), r0_8(), r0_9(), r0_10(), r0_11()], T.foot(), T.lamps(), T.a0(), T.b5(), [T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r0_5m(), r0_5e(), r0_5_ok(), C.row_ok(r0_6(), [r0_7(), r0_8(), r0_9(), r0_10(), r0_11()], T.foot(), T.lamps(), T.a0(), T.b6(), [T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r0_6m(), r0_6e(), r0_6_ok(), C.row_ok(r0_7(), [r0_8(), r0_9(), r0_10(), r0_11()], T.foot(), T.lamps(), T.a0(), T.b7(), [T.b8(), T.b9(), T.b10(), T.b11()], r0_7m(), r0_7e(), r0_7_ok(), C.row_ok(r0_8(), [r0_9(), r0_10(), r0_11()], T.foot(), T.lamps(), T.a0(), T.b8(), [T.b9(), T.b10(), T.b11()], r0_8m(), r0_8e(), r0_8_ok(), C.row_ok(r0_9(), [r0_10(), r0_11()], T.foot(), T.lamps(), T.a0(), T.b9(), [T.b10(), T.b11()], r0_9m(), r0_9e(), r0_9_ok(), C.row_ok(r0_10(), [r0_11()], T.foot(), T.lamps(), T.a0(), T.b10(), [T.b11()], r0_10m(), r0_10e(), r0_10_ok(), C.row_ok(r0_11(), [], T.foot(), T.lamps(), T.a0(), T.b11(), [], r0_11m(), r0_11e(), r0_11_ok(), {==}))))))))))))

def r1_0m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r1_0e() -> {r1_0m() == B.meld(T.a1(), T.b0()) : +List<B.Mask>}:
  {==}

def r1_0() -> B.Tree:
  B.Dark{0n}

def r1_0_ok() -> M.Yes(B.check(r1_0(), T.foot(), T.lamps(), r1_0m(), Nil{})):
  {==}

def r1_1m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}, B.Tray{}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r1_1e() -> {r1_1m() == B.meld(T.a1(), T.b1()) : +List<B.Mask>}:
  {==}

def r1_1() -> B.Tree:
  B.Dark{0n}

def r1_1_ok() -> M.Yes(B.check(r1_1(), T.foot(), T.lamps(), r1_1m(), Nil{})):
  {==}

def r1_2m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r1_2e() -> {r1_2m() == B.meld(T.a1(), T.b2()) : +List<B.Mask>}:
  {==}

def r1_2() -> B.Tree:
  B.Dark{0n}

def r1_2_ok() -> M.Yes(B.check(r1_2(), T.foot(), T.lamps(), r1_2m(), Nil{})):
  {==}

def r1_3m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{2n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r1_3e() -> {r1_3m() == B.meld(T.a1(), T.b3()) : +List<B.Mask>}:
  {==}

def r1_3() -> B.Tree:
  B.Dark{0n}

def r1_3_ok() -> M.Yes(B.check(r1_3(), T.foot(), T.lamps(), r1_3m(), Nil{})):
  {==}

def r1_4m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r1_4e() -> {r1_4m() == B.meld(T.a1(), T.b4()) : +List<B.Mask>}:
  {==}

def r1_4() -> B.Tree:
  B.Dark{0n}

def r1_4_ok() -> M.Yes(B.check(r1_4(), T.foot(), T.lamps(), r1_4m(), Nil{})):
  {==}

def r1_5m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r1_5e() -> {r1_5m() == B.meld(T.a1(), T.b5()) : +List<B.Mask>}:
  {==}

def r1_5() -> B.Tree:
  B.Dark{0n}

def r1_5_ok() -> M.Yes(B.check(r1_5(), T.foot(), T.lamps(), r1_5m(), Nil{})):
  {==}

def r1_6m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r1_6e() -> {r1_6m() == B.meld(T.a1(), T.b6()) : +List<B.Mask>}:
  {==}

def r1_6() -> B.Tree:
  B.Dark{0n}

def r1_6_ok() -> M.Yes(B.check(r1_6(), T.foot(), T.lamps(), r1_6m(), Nil{})):
  {==}

def r1_7m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r1_7e() -> {r1_7m() == B.meld(T.a1(), T.b7()) : +List<B.Mask>}:
  {==}

def r1_7() -> B.Tree:
  B.Dark{0n}

def r1_7_ok() -> M.Yes(B.check(r1_7(), T.foot(), T.lamps(), r1_7m(), Nil{})):
  {==}

def r1_8m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r1_8e() -> {r1_8m() == B.meld(T.a1(), T.b8()) : +List<B.Mask>}:
  {==}

def r1_8() -> B.Tree:
  B.Dark{0n}

def r1_8_ok() -> M.Yes(B.check(r1_8(), T.foot(), T.lamps(), r1_8m(), Nil{})):
  {==}

def r1_9m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r1_9e() -> {r1_9m() == B.meld(T.a1(), T.b9()) : +List<B.Mask>}:
  {==}

def r1_9() -> B.Tree:
  B.Dark{0n}

def r1_9_ok() -> M.Yes(B.check(r1_9(), T.foot(), T.lamps(), r1_9m(), Nil{})):
  {==}

def r1_10m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r1_10e() -> {r1_10m() == B.meld(T.a1(), T.b10()) : +List<B.Mask>}:
  {==}

def r1_10() -> B.Tree:
  B.Dark{0n}

def r1_10_ok() -> M.Yes(B.check(r1_10(), T.foot(), T.lamps(), r1_10m(), Nil{})):
  {==}

def r1_11m() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r1_11e() -> {r1_11m() == B.meld(T.a1(), T.b11()) : +List<B.Mask>}:
  {==}

def r1_11() -> B.Tree:
  B.Dark{0n}

def r1_11_ok() -> M.Yes(B.check(r1_11(), T.foot(), T.lamps(), r1_11m(), Nil{})):
  {==}

def row1() -> +List<B.Tree>:
  [r1_0(), r1_1(), r1_2(), r1_3(), r1_4(), r1_5(), r1_6(), r1_7(), r1_8(), r1_9(), r1_10(), r1_11()]

def row1_is() -> {[r1_0(), r1_1(), r1_2(), r1_3(), r1_4(), r1_5(), r1_6(), r1_7(), r1_8(), r1_9(), r1_10(), r1_11()] == row1() : +List<B.Tree>}:
  {==}

def row1_bs() -> {[T.b0(), T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()] == T.bs() : +List<+List<B.Mask>>}:
  {==}

def row1_ok() -> M.Yes(B.row(row1(), T.foot(), T.lamps(), T.a1(), T.bs())):
  %row1_is() : M.Yes(B.row(_, T.foot(), T.lamps(), T.a1(), T.bs()))
  %row1_bs() : M.Yes(B.row([r1_0(), r1_1(), r1_2(), r1_3(), r1_4(), r1_5(), r1_6(), r1_7(), r1_8(), r1_9(), r1_10(), r1_11()], T.foot(), T.lamps(), T.a1(), _))
  C.row_ok(r1_0(), [r1_1(), r1_2(), r1_3(), r1_4(), r1_5(), r1_6(), r1_7(), r1_8(), r1_9(), r1_10(), r1_11()], T.foot(), T.lamps(), T.a1(), T.b0(), [T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r1_0m(), r1_0e(), r1_0_ok(), C.row_ok(r1_1(), [r1_2(), r1_3(), r1_4(), r1_5(), r1_6(), r1_7(), r1_8(), r1_9(), r1_10(), r1_11()], T.foot(), T.lamps(), T.a1(), T.b1(), [T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r1_1m(), r1_1e(), r1_1_ok(), C.row_ok(r1_2(), [r1_3(), r1_4(), r1_5(), r1_6(), r1_7(), r1_8(), r1_9(), r1_10(), r1_11()], T.foot(), T.lamps(), T.a1(), T.b2(), [T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r1_2m(), r1_2e(), r1_2_ok(), C.row_ok(r1_3(), [r1_4(), r1_5(), r1_6(), r1_7(), r1_8(), r1_9(), r1_10(), r1_11()], T.foot(), T.lamps(), T.a1(), T.b3(), [T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r1_3m(), r1_3e(), r1_3_ok(), C.row_ok(r1_4(), [r1_5(), r1_6(), r1_7(), r1_8(), r1_9(), r1_10(), r1_11()], T.foot(), T.lamps(), T.a1(), T.b4(), [T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r1_4m(), r1_4e(), r1_4_ok(), C.row_ok(r1_5(), [r1_6(), r1_7(), r1_8(), r1_9(), r1_10(), r1_11()], T.foot(), T.lamps(), T.a1(), T.b5(), [T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r1_5m(), r1_5e(), r1_5_ok(), C.row_ok(r1_6(), [r1_7(), r1_8(), r1_9(), r1_10(), r1_11()], T.foot(), T.lamps(), T.a1(), T.b6(), [T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r1_6m(), r1_6e(), r1_6_ok(), C.row_ok(r1_7(), [r1_8(), r1_9(), r1_10(), r1_11()], T.foot(), T.lamps(), T.a1(), T.b7(), [T.b8(), T.b9(), T.b10(), T.b11()], r1_7m(), r1_7e(), r1_7_ok(), C.row_ok(r1_8(), [r1_9(), r1_10(), r1_11()], T.foot(), T.lamps(), T.a1(), T.b8(), [T.b9(), T.b10(), T.b11()], r1_8m(), r1_8e(), r1_8_ok(), C.row_ok(r1_9(), [r1_10(), r1_11()], T.foot(), T.lamps(), T.a1(), T.b9(), [T.b10(), T.b11()], r1_9m(), r1_9e(), r1_9_ok(), C.row_ok(r1_10(), [r1_11()], T.foot(), T.lamps(), T.a1(), T.b10(), [T.b11()], r1_10m(), r1_10e(), r1_10_ok(), C.row_ok(r1_11(), [], T.foot(), T.lamps(), T.a1(), T.b11(), [], r1_11m(), r1_11e(), r1_11_ok(), {==}))))))))))))

def r2_0m() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_0e() -> {r2_0m() == B.meld(T.a2(), T.b0()) : +List<B.Mask>}:
  {==}

def r2_0() -> B.Tree:
  B.Dark{0n}

def r2_0_ok() -> M.Yes(B.check(r2_0(), T.foot(), T.lamps(), r2_0m(), Nil{})):
  {==}

def r2_1m() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}, B.Tray{}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_1e() -> {r2_1m() == B.meld(T.a2(), T.b1()) : +List<B.Mask>}:
  {==}

def r2_1() -> B.Tree:
  B.Dark{0n}

def r2_1_ok() -> M.Yes(B.check(r2_1(), T.foot(), T.lamps(), r2_1m(), Nil{})):
  {==}

def r2_2m() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_2e() -> {r2_2m() == B.meld(T.a2(), T.b2()) : +List<B.Mask>}:
  {==}

def r2_2() -> B.Tree:
  B.Dark{0n}

def r2_2_ok() -> M.Yes(B.check(r2_2(), T.foot(), T.lamps(), r2_2m(), Nil{})):
  {==}

def r2_3m() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{2n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_3e() -> {r2_3m() == B.meld(T.a2(), T.b3()) : +List<B.Mask>}:
  {==}

def r2_3() -> B.Tree:
  B.Dark{0n}

def r2_3_ok() -> M.Yes(B.check(r2_3(), T.foot(), T.lamps(), r2_3m(), Nil{})):
  {==}

def r2_4m() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_4e() -> {r2_4m() == B.meld(T.a2(), T.b4()) : +List<B.Mask>}:
  {==}

def r2_4() -> B.Tree:
  B.Dark{0n}

def r2_4_ok() -> M.Yes(B.check(r2_4(), T.foot(), T.lamps(), r2_4m(), Nil{})):
  {==}

def r2_5m() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_5e() -> {r2_5m() == B.meld(T.a2(), T.b5()) : +List<B.Mask>}:
  {==}

def r2_5() -> B.Tree:
  B.Dark{0n}

def r2_5_ok() -> M.Yes(B.check(r2_5(), T.foot(), T.lamps(), r2_5m(), Nil{})):
  {==}

def r2_6m() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_6e() -> {r2_6m() == B.meld(T.a2(), T.b6()) : +List<B.Mask>}:
  {==}

def r2_6() -> B.Tree:
  B.Dark{0n}

def r2_6_ok() -> M.Yes(B.check(r2_6(), T.foot(), T.lamps(), r2_6m(), Nil{})):
  {==}

def r2_7m() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_7e() -> {r2_7m() == B.meld(T.a2(), T.b7()) : +List<B.Mask>}:
  {==}

def r2_7() -> B.Tree:
  B.Dark{0n}

def r2_7_ok() -> M.Yes(B.check(r2_7(), T.foot(), T.lamps(), r2_7m(), Nil{})):
  {==}

def r2_8m() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_8e() -> {r2_8m() == B.meld(T.a2(), T.b8()) : +List<B.Mask>}:
  {==}

def r2_8() -> B.Tree:
  B.Dark{0n}

def r2_8_ok() -> M.Yes(B.check(r2_8(), T.foot(), T.lamps(), r2_8m(), Nil{})):
  {==}

def r2_9m() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_9e() -> {r2_9m() == B.meld(T.a2(), T.b9()) : +List<B.Mask>}:
  {==}

def r2_9() -> B.Tree:
  B.Dark{0n}

def r2_9_ok() -> M.Yes(B.check(r2_9(), T.foot(), T.lamps(), r2_9m(), Nil{})):
  {==}

def r2_10m() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_10e() -> {r2_10m() == B.meld(T.a2(), T.b10()) : +List<B.Mask>}:
  {==}

def r2_10() -> B.Tree:
  B.Dark{0n}

def r2_10_ok() -> M.Yes(B.check(r2_10(), T.foot(), T.lamps(), r2_10m(), Nil{})):
  {==}

def r2_11m() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r2_11e() -> {r2_11m() == B.meld(T.a2(), T.b11()) : +List<B.Mask>}:
  {==}

def r2_11() -> B.Tree:
  B.Dark{0n}

def r2_11_ok() -> M.Yes(B.check(r2_11(), T.foot(), T.lamps(), r2_11m(), Nil{})):
  {==}

def row2() -> +List<B.Tree>:
  [r2_0(), r2_1(), r2_2(), r2_3(), r2_4(), r2_5(), r2_6(), r2_7(), r2_8(), r2_9(), r2_10(), r2_11()]

def row2_is() -> {[r2_0(), r2_1(), r2_2(), r2_3(), r2_4(), r2_5(), r2_6(), r2_7(), r2_8(), r2_9(), r2_10(), r2_11()] == row2() : +List<B.Tree>}:
  {==}

def row2_bs() -> {[T.b0(), T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()] == T.bs() : +List<+List<B.Mask>>}:
  {==}

def row2_ok() -> M.Yes(B.row(row2(), T.foot(), T.lamps(), T.a2(), T.bs())):
  %row2_is() : M.Yes(B.row(_, T.foot(), T.lamps(), T.a2(), T.bs()))
  %row2_bs() : M.Yes(B.row([r2_0(), r2_1(), r2_2(), r2_3(), r2_4(), r2_5(), r2_6(), r2_7(), r2_8(), r2_9(), r2_10(), r2_11()], T.foot(), T.lamps(), T.a2(), _))
  C.row_ok(r2_0(), [r2_1(), r2_2(), r2_3(), r2_4(), r2_5(), r2_6(), r2_7(), r2_8(), r2_9(), r2_10(), r2_11()], T.foot(), T.lamps(), T.a2(), T.b0(), [T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r2_0m(), r2_0e(), r2_0_ok(), C.row_ok(r2_1(), [r2_2(), r2_3(), r2_4(), r2_5(), r2_6(), r2_7(), r2_8(), r2_9(), r2_10(), r2_11()], T.foot(), T.lamps(), T.a2(), T.b1(), [T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r2_1m(), r2_1e(), r2_1_ok(), C.row_ok(r2_2(), [r2_3(), r2_4(), r2_5(), r2_6(), r2_7(), r2_8(), r2_9(), r2_10(), r2_11()], T.foot(), T.lamps(), T.a2(), T.b2(), [T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r2_2m(), r2_2e(), r2_2_ok(), C.row_ok(r2_3(), [r2_4(), r2_5(), r2_6(), r2_7(), r2_8(), r2_9(), r2_10(), r2_11()], T.foot(), T.lamps(), T.a2(), T.b3(), [T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r2_3m(), r2_3e(), r2_3_ok(), C.row_ok(r2_4(), [r2_5(), r2_6(), r2_7(), r2_8(), r2_9(), r2_10(), r2_11()], T.foot(), T.lamps(), T.a2(), T.b4(), [T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r2_4m(), r2_4e(), r2_4_ok(), C.row_ok(r2_5(), [r2_6(), r2_7(), r2_8(), r2_9(), r2_10(), r2_11()], T.foot(), T.lamps(), T.a2(), T.b5(), [T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r2_5m(), r2_5e(), r2_5_ok(), C.row_ok(r2_6(), [r2_7(), r2_8(), r2_9(), r2_10(), r2_11()], T.foot(), T.lamps(), T.a2(), T.b6(), [T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r2_6m(), r2_6e(), r2_6_ok(), C.row_ok(r2_7(), [r2_8(), r2_9(), r2_10(), r2_11()], T.foot(), T.lamps(), T.a2(), T.b7(), [T.b8(), T.b9(), T.b10(), T.b11()], r2_7m(), r2_7e(), r2_7_ok(), C.row_ok(r2_8(), [r2_9(), r2_10(), r2_11()], T.foot(), T.lamps(), T.a2(), T.b8(), [T.b9(), T.b10(), T.b11()], r2_8m(), r2_8e(), r2_8_ok(), C.row_ok(r2_9(), [r2_10(), r2_11()], T.foot(), T.lamps(), T.a2(), T.b9(), [T.b10(), T.b11()], r2_9m(), r2_9e(), r2_9_ok(), C.row_ok(r2_10(), [r2_11()], T.foot(), T.lamps(), T.a2(), T.b10(), [T.b11()], r2_10m(), r2_10e(), r2_10_ok(), C.row_ok(r2_11(), [], T.foot(), T.lamps(), T.a2(), T.b11(), [], r2_11m(), r2_11e(), r2_11_ok(), {==}))))))))))))

def r3_0m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_0e() -> {r3_0m() == B.meld(T.a3(), T.b0()) : +List<B.Mask>}:
  {==}

def r3_0() -> B.Tree:
  B.Dark{0n}

def r3_0_ok() -> M.Yes(B.check(r3_0(), T.foot(), T.lamps(), r3_0m(), Nil{})):
  {==}

def r3_1m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Cross{}, B.Tray{}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_1e() -> {r3_1m() == B.meld(T.a3(), T.b1()) : +List<B.Mask>}:
  {==}

def r3_1() -> B.Tree:
  B.Dark{0n}

def r3_1_ok() -> M.Yes(B.check(r3_1(), T.foot(), T.lamps(), r3_1m(), Nil{})):
  {==}

def r3_2m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{1n, Game.West{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_2e() -> {r3_2m() == B.meld(T.a3(), T.b2()) : +List<B.Mask>}:
  {==}

def r3_2() -> B.Tree:
  B.Dark{0n}

def r3_2_ok() -> M.Yes(B.check(r3_2(), T.foot(), T.lamps(), r3_2m(), Nil{})):
  {==}

def r3_3m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{2n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_3e() -> {r3_3m() == B.meld(T.a3(), T.b3()) : +List<B.Mask>}:
  {==}

def r3_3() -> B.Tree:
  B.Dark{0n}

def r3_3_ok() -> M.Yes(B.check(r3_3(), T.foot(), T.lamps(), r3_3m(), Nil{})):
  {==}

def r3_4m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_4e() -> {r3_4m() == B.meld(T.a3(), T.b4()) : +List<B.Mask>}:
  {==}

def r3_4() -> B.Tree:
  B.Dark{0n}

def r3_4_ok() -> M.Yes(B.check(r3_4(), T.foot(), T.lamps(), r3_4m(), Nil{})):
  {==}

def r3_5m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_5e() -> {r3_5m() == B.meld(T.a3(), T.b5()) : +List<B.Mask>}:
  {==}

def r3_5() -> B.Tree:
  B.Dark{0n}

def r3_5_ok() -> M.Yes(B.check(r3_5(), T.foot(), T.lamps(), r3_5m(), Nil{})):
  {==}

def r3_6m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{3n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_6e() -> {r3_6m() == B.meld(T.a3(), T.b6()) : +List<B.Mask>}:
  {==}

def r3_6() -> B.Tree:
  B.Dark{0n}

def r3_6_ok() -> M.Yes(B.check(r3_6(), T.foot(), T.lamps(), r3_6m(), Nil{})):
  {==}

def r3_7m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_7e() -> {r3_7m() == B.meld(T.a3(), T.b7()) : +List<B.Mask>}:
  {==}

def r3_7() -> B.Tree:
  B.Dark{0n}

def r3_7_ok() -> M.Yes(B.check(r3_7(), T.foot(), T.lamps(), r3_7m(), Nil{})):
  {==}

def r3_8m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_8e() -> {r3_8m() == B.meld(T.a3(), T.b8()) : +List<B.Mask>}:
  {==}

def r3_8() -> B.Tree:
  B.Dark{0n}

def r3_8_ok() -> M.Yes(B.check(r3_8(), T.foot(), T.lamps(), r3_8m(), Nil{})):
  {==}

def r3_9m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_9e() -> {r3_9m() == B.meld(T.a3(), T.b9()) : +List<B.Mask>}:
  {==}

def r3_9() -> B.Tree:
  B.Dark{0n}

def r3_9_ok() -> M.Yes(B.check(r3_9(), T.foot(), T.lamps(), r3_9m(), Nil{})):
  {==}

def r3_10m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_10e() -> {r3_10m() == B.meld(T.a3(), T.b10()) : +List<B.Mask>}:
  {==}

def r3_10() -> B.Tree:
  B.Dark{0n}

def r3_10_ok() -> M.Yes(B.check(r3_10(), T.foot(), T.lamps(), r3_10m(), Nil{})):
  {==}

def r3_11m() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def r3_11e() -> {r3_11m() == B.meld(T.a3(), T.b11()) : +List<B.Mask>}:
  {==}

def r3_11() -> B.Tree:
  B.Dark{0n}

def r3_11_ok() -> M.Yes(B.check(r3_11(), T.foot(), T.lamps(), r3_11m(), Nil{})):
  {==}

def row3() -> +List<B.Tree>:
  [r3_0(), r3_1(), r3_2(), r3_3(), r3_4(), r3_5(), r3_6(), r3_7(), r3_8(), r3_9(), r3_10(), r3_11()]

def row3_is() -> {[r3_0(), r3_1(), r3_2(), r3_3(), r3_4(), r3_5(), r3_6(), r3_7(), r3_8(), r3_9(), r3_10(), r3_11()] == row3() : +List<B.Tree>}:
  {==}

def row3_bs() -> {[T.b0(), T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()] == T.bs() : +List<+List<B.Mask>>}:
  {==}

def row3_ok() -> M.Yes(B.row(row3(), T.foot(), T.lamps(), T.a3(), T.bs())):
  %row3_is() : M.Yes(B.row(_, T.foot(), T.lamps(), T.a3(), T.bs()))
  %row3_bs() : M.Yes(B.row([r3_0(), r3_1(), r3_2(), r3_3(), r3_4(), r3_5(), r3_6(), r3_7(), r3_8(), r3_9(), r3_10(), r3_11()], T.foot(), T.lamps(), T.a3(), _))
  C.row_ok(r3_0(), [r3_1(), r3_2(), r3_3(), r3_4(), r3_5(), r3_6(), r3_7(), r3_8(), r3_9(), r3_10(), r3_11()], T.foot(), T.lamps(), T.a3(), T.b0(), [T.b1(), T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r3_0m(), r3_0e(), r3_0_ok(), C.row_ok(r3_1(), [r3_2(), r3_3(), r3_4(), r3_5(), r3_6(), r3_7(), r3_8(), r3_9(), r3_10(), r3_11()], T.foot(), T.lamps(), T.a3(), T.b1(), [T.b2(), T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r3_1m(), r3_1e(), r3_1_ok(), C.row_ok(r3_2(), [r3_3(), r3_4(), r3_5(), r3_6(), r3_7(), r3_8(), r3_9(), r3_10(), r3_11()], T.foot(), T.lamps(), T.a3(), T.b2(), [T.b3(), T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r3_2m(), r3_2e(), r3_2_ok(), C.row_ok(r3_3(), [r3_4(), r3_5(), r3_6(), r3_7(), r3_8(), r3_9(), r3_10(), r3_11()], T.foot(), T.lamps(), T.a3(), T.b3(), [T.b4(), T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r3_3m(), r3_3e(), r3_3_ok(), C.row_ok(r3_4(), [r3_5(), r3_6(), r3_7(), r3_8(), r3_9(), r3_10(), r3_11()], T.foot(), T.lamps(), T.a3(), T.b4(), [T.b5(), T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r3_4m(), r3_4e(), r3_4_ok(), C.row_ok(r3_5(), [r3_6(), r3_7(), r3_8(), r3_9(), r3_10(), r3_11()], T.foot(), T.lamps(), T.a3(), T.b5(), [T.b6(), T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r3_5m(), r3_5e(), r3_5_ok(), C.row_ok(r3_6(), [r3_7(), r3_8(), r3_9(), r3_10(), r3_11()], T.foot(), T.lamps(), T.a3(), T.b6(), [T.b7(), T.b8(), T.b9(), T.b10(), T.b11()], r3_6m(), r3_6e(), r3_6_ok(), C.row_ok(r3_7(), [r3_8(), r3_9(), r3_10(), r3_11()], T.foot(), T.lamps(), T.a3(), T.b7(), [T.b8(), T.b9(), T.b10(), T.b11()], r3_7m(), r3_7e(), r3_7_ok(), C.row_ok(r3_8(), [r3_9(), r3_10(), r3_11()], T.foot(), T.lamps(), T.a3(), T.b8(), [T.b9(), T.b10(), T.b11()], r3_8m(), r3_8e(), r3_8_ok(), C.row_ok(r3_9(), [r3_10(), r3_11()], T.foot(), T.lamps(), T.a3(), T.b9(), [T.b10(), T.b11()], r3_9m(), r3_9e(), r3_9_ok(), C.row_ok(r3_10(), [r3_11()], T.foot(), T.lamps(), T.a3(), T.b10(), [T.b11()], r3_10m(), r3_10e(), r3_10_ok(), C.row_ok(r3_11(), [], T.foot(), T.lamps(), T.a3(), T.b11(), [], r3_11m(), r3_11e(), r3_11_ok(), {==}))))))))))))
