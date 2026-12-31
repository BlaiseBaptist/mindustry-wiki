import Base
import ./AnyUp.bend as Up
import ./Auto.bend as Au
import ./AutoPlan.bend as Pl
import ./AutoSpot.bend as Sp
import ./Drift.bend as Dr
import ./FourPrint.bend as Fo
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

def ok_one() -> M.Yes(Au.ok(Tb.one(), ks_one(), [3n], 1n, Pl.Onto{False{}}, 2n, Pl.Onto{False{}}, 1n, 6n)):
  {==}

law auto_one:
  Up.AnyUp(Tb.one(), Tb.rate(Nat.mul(30n, 1n)))

def auto_one():
  Au.sound(Tb.one(), ks_one(), [3n], 1n, Pl.Onto{False{}}, 2n, Pl.Onto{False{}}, 1n, 6n, ok_one())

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

def ok_two() -> M.Yes(Au.ok(Tb.two(), ks_two(), [3n], 6n, Pl.Onto{True{}}, 7n, Pl.Onto{True{}}, 2n, 7n)):
  {==}

law auto_two:
  Up.AnyUp(Tb.two(), Tb.rate(Nat.mul(30n, 2n)))

def auto_two():
  Au.sound(Tb.two(), ks_two(), [3n], 6n, Pl.Onto{True{}}, 7n, Pl.Onto{True{}}, 2n, 7n, ok_two())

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

def ok_three() -> M.Yes(Au.ok(Tb.three(), ks_three(), [3n, 4n], 8n, Pl.Onto{True{}}, 9n, Pl.Onto{True{}}, 3n, 10n)):
  {==}

law auto_three:
  Up.AnyUp(Tb.three(), Tb.rate(Nat.mul(30n, 3n)))

def auto_three():
  Au.sound(Tb.three(), ks_three(), [3n, 4n], 8n, Pl.Onto{True{}}, 9n, Pl.Onto{True{}}, 3n, 10n, ok_three())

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

def ok_best3() -> M.Yes(Au.ok(Gd.three(), ks_best3(), [6n, 10n], 8n, Pl.Onto{True{}}, 9n, Pl.Onto{True{}}, 3n, 10n)):
  {==}

law auto_best3:
  Up.AnyUp(Gd.three(), Tb.rate(Nat.mul(30n, 3n)))

def auto_best3():
  Au.sound(Gd.three(), ks_best3(), [6n, 10n], 8n, Pl.Onto{True{}}, 9n, Pl.Onto{True{}}, 3n, 10n, ok_best3())

# 6x4 of cost 277, four smelters, sand through a phase conveyor
def ks_four() -> +List<Sp.Spot>:
  [Sp.Melt{False{}, False{}, 8n, 3n, 0n, 0n, 0n, 0n, 0n},
    Sp.Melt{False{}, False{}, 9n, 3n, 0n, 0n, 0n, 0n, 0n},
    Sp.Melt{False{}, False{}, 8n, 5n, 0n, 0n, 0n, 0n, 0n},
    Sp.Melt{False{}, False{}, 9n, 5n, 0n, 0n, 0n, 0n, 0n},
    Sp.Head{False{}, M.Coal{}, True{}, Dr.D0{}, 0n},
    Sp.Tail{False{}, M.Sand{}, 0n, 0n, 0n, 11n},
    Sp.Rest{},
    Sp.Rest{},
    Sp.Drain{False{}, False{}, True{}, Dr.D0{}, 0n},
    Sp.Drain{False{}, False{}, True{}, Dr.D0{}, 0n},
    Sp.Rest{},
    Sp.Link{False{}, M.Sand{}, 0n, False{}, False{}, 5n},
    Sp.Idle{False{}},
    Sp.Idle{False{}},
    Sp.Idle{False{}},
    Sp.Idle{False{}}]

def ok_four() -> M.Yes(Au.ok(Tb.four(), ks_four(), [8n, 9n], 4n, Pl.Onto{True{}}, 11n, Pl.Thru{5n}, 4n, 12n)):
  {==}

law auto_four:
  Up.AnyUp(Tb.four(), Tb.rate(Nat.mul(30n, 4n)))

def auto_four():
  Au.sound(Tb.four(), ks_four(), [8n, 9n], 4n, Pl.Onto{True{}}, 11n, Pl.Thru{5n}, 4n, 12n, ok_four())

# 6x4 of cost 310, four smelters, both inlets through phase conveyors
def ks_four2() -> +List<Sp.Spot>:
  [Sp.Melt{False{}, False{}, 8n, 2n, 0n, 0n, 0n, 0n, 0n},
    Sp.Melt{False{}, False{}, 8n, 3n, 0n, 0n, 0n, 0n, 0n},
    Sp.Melt{False{}, False{}, 9n, 2n, 0n, 0n, 0n, 0n, 0n},
    Sp.Melt{False{}, False{}, 9n, 3n, 0n, 0n, 0n, 0n, 0n},
    Sp.Tail{False{}, M.Coal{}, 0n, 0n, 0n, 11n},
    Sp.Tail{False{}, M.Sand{}, 0n, 0n, 0n, 12n},
    Sp.Rest{},
    Sp.Rest{},
    Sp.Drain{False{}, True{}, True{}, Dr.D0{}, 0n},
    Sp.Drain{False{}, True{}, True{}, Dr.D0{}, 0n},
    Sp.Rest{},
    Sp.Link{False{}, M.Coal{}, 0n, False{}, False{}, 4n},
    Sp.Link{False{}, M.Sand{}, 0n, False{}, False{}, 5n},
    Sp.Idle{False{}},
    Sp.Idle{False{}},
    Sp.Idle{False{}},
    Sp.Idle{False{}}]

def ok_four2() -> M.Yes(Au.ok(Fo.four(), ks_four2(), [8n, 9n], 11n, Pl.Thru{4n}, 12n, Pl.Thru{5n}, 4n, 13n)):
  {==}

law auto_four2:
  Up.AnyUp(Fo.four(), Tb.rate(Nat.mul(30n, 4n)))

def auto_four2():
  Au.sound(Fo.four(), ks_four2(), [8n, 9n], 11n, Pl.Thru{4n}, 12n, Pl.Thru{5n}, 4n, 13n, ok_four2())
