import Base
import ../../model/BlockPlace.bend as Pl
import ../../model/Files.bend as W
import ../../model/Rate.bend as R
import ../../model/RuleCertain3.bend as Three
import ../../model/RuleNamed.bend as N
import ../../model/WiringFiles.bend as Wiring

# The laws of WiringFiles at the ends of their ranges, with just enough coal and sand.

def one_and_a_half() -> Wiring.BestFile(W.Built{}, R.Request{R.Rate{3n, 1n}, R.Rate{3n, 1n}, R.Rate{3n, 0n}},
    Wiring.file_4x2(R.Rate{3n, 1n}), Pl.layout(N.four_by_two(R.Rate{3n, 1n})), 8n, 1n):
  Wiring.best_file_4x2(W.Built{}, R.Rate{3n, 1n}, R.Rate{3n, 1n}, R.Rate{3n, 0n}, {==}, {==}, {==}, {==})

def three() -> Wiring.BestFile(W.Own{}, R.Request{R.Rate{3n, 0n}, R.Rate{3n, 0n}, R.Rate{6n, 0n}},
    Wiring.file_2x6(R.Rate{3n, 0n}), Pl.layout(N.two_by_six(R.Rate{3n, 0n})), 12n, 1n):
  Wiring.best_file_2x6(W.Own{}, R.Rate{3n, 0n}, R.Rate{3n, 0n}, R.Rate{6n, 0n}, {==}, {==}, {==}, {==})

def four_and_a_half() -> Wiring.BestFile(W.Built{}, R.Request{R.Rate{9n, 1n}, R.Rate{9n, 1n}, R.Rate{9n, 0n}},
    Wiring.file_6x3(R.Rate{9n, 1n}), Pl.layout(Three.six_by_three(R.Rate{9n, 1n})), 18n, 1n):
  Wiring.best_file_6x3(W.Built{}, R.Rate{9n, 1n}, R.Rate{9n, 1n}, R.Rate{9n, 0n}, {==}, {==}, {==}, {==})
