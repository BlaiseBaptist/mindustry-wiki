import Base
import ./Arith.bend as A
import ./Game.bend as Game
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./SharedSize.bend as S
import ./SizesFlood.bend as Fl
import ./SizesKind.bend as K

# What SizesKind.none says is true of every full choice: with all roles chosen as in ts, some smelter gets no coal, no sand, or
# can't be rid of its silicon, if coal and sand have one inlet each. Written by explore/sizes/gen_scan.py.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- A role that isn't chosen stands for all of them ----

def same_role(a: K.Role, b: K.Role) -> Bool:
  match a b:
    case K.Open{} K.Open{}:
      True{}
    case K.Idle{} K.Idle{}:
      True{}
    case K.Oven{} K.Oven{}:
      True{}
    case K.Lift{} K.Lift{}:
      True{}
    case K.End{} K.End{}:
      True{}
    case K.Link{d} K.Link{e}:
      P.same_rot(d, e)
    case K.Any{} K.Any{}:
      True{}
    case _ _:
      False{}

def fit(a: K.Role, b: K.Role) -> Bool:
  match a:
    case K.Open{}:
      True{}
    case o:
      same_role(o, b)

def rot_is(a: Game.Rot, b: Game.Rot, h: Yes(P.same_rot(a, b))) -> {a == b : Game.Rot}:
  match a b:
    case Game.East{} Game.East{}:
      {==}
    case Game.East{} Game.North{}:
      Empty.absurd({Game.East{} == Game.North{} : Game.Rot}, A.false_true(h))
    case Game.East{} Game.West{}:
      Empty.absurd({Game.East{} == Game.West{} : Game.Rot}, A.false_true(h))
    case Game.East{} Game.South{}:
      Empty.absurd({Game.East{} == Game.South{} : Game.Rot}, A.false_true(h))
    case Game.North{} Game.East{}:
      Empty.absurd({Game.North{} == Game.East{} : Game.Rot}, A.false_true(h))
    case Game.North{} Game.North{}:
      {==}
    case Game.North{} Game.West{}:
      Empty.absurd({Game.North{} == Game.West{} : Game.Rot}, A.false_true(h))
    case Game.North{} Game.South{}:
      Empty.absurd({Game.North{} == Game.South{} : Game.Rot}, A.false_true(h))
    case Game.West{} Game.East{}:
      Empty.absurd({Game.West{} == Game.East{} : Game.Rot}, A.false_true(h))
    case Game.West{} Game.North{}:
      Empty.absurd({Game.West{} == Game.North{} : Game.Rot}, A.false_true(h))
    case Game.West{} Game.West{}:
      {==}
    case Game.West{} Game.South{}:
      Empty.absurd({Game.West{} == Game.South{} : Game.Rot}, A.false_true(h))
    case Game.South{} Game.East{}:
      Empty.absurd({Game.South{} == Game.East{} : Game.Rot}, A.false_true(h))
    case Game.South{} Game.North{}:
      Empty.absurd({Game.South{} == Game.North{} : Game.Rot}, A.false_true(h))
    case Game.South{} Game.West{}:
      Empty.absurd({Game.South{} == Game.West{} : Game.Rot}, A.false_true(h))
    case Game.South{} Game.South{}:
      {==}

def role_is(a: K.Role, b: K.Role, h: Yes(same_role(a, b))) -> {a == b : K.Role}:
  match a b:
    case K.Open{} K.Open{}:
      {==}
    case K.Open{} K.Idle{}:
      Empty.absurd({K.Open{} == K.Idle{} : K.Role}, A.false_true(h))
    case K.Open{} K.Oven{}:
      Empty.absurd({K.Open{} == K.Oven{} : K.Role}, A.false_true(h))
    case K.Open{} K.Lift{}:
      Empty.absurd({K.Open{} == K.Lift{} : K.Role}, A.false_true(h))
    case K.Open{} K.End{}:
      Empty.absurd({K.Open{} == K.End{} : K.Role}, A.false_true(h))
    case K.Open{} K.Link{e}:
      Empty.absurd({K.Open{} == K.Link{e} : K.Role}, A.false_true(h))
    case K.Open{} K.Any{}:
      Empty.absurd({K.Open{} == K.Any{} : K.Role}, A.false_true(h))
    case K.Idle{} K.Open{}:
      Empty.absurd({K.Idle{} == K.Open{} : K.Role}, A.false_true(h))
    case K.Idle{} K.Idle{}:
      {==}
    case K.Idle{} K.Oven{}:
      Empty.absurd({K.Idle{} == K.Oven{} : K.Role}, A.false_true(h))
    case K.Idle{} K.Lift{}:
      Empty.absurd({K.Idle{} == K.Lift{} : K.Role}, A.false_true(h))
    case K.Idle{} K.End{}:
      Empty.absurd({K.Idle{} == K.End{} : K.Role}, A.false_true(h))
    case K.Idle{} K.Link{e}:
      Empty.absurd({K.Idle{} == K.Link{e} : K.Role}, A.false_true(h))
    case K.Idle{} K.Any{}:
      Empty.absurd({K.Idle{} == K.Any{} : K.Role}, A.false_true(h))
    case K.Oven{} K.Open{}:
      Empty.absurd({K.Oven{} == K.Open{} : K.Role}, A.false_true(h))
    case K.Oven{} K.Idle{}:
      Empty.absurd({K.Oven{} == K.Idle{} : K.Role}, A.false_true(h))
    case K.Oven{} K.Oven{}:
      {==}
    case K.Oven{} K.Lift{}:
      Empty.absurd({K.Oven{} == K.Lift{} : K.Role}, A.false_true(h))
    case K.Oven{} K.End{}:
      Empty.absurd({K.Oven{} == K.End{} : K.Role}, A.false_true(h))
    case K.Oven{} K.Link{e}:
      Empty.absurd({K.Oven{} == K.Link{e} : K.Role}, A.false_true(h))
    case K.Oven{} K.Any{}:
      Empty.absurd({K.Oven{} == K.Any{} : K.Role}, A.false_true(h))
    case K.Lift{} K.Open{}:
      Empty.absurd({K.Lift{} == K.Open{} : K.Role}, A.false_true(h))
    case K.Lift{} K.Idle{}:
      Empty.absurd({K.Lift{} == K.Idle{} : K.Role}, A.false_true(h))
    case K.Lift{} K.Oven{}:
      Empty.absurd({K.Lift{} == K.Oven{} : K.Role}, A.false_true(h))
    case K.Lift{} K.Lift{}:
      {==}
    case K.Lift{} K.End{}:
      Empty.absurd({K.Lift{} == K.End{} : K.Role}, A.false_true(h))
    case K.Lift{} K.Link{e}:
      Empty.absurd({K.Lift{} == K.Link{e} : K.Role}, A.false_true(h))
    case K.Lift{} K.Any{}:
      Empty.absurd({K.Lift{} == K.Any{} : K.Role}, A.false_true(h))
    case K.End{} K.Open{}:
      Empty.absurd({K.End{} == K.Open{} : K.Role}, A.false_true(h))
    case K.End{} K.Idle{}:
      Empty.absurd({K.End{} == K.Idle{} : K.Role}, A.false_true(h))
    case K.End{} K.Oven{}:
      Empty.absurd({K.End{} == K.Oven{} : K.Role}, A.false_true(h))
    case K.End{} K.Lift{}:
      Empty.absurd({K.End{} == K.Lift{} : K.Role}, A.false_true(h))
    case K.End{} K.End{}:
      {==}
    case K.End{} K.Link{e}:
      Empty.absurd({K.End{} == K.Link{e} : K.Role}, A.false_true(h))
    case K.End{} K.Any{}:
      Empty.absurd({K.End{} == K.Any{} : K.Role}, A.false_true(h))
    case K.Link{d} K.Open{}:
      Empty.absurd({K.Link{d} == K.Open{} : K.Role}, A.false_true(h))
    case K.Link{d} K.Idle{}:
      Empty.absurd({K.Link{d} == K.Idle{} : K.Role}, A.false_true(h))
    case K.Link{d} K.Oven{}:
      Empty.absurd({K.Link{d} == K.Oven{} : K.Role}, A.false_true(h))
    case K.Link{d} K.Lift{}:
      Empty.absurd({K.Link{d} == K.Lift{} : K.Role}, A.false_true(h))
    case K.Link{d} K.End{}:
      Empty.absurd({K.Link{d} == K.End{} : K.Role}, A.false_true(h))
    case K.Link{d} K.Link{e}:
      Equal.cong(Game.Rot, K.Role, z => K.Link{z}, d, e, rot_is(d, e, h))
    case K.Link{d} K.Any{}:
      Empty.absurd({K.Link{d} == K.Any{} : K.Role}, A.false_true(h))
    case K.Any{} K.Open{}:
      Empty.absurd({K.Any{} == K.Open{} : K.Role}, A.false_true(h))
    case K.Any{} K.Idle{}:
      Empty.absurd({K.Any{} == K.Idle{} : K.Role}, A.false_true(h))
    case K.Any{} K.Oven{}:
      Empty.absurd({K.Any{} == K.Oven{} : K.Role}, A.false_true(h))
    case K.Any{} K.Lift{}:
      Empty.absurd({K.Any{} == K.Lift{} : K.Role}, A.false_true(h))
    case K.Any{} K.End{}:
      Empty.absurd({K.Any{} == K.End{} : K.Role}, A.false_true(h))
    case K.Any{} K.Link{e}:
      Empty.absurd({K.Any{} == K.Link{e} : K.Role}, A.false_true(h))
    case K.Any{} K.Any{}:
      {==}

