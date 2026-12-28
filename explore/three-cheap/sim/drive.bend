import Base
import ../../../model/Blocks.bend as B
import ../../../model/Law.bend as L
import ../../../model/Machine.bend as M
import ../../../model/Rate.bend as R
import ../../../model/Table.bend as T

# The 6x3 of cost 185, the table's print for k = 3, compiled to JavaScript for compare.py.

def timing(float: Bool) -> M.Timing:
  match float:
    case True{}:
      M.Float{}
    case False{}:
      M.Nominal{}

def begin(+float: Bool, +rs: +List<R.Rate>, +l: B.Luck) -> B.Live:
  B.init(B.Job{L.supplied(T.base_of(T.chosen(3n)), rs), timing(float), l})

def step(x: B.Live) -> B.Live:
  B.step(x)

def places(+rs: +List<R.Rate>) -> +List<B.Tile>:
  B.places_of(B.site(L.supplied(T.base_of(T.chosen(3n)), rs)))
