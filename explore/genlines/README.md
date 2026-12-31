# Longer lines: what a certificate has to know when an item passes several blocks

For the general law of explore/genauto/DESIGN.md. **The law isn't proved, and nothing here may use it.** What is proved is the arithmetic
in `model/GenLineServe` and `GenLineBank`; that real blocks keep these numbers is only tested, with `serve.py`.

## The invariant

Follow one item from the inlet to the makers. Each block hands to one or more targets, and no block gets the item from two sides: a tree.
Count in steps of work: k makers do k steps a tick, an item is worth q = T / n. A block has

- `cap`, the items it can hold; `through`, the ticks an item needs for its way through it; `lag`, the ticks from "a target is open" to "it has
  room again" when an item is through. An item is **due** if it is in the block for more than through + lag ticks;
- a `debt`: q more for an item that comes in, k less a tick, never under 0;
- a `loss`: (lag + 1) steps for each maker behind it, and the losses of the blocks behind it. It is what the makers do while it is slow.

Its targets are **hungry** from when together they lack more than the block's loss, until they lack no more than their own losses.

1. **Targets become hungry only while no item of the block is due.** As long as there is one, it hands on in time.
2. **While they are hungry, an item is due only while some target has a debt of k or more**, that is, while it still has enough to pass on.
3. So while they are hungry, `debt + k (through + lag) >= q x items held + the largest debt of a target`. It holds when they become hungry, since
   all items are fresh then; it stays when an item comes in or goes on; and a tick can only break it when no target has a debt of k, and then
   again all items are fresh (`GenLineServe`: `serves_fresh`, `serves_came`, `serves_went`, `serves_tick`, proved).
4. **A full block with hungry targets has a debt** of at least k (1 + lag of the block before), if `q cap >= k (through + lag + 1 + lag before)`
   (`full_owes`, proved). So it opens again in time, which gives 2 for the block before it.
5. So if the first block refuses with a debt under k, nothing on the line is hungry: **the stock is at least F** = all makers full + all blocks
   full - the loss of the first block.
6. A maker without the item: the stock is at most `low` = q (C (k - 1) + n - 1 + all caps).
7. **The credit** stays as in the frame, at most five items. What goes over while the first block has a debt is put in a bank, and an item that
   comes in is paid from the bank when the credit doesn't do. Without a debt, what goes over is lost and the bank is filled to its most. Then
   stock + credit + bank grows by what is owed and falls by what is worked, or it is as high as after a jam (`GenLineBank`, proved, with rest = 0).

So a print passes if **F - low > k**, and each block has places enough (4). Both are in `GenLineSum.long_ok` for the kernel;
`tests/model/gen-lines.bend` has it for all lines below that pass, exact to the last unit.

Real blocks have to show 1 and 2: each is about one block and its targets, never about the whole line.

| block | cap | through | lag |
| --- | ---: | ---: | ---: |
| titanium, armored belt | 3; 2 if filled only from the side | 12; side 6 | 5 |
| conveyor | 3; 2 if filled only from the side | 28; side 14 | 12 |
| router | 1 | 0 | 1; 9 in front of a router or gate |
| junction, one lane | 6 | 26 | 1 |
| phase conveyor that sends / its end | 10 / 10 | 2 / 1 | 2 / 1 |
| bridge that sends: its store / its link | 10 / 14 | 1 / 74 | 1 / 4 |

A lane that leads to no maker (behind a router) can swallow items: its cap counts in `low`, not in F.

## Which prints pass

