import Base
import ../../model/Auto.bend as Au
import ../../model/AutoPlan.bend as Pl
import ../../model/AutoPrints.bend as Ap
import ../../model/AutoSpot.bend as Sp
import ../../model/Drift.bend as Dr
import ../../model/Machine.bend as M
import ../../model/Table.bend as Tb

# What `ok` says about certificates that are wrong: it has to be False.

# The 4x2 with its own certificate.
law yes_one:
  {Au.ok(Tb.one(), Ap.ks_one(), [3n], 1n, Pl.Onto{False{}}, 2n, Pl.Onto{False{}}, 1n, 6n) == True{} : Bool}

def yes_one():
  {==}

# Coal and sand swapped.
law no_swap:
  {Au.ok(Tb.one(), Ap.ks_one(), [3n], 2n, Pl.Onto{False{}}, 1n, Pl.Onto{False{}}, 1n, 6n) == False{} : Bool}

def no_swap():
  {==}

# A smelter more than there is.
law no_more:
  {Au.ok(Tb.one(), Ap.ks_one(), [3n], 1n, Pl.Onto{False{}}, 2n, Pl.Onto{False{}}, 2n, 6n) == False{} : Bool}

def no_more():
  {==}

# A bound too low for the blocks that update.
law no_top:
  {Au.ok(Tb.one(), Ap.ks_one(), [3n], 1n, Pl.Onto{False{}}, 2n, Pl.Onto{False{}}, 1n, 5n) == False{} : Bool}

def no_top():
  {==}

# The certificate of another print.
law no_other:
  {Au.ok(Tb.three(), Ap.ks_two(), [3n], 6n, Pl.Onto{True{}}, 7n, Pl.Onto{True{}}, 2n, 7n) == False{} : Bool}

def no_other():
  {==}

# An outlet with a step too little for its smelter.
law no_tight:
  {Au.ok(Tb.one(), [Sp.Melt{False{}, False{}, 3n, 2n, 0n, 0n, 0n, 0n, 0n}, Sp.Head{False{}, M.Coal{}, False{}, Dr.D0{}, 0n}, Sp.Head{False{}, M.Sand{}, False{}, Dr.D0{}, 0n}, Sp.Drain{False{}, False{}, False{}, Dr.D0{}, 0n}, Sp.Rest{}, Sp.Idle{False{}}, Sp.Idle{False{}}, Sp.Idle{False{}}], [3n], 1n, Pl.Onto{False{}}, 2n, Pl.Onto{False{}}, 1n, 6n) == False{} : Bool}

def no_tight():
  {==}

# The 6x4 of cost 277, sand through a phase conveyor, with its own certificate.
law yes_four:
  {Au.ok(Tb.four(), Ap.ks_four(), [8n, 9n], 4n, Pl.Onto{True{}}, 11n, Pl.Thru{5n}, 4n, 12n) == True{} : Bool}

def yes_four():
  {==}

# Its phase conveyor taken for a belt.
law no_belt:
  {Au.ok(Tb.four(), Ap.ks_four(), [8n, 9n], 4n, Pl.Onto{True{}}, 5n, Pl.Onto{True{}}, 4n, 12n) == False{} : Bool}

def no_belt():
  {==}

# The link going to another block.
law no_far:
  {Au.ok(Tb.four(), Ap.ks_four(), [8n, 9n], 4n, Pl.Onto{True{}}, 11n, Pl.Thru{4n}, 4n, 12n) == False{} : Bool}

def no_far():
  {==}

# The certificate of the 6x4 of cost 310 for the one of cost 277.
law no_twin:
  {Au.ok(Tb.four(), Ap.ks_four2(), [8n, 9n], 11n, Pl.Thru{4n}, 12n, Pl.Thru{5n}, 4n, 13n) == False{} : Bool}

def no_twin():
  {==}
