import Base
import ./Game.bend as Game
import ./Loads.bend as D
import ./Machine.bend as M

# The loads of a plain conveyor with an item always waiting behind it are closed:
# checked by going through all of them. explore/cost/loads.py works them out.
# The kernel does this fast only for a statement without variables, so each item
# has its own.

def raw(a: M.Item) -> Bool:
  match a:
    case M.Silicon{}:
      False{}
    case o:
      True{}

def coal_true() -> M.Yes(D.closed(D.Flow{M.Coal{}, True{}})):
  {==}

def coal_false() -> M.Yes(D.closed(D.Flow{M.Coal{}, False{}})):
  {==}

def sand_true() -> M.Yes(D.closed(D.Flow{M.Sand{}, True{}})):
  {==}

def sand_false() -> M.Yes(D.closed(D.Flow{M.Sand{}, False{}})):
  {==}

def all_closed(a: M.Item, e: Bool, +ok: M.Yes(raw(a))) -> M.Yes(D.closed(D.Flow{a, e})):
  match a e:
    case M.Coal{} True{}:
      coal_true()
    case M.Coal{} False{}:
      coal_false()
    case M.Sand{} True{}:
      sand_true()
    case M.Sand{} False{}:
      sand_false()
    case M.Silicon{} e:
      Empty.absurd(M.Yes(D.closed(D.Flow{M.Silicon{}, e})), M.clash(ok))

# After the first tick the belt has a load of the later lists.
def coal_next() -> M.Yes(D.within(D.moved_of(D.Flow{M.Coal{}, True{}}), D.Flow{M.Coal{}, False{}})):
  {==}

def sand_next() -> M.Yes(D.within(D.moved_of(D.Flow{M.Sand{}, True{}}), D.Flow{M.Sand{}, False{}})):
  {==}

def goes_on(a: M.Item, +ok: M.Yes(raw(a))) -> M.Yes(D.within(D.moved_of(D.Flow{a, True{}}), D.Flow{a, False{}})):
  match a:
    case M.Coal{}:
      coal_next()
    case M.Sand{}:
      sand_next()
    case M.Silicon{}:
      Empty.absurd(M.Yes(D.within(D.moved_of(D.Flow{M.Silicon{}, True{}}), D.Flow{M.Silicon{}, False{}})), M.clash(ok))