# What an open cell may do is all that the others may.
def open_from(raw: Bool, a: K.Role, d: Game.Rot, b: K.Role, h: Yes(K.beside(raw, a, d, b))) -> Yes(K.beside(raw, K.Open{}, d, b)):
  match raw a b:
    case True{} K.Open{} K.Open{}:
      {==}
    case True{} K.Open{} K.Idle{}:
      Empty.absurd(Yes(K.beside(True{}, K.Open{}, d, K.Idle{})), A.false_true(h))
    case True{} K.Open{} K.Oven{}:
      {==}
    case True{} K.Open{} K.Lift{}:
      {==}
    case True{} K.Open{} K.End{}:
      {==}
    case True{} K.Open{} K.Link{e}:
      {==}
    case True{} K.Open{} K.Any{}:
      {==}
    case True{} K.Idle{} K.Open{}:
      Empty.absurd(Yes(K.beside(True{}, K.Open{}, d, K.Open{})), A.false_true(h))
    case True{} K.Idle{} K.Idle{}:
      Empty.absurd(Yes(K.beside(True{}, K.Open{}, d, K.Idle{})), A.false_true(h))
    case True{} K.Idle{} K.Oven{}:
      Empty.absurd(Yes(K.beside(True{}, K.Open{}, d, K.Oven{})), A.false_true(h))
    case True{} K.Idle{} K.Lift{}:
      Empty.absurd(Yes(K.beside(True{}, K.Open{}, d, K.Lift{})), A.false_true(h))
    case True{} K.Idle{} K.End{}:
      Empty.absurd(Yes(K.beside(True{}, K.Open{}, d, K.End{})), A.false_true(h))
    case True{} K.Idle{} K.Link{e}:
      Empty.absurd(Yes(K.beside(True{}, K.Open{}, d, K.Link{e})), A.false_true(h))
    case True{} K.Idle{} K.Any{}:
      Empty.absurd(Yes(K.beside(True{}, K.Open{}, d, K.Any{})), A.false_true(h))
    case True{} K.Oven{} K.Open{}:
      {==}
    case True{} K.Oven{} K.Idle{}:
      Empty.absurd(Yes(K.beside(True{}, K.Open{}, d, K.Idle{})), A.false_true(h))
    case True{} K.Oven{} K.Oven{}:
      Empty.absurd(Yes(K.beside(True{}, K.Open{}, d, K.Oven{})), A.false_true(h))
    case True{} K.Oven{} K.Lift{}:
      {==}
    case True{} K.Oven{} K.End{}:
      Empty.absurd(Yes(K.beside(True{}, K.Open{}, d, K.End{})), A.false_true(h))
    case True{} K.Oven{} K.Link{e}:
      Empty.absurd(Yes(K.beside(True{}, K.Open{}, d, K.Link{e})), A.false_true(h))
    case True{} K.Oven{} K.Any{}:
      Empty.absurd(Yes(K.beside(True{}, K.Open{}, d, K.Any{})), A.false_true(h))
    case True{} K.Lift{} K.Open{}:
      {==}
    case True{} K.Lift{} K.Idle{}:
      Empty.absurd(Yes(K.beside(True{}, K.Open{}, d, K.Idle{})), A.false_true(h))
    case True{} K.Lift{} K.Oven{}:
      {==}
    case True{} K.Lift{} K.Lift{}:
      Empty.absurd(Yes(K.beside(True{}, K.Open{}, d, K.Lift{})), A.false_true(h))
    case True{} K.Lift{} K.End{}:
      Empty.absurd(Yes(K.beside(True{}, K.Open{}, d, K.End{})), A.false_true(h))
    case True{} K.Lift{} K.Link{e}:
      {==}
    case True{} K.Lift{} K.Any{}:
      {==}
    case True{} K.End{} K.Open{}:
      {==}
    case True{} K.End{} K.Idle{}:
      Empty.absurd(Yes(K.beside(True{}, K.Open{}, d, K.Idle{})), A.false_true(h))
    case True{} K.End{} K.Oven{}:
      {==}
    case True{} K.End{} K.Lift{}:
      Empty.absurd(Yes(K.beside(True{}, K.Open{}, d, K.Lift{})), A.false_true(h))
    case True{} K.End{} K.End{}:
      Empty.absurd(Yes(K.beside(True{}, K.Open{}, d, K.End{})), A.false_true(h))
    case True{} K.End{} K.Link{e}:
      {==}
    case True{} K.End{} K.Any{}:
      {==}
    case True{} K.Link{c} K.Open{}:
      Empty.absurd(Yes(K.beside(True{}, K.Open{}, d, K.Open{})), A.false_true(h))
    case True{} K.Link{c} K.Idle{}:
      Empty.absurd(Yes(K.beside(True{}, K.Open{}, d, K.Idle{})), A.false_true(h))
    case True{} K.Link{c} K.Oven{}:
      Empty.absurd(Yes(K.beside(True{}, K.Open{}, d, K.Oven{})), A.false_true(h))
    case True{} K.Link{c} K.Lift{}:
      Empty.absurd(Yes(K.beside(True{}, K.Open{}, d, K.Lift{})), A.false_true(h))
    case True{} K.Link{c} K.End{}:
      Empty.absurd(Yes(K.beside(True{}, K.Open{}, d, K.End{})), A.false_true(h))
    case True{} K.Link{c} K.Link{e}:
      Empty.absurd(Yes(K.beside(True{}, K.Open{}, d, K.Link{e})), A.false_true(h))
    case True{} K.Link{c} K.Any{}:
      Empty.absurd(Yes(K.beside(True{}, K.Open{}, d, K.Any{})), A.false_true(h))
    case True{} K.Any{} K.Open{}:
      {==}
    case True{} K.Any{} K.Idle{}:
      Empty.absurd(Yes(K.beside(True{}, K.Open{}, d, K.Idle{})), A.false_true(h))
    case True{} K.Any{} K.Oven{}:
      {==}
    case True{} K.Any{} K.Lift{}:
      {==}
    case True{} K.Any{} K.End{}:
      {==}
    case True{} K.Any{} K.Link{e}:
      {==}
    case True{} K.Any{} K.Any{}:
      {==}
    case False{} K.Open{} K.Open{}:
      {==}
    case False{} K.Open{} K.Idle{}:
      Empty.absurd(Yes(K.beside(False{}, K.Open{}, d, K.Idle{})), A.false_true(h))
    case False{} K.Open{} K.Oven{}:
      Empty.absurd(Yes(K.beside(False{}, K.Open{}, d, K.Oven{})), A.false_true(h))
    case False{} K.Open{} K.Lift{}:
      {==}
    case False{} K.Open{} K.End{}:
      {==}
    case False{} K.Open{} K.Link{e}:
      {==}
    case False{} K.Open{} K.Any{}:
      {==}
    case False{} K.Idle{} K.Open{}:
      Empty.absurd(Yes(K.beside(False{}, K.Open{}, d, K.Open{})), A.false_true(h))
    case False{} K.Idle{} K.Idle{}:
      Empty.absurd(Yes(K.beside(False{}, K.Open{}, d, K.Idle{})), A.false_true(h))
    case False{} K.Idle{} K.Oven{}:
      Empty.absurd(Yes(K.beside(False{}, K.Open{}, d, K.Oven{})), A.false_true(h))
    case False{} K.Idle{} K.Lift{}:
      Empty.absurd(Yes(K.beside(False{}, K.Open{}, d, K.Lift{})), A.false_true(h))
    case False{} K.Idle{} K.End{}:
      Empty.absurd(Yes(K.beside(False{}, K.Open{}, d, K.End{})), A.false_true(h))
    case False{} K.Idle{} K.Link{e}:
      Empty.absurd(Yes(K.beside(False{}, K.Open{}, d, K.Link{e})), A.false_true(h))
    case False{} K.Idle{} K.Any{}:
      Empty.absurd(Yes(K.beside(False{}, K.Open{}, d, K.Any{})), A.false_true(h))
    case False{} K.Oven{} K.Open{}:
      {==}
    case False{} K.Oven{} K.Idle{}:
      Empty.absurd(Yes(K.beside(False{}, K.Open{}, d, K.Idle{})), A.false_true(h))
    case False{} K.Oven{} K.Oven{}:
      Empty.absurd(Yes(K.beside(False{}, K.Open{}, d, K.Oven{})), A.false_true(h))
    case False{} K.Oven{} K.Lift{}:
      {==}
    case False{} K.Oven{} K.End{}:
      Empty.absurd(Yes(K.beside(False{}, K.Open{}, d, K.End{})), A.false_true(h))
    case False{} K.Oven{} K.Link{e}:
      {==}
    case False{} K.Oven{} K.Any{}:
      {==}
    case False{} K.Lift{} K.Open{}:
      {==}
    case False{} K.Lift{} K.Idle{}:
      Empty.absurd(Yes(K.beside(False{}, K.Open{}, d, K.Idle{})), A.false_true(h))
    case False{} K.Lift{} K.Oven{}:
      Empty.absurd(Yes(K.beside(False{}, K.Open{}, d, K.Oven{})), A.false_true(h))
    case False{} K.Lift{} K.Lift{}:
      Empty.absurd(Yes(K.beside(False{}, K.Open{}, d, K.Lift{})), A.false_true(h))
    case False{} K.Lift{} K.End{}:
      Empty.absurd(Yes(K.beside(False{}, K.Open{}, d, K.End{})), A.false_true(h))
    case False{} K.Lift{} K.Link{e}:
      {==}
    case False{} K.Lift{} K.Any{}:
      {==}
    case False{} K.End{} K.Open{}:
      {==}
    case False{} K.End{} K.Idle{}:
      Empty.absurd(Yes(K.beside(False{}, K.Open{}, d, K.Idle{})), A.false_true(h))
    case False{} K.End{} K.Oven{}:
      Empty.absurd(Yes(K.beside(False{}, K.Open{}, d, K.Oven{})), A.false_true(h))
    case False{} K.End{} K.Lift{}:
      Empty.absurd(Yes(K.beside(False{}, K.Open{}, d, K.Lift{})), A.false_true(h))
    case False{} K.End{} K.End{}:
      Empty.absurd(Yes(K.beside(False{}, K.Open{}, d, K.End{})), A.false_true(h))
    case False{} K.End{} K.Link{e}:
      {==}
    case False{} K.End{} K.Any{}:
      {==}
    case False{} K.Link{c} K.Open{}:
      Empty.absurd(Yes(K.beside(False{}, K.Open{}, d, K.Open{})), A.false_true(h))
    case False{} K.Link{c} K.Idle{}:
      Empty.absurd(Yes(K.beside(False{}, K.Open{}, d, K.Idle{})), A.false_true(h))
    case False{} K.Link{c} K.Oven{}:
      Empty.absurd(Yes(K.beside(False{}, K.Open{}, d, K.Oven{})), A.false_true(h))
    case False{} K.Link{c} K.Lift{}:
      Empty.absurd(Yes(K.beside(False{}, K.Open{}, d, K.Lift{})), A.false_true(h))
    case False{} K.Link{c} K.End{}:
      Empty.absurd(Yes(K.beside(False{}, K.Open{}, d, K.End{})), A.false_true(h))
    case False{} K.Link{c} K.Link{e}:
      Empty.absurd(Yes(K.beside(False{}, K.Open{}, d, K.Link{e})), A.false_true(h))
    case False{} K.Link{c} K.Any{}:
      Empty.absurd(Yes(K.beside(False{}, K.Open{}, d, K.Any{})), A.false_true(h))
    case False{} K.Any{} K.Open{}:
      {==}
    case False{} K.Any{} K.Idle{}:
      Empty.absurd(Yes(K.beside(False{}, K.Open{}, d, K.Idle{})), A.false_true(h))
    case False{} K.Any{} K.Oven{}:
      Empty.absurd(Yes(K.beside(False{}, K.Open{}, d, K.Oven{})), A.false_true(h))
    case False{} K.Any{} K.Lift{}:
      {==}
    case False{} K.Any{} K.End{}:
      {==}
    case False{} K.Any{} K.Link{e}:
      {==}
    case False{} K.Any{} K.Any{}:
      {==}

