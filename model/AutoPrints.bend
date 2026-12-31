import Base
import ./AnyUp.bend as Up
import ./Auto.bend as Au
import ./AutoSpot.bend as Sp
import ./Drift.bend as Dr
import ./Machine.bend as M
import ./Table.bend as Tb
import ./ThreeGood.bend as Gd

# The prints that were proved by hand, each from its certificate alone.

# 4x2, one smelter
def ks_one() -> +List<Sp.Spot>:
  [Sp.Melt{False{}, False{}, 3n, 3n, 0n, 0n, 0n, 0n, 0n},
    Sp.Head{False{}, M.Coal{}, False{}, Dr.D0{}, 0n},
    Sp.Head{False{}, M.Sand{}, False{}, Dr.D0{}, 0n},
    Sp.Drain{False{}, False{}, False{}, Dr.D0{}, 0n},
    Sp.Rest{},
    Sp.Idle{False{}},
    Sp.Idle{False{}},
    Sp.Idle{False{}}]

def ok_one() -> M.Yes(Au.ok(Tb.one(), ks_one(), [3n], 1n, False{}, 2n, False{}, 1n, 6n)):
  {==}

law auto_one:
  Up.AnyUp(Tb.one(), Tb.rate(Nat.mul(30n, 1n)))

def auto_one():
  Au.sound(Tb.one(), ks_one(), [3n], 1n, False{}, 2n, False{}, 1n, 6n, ok_one())

# 2x6, two smelters
def ks_two() -> +List<Sp.Spot>:
  [Sp.Melt{False{}, False{}, 3n, 3n, 0n, 0n, 0n, 0n, 0n},
    Sp.Melt{False{}, False{}, 3n, 3n, 0n, 0n, 0n, 0n, 0n},
    Sp.Rest{},
    Sp.Drain{False{}, False{}, False{}, Dr.D0{}, 0n},
    Sp.Rest{},
    Sp.Rest{},
    Sp.Head{False{}, M.Coal{}, True{}, Dr.D0{}, 0n},
    Sp.Head{False{}, M.Sand{}, True{}, Dr.D0{}, 0n},
    Sp.Idle{False{}},
    Sp.Idle{False{}},
    Sp.Idle{False{}}]

def ok_two() -> M.Yes(Au.ok(Tb.two(), ks_two(), [3n], 6n, True{}, 7n, True{}, 2n, 7n)):
  {==}

law auto_two:
  Up.AnyUp(Tb.two(), Tb.rate(Nat.mul(30n, 2n)))

def auto_two():
  Au.sound(Tb.two(), ks_two(), [3n], 6n, True{}, 7n, True{}, 2n, 7n, ok_two())

# 6x3 of cost 185, three smelters
def ks_three() -> +List<Sp.Spot>:
  [Sp.Melt{False{}, False{}, 3n, 3n, 0n, 0n, 0n, 0n, 0n},
    Sp.Melt{False{}, False{}, 4n, 5n, 0n, 0n, 0n, 0n, 0n},
    Sp.Melt{False{}, False{}, 4n, 3n, 0n, 0n, 0n, 0n, 0n},
    Sp.Drain{False{}, False{}, False{}, Dr.D0{}, 0n},
    Sp.Drain{False{}, False{}, True{}, Dr.D0{}, 0n},
    Sp.Rest{},
    Sp.Rest{},
    Sp.Rest{},
    Sp.Head{False{}, M.Coal{}, True{}, Dr.D0{}, 0n},
    Sp.Head{False{}, M.Sand{}, True{}, Dr.D0{}, 0n},
    Sp.Idle{False{}},
    Sp.Idle{False{}},
    Sp.Idle{False{}},
    Sp.Idle{False{}}]

def ok_three() -> M.Yes(Au.ok(Tb.three(), ks_three(), [3n, 4n], 8n, True{}, 9n, True{}, 3n, 10n)):
  {==}

law auto_three:
  Up.AnyUp(Tb.three(), Tb.rate(Nat.mul(30n, 3n)))

def auto_three():
  Au.sound(Tb.three(), ks_three(), [3n, 4n], 8n, True{}, 9n, True{}, 3n, 10n, ok_three())

# 6x3 of cost 192, three smelters
def ks_best3() -> +List<Sp.Spot>:
  [Sp.Melt{False{}, False{}, 6n, 3n, 0n, 0n, 0n, 0n, 0n},
    Sp.Rest{},
    Sp.Rest{},
    Sp.Melt{False{}, False{}, 10n, 3n, 0n, 0n, 0n, 0n, 0n},
    Sp.Melt{False{}, False{}, 6n, 2n, 0n, 0n, 0n, 0n, 0n},
    Sp.Rest{},
    Sp.Drain{False{}, True{}, True{}, Dr.D0{}, 0n},
    Sp.Rest{},
    Sp.Head{False{}, M.Coal{}, True{}, Dr.D0{}, 0n},
    Sp.Head{False{}, M.Sand{}, True{}, Dr.D0{}, 0n},
    Sp.Drain{False{}, False{}, False{}, Dr.D0{}, 0n},
    Sp.Idle{False{}},
    Sp.Idle{False{}},
    Sp.Idle{False{}},
    Sp.Idle{False{}}]

def ok_best3() -> M.Yes(Au.ok(Gd.three(), ks_best3(), [6n, 10n], 8n, True{}, 9n, True{}, 3n, 10n)):
  {==}

law auto_best3:
  Up.AnyUp(Gd.three(), Tb.rate(Nat.mul(30n, 3n)))

def auto_best3():
  Au.sound(Gd.three(), ks_best3(), [6n, 10n], 8n, True{}, 9n, True{}, 3n, 10n, ok_best3())
