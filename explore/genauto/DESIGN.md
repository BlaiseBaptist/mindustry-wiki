# One law for many prints of any recipe

`GenAutoOk.ok(recipe, print, cert)` is worked out by the kernel. The law to prove, `GenAutoInv.Sound`: if it is True,
the print keeps up (`GenUp.AnyUp`) at every rate its makers can make. **So far these are definitions. Nothing here is
proved, and nothing may use `Sound`.** It is the design of explore/auto/DESIGN.md (silicon) with lists where silicon
has coal and sand.

Tests: `check.py` tests the invariant on runs of `sim.py` (38 prints), `compare.py` compares sim.py with GenBlocks tick by tick
(35 prints, 140 runs of 400 ticks, no difference), `certs.py` works out `ok` for the prints of the banks (32 dry prints
of class 1 and 1\* as TABLE.md says; the exception is listed below), `tests/model/gen-auto.bend` has nine prints
that pass and six cases that must not.

## Where things are

| file | what |
| --- | --- |
| `model/GenAutoCert.bend` | the certificate (`Cert`, `Line`, `Lip`, `Spot`), belt numbers, and all sums: `line_ok`, `out_ok`, `small`, `clock_ok` |
| `model/GenMoves.bend`, `GenLuck`, `GenPhaseEnd`, `GenPhaseLag` | proved, from claude/bend2-genphase 5ce69d50, unchanged |
| `model/GenAutoDoor.bend` | the tests on where an item can end (`Test`, `passes`), over `GenMoves.outs` |
| `model/GenAutoOk.bend` | `ok`: recipe, blocks (`known`, `fit_at`), order (`ranks`), lines (`line_at`), outlets |
| `model/GenAutoSpot.bend` | what holds of a block in a tick: `Fit` for each spot, `Good` for all, `Queue`, the clock `Timed`, `Ties` |
| `model/GenAutoTally.bend` | sums over the spots (`Sel`, `val`, `sum`) and the limit at an outlet (`Outlet`) |
| `model/GenAutoInv.bend` | between two ticks: `Fixed`, `Front`, `Morn`, `Side`, `Stocks`, together `Inv`; the statement `Sound` |
| `model/GenAutoPay.bend` | proved: the arithmetic of an outlet |
| `explore/genauto/cert.py` | writes a print of the banks with its certificate, `cert.py NAME=session/print` |

## The measure

T: ticks of a craft, C: itemCapacity, a craft takes n of an item and makes c, k makers. All numbers are whole.

- Stock of an item: an item is T, a step of a craft n. A maker has T held + n rest, rest = T - steps. A tick of work
  lowers it by n, the end of a craft doesn't change it. A maker without the item has at most T(2n - 1).
- Rates are scaled by m: an item is mT, the makers use n owed a tick with owed <= m k.
- A line's credit h counts as stock. It grows by n owed a tick and pays for each item that comes in. `Li.Calm`: it is
  at most five items when the belt has room again; else the line is jammed, every maker is full and h is cut.
- `line_ok`: a jam is over before the credit is five items, and after a jam the stock is at least `brim`. From `brim`
  up no maker lacks the item.
- An outlet: an item counts P, a step c, both times 5 g of its maker, and P for each tick until it is open again. P is
  the least ticks of a craft, T or T - 1. Never more than P(P + 4). `out_ok`: a tick adds at most P.
- Crafts: with the game's floats some take T - 1 ticks (`short`, seen for T = 30 and 90) and some T + 1. Where the law
  asks for the goal and not for work (no toils) T + 1 must not happen. `clock_ok` works out both. A craft of T - 1
  takes one more n from the stock and gives one step more of work, so the loss is counted against work, not ticks.

## Who puts what where

**Phase conveyors** (auto, bend2-genphase; done as definitions). `Spot.Fit`, `Spot.Ties`, `Tally.val`, `Tally.Outlets` and `Inv.Front` have
the cases of `Link` and `Tail` (with `side`) and use GenPhaseEnd and GenPhaseLag. The ore of an item comes from the maker (`Spot.ore`: its
needs have an entry for every item), so `Rule` needs no field for it. A line is `Line{item, [j, far], Thru{far}}`. `Ok.known` lets the
block in. `Ok.fit_at` wants of a Link power, an item the makers use, and that its end names it (`ends_at`); of a Tail that a link reaches
it from `side` alone, no neighbour on that side, that its link names it (`links_to`), and that its neighbours lead to every maker and
nowhere else (`feeds_by`). So `Spot.Ties` holds at the start for every pair. `Ok.line_at` wants the feed to enter the Link itself.
Tests: `tests/model/gen-auto-phase.bend`, written by explore/genphase/turned.py (all four sides, eight cases that must not pass).

**Unloaders** (pyratite, bend2-genunload). `Ok.known` lets the block in and `Ok.fit_at` checks it. The stock behind it
isn't on a line: add a list of groups to `Cert` (item, the makers that give, the makers that take, the unloaders), which
is empty for today's prints, a spot for the unloader with its timer, and a `Sel` for the stock of a group. `Ok.fit_at`
wants every line to reach every maker (`feeds_all`), `Ok.lined` one line for each item: both are to say "or its group
does". `Inv.Stocks` has one bound for each line: groups get their own beside it.

