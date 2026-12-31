import Base
import ./FloorTouch.bend as T

# The kernel goes through the boxes of FloorTouch.limit.

# A graphite press: side 2, no power, one inlet and one outlet. Touch alone.
def press() -> T.Job:
  T.Job{1n, False{}, 2n, False{}}

def press_1() -> T.Clean(press(), 1n, 6n):
  {==}

def press_2() -> T.Clean(press(), 2n, 10n):
  {==}

def press_3() -> T.Clean(press(), 3n, 16n):
  {==}

def press_4() -> T.Clean(press(), 4n, 20n):
  {==}

def press_5() -> T.Clean(press(), 5n, 24n):
  {==}

# Side 2 with power and that many ports. Touch alone, then deep.
def wide(ports: Nat, deep: Bool) -> T.Job:
  T.Job{1n, True{}, ports, deep}

def wide_1() -> T.Clean(wide(3n, False{}), 1n, 8n):
  {==}

def wide_2() -> T.Clean(wide(3n, False{}), 2n, 12n):
  {==}

def wide_3() -> T.Clean(wide(3n, False{}), 3n, 16n):
  {==}

def wide_4() -> T.Clean(wide(3n, False{}), 4n, 20n):
  {==}

def wide_5() -> T.Clean(wide(3n, False{}), 5n, 26n):
  {==}

def deep_3() -> T.Clean(wide(3n, True{}), 3n, 18n):
  {==}

def deep_4() -> T.Clean(wide(3n, True{}), 4n, 22n):
  {==}

def deep_5() -> T.Clean(wide(3n, True{}), 5n, 28n):
  {==}
