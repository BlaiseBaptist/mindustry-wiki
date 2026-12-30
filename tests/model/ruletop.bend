import Base
import ../../model/Final.bend as F
import ../../model/Machine.bend as M
import ../../model/Rate.bend as R
import ../../model/RuleTop.bend as Top
import ../../model/Supply.bend as Supply

# Too little sand, and nothing wanted: an answer for each, where no print has to run.
def short() -> R.Request:
  F.ask(2n, 1n, R.Rate{3n, 1n}, R.Rate{1n, 0n})

def short_not(h: Supply.Fits(short())) -> Empty:
  (a, b) = h
  M.clash(b)

def short_run() -> Top.Run(short()):
  want => fit => Empty.absurd(Top.claim(short()), short_not(fit))

def unserved() -> F.Verdict(Top.official, short()):
  Top.plain(short(), short_run())

def nothing() -> R.Request:
  R.Request{R.Rate{0n, 0n}, R.Rate{1n, 0n}, R.Rate{1n, 0n}}

def nothing_run() -> Top.Run(nothing()):
  want => fit => Empty.absurd(Top.claim(nothing()), M.clash(want))

def blank() -> F.Verdict(Top.official, nothing()):
  Top.plain(nothing(), nothing_run())