| print | makers | class in TABLE.md | supply passes | spare (needed: over) |
| --- | ---: | --- | --- | --- |
| fluids/cryofluid-k1-4x2 | 1 | 1+ | yes | titanium 1054 (1) |
| fluids/cryofluid-k2-5x3 | 2 | 1+ | yes | titanium 935 (2) |
| fluids/oil-k1-4x2 | 1 | 1+ | yes | spore-pod 154 (1) |
| fluids/oil-k2-4x3 | 2 | 1+ | yes | spore-pod 144 (2) |
| fluids/oil-k2-6x2 | 2 | 1+ | yes | spore-pod 144 (2) |
| fluids/oil-k4-6x4 | 4 | 1+ | yes | spore-pod 86 (4) |
| prints/oil-k5-6x5-phase | 5 | new | yes | spore-pod 56 (5) |
| fluids/oil-k6-7x5 | 6 | 1+ | yes | spore-pod 26 (6) |
| fluids/slag-k1-4x1 | 1 | 1+ | yes | scrap 78 (1) |
| multi/crucible-k2-6x4 | 2 | 2 | yes | sand 93, coal 280, pyratite 2504 (2) |
| multi/crucible-k2-6x4-one-out | 2 | 1* | yes | sand 183, coal 415, pyratite 2508 (2) |
| multi/crucible-k2-6x4-to-9.33 | 2 | 2 | yes | sand 93, coal 280, pyratite 2504 (2) |
| multi/crucible-k2-8x3 | 2 | 1+ | yes | sand 183, coal 399, pyratite 2508 (2) |
| fluids/oil-k5-6x5 | 5 | 1+ | no: the bridge has too few places | spore-pod 44 (5) |
| graphite/k4-5x4 | 4 | 2 | no: a circle of routers | - |
| graphite/k6-5x6 | 6 | 2 | no: a router shared with the goal, and the sum | coal -314 (6) |
| plast/k3-5x4 | 3 | 2 | no: a circle of routers | - |
| surge/k2-6x4-cheap | 2 | 2 | no: a router shared with the goal | copper 288, lead 108, titanium 538, silicon 288 (2) |

"spare" is F - low in steps of work; more than k is needed. Every line was tested in 16 runs of 9000 ticks: both timings, random neighbour and
update orders, steady supply, lumps, long pauses, twice the supply, and in half of the runs makers that stand still at random.

## Why the others don't

- **fluids/oil-k5-6x5**: its bridge has too few places. The link holds 14 items, which last five makers 56 ticks, but an item needs 74 for its
  way. Only three of the five makers are behind it, so it does keep up; a debt that falls by the makers behind the block instead of all k may
  show it. With phase conveyors instead (`prints/oil-k5-6x5-phase.json`, same size, cost 469 instead of 429) it passes.
- **graphite/k6-5x6, surge/k2-6x4-cheap** (class 2): the supply shares a router with the goal, so an item may wait for the goal's belt. The
  router's one place lasts 7.5 and 9.4 ticks, and 21 are needed. In k6 the stock says too little as well.
- **graphite/k4-5x4, plast/k3-5x4** (class 2): routers pass items to each other in a circle. There is no tree, so no rest.
- **multi/crucible-k2-6x4** and its two variants, listed as class 2: they only share a junction, whose lanes don't meet. Their supply passes; their
  outlets are too tight (class 1\*).
- **multi/crucible-k2-8x3**: the supply passes. Its goal goes through a junction before the outlet belt, which `GenAutoCert.out_ok` doesn't know yet.

So class 2 does **not** fall out of the same idea, except where the shared block is a junction.

## Files

- `lines.py`: explore/genauto/sim.py with routers, junctions, bridges and several phase conveyors. `against.py` compares it with explore/sim2 of
  claude/bend2-sims (`against.txt`), `models.py` with model/GenBlocks.bend after every tick (`models.txt`, the dry prints).
- `serve.py`: the invariant on runs (`serve.txt`), with the stock and the credit from `check.py`. `margin.py`: the gap between a jam and a starved
  maker without any invariant (`margin.txt`). Only in oil-k5-6x5 do the two overlap, for a credit of two items.
- `wrong.py`: serve.py with wrong numbers put in, which it has to notice (`wrong.txt`).
- `sums.py`: writes tests/model/gen-lines.bend. `prints/`: the print for five spore presses with phase conveyors.
