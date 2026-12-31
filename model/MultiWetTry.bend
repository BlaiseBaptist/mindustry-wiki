import Base
import ./FloorTouch.bend as T
import ./MultiWetScan.bend as S

def two() -> Bool:
  S.shut_all(24n, 24n, T.Job{2n, True{}, 2n, False{}}, 2n, 24n)
def twop() -> Bool:
  S.shut_all(25n, 25n, T.Job{2n, True{}, 2n, False{}}, 2n, 25n)
def two_clean() -> S.Clean(T.Job{2n, True{}, 2n, False{}}, 2n, 24n):
  {==}