def open_into(raw: Bool, a: K.Role, d: Game.Rot, b: K.Role, h: Yes(K.beside(raw, a, d, b))) -> Yes(K.beside(raw, a, d, K.Open{})):
  match raw a b:
    case True{} K.Open{} K.Open{}:
      {==}
    case True{} K.Open{} K.Idle{}:
      Empty.absurd(Yes(K.beside(True{}, K.Open{}, d, K.Open{})), A.false_true(h))
    case True{} K.Open{} K.Oven{}:
      {==}
    case True{} K.Open{} K.Lift{}:
      {==}
    case True{} K.Open{} K.End{}:
      {==}
    case True{} K.Open{} K.Link{e}:
      {==}
    case True{} K.Open{} K.Any{}:
      {==}
    case True{} K.Idle{} K.Open{}:
      Empty.absurd(Yes(K.beside(True{}, K.Idle{}, d, K.Open{})), A.false_true(h))
    case True{} K.Idle{} K.Idle{}:
      Empty.absurd(Yes(K.beside(True{}, K.Idle{}, d, K.Open{})), A.false_true(h))
    case True{} K.Idle{} K.Oven{}:
      Empty.absurd(Yes(K.beside(True{}, K.Idle{}, d, K.Open{})), A.false_true(h))
    case True{} K.Idle{} K.Lift{}:
      Empty.absurd(Yes(K.beside(True{}, K.Idle{}, d, K.Open{})), A.false_true(h))
    case True{} K.Idle{} K.End{}:
      Empty.absurd(Yes(K.beside(True{}, K.Idle{}, d, K.Open{})), A.false_true(h))
    case True{} K.Idle{} K.Link{e}:
      Empty.absurd(Yes(K.beside(True{}, K.Idle{}, d, K.Open{})), A.false_true(h))
    case True{} K.Idle{} K.Any{}:
      Empty.absurd(Yes(K.beside(True{}, K.Idle{}, d, K.Open{})), A.false_true(h))
    case True{} K.Oven{} K.Open{}:
      {==}
    case True{} K.Oven{} K.Idle{}:
      Empty.absurd(Yes(K.beside(True{}, K.Oven{}, d, K.Open{})), A.false_true(h))
    case True{} K.Oven{} K.Oven{}:
      Empty.absurd(Yes(K.beside(True{}, K.Oven{}, d, K.Open{})), A.false_true(h))
    case True{} K.Oven{} K.Lift{}:
      {==}
    case True{} K.Oven{} K.End{}:
      Empty.absurd(Yes(K.beside(True{}, K.Oven{}, d, K.Open{})), A.false_true(h))
    case True{} K.Oven{} K.Link{e}:
      Empty.absurd(Yes(K.beside(True{}, K.Oven{}, d, K.Open{})), A.false_true(h))
    case True{} K.Oven{} K.Any{}:
      Empty.absurd(Yes(K.beside(True{}, K.Oven{}, d, K.Open{})), A.false_true(h))
    case True{} K.Lift{} K.Open{}:
      {==}
    case True{} K.Lift{} K.Idle{}:
      Empty.absurd(Yes(K.beside(True{}, K.Lift{}, d, K.Open{})), A.false_true(h))
    case True{} K.Lift{} K.Oven{}:
      {==}
    case True{} K.Lift{} K.Lift{}:
      Empty.absurd(Yes(K.beside(True{}, K.Lift{}, d, K.Open{})), A.false_true(h))
    case True{} K.Lift{} K.End{}:
      Empty.absurd(Yes(K.beside(True{}, K.Lift{}, d, K.Open{})), A.false_true(h))
    case True{} K.Lift{} K.Link{e}:
      {==}
    case True{} K.Lift{} K.Any{}:
      {==}
    case True{} K.End{} K.Open{}:
      {==}
    case True{} K.End{} K.Idle{}:
      Empty.absurd(Yes(K.beside(True{}, K.End{}, d, K.Open{})), A.false_true(h))
    case True{} K.End{} K.Oven{}:
      {==}
    case True{} K.End{} K.Lift{}:
      Empty.absurd(Yes(K.beside(True{}, K.End{}, d, K.Open{})), A.false_true(h))
    case True{} K.End{} K.End{}:
      Empty.absurd(Yes(K.beside(True{}, K.End{}, d, K.Open{})), A.false_true(h))
    case True{} K.End{} K.Link{e}:
      {==}
    case True{} K.End{} K.Any{}:
      {==}
    case True{} K.Link{c} K.Open{}:
      Empty.absurd(Yes(K.beside(True{}, K.Link{c}, d, K.Open{})), A.false_true(h))
    case True{} K.Link{c} K.Idle{}:
      Empty.absurd(Yes(K.beside(True{}, K.Link{c}, d, K.Open{})), A.false_true(h))
    case True{} K.Link{c} K.Oven{}:
      Empty.absurd(Yes(K.beside(True{}, K.Link{c}, d, K.Open{})), A.false_true(h))
    case True{} K.Link{c} K.Lift{}:
      Empty.absurd(Yes(K.beside(True{}, K.Link{c}, d, K.Open{})), A.false_true(h))
    case True{} K.Link{c} K.End{}:
      Empty.absurd(Yes(K.beside(True{}, K.Link{c}, d, K.Open{})), A.false_true(h))
    case True{} K.Link{c} K.Link{e}:
      Empty.absurd(Yes(K.beside(True{}, K.Link{c}, d, K.Open{})), A.false_true(h))
    case True{} K.Link{c} K.Any{}:
      Empty.absurd(Yes(K.beside(True{}, K.Link{c}, d, K.Open{})), A.false_true(h))
    case True{} K.Any{} K.Open{}:
      {==}
    case True{} K.Any{} K.Idle{}:
      Empty.absurd(Yes(K.beside(True{}, K.Any{}, d, K.Open{})), A.false_true(h))
    case True{} K.Any{} K.Oven{}:
      {==}
    case True{} K.Any{} K.Lift{}:
      {==}
    case True{} K.Any{} K.End{}:
      {==}
    case True{} K.Any{} K.Link{e}:
      {==}
    case True{} K.Any{} K.Any{}:
      {==}
    case False{} K.Open{} K.Open{}:
      {==}
    case False{} K.Open{} K.Idle{}:
      Empty.absurd(Yes(K.beside(False{}, K.Open{}, d, K.Open{})), A.false_true(h))
    case False{} K.Open{} K.Oven{}:
      Empty.absurd(Yes(K.beside(False{}, K.Open{}, d, K.Open{})), A.false_true(h))
    case False{} K.Open{} K.Lift{}:
      {==}
    case False{} K.Open{} K.End{}:
      {==}
    case False{} K.Open{} K.Link{e}:
      {==}
    case False{} K.Open{} K.Any{}:
      {==}
    case False{} K.Idle{} K.Open{}:
      Empty.absurd(Yes(K.beside(False{}, K.Idle{}, d, K.Open{})), A.false_true(h))
    case False{} K.Idle{} K.Idle{}:
      Empty.absurd(Yes(K.beside(False{}, K.Idle{}, d, K.Open{})), A.false_true(h))
    case False{} K.Idle{} K.Oven{}:
      Empty.absurd(Yes(K.beside(False{}, K.Idle{}, d, K.Open{})), A.false_true(h))
    case False{} K.Idle{} K.Lift{}:
      Empty.absurd(Yes(K.beside(False{}, K.Idle{}, d, K.Open{})), A.false_true(h))
    case False{} K.Idle{} K.End{}:
      Empty.absurd(Yes(K.beside(False{}, K.Idle{}, d, K.Open{})), A.false_true(h))
    case False{} K.Idle{} K.Link{e}:
      Empty.absurd(Yes(K.beside(False{}, K.Idle{}, d, K.Open{})), A.false_true(h))
    case False{} K.Idle{} K.Any{}:
      Empty.absurd(Yes(K.beside(False{}, K.Idle{}, d, K.Open{})), A.false_true(h))
    case False{} K.Oven{} K.Open{}:
      {==}
    case False{} K.Oven{} K.Idle{}:
      Empty.absurd(Yes(K.beside(False{}, K.Oven{}, d, K.Open{})), A.false_true(h))
    case False{} K.Oven{} K.Oven{}:
      Empty.absurd(Yes(K.beside(False{}, K.Oven{}, d, K.Open{})), A.false_true(h))
    case False{} K.Oven{} K.Lift{}:
      {==}
    case False{} K.Oven{} K.End{}:
      Empty.absurd(Yes(K.beside(False{}, K.Oven{}, d, K.Open{})), A.false_true(h))
    case False{} K.Oven{} K.Link{e}:
      {==}
    case False{} K.Oven{} K.Any{}:
      {==}
    case False{} K.Lift{} K.Open{}:
      {==}
    case False{} K.Lift{} K.Idle{}:
      Empty.absurd(Yes(K.beside(False{}, K.Lift{}, d, K.Open{})), A.false_true(h))
    case False{} K.Lift{} K.Oven{}:
      Empty.absurd(Yes(K.beside(False{}, K.Lift{}, d, K.Open{})), A.false_true(h))
    case False{} K.Lift{} K.Lift{}:
      Empty.absurd(Yes(K.beside(False{}, K.Lift{}, d, K.Open{})), A.false_true(h))
    case False{} K.Lift{} K.End{}:
      Empty.absurd(Yes(K.beside(False{}, K.Lift{}, d, K.Open{})), A.false_true(h))
    case False{} K.Lift{} K.Link{e}:
      {==}
    case False{} K.Lift{} K.Any{}:
      {==}
    case False{} K.End{} K.Open{}:
      {==}
    case False{} K.End{} K.Idle{}:
      Empty.absurd(Yes(K.beside(False{}, K.End{}, d, K.Open{})), A.false_true(h))
    case False{} K.End{} K.Oven{}:
      Empty.absurd(Yes(K.beside(False{}, K.End{}, d, K.Open{})), A.false_true(h))
    case False{} K.End{} K.Lift{}:
      Empty.absurd(Yes(K.beside(False{}, K.End{}, d, K.Open{})), A.false_true(h))
    case False{} K.End{} K.End{}:
      Empty.absurd(Yes(K.beside(False{}, K.End{}, d, K.Open{})), A.false_true(h))
    case False{} K.End{} K.Link{e}:
      {==}
    case False{} K.End{} K.Any{}:
      {==}
    case False{} K.Link{c} K.Open{}:
      Empty.absurd(Yes(K.beside(False{}, K.Link{c}, d, K.Open{})), A.false_true(h))
    case False{} K.Link{c} K.Idle{}:
      Empty.absurd(Yes(K.beside(False{}, K.Link{c}, d, K.Open{})), A.false_true(h))
    case False{} K.Link{c} K.Oven{}:
      Empty.absurd(Yes(K.beside(False{}, K.Link{c}, d, K.Open{})), A.false_true(h))
    case False{} K.Link{c} K.Lift{}:
      Empty.absurd(Yes(K.beside(False{}, K.Link{c}, d, K.Open{})), A.false_true(h))
    case False{} K.Link{c} K.End{}:
      Empty.absurd(Yes(K.beside(False{}, K.Link{c}, d, K.Open{})), A.false_true(h))
    case False{} K.Link{c} K.Link{e}:
      Empty.absurd(Yes(K.beside(False{}, K.Link{c}, d, K.Open{})), A.false_true(h))
    case False{} K.Link{c} K.Any{}:
      Empty.absurd(Yes(K.beside(False{}, K.Link{c}, d, K.Open{})), A.false_true(h))
    case False{} K.Any{} K.Open{}:
      {==}
    case False{} K.Any{} K.Idle{}:
      Empty.absurd(Yes(K.beside(False{}, K.Any{}, d, K.Open{})), A.false_true(h))
    case False{} K.Any{} K.Oven{}:
      Empty.absurd(Yes(K.beside(False{}, K.Any{}, d, K.Open{})), A.false_true(h))
    case False{} K.Any{} K.Lift{}:
      {==}
    case False{} K.Any{} K.End{}:
      {==}
    case False{} K.Any{} K.Link{e}:
      {==}
    case False{} K.Any{} K.Any{}:
      {==}

