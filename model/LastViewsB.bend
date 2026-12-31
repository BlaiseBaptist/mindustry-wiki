import Base
import ./Game.bend as Game
import ./LastBoard.bend as B
import ./LastCheck.bend as C
import ./LastSort.bend as S
import ./LastTreesB.bend as D
import ./Machine.bend as M

# Drawing B of four smelters: the boxes in which every good view lies (`boxes`), and where the chunks of its tree start. The strip is in
# LastTreesB.bend.
# Printed by explore/rest/sort (emit.py); the kernel checks it.

def box0() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box1() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box2() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box3() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box4() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box5() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box6() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box7() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box8() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box9() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box10() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box11() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box12() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box13() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box14() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box15() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box16() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box17() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box18() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box19() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box20() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box21() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box22() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box23() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box24() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box25() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box26() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box27() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box28() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box29() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box30() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box31() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box32() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box33() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box34() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box35() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box36() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box37() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box38() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box39() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box40() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box41() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box42() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box43() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box44() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box45() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box46() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box47() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Link{0n, Game.South{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box48() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box49() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box50() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box51() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box52() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box53() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box54() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box55() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box56() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box57() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box58() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box59() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box60() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box61() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box62() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box63() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box64() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box65() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box66() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box67() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box68() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box69() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box70() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box71() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box72() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box73() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box74() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box75() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box76() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box77() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box78() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box79() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box80() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box81() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box82() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box83() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box84() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box85() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box86() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box87() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box88() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box89() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box90() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box91() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box92() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box93() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box94() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box95() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box96() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box97() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box98() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box99() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box100() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box101() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box102() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box103() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box104() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box105() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box106() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box107() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box108() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box109() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box110() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box111() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box112() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box113() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box114() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box115() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box116() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box117() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box118() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box119() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box120() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box121() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box122() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box123() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box124() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box125() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box126() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box127() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box128() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box129() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box130() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box131() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box132() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box133() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box134() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box135() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box136() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box137() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box138() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box139() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box140() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box141() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box142() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box143() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box144() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box145() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box146() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box147() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box148() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box149() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box150() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box151() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box152() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box153() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box154() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box155() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box156() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box157() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box158() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box159() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box160() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box161() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box162() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box163() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box164() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box165() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box166() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box167() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box168() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box169() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box170() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box171() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box172() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box173() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box174() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box175() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box176() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box177() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box178() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box179() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box180() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box181() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box182() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box183() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box184() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box185() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box186() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box187() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box188() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box189() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box190() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box191() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]}]

def box192() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box193() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box194() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box195() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box196() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box197() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box198() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box199() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box200() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box201() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box202() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box203() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box204() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box205() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box206() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box207() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box208() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box209() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box210() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box211() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box212() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box213() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box214() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box215() -> +List<B.Mask>:
  [B.Mask{[B.Link{1n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Sand{}}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.In{B.Coal{}}], [B.Shut{}], [B.Shut{}]}]

