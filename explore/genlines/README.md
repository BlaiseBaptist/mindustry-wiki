# Longer lines: what a certificate has to know when an item passes several blocks

For the general law of explore/genauto/DESIGN.md. **The law isn't proved, and nothing here may use it.** What is proved is the arithmetic
in `model/GenLinePay`, `GenLineBank` and `GenLineTies`; that real blocks keep these numbers is only tested, with `check.py`.

## The invariant

Follow one item from the inlet to the makers. Each block hands to one or more targets, and no block gets the item from two sides: a tree.
Count in steps of work: k makers do k steps a tick, an item is worth q = T / n. A block has

- `cap`, the items it can hold, and `lag`, the ticks from "a target is open" to "it has room again" when its items had time to go through;
- `rest`: how low its debt can go. A target's rest is lag x k lower than that of the block before it. None may be under 0;
- `debt`: k less each tick, down to rest, and q more for each item that comes in. "At rest" means that its items had time to go through.

1. **Between a block and each target:** `debt(target) + k lag <= debt(block) + q x free places`. A tick, an item that comes in and an item that
   goes on keep it (`GenLineTies.ties_tick`, `ties_came`, `ties_went`, `ties_left`: proved for every tree). So a full block at rest has targets at rest.
2. **A block at rest that refuses is full, and so is all behind it.** A target that had been open would have taken an item, and after `lag`
   ticks the block would have room. Only what the makers did in those lag + 1 ticks is missing. So the stock is at least
   F = all makers full + all blocks full - the sum over the blocks of (makers behind it) x (lag + 1).
3. **A maker without the item:** the stock is at most `low` = q (C (k - 1) + n - 1 + all caps).
4. **The credit** stays as in the frame, at most five items. What goes over while the first block is only busy is put in a bank, and
   an item that comes in is paid from the bank when the credit doesn't do. At rest, what goes over is lost and the bank is filled to
   its most. Then stock + credit + bank grows by what is owed and falls by what is worked, or it is as high as after a jam (`GenLineBank`, proved).

So a print passes if **F - low > k**. The lags cost next to nothing (one step for each maker and tick), so a line may be long.
`GenLineSum.long_ok` is this sum for the kernel; `tests/model/gen-lines.bend` has it for all lines below that pass, exact to the last unit.

| block | cap | lag | |
| --- | ---: | ---: | --- |
| belt | 3; 2 if filled only from the side | 5; plain 12 | |
| router | 1 | 1; 9 in front of a router or gate | |
| junction, one lane | 6 | 1 | |
| phase conveyor that sends / its end | 10 / 10 | 2 / 1 | |
| bridge that sends: its store / its link | 10 / 14 | 1 / 6 or more | the link passes 14 items in 74 ticks: 14 q must be 75 k or more |

A lane that leads to no maker (behind a router) can swallow items: its cap counts in `low`, not in F.

## Which prints pass

| print | makers | class in TABLE.md | supply passes | spare (needed: over) |
| --- | ---: | --- | --- | --- |
| fluids/cryofluid-k1-4x2 | 1 | 1+ | yes | titanium 1054 (1) |
| fluids/cryofluid-k2-5x3 | 2 | 1+ | yes | titanium 933 (2) |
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
| fluids/oil-k5-6x5 | 5 | 1+ | no: the bridge is too slow for the whole line | - |
| graphite/k4-5x4 | 4 | 2 | no: a circle of routers | - |
| graphite/k6-5x6 | 6 | 2 | no: the sum, and a router shared with the goal | coal -314 (6) |
| plast/k3-5x4 | 3 | 2 | no: a circle of routers | - |
| surge/k2-6x4-cheap | 2 | 2 | no: a router shared with the goal | copper 288, lead 108, titanium 538, silicon 288 (2) |

"spare" is F - low in steps of work; more than k is needed. Every line was tested in 16 runs of 9000 ticks: both timings, random neighbour and
update orders, steady supply, lumps, long pauses, twice the supply, and in half of the runs makers that stand still at random.

## Why the others don't

- **fluids/oil-k5-6x5**: its bridge link passes an item every 5.3 ticks, and the line is counted with one every 4. Three of the five
  makers are behind it, so it does keep up; a debt that falls by the makers behind the block instead of all k would show it, but (1) then needs
  another form. With phase conveyors instead (`prints/oil-k5-6x5-phase.json`, same size, cost 469 instead of 429) it passes.
- **graphite/k6-5x6** (class 2): the goal goes through the same router as the coal, so the router waits for the goal's belt. The sum is
  under 0 and (2) fails in runs. **surge/k2-6x4-cheap** (class 2): the lead's sum works out, but a router that holds the goal refuses with
  nothing behind it full, so (2) fails.
- **graphite/k4-5x4, plast/k3-5x4** (class 2): routers pass items to each other in a circle. There is no tree, so no rest.
- **multi/crucible-k2-6x4** and its two variants, listed as class 2: they only share a junction, whose lanes don't meet. Their supply passes; their
  outlets are too tight (class 1\*).
- **multi/crucible-k2-8x3**: the supply passes. Its goal goes through a junction before the outlet belt, which `GenAutoCert.out_ok` doesn't know yet.

So class 2 does **not** fall out of the same idea, except where the shared block is a junction.

## Files

- `lines.py`: explore/genauto/sim.py with routers, junctions, bridges and several phase conveyors. `against.py` compares it with explore/sim2 of
  claude/bend2-sims (`against.txt`), `models.py` with model/GenBlocks.bend after every tick (`models.txt`, the dry prints).
- `check.py`: the invariant on runs (`check.txt`). `margin.py`: the gap between a jam and a starved maker without any invariant (`margin.txt`). Only in oil-k5-6x5 do the two overlap,
  for a credit of two items; that is why its bridge needs a sharper count.
- `wrong.py`: check.py with wrong numbers put in, which it has to notice (`wrong.txt`).
- `sums.py`: writes tests/model/gen-lines.bend. `prints/`: the print for five spore presses with phase conveyors.