def fly_from(a: K.Role, +c: Game.Rot, b: K.Role, h: Yes(K.flies(a, c, b))) -> Yes(K.flies(K.Open{}, c, b)):
  match a b:
    case K.Open{} K.Open{}:
      {==}
    case K.Open{} K.Idle{}:
      h
    case K.Open{} K.Oven{}:
      h
    case K.Open{} K.Lift{}:
      h
    case K.Open{} K.End{}:
      {==}
    case K.Open{} K.Link{e}:
      {==}
    case K.Open{} K.Any{}:
      h
    case K.Idle{} K.Open{}:
      Empty.absurd(Yes(K.flies(K.Open{}, c, K.Open{})), A.false_true(h))
    case K.Idle{} K.Idle{}:
      Empty.absurd(Yes(K.flies(K.Open{}, c, K.Idle{})), A.false_true(h))
    case K.Idle{} K.Oven{}:
      Empty.absurd(Yes(K.flies(K.Open{}, c, K.Oven{})), A.false_true(h))
    case K.Idle{} K.Lift{}:
      Empty.absurd(Yes(K.flies(K.Open{}, c, K.Lift{})), A.false_true(h))
    case K.Idle{} K.End{}:
      Empty.absurd(Yes(K.flies(K.Open{}, c, K.End{})), A.false_true(h))
    case K.Idle{} K.Link{e}:
      Empty.absurd(Yes(K.flies(K.Open{}, c, K.Link{e})), A.false_true(h))
    case K.Idle{} K.Any{}:
      Empty.absurd(Yes(K.flies(K.Open{}, c, K.Any{})), A.false_true(h))
    case K.Oven{} K.Open{}:
      Empty.absurd(Yes(K.flies(K.Open{}, c, K.Open{})), A.false_true(h))
    case K.Oven{} K.Idle{}:
      Empty.absurd(Yes(K.flies(K.Open{}, c, K.Idle{})), A.false_true(h))
    case K.Oven{} K.Oven{}:
      Empty.absurd(Yes(K.flies(K.Open{}, c, K.Oven{})), A.false_true(h))
    case K.Oven{} K.Lift{}:
      Empty.absurd(Yes(K.flies(K.Open{}, c, K.Lift{})), A.false_true(h))
    case K.Oven{} K.End{}:
      Empty.absurd(Yes(K.flies(K.Open{}, c, K.End{})), A.false_true(h))
    case K.Oven{} K.Link{e}:
      Empty.absurd(Yes(K.flies(K.Open{}, c, K.Link{e})), A.false_true(h))
    case K.Oven{} K.Any{}:
      Empty.absurd(Yes(K.flies(K.Open{}, c, K.Any{})), A.false_true(h))
    case K.Lift{} K.Open{}:
      Empty.absurd(Yes(K.flies(K.Open{}, c, K.Open{})), A.false_true(h))
    case K.Lift{} K.Idle{}:
      Empty.absurd(Yes(K.flies(K.Open{}, c, K.Idle{})), A.false_true(h))
    case K.Lift{} K.Oven{}:
      Empty.absurd(Yes(K.flies(K.Open{}, c, K.Oven{})), A.false_true(h))
    case K.Lift{} K.Lift{}:
      Empty.absurd(Yes(K.flies(K.Open{}, c, K.Lift{})), A.false_true(h))
    case K.Lift{} K.End{}:
      Empty.absurd(Yes(K.flies(K.Open{}, c, K.End{})), A.false_true(h))
    case K.Lift{} K.Link{e}:
      Empty.absurd(Yes(K.flies(K.Open{}, c, K.Link{e})), A.false_true(h))
    case K.Lift{} K.Any{}:
      Empty.absurd(Yes(K.flies(K.Open{}, c, K.Any{})), A.false_true(h))
    case K.End{} K.Open{}:
      Empty.absurd(Yes(K.flies(K.Open{}, c, K.Open{})), A.false_true(h))
    case K.End{} K.Idle{}:
      Empty.absurd(Yes(K.flies(K.Open{}, c, K.Idle{})), A.false_true(h))
    case K.End{} K.Oven{}:
      Empty.absurd(Yes(K.flies(K.Open{}, c, K.Oven{})), A.false_true(h))
    case K.End{} K.Lift{}:
      Empty.absurd(Yes(K.flies(K.Open{}, c, K.Lift{})), A.false_true(h))
    case K.End{} K.End{}:
      Empty.absurd(Yes(K.flies(K.Open{}, c, K.End{})), A.false_true(h))
    case K.End{} K.Link{e}:
      Empty.absurd(Yes(K.flies(K.Open{}, c, K.Link{e})), A.false_true(h))
    case K.End{} K.Any{}:
      Empty.absurd(Yes(K.flies(K.Open{}, c, K.Any{})), A.false_true(h))
    case K.Link{d} K.Open{}:
      {==}
    case K.Link{d} K.Idle{}:
      Pl.and_r(P.same_rot(d, c), False{}, h)
    case K.Link{d} K.Oven{}:
      Pl.and_r(P.same_rot(d, c), False{}, h)
    case K.Link{d} K.Lift{}:
      Pl.and_r(P.same_rot(d, c), False{}, h)
    case K.Link{d} K.End{}:
      {==}
    case K.Link{d} K.Link{e}:
      {==}
    case K.Link{d} K.Any{}:
      Pl.and_r(P.same_rot(d, c), False{}, h)
    case K.Any{} K.Open{}:
      Empty.absurd(Yes(K.flies(K.Open{}, c, K.Open{})), A.false_true(h))
    case K.Any{} K.Idle{}:
      Empty.absurd(Yes(K.flies(K.Open{}, c, K.Idle{})), A.false_true(h))
    case K.Any{} K.Oven{}:
      Empty.absurd(Yes(K.flies(K.Open{}, c, K.Oven{})), A.false_true(h))
    case K.Any{} K.Lift{}:
      Empty.absurd(Yes(K.flies(K.Open{}, c, K.Lift{})), A.false_true(h))
    case K.Any{} K.End{}:
      Empty.absurd(Yes(K.flies(K.Open{}, c, K.End{})), A.false_true(h))
    case K.Any{} K.Link{e}:
      Empty.absurd(Yes(K.flies(K.Open{}, c, K.Link{e})), A.false_true(h))
    case K.Any{} K.Any{}:
      Empty.absurd(Yes(K.flies(K.Open{}, c, K.Any{})), A.false_true(h))