def box216() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box217() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box218() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box219() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box220() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box221() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box222() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box223() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box224() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box225() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box226() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box227() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box228() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box229() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box230() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box231() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box232() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box233() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box234() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box235() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{False{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box236() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box237() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box238() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box239() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box240() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box241() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box242() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box243() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box244() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box245() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box246() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box247() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box248() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box249() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box250() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box251() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box252() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box253() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box254() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box255() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box256() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box257() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box258() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box259() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box260() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box261() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box262() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box263() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box264() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box265() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box266() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box267() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box268() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box269() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box270() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box271() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box272() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box273() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box274() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box275() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box276() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box277() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box278() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box279() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box280() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box281() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box282() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box283() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box284() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box285() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box286() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box287() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box288() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box289() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box290() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box291() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box292() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box293() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box294() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box295() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Sort{True{}, False{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box296() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box297() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box298() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box299() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box300() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box301() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box302() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box303() -> +List<B.Mask>:
  [B.Mask{[B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box304() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box305() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box306() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box307() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box308() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box309() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box310() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box311() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box312() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box313() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box314() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box315() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box316() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box317() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box318() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box319() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box320() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box321() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box322() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box323() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box324() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box325() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box326() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box327() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box328() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box329() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box330() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box331() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box332() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box333() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def box334() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}]}]

def box335() -> +List<B.Mask>:
  [B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Sand{}}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Gate{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.In{B.Coal{}}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]}]

def boxes() -> +List<+List<B.Mask>>:
  [box0(), box1(), box2(), box3(), box4(), box5(), box6(), box7(), box8(), box9(), box10(), box11(), box12(), box13(), box14(), box15(), box16(), box17(), box18(), box19(), box20(), box21(), box22(), box23(), box24(), box25(), box26(), box27(), box28(), box29(), box30(), box31(), box32(), box33(), box34(), box35(), box36(), box37(), box38(), box39(), box40(), box41(), box42(), box43(), box44(), box45(), box46(), box47(), box48(), box49(), box50(), box51(), box52(), box53(), box54(), box55(), box56(), box57(), box58(), box59(), box60(), box61(), box62(), box63(), box64(), box65(), box66(), box67(), box68(), box69(), box70(), box71(), box72(), box73(), box74(), box75(), box76(), box77(), box78(), box79(), box80(), box81(), box82(), box83(), box84(), box85(), box86(), box87(), box88(), box89(), box90(), box91(), box92(), box93(), box94(), box95(), box96(), box97(), box98(), box99(), box100(), box101(), box102(), box103(), box104(), box105(), box106(), box107(), box108(), box109(), box110(), box111(), box112(), box113(), box114(), box115(), box116(), box117(), box118(), box119(), box120(), box121(), box122(), box123(), box124(), box125(), box126(), box127(), box128(), box129(), box130(), box131(), box132(), box133(), box134(), box135(), box136(), box137(), box138(), box139(), box140(), box141(), box142(), box143(), box144(), box145(), box146(), box147(), box148(), box149(), box150(), box151(), box152(), box153(), box154(), box155(), box156(), box157(), box158(), box159(), box160(), box161(), box162(), box163(), box164(), box165(), box166(), box167(), box168(), box169(), box170(), box171(), box172(), box173(), box174(), box175(), box176(), box177(), box178(), box179(), box180(), box181(), box182(), box183(), box184(), box185(), box186(), box187(), box188(), box189(), box190(), box191(), box192(), box193(), box194(), box195(), box196(), box197(), box198(), box199(), box200(), box201(), box202(), box203(), box204(), box205(), box206(), box207(), box208(), box209(), box210(), box211(), box212(), box213(), box214(), box215(), box216(), box217(), box218(), box219(), box220(), box221(), box222(), box223(), box224(), box225(), box226(), box227(), box228(), box229(), box230(), box231(), box232(), box233(), box234(), box235(), box236(), box237(), box238(), box239(), box240(), box241(), box242(), box243(), box244(), box245(), box246(), box247(), box248(), box249(), box250(), box251(), box252(), box253(), box254(), box255(), box256(), box257(), box258(), box259(), box260(), box261(), box262(), box263(), box264(), box265(), box266(), box267(), box268(), box269(), box270(), box271(), box272(), box273(), box274(), box275(), box276(), box277(), box278(), box279(), box280(), box281(), box282(), box283(), box284(), box285(), box286(), box287(), box288(), box289(), box290(), box291(), box292(), box293(), box294(), box295(), box296(), box297(), box298(), box299(), box300(), box301(), box302(), box303(), box304(), box305(), box306(), box307(), box308(), box309(), box310(), box311(), box312(), box313(), box314(), box315(), box316(), box317(), box318(), box319(), box320(), box321(), box322(), box323(), box324(), box325(), box326(), box327(), box328(), box329(), box330(), box331(), box332(), box333(), box334(), box335()]

def at0() -> +List<B.Mask>:
  D.full()

def at1() -> +List<B.Mask>:
  [B.Mask{[B.End{}, B.Link{0n, Game.East{}}, B.Link{0n, Game.North{}}, B.Link{0n, Game.West{}}, B.Link{0n, Game.South{}}, B.Link{1n, Game.North{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.South{}}, B.Link{1n, Game.East{}}, B.Link{1n, Game.North{}}, B.Link{1n, Game.West{}}, B.Link{1n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def at2() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def at3() -> +List<B.Mask>:
  [B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Gate{}, B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Load{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Link{0n, Game.West{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def at4() -> +List<B.Mask>:
  [B.Mask{[B.Link{0n, Game.East{}}, B.Link{0n, Game.North{}}, B.Link{0n, Game.West{}}, B.Link{0n, Game.South{}}, B.Link{1n, Game.North{}}, B.Link{2n, Game.East{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.South{}}, B.Link{1n, Game.East{}}, B.Link{1n, Game.North{}}, B.Link{1n, Game.West{}}, B.Link{1n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def at5() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.East{}}, B.Link{2n, Game.North{}}, B.Link{2n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.North{}}, B.Link{4n, Game.East{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Load{Game.East{}}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{2n, Game.South{}}, B.Link{3n, Game.East{}}, B.Link{3n, Game.North{}}, B.Link{3n, Game.West{}}, B.Link{3n, Game.South{}}, B.Link{5n, Game.East{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Load{Game.North{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{0n, Game.West{}}, B.Link{2n, Game.West{}}, B.Link{4n, Game.East{}}, B.Link{4n, Game.North{}}, B.Link{4n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.North{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}, B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Belt{Game.East{}}, B.Arm{Game.East{}}, B.Belt{Game.North{}}, B.Arm{Game.North{}}, B.Load{Game.West{}}, B.Belt{Game.West{}}, B.Arm{Game.West{}}, B.Load{Game.South{}}, B.Belt{Game.South{}}, B.Arm{Game.South{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}, B.Link{1n, Game.West{}}, B.Link{3n, Game.West{}}, B.Link{4n, Game.South{}}, B.Link{5n, Game.East{}}, B.Link{5n, Game.North{}}, B.Link{5n, Game.West{}}, B.Link{5n, Game.South{}}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def at6() -> +List<B.Mask>:
  [B.Mask{[B.Hub{}, B.Gate{}, B.Sort{False{}, False{}, False{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Way{}]},
    B.Mask{[B.End{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Load{Game.East{}}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Inert{}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]},
    B.Mask{[B.Hub{}, B.Cross{}, B.Gate{}, B.Tray{}, B.End{}, B.Sort{False{}, False{}, False{}}, B.Sort{True{}, False{}, False{}}, B.Sort{False{}, True{}, False{}}, B.Sort{True{}, True{}, False{}}, B.Sort{False{}, False{}, True{}}, B.Sort{True{}, False{}, True{}}, B.Sort{False{}, True{}, True{}}, B.Sort{True{}, True{}, True{}}, B.Unl{True{}, False{}, False{}}, B.Unl{False{}, True{}, False{}}, B.Unl{False{}, False{}, True{}}, B.Unl{True{}, True{}, True{}}], [B.Shut{}], [B.Shut{}], [B.Shut{}], [B.Shut{}, B.In{B.Coal{}}, B.In{B.Sand{}}, B.Way{}]},
    B.Mask{[B.Link{1n, Game.West{}}], [B.Shut{}], [B.Shut{}, B.Way{}], [B.Shut{}], [B.Shut{}]}]

def ends0() -> +List<+List<B.Mask>>:
  [at1(), at5()]

def ends1() -> +List<+List<B.Mask>>:
  [box0(), box1(), box2(), box3(), box4(), box5(), box6(), box7(), box8(), box9(), box10(), box11(), box12(), box13(), box14(), box15(), box16(), box17(), box18(), box19(), box20(), box21(), box22(), box23(), box24(), box25(), box26(), box27(), box28(), box29(), box30(), box31(), box32(), box33(), box34(), box35(), box36(), box37(), box38(), box39(), box40(), box41(), box42(), box43(), box44(), box45(), box46(), box47(), at2(), at4()]

def ends2() -> +List<+List<B.Mask>>:
  [box48(), box49(), box50(), box51(), box52(), box53(), box54(), box55(), box56(), box57(), box58(), box59(), box60(), box61(), box62(), box63(), box64(), box65(), box66(), box67(), box68(), box69(), box70(), box71(), box72(), box73(), box74(), box75(), box76(), box77(), box78(), box79(), box80(), box81(), box82(), box83(), box84(), box85(), box86(), box87(), box88(), box89(), box90(), box91(), box92(), box93(), box94(), box95(), box96(), box97(), box98(), box99(), box100(), box101(), box102(), box103(), box104(), box105(), box106(), box107(), at3()]

def ends3() -> +List<+List<B.Mask>>:
  [box108(), box109(), box110(), box111(), box112(), box113(), box114(), box115(), box116(), box117(), box118(), box119(), box120(), box121(), box122(), box123(), box124(), box125(), box126(), box127(), box128(), box129(), box130(), box131(), box132(), box133(), box134(), box135(), box136(), box137(), box138(), box139(), box140(), box141(), box142(), box143(), box144(), box145(), box146(), box147(), box148(), box149(), box150(), box151(), box152(), box153(), box154(), box155(), box156(), box157(), box158(), box159(), box160(), box161(), box162(), box163(), box164(), box165(), box166(), box167()]

def ends4() -> +List<+List<B.Mask>>:
  [box168(), box169(), box170(), box171(), box172(), box173(), box174(), box175(), box176(), box177(), box178(), box179(), box180(), box181(), box182(), box183(), box184(), box185(), box186(), box187(), box188(), box189(), box190(), box191(), box192(), box193(), box194(), box195(), box196(), box197(), box198(), box199(), box200(), box201(), box202(), box203(), box204(), box205(), box206(), box207(), box208(), box209(), box210(), box211(), box212(), box213(), box214(), box215()]

def ends5() -> +List<+List<B.Mask>>:
  [box216(), box217(), box218(), box219(), box220(), box221(), box222(), box223(), box224(), box225(), box226(), box227(), box228(), box229(), box230(), box231(), box232(), box233(), box234(), box235(), box236(), box237(), box238(), box239(), box240(), box241(), box242(), box243(), box244(), box245(), box246(), box247(), box248(), box249(), box250(), box251(), box252(), box253(), box254(), box255(), box256(), box257(), box258(), box259(), box260(), box261(), box262(), box263(), box264(), box265(), box266(), box267(), box268(), box269(), box270(), box271(), box272(), box273(), box274(), box275(), at6()]

def ends6() -> +List<+List<B.Mask>>:
  [box276(), box277(), box278(), box279(), box280(), box281(), box282(), box283(), box284(), box285(), box286(), box287(), box288(), box289(), box290(), box291(), box292(), box293(), box294(), box295(), box296(), box297(), box298(), box299(), box300(), box301(), box302(), box303(), box304(), box305(), box306(), box307(), box308(), box309(), box310(), box311(), box312(), box313(), box314(), box315(), box316(), box317(), box318(), box319(), box320(), box321(), box322(), box323(), box324(), box325(), box326(), box327(), box328(), box329(), box330(), box331(), box332(), box333(), box334(), box335()]
