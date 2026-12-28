import Base
import ../../model/Chain.bend as C
import ../../model/Crossed.bend as X
import ../../model/Law.bend as L
import ../../model/Machine.bend as M
import ../../model/Rate.bend as R
import ./chain.bend as T
import ./handover.bend as Hand
import ./law.bend as K

# The laws apply to a design with a crossed inlet, which Chain.chains_uncrossed leaves out.
def crossed_met() -> {C.crossed(T.met()) == True{} : Bool}:
  {==}

def lists_met(+q: R.Request, +n: Nat, w: L.works(q, T.met(), n), +i: Nat, +m: M.Yes(C.maker(T.met(), i))) -> X.Lists(T.met(), i):
  X.lists(q, T.met(), n, w, i, m)

def contacts_met(+q: R.Request, +n: Nat, w: L.works(q, T.met(), n), +i: Nat, +m: M.Yes(C.maker(T.met(), i))) -> X.Contacts(T.met(), i):
  X.contacts(q, T.met(), n, w, i, m)

# A plain list stays a list, and a print whose sand belt points past its smelter still has none here.
def sand_list() -> {X.short2(K.p_4x2(), False{}, M.Sand{}, 0n, [0n, 2n]) == True{} : Bool}:
  {==}

def no_sand_list() -> {X.short2(Hand.no_sand(), False{}, M.Sand{}, 0n, [0n, 2n]) == False{} : Bool}:
  {==}