def fly_into(a: K.Role, +c: Game.Rot, b: K.Role, h: Yes(K.flies(a, c, b))) -> Yes(K.flies(a, c, K.Open{})):
  match a b:
    case K.Open{} K.Open{}:
      {==}
    case K.Open{} K.Idle{}:
      Empty.absurd(Yes(K.flies(K.Open{}, c, K.Open{})), A.false_true(h))
    case K.Open{} K.Oven{}:
      Empty.absurd(Yes(K.flies(K.Open{}, c, K.Open{})), A.false_true(h))
    case K.Open{} K.Lift{}:
      Empty.absurd(Yes(K.flies(K.Open{}, c, K.Open{})), A.false_true(h))
    case K.Open{} K.End{}:
      {==}
    case K.Open{} K.Link{e}:
      {==}
    case K.Open{} K.Any{}:
      Empty.absurd(Yes(K.flies(K.Open{}, c, K.Open{})), A.false_true(h))
    case K.Idle{} K.Open{}:
      Empty.absurd(Yes(K.flies(K.Idle{}, c, K.Open{})), A.false_true(h))
    case K.Idle{} K.Idle{}:
      Empty.absurd(Yes(K.flies(K.Idle{}, c, K.Open{})), A.false_true(h))
    case K.Idle{} K.Oven{}:
      Empty.absurd(Yes(K.flies(K.Idle{}, c, K.Open{})), A.false_true(h))
    case K.Idle{} K.Lift{}:
      Empty.absurd(Yes(K.flies(K.Idle{}, c, K.Open{})), A.false_true(h))
    case K.Idle{} K.End{}:
      Empty.absurd(Yes(K.flies(K.Idle{}, c, K.Open{})), A.false_true(h))
    case K.Idle{} K.Link{e}:
      Empty.absurd(Yes(K.flies(K.Idle{}, c, K.Open{})), A.false_true(h))
    case K.Idle{} K.Any{}:
      Empty.absurd(Yes(K.flies(K.Idle{}, c, K.Open{})), A.false_true(h))
    case K.Oven{} K.Open{}:
      Empty.absurd(Yes(K.flies(K.Oven{}, c, K.Open{})), A.false_true(h))
    case K.Oven{} K.Idle{}:
      Empty.absurd(Yes(K.flies(K.Oven{}, c, K.Open{})), A.false_true(h))
    case K.Oven{} K.Oven{}:
      Empty.absurd(Yes(K.flies(K.Oven{}, c, K.Open{})), A.false_true(h))
    case K.Oven{} K.Lift{}:
      Empty.absurd(Yes(K.flies(K.Oven{}, c, K.Open{})), A.false_true(h))
    case K.Oven{} K.End{}:
      Empty.absurd(Yes(K.flies(K.Oven{}, c, K.Open{})), A.false_true(h))
    case K.Oven{} K.Link{e}:
      Empty.absurd(Yes(K.flies(K.Oven{}, c, K.Open{})), A.false_true(h))
    case K.Oven{} K.Any{}:
      Empty.absurd(Yes(K.flies(K.Oven{}, c, K.Open{})), A.false_true(h))
    case K.Lift{} K.Open{}:
      Empty.absurd(Yes(K.flies(K.Lift{}, c, K.Open{})), A.false_true(h))
    case K.Lift{} K.Idle{}:
      Empty.absurd(Yes(K.flies(K.Lift{}, c, K.Open{})), A.false_true(h))
    case K.Lift{} K.Oven{}:
      Empty.absurd(Yes(K.flies(K.Lift{}, c, K.Open{})), A.false_true(h))
    case K.Lift{} K.Lift{}:
      Empty.absurd(Yes(K.flies(K.Lift{}, c, K.Open{})), A.false_true(h))
    case K.Lift{} K.End{}:
      Empty.absurd(Yes(K.flies(K.Lift{}, c, K.Open{})), A.false_true(h))
    case K.Lift{} K.Link{e}:
      Empty.absurd(Yes(K.flies(K.Lift{}, c, K.Open{})), A.false_true(h))
    case K.Lift{} K.Any{}:
      Empty.absurd(Yes(K.flies(K.Lift{}, c, K.Open{})), A.false_true(h))
    case K.End{} K.Open{}:
      Empty.absurd(Yes(K.flies(K.End{}, c, K.Open{})), A.false_true(h))
    case K.End{} K.Idle{}:
      Empty.absurd(Yes(K.flies(K.End{}, c, K.Open{})), A.false_true(h))
    case K.End{} K.Oven{}:
      Empty.absurd(Yes(K.flies(K.End{}, c, K.Open{})), A.false_true(h))
    case K.End{} K.Lift{}:
      Empty.absurd(Yes(K.flies(K.End{}, c, K.Open{})), A.false_true(h))
    case K.End{} K.End{}:
      Empty.absurd(Yes(K.flies(K.End{}, c, K.Open{})), A.false_true(h))
    case K.End{} K.Link{e}:
      Empty.absurd(Yes(K.flies(K.End{}, c, K.Open{})), A.false_true(h))
    case K.End{} K.Any{}:
      Empty.absurd(Yes(K.flies(K.End{}, c, K.Open{})), A.false_true(h))
    case K.Link{d} K.Open{}:
      h
    case K.Link{d} K.Idle{}:
      Empty.absurd(Yes(K.flies(K.Link{d}, c, K.Open{})), A.false_true(Pl.and_r(P.same_rot(d, c), False{}, h)))
    case K.Link{d} K.Oven{}:
      Empty.absurd(Yes(K.flies(K.Link{d}, c, K.Open{})), A.false_true(Pl.and_r(P.same_rot(d, c), False{}, h)))
    case K.Link{d} K.Lift{}:
      Empty.absurd(Yes(K.flies(K.Link{d}, c, K.Open{})), A.false_true(Pl.and_r(P.same_rot(d, c), False{}, h)))
    case K.Link{d} K.End{}:
      h
    case K.Link{d} K.Link{e}:
      h
    case K.Link{d} K.Any{}:
      Empty.absurd(Yes(K.flies(K.Link{d}, c, K.Open{})), A.false_true(Pl.and_r(P.same_rot(d, c), False{}, h)))
    case K.Any{} K.Open{}:
      Empty.absurd(Yes(K.flies(K.Any{}, c, K.Open{})), A.false_true(h))
    case K.Any{} K.Idle{}:
      Empty.absurd(Yes(K.flies(K.Any{}, c, K.Open{})), A.false_true(h))
    case K.Any{} K.Oven{}:
      Empty.absurd(Yes(K.flies(K.Any{}, c, K.Open{})), A.false_true(h))
    case K.Any{} K.Lift{}:
      Empty.absurd(Yes(K.flies(K.Any{}, c, K.Open{})), A.false_true(h))
    case K.Any{} K.End{}:
      Empty.absurd(Yes(K.flies(K.Any{}, c, K.Open{})), A.false_true(h))
    case K.Any{} K.Link{e}:
      Empty.absurd(Yes(K.flies(K.Any{}, c, K.Open{})), A.false_true(h))
    case K.Any{} K.Any{}:
      Empty.absurd(Yes(K.flies(K.Any{}, c, K.Open{})), A.false_true(h))

