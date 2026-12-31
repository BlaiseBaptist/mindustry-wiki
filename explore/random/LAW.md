# What "keeps up" means when the output is drawn at random

The law is `works` in model/RandLaw.bend. Decision: **a law for every sequence of draws**, not for the average.

For every supply that doesn't fall behind its guaranteed rate, every start, both timings and **every sequence of draws**, up to one constant c for all runs:

1. the machines do the work that is asked for (counted in ticks of crafting, so a machine that waits because it is full counts against the print);
2. of every item, what comes out is at least what was drawn, less c;
3. an outlet for the goal gives nothing else, an outlet for the rest never gives the goal, and there is no fault.

## Why not the average

- With independent draws, every finite sequence comes up again and again, with probability 1. If some sequence stops a machine for a while, the print loses that time
  over and over, for ever. So a print that is right "on average" and jams on some sequence makes less than the full rate.
- The law needs no chances, so it is about the print alone, and can be proved by going through states.
- The average follows by counting: `mean` in model/RandMean.bend. If in a run the item was a share a/b of the draws up to d, then a/b of the full rate came out, up to a
  constant. That d stays small against the run is the law of large numbers; it is about the game's random numbers and is left outside.

## Edge cases

- *A request for an item.* p of 12/7 a second is what one separator gives on average (copper 5/12: 0.714/s). The request is turned into crafts first; the calculator
  does the same. Below full rate the law asks only for the crafts that are needed.
- *Only one item for a long time.* Allowed. So the way out for each item has to carry the full rate of all machines, not its share. This is what makes sorted prints larger.
- *The other items.* They need a way out too, or the machine is full of them after at most 10 (20) crafts. A print with an outlet only for the goal is never right.
- *Sorted or mixed.* A request says which (`goal`: Some item or None). For one goal the calculator wants sorted outlets.
- *An item thrown away.* Can't happen: a machine is full in total before it is full of one item.
- *Outside takes everything.* The law's outlets go into something that always takes items, as in Rule.bend. If the belt for the rest is full, a separator stops, whatever the print.
- *Two machines.* Their draws are independent, and the law allows any pair of sequences, so also all machines alike.
- *The seed.* The game's own numbers are one of the sequences, so the place on the map doesn't matter.

## What doesn't depend on the choice

- From every state the print can get into, whatever is drawn next, the machines work on in the next tick (the tables behind RandMixedOne, RandPairOne and
  RandSortedOne0 to 3). No sequence of draws jams these prints. A law about the average would need that just the same.
- A print needs as many separators as the work takes: `needs` in model/RandWork.bend. It uses only that a machine does one tick of work a tick.
- The size limits (RandSize, RandTwoSize) use only what a legal print is.
