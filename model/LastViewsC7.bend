import Base
import ./Game.bend as Game
import ./LastBoard.bend as B
import ./LastCheck.bend as C
import ./LastSort.bend as S
import ./LastTreesC.bend as D
import ./Machine.bend as M
import ./LastViewsC.bend as T

# Drawing C: chunks 75 to 75 of its tree.
# Printed by explore/rest/sort (emit.py); the kernel checks it.

def t75() -> S.Tree:
  S.Sole{2n, Game.South{}, B.Sand{}, S.Starve{B.Sand{}, 0n}, S.Cut{3n, B.Dead{}, S.Starve{B.Sand{}, 0n}, S.Cut{3n, B.Crosses{}, S.Starve{B.Sand{}, 0n}, S.Cut{3n, B.Unls{}, S.Starve{B.Sand{}, 0n}, S.Cut{0n, B.Dead{}, S.Starve{B.Coal{}, 0n}, S.Cut{0n, B.Hubs{}, S.Starve{B.Coal{}, 0n}, S.Cut{0n, B.Crosses{}, S.Starve{B.Coal{}, 0n}, S.Cut{0n, B.Unls{}, S.Starve{B.Coal{}, 0n}, S.Cut{1n, B.Dead{}, S.Starve{B.Sil{}, 0n}, S.Cut{1n, B.Crosses{}, S.Starve{B.Sil{}, 0n}, S.Cut{1n, B.Ends{}, S.Starve{B.Sil{}, 0n}, S.Cut{1n, B.Packs{}, S.Starve{B.Sil{}, 0n}, S.Cut{1n, B.Points{Game.East{}}, S.Starve{B.Sil{}, 0n}, S.Cut{1n, B.Points{Game.West{}}, S.Starve{B.Sil{}, 0n}, S.Cut{1n, B.Points{Game.South{}}, S.Starve{B.Sil{}, 0n}, S.Cut{1n, B.Passes{B.Sil{}}, S.Starve{B.Sil{}, 0n}, S.Cut{1n, B.Aims{Game.North{}}, S.Starve{B.Sil{}, 0n}, S.Cut{1n, B.Aims{Game.West{}}, S.Starve{B.Sil{}, 0n}, S.Cut{1n, B.To{1n}, S.Starve{B.Sil{}, 0n}, S.Cut{3n, B.Packs{}, S.Starve{B.Sand{}, 0n}, S.Cut{3n, B.Loads{}, S.Lone{3n}, S.Cut{3n, B.Points{Game.North{}}, S.Starve{B.Sand{}, 0n}, S.Cut{3n, B.Points{Game.South{}}, S.Starve{B.Sand{}, 0n}, S.Cut{3n, B.Passes{B.Sand{}}, S.Starve{B.Sand{}, 0n}, S.Cut{3n, B.Aims{Game.North{}}, S.Starve{B.Sand{}, 0n}, S.Cut{3n, B.Aims{Game.South{}}, S.Starve{B.Sand{}, 0n}, S.Cut{3n, B.To{3n}, S.Starve{B.Sand{}, 0n}, S.Gap{3n, Game.North{}, B.Shuts{}, S.Starve{B.Sand{}, 0n}, S.Sole{3n, Game.North{}, B.Sand{}, S.Cut{4n, B.Hubs{}, S.Starve{B.Coal{}, 0n}, S.Cut{4n, B.Crosses{}, S.Starve{B.Coal{}, 0n}, S.Cut{4n, B.Overs{}, S.Starve{B.Coal{}, 0n}, S.Cut{4n, B.Gates{}, S.Starve{B.Coal{}, 0n}, S.Cut{4n, B.Unls{}, S.Starve{B.Coal{}, 0n}, S.Cut{3n, B.Points{Game.East{}}, S.Starve{B.Sand{}, 0n}, S.Cut{4n, B.Ends{}, S.Starve{B.Coal{}, 0n}, S.Cut{4n, B.Links{}, S.Cut{4n, B.To{0n}, S.Cut{1n, B.Belts{}, S.Starve{B.Coal{}, 1n}, S.Cut{1n, B.Passes{B.Coal{}}, S.Starve{B.Coal{}, 1n}, S.Cut{1n, B.Aims{Game.South{}}, S.Starve{B.Coal{}, 1n}, S.Cut{1n, B.To{5n}, S.Starve{B.Coal{}, 1n}, S.Cut{3n, B.Hubs{}, S.Starve{B.Sand{}, 3n}, S.Cut{3n, B.Overs{}, S.Starve{B.Sand{}, 3n}, S.Cut{3n, B.Gates{}, S.Starve{B.Sand{}, 3n}, S.Cut{3n, B.Ends{}, S.Starve{B.Sand{}, 3n}, S.Cut{3n, B.Links{}, S.Cut{1n, B.Links{}, S.Starve{B.Coal{}, 1n}, S.Cut{1n, B.Passes{B.Sand{}}, S.Starve{B.Sand{}, 1n}, S.Gap{1n, Game.North{}, B.Shuts{}, S.Starve{B.Sil{}, 0n}, S.Cut{1n, B.Frees{}, S.Tap{1n}, S.Cut{1n, B.Lets{B.Coal{}}, S.Starve{B.Sil{}, 0n}, S.Cut{1n, B.Unls{}, S.Starve{B.Coal{}, 1n}, S.Cut{3n, B.Aims{Game.East{}}, S.Cut{5n, B.Hubs{}, S.Starve{B.Sand{}, 0n}, S.Cut{5n, B.Crosses{}, S.Starve{B.Sand{}, 0n}, S.Cut{5n, B.Overs{}, S.Starve{B.Sand{}, 0n}, S.Cut{5n, B.Gates{}, S.Starve{B.Sand{}, 0n}, S.Cut{5n, B.Ends{}, S.Starve{B.Coal{}, 2n}, S.Starve{B.Sand{}, 0n}}}}}}, S.Starve{B.Sand{}, 0n}}}}}}}}, S.Starve{B.Sand{}, 2n}}}}}}}}}}, S.Starve{B.Coal{}, 0n}}, S.Starve{B.Coal{}, 0n}}}}}}}}}, S.Starve{B.Sand{}, 0n}}}}}}}}}}}}}}}}}}}}}}}}}}}}}}

def ok75() -> M.Yes(S.check(t75(), D.foot(), D.lamps(), T.at75(), T.ends75())):
  {==}