def fits(a: K.Role, +b: K.Role, -r: Type, h: Yes(fit(a, b)), f: {K.Open{} == a : K.Role} -> r, g: {b == a : K.Role} -> r) -> r:
  match a:
    case K.Open{}:
      f({==})
    case K.Idle{}:
      g(Equal.sym(K.Role, K.Idle{}, b, role_is(K.Idle{}, b, h)))
    case K.Oven{}:
      g(Equal.sym(K.Role, K.Oven{}, b, role_is(K.Oven{}, b, h)))
    case K.Lift{}:
      g(Equal.sym(K.Role, K.Lift{}, b, role_is(K.Lift{}, b, h)))
    case K.End{}:
      g(Equal.sym(K.Role, K.End{}, b, role_is(K.End{}, b, h)))
    case K.Link{+d}:
      g(Equal.sym(K.Role, K.Link{d}, b, role_is(K.Link{d}, b, h)))
    case K.Any{}:
      g(Equal.sym(K.Role, K.Any{}, b, role_is(K.Any{}, b, h)))

def beside_up(+raw: Bool, +a: K.Role, +b: K.Role, +d: Game.Rot, +x: K.Role, +y: K.Role, +p: Yes(fit(x, a)), +q: Yes(fit(y, b)), +h: Yes(K.beside(raw, a, d, b))) -> Yes(K.beside(raw, x, d, y)):
  +g = {fits(x, a, Yes(K.beside(raw, x, d, b)), p, e => (%e : Yes(K.beside(raw, _, d, b)) open_from(raw, a, d, b, h)), e => (%e : Yes(K.beside(raw, _, d, b)) h)) : Yes(K.beside(raw, x, d, b))}
  fits(y, b, Yes(K.beside(raw, x, d, y)), q, e => (%e : Yes(K.beside(raw, x, d, _)) open_into(raw, x, d, b, g)), e => (%e : Yes(K.beside(raw, x, d, _)) g))