**Longer lines** (metaglass, bend2-genlines). `Line.blocks` is a list already; `Ok.line_at` and `Inv.Front` accept a
list of one. Each block before the last needs a spot that names the next one. It counts in `Tally.InLine` like a head
without credit. The feed then gives to the first block (`Feeds`), and `line_ok` is to take the list: a jam has to clear
through all blocks, the brim counts what they hold. Routers and junctions are let in at `Ok.known`. If a line splits,
`heads_of` = 1 is the test to change.

**Sharper sums** (phase, bend2-gensums). For the supply only `Cert.line_ok` (with `brim`, `plenty`, `spare`), for an outlet
only `Cert.out_ok` and `limit`. The proof uses of `line_ok` just the two sentences above, and of `out_ok` that the
level stays at or below `limit`. If that needs more facts of the state, they belong in `Spot.Fit` or `Tally.Outlet`.

**A maker beside two outlets** (pulver/k5-4x3). `Make` names one outlet. A list of outlets with their g would do, with the
maker's whole pot counted at each. Not done.

## Compared with TABLE.md

`certs.py`, dry prints: all of class 1 are ok except pulver/k5-4x3 (two outlets). All of class 1\* are refused.

## Names against the silicon files

AutoSpot is GenAutoSpot, except the type `Spot` and the belt numbers (GenAutoCert). AutoTally is GenAutoTally; its sums take the maker as
`Of{mk, short}`. AutoPlan and AutoSites are GenAutoOk, their tests on doors GenAutoDoor. AutoState (`Blocks`, `Size`, `Hall`) and AutoMorn are
in GenAutoInv: `Hall` is `Aim`, whose plan holds the run's own parts, so nothing has to be carried over from the bare print.
Melt is `Make`, Melts is `Makes`; coal and sand are `held`, a list; `rest` is T - steps, one more than in silicon.

## Who ports which proof file (31 December)
Session auto: List, State, Put, Step, Count, Fire, Goes, End, Sell, and all phase conveyor files. Session recipe: the
craft clock (GenAutoRound, GenAutoClock), Tally's lemmas, Gear, Land, then Fuel, Drop, Board, Stow, Open, heads, makers,
outlets, the tick, all ticks. None of auto's files was started here.
- The lemmas of AutoTally are now in GenAutoTally itself, with the constants of the sums (`+qq: Ta.Of`) as first argument.
  With a hall `e` at hand pass `S.h_q(e)`, to be defined in GenAutoState as `Ta.Of{Sp.r_mk(h_r(e)), Sp.r_short(h_r(e))}`.
- `explore/genauto/port.py DIR/AutoX.bend > model/GenAutoX.bend` makes the first draft, that argument included.
- AutoSpot's belt_cell and melt_cell are Sp.belt_cell(c) and Sp.make_cell(mk, held, c); Pl.door_way is D.way_of.
- La.Burns and La.brimful speak of a maker's list: G.more_at(held, item), below its cap.
- AutoSums is copied unchanged from claude/bend2-auto deba92aa.
- Taken so that nobody writes a file twice.
  Done here: Oven, Outlet, Wake, Fill, Board, Refuse (a door that doesn't take the item), Full, Caps, Mute, Stow, Open, Head, Flow,
  Run, Roll, Gives (AutoBooks), Meal, Melt, Craft (the three things a maker's clock can do), Cooks (a maker's whole turn).
  Done by auto: Drop, Shut, Goes, Tie, Kin, Paid, Sell, Sold, Feed, Phase, Thru, Firm and Scene (AutoScene), Tall, Level, Inlet, Hop.
  Next here: Doze, Rolls, Visit, Turn, Work, Day, Ride, Any, Dress, Sites.
  Next for auto, if it agrees: Night, Gauge, Morn, Exit, Intake, Fed, then Start, Keep, Ports.
- **The work of a turn** (`w` in Meal, Craft, Cooks). A craft that ends a tick early does two steps of work in one tick, one that takes a tick
  more does one. `Meal.Eaten` says for a turn of work w: every used item's line falls by at most m need w and never grows; the goal's worth
  grows by count w (where late is 0); w is at most 1 + short. `Cooks.cooks_is` gives `Eaten` for the real update.
- `Cooks.Site` is what `cooks_is` wants to know of the maker; `Craft.Keen` in it is what is checked of the recipe.
- `Stow.Room` is Fuel in two forms: a further item for a belt that is awake costs no update, so a craft may give any number.
- `explore/genauto/port2.py DIR/AutoX.bend` runs autoport.py and then rewrites worth, owed, the goal, the sums' argument and
  the list `held`. Drop and Board passed as it wrote them.
- **Bank.** `Inv.Stocks` bounds stock + bank for each line, and `Inv.Inv` has the list `bs` of the banks. `Inv.Bank` says a line of
  one block, or of a phase conveyor and its end, has 0; a longer line gets its own case there (GenLineBank, GenLineSum.long_ok).
- `Ok.tight` (new, beside `line_ok`): with one maker short of the item, line and makers have less than `brim` (`Ok.caps`). `Cert.plenty`
  asks for one tick more than before, as a craft with the game's floats may take T + 1 ticks, and for one more still where a craft may end a
  tick early (`short`). All prints of tests/model/gen-auto*.bend still pass; certs.py gives the same table as before (computed).
