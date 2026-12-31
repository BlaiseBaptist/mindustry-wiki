import Base
import ./Final.bend as F
import ./LastColumns.bend as Co
import ./LastSmall.bend as Sm
import ./Rate.bend as Rate
import ./RestJoin.bend as J
import ./RuleRooms3.bend as RR

# The last case of four needed smelters from two open arguments: Strip (LastColumns: no print with a trail on the strip
# works) and Crossed (RestJoin: an inlet for more than 11 a second on a linked phase conveyor).

def small_strip(s: Co.Strip(), x: J.Crossed()) -> Sm.Small():
  J.small_from(Co.left_from(s), x)

# The size limit of four smelters under Rule.works, the official law.
law rooms_strip:
  for s: Co.Strip()
  for x: J.Crossed()
  for +a: Nat
  for +p: Nat
  for +c: Rate.Rate
  for +r: Rate.Rate
  for +need: {F.needed(F.ask(a, p, c, r)) == 4n : Nat}
  RR.Rooms(F.ask(a, p, c, r))

def rooms_strip(s, x, a, p, c, r, need):
  J.rooms_four(Co.left_from(s), x, a, p, c, r, need)