def flies_up(+a: K.Role, +b: K.Role, +d: Game.Rot, +x: K.Role, +y: K.Role, +p: Yes(fit(x, a)), +q: Yes(fit(y, b)), +h: Yes(K.flies(a, d, b))) -> Yes(K.flies(x, d, y)):
  +g = {fits(x, a, Yes(K.flies(x, d, b)), p, e => (%e : Yes(K.flies(_, d, b)) fly_from(a, d, b, h)), e => (%e : Yes(K.flies(_, d, b)) h)) : Yes(K.flies(x, d, b))}
  fits(y, b, Yes(K.flies(x, d, y)), q, e => (%e : Yes(K.flies(x, d, _)) fly_into(x, d, b, g)), e => (%e : Yes(K.flies(x, d, _)) g))

def out_up(+a: K.Role, +x: K.Role, +p: Yes(fit(x, a)), +h: Yes(K.lets_out(a))) -> Yes(K.lets_out(x)):
  fits(x, a, Yes(K.lets_out(x)), p, e => (%e : Yes(K.lets_out(_)) {==}), e => (%e : Yes(K.lets_out(_)) h))

def in_up(+a: K.Role, +x: K.Role, +p: Yes(fit(x, a)), +h: Yes(K.lets_in(a))) -> Yes(K.lets_in(x)):
  fits(x, a, Yes(K.lets_in(x)), p, e => (%e : Yes(K.lets_in(_)) {==}), e => (%e : Yes(K.lets_in(_)) h))

