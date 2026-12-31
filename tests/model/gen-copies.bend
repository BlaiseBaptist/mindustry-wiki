import Base
import ./gen.bend as T
import ../../model/Game.bend as Game
import ../../model/GenBlocks.bend as G
import ../../model/GenCopies.bend as C
import ../../model/GenLaw.bend as L
import ../../model/GenRecipes.bend as Rs
import ../../model/GenUp.bend as Up
import ../../model/Rate.bend as R

# How a session uses GenCopies.copies_work: the checks of a print are {==}, and
# what is left is the claim about it.

def press_core() -> C.Core(Rs.graphite(), T.press_print(), R.Rate{2n, 2n}):
  ({==}, ({==}, ({==}, {==})))

def press_placed() -> C.Placed(Rs.graphite(), T.press_print()):
  r => {==}

# 10 graphite a second with 20 coal, from 15 presses.
def ten() -> L.Request:
  L.Request{Rs.graphite(), R.Rate{10n, 0n}, [R.Rate{0n, 0n}, R.Rate{20n, 0n}]}

def fifteen(claim: Up.AnyUp(Rs.graphite(), T.press_print(), R.Rate{2n, 2n})) -> L.works(ten(), C.design_of(T.press_print(), ten(), 15n), 15n):
  C.copies_work(T.press_print(), R.Rate{2n, 2n}, ten(), press_core(), press_placed(), claim, 15n, {==}, {==}, {==})

# A kiln has two inlets.
def kiln_up() -> Up.Print:
  Up.Print{12n, 0n, T.kiln_print(G.Node{}, [Game.Link{1n, 0n}], [Game.Link{4n, 0n}])}

def kiln_core() -> C.Core(Rs.metaglass(), kiln_up(), R.Rate{2n, 0n}):
  ({==}, ({==}, ({==}, {==})))

def kiln_placed() -> C.Placed(Rs.metaglass(), kiln_up()):
  r => {==}

def any_metaglass(claim: Up.AnyUp(Rs.metaglass(), kiln_up(), R.Rate{2n, 0n}), +w: R.Rate, +bs: +List<R.Rate>, +n: Nat, +want: Up.positive(w),
  +fit: C.Fits(L.Request{Rs.metaglass(), w, bs}), +enough: R.Le(w, R.scale(n, R.Rate{2n, 0n}))) ->
    L.works(L.Request{Rs.metaglass(), w, bs}, C.design_of(kiln_up(), L.Request{Rs.metaglass(), w, bs}, n), n):
  C.copies_work(kiln_up(), R.Rate{2n, 0n}, L.Request{Rs.metaglass(), w, bs}, kiln_core(), kiln_placed(), claim, n, want, fit, enough)