# ---- What is chosen agrees with ts ----

def within(ms: +List<K.Pick>, +ts: +List<K.Pick>) -> Bool:
  match ms:
    case Nil{}:
      True{}
    case Con{K.Pick{+c, k}, r}:
      same_role(k, K.role_in(ts, c)) && within(r, ts)

def fit_same(a: K.Role, +b: K.Role, h: Yes(same_role(a, b))) -> Yes(fit(a, b)):
  match a:
    case K.Open{}:
      {==}
    case K.Idle{}:
      h
    case K.Oven{}:
      h
    case K.Lift{}:
      h
    case K.End{}:
      h
    case K.Link{d}:
      h
    case K.Any{}:
      h

def fit_pick(b: Bool, +k: K.Role, +ts: +List<K.Pick>, +c: S.Cell, +d: S.Cell, +r: +List<K.Pick>, +e: {S.same(c, d) == b : Bool}, +h: Yes(same_role(k, K.role_in(ts, c))), i: Yes(fit(K.role_in(r, d), K.role_in(ts, d)))) ->
    Yes(fit(K.pick(b, k, u => K.role_in(r, d)), K.role_in(ts, d))):
  match b:
    case True{}:
      %S.same_eq(c, d, e) : Yes(fit(k, K.role_in(ts, _)))
      fit_same(k, K.role_in(ts, c), h)
    case False{}:
      i

def fit_in(ms: +List<K.Pick>, +ts: +List<K.Pick>, +d: S.Cell, +h: Yes(within(ms, ts))) -> Yes(fit(K.role_in(ms, d), K.role_in(ts, d))):
  match ms:
    case Nil{}:
      {==}
    case Con{K.Pick{+c, +k}, +r}:
      fit_pick(S.same(c, d), k, ts, c, d, r, {==}, Pl.and_l(same_role(k, K.role_in(ts, c)), within(r, ts), h), fit_in(r, ts, d, Pl.and_r(same_role(k, K.role_in(ts, c)), within(r, ts), h)))

def fit_coat(old: K.Role, -a: K.Role, -b: K.Role, h: Yes(fit(a, b))) -> Yes(fit(K.coat(old, a), K.coat(old, b))):
  match old:
    case K.Open{}:
      h
    case K.Idle{}:
      h
    case K.Oven{}:
      {==}
    case K.Lift{}:
      h
    case K.End{}:
      h
    case K.Link{d}:
      h
    case K.Any{}:
      h

def fit_at_pick(b: Bool, +k: K.Role, +c: S.Cell, +d: S.Cell, +r: +List<K.Row>, +ms: +List<K.Pick>, +ts: +List<K.Pick>, +h: Yes(within(ms, ts)), i: Yes(fit(K.kind_at(K.paint(r, ms), d), K.kind_at(K.paint(r, ts), d)))) ->
    Yes(fit(K.pick(b, K.coat(k, K.role_in(ms, c)), u => K.kind_at(K.paint(r, ms), d)), K.pick(b, K.coat(k, K.role_in(ts, c)), u => K.kind_at(K.paint(r, ts), d)))):
  match b:
    case True{}:
      fit_coat(k, K.role_in(ms, c), K.role_in(ts, c), fit_in(ms, ts, c, h))
    case False{}:
      i

def fit_at(bs: +List<K.Row>, +ms: +List<K.Pick>, +ts: +List<K.Pick>, +d: S.Cell, +h: Yes(within(ms, ts))) -> Yes(fit(K.kind_at(K.paint(bs, ms), d), K.kind_at(K.paint(bs, ts), d))):
  match bs:
    case Nil{}:
      {==}
    case Con{K.Row{+c, +k, n, f, o}, +r}:
      fit_at_pick(S.same(c, d), k, c, d, r, ms, ts, h, fit_at(r, ms, ts, d, h))
