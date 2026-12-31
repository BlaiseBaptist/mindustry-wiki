# Which prints can get their proof from one law with a certificate

The law planned here is `GenAuto.sound`, the silicon law `Auto.sound` for any recipe. This table says what it would cover.
**Nothing here is proved.** `classify.py` follows every item through a print and works out the sums of explore/auto/DESIGN.md with the
recipe's own numbers. `check.py` tests the invariants on random runs. The prints are read at the commits in `banks.txt`.

## Classes

| class | what it means | prints | no hand proof, done or nearly done |
| --- | --- | ---: | ---: |
| 1 | covered | 27 | 7 |
| 1 +4 | covered, a liquid comes in | 11 | 6 |
| 1 +out | covered, a liquid goes out | 2 | 1 |
| 1\* | layout fits, sums do not | 8 | 5 |
| 1\* +4 | the same, a liquid comes in | 8 | 6 |
| 1+ | longer line | 1 | 1 |
| 1+ +out | longer line, a liquid goes out | 7 | 6 |
| 1+ +4 +out | longer line, liquids in and out | 2 | 1 |
| 2 | shared block | 5 | 5 |
| 2 +4 | shared block, a liquid comes in | 1 | 1 |
| 3 | unloader | 36 | 36 |
| 3 +4 | unloader, a liquid comes in | 1 | 1 |
| 3 +out | unloader, a liquid goes out | 5 | 5 |
| 3 +4 +out | unloader, liquids in and out | 3 | 3 |
| none | another law | 16 | 13 |

- **1**: each item has one line, from which it reaches every maker, only through sorters and gates; the goal goes straight to belts that lead out.
- **1\***: laid out like 1, but the sums don't work out: an outlet has too little time to spare, or the stock says too little. The invariant would have to be sharper.
- **1+**: a line of several blocks (belts, routers, a junction) before the makers. **2**: goal and supply share a block. **3**: an unloader draws supply or goal.
- **+4**: a liquid comes in from outside, so `GenWet` turns the claim into one about the items. **+out**: the goal is a liquid, so only the supply half and the makers' work are needed (`GenPour`).
- **none**: two kinds of maker, or a maker that draws at random. Both need another law.

A print of class 3 or 2 may have more than one problem; the table lists all of them. A way named here may never be taken in the game.

## What follows

1. **Class 1 first, with the prints whose maker takes no item (+4) right behind.** Those need no new invariant: the supply half falls away. This brings
   the spore prints for 1 to 6 machines, and with titanium outlets the coal prints for 1 to 6.
2. **Then class 3, before class 2.** It has 45 prints, class 2 has 6. From three machines on nearly every best print has an unloader.
3. Then 1+ (10 prints, most of them for oil), and class 2 last.

- **Most of class 1 is already proved by hand.** What the law adds there: pyratite/k2-4x3, pulver/k5-4x3, blast/k3-6x3, blast/k4-6x4, multi/crucible-k1-5x3, tricks/k2-4x3, tricks/k2-6x2, fluids/spores-k2-4x3, fluids/spores-k3-6x3, fluids/spores-k4-6x4, fluids/spores-k4-8x3, fluids/spores-k5-6x5, fluids/spores-k6-7x5, fluids/slag-k2-3x2.
- **Cheap way into class 1:** titanium instead of plain belts at one to three outlets, 2 dearer each, brings in all coal prints and the metaglass prints for 2, 3 and 4
  kilns (the last two are the "fast" ones that session metaglass proved). The size, and so the score, stays the same; the cost isn't the least.
- **Kilns, centrifuges and presses:** with the game's floats some of their crafts take one tick less (`crafts.py`: 29 for 30, 89 for 90). So an outlet with no time to
  spare can't be covered by this invariant, and "outlet 30/30" is 1\*. The silicon law doesn't have this case.
- **Phase with two weavers** misses by 10 steps of work in the stock of sand. It is proved by hand; four weavers miss by 240, which needs another idea.

## Who can stop

Hand proofs of "keeps up" that the law will cover, once it exists:

| session | leave to the law | go on by hand |
| --- | --- | --- |
| fluids | coal and spores from the 4x3 up to six machines (coal with titanium outlets), slag with two melters | the two spore presses it is at; oil and cryofluid for two are 1+ and come later |
| pulver2 | the 4x3 for five | from six on it is class 3: wait for its design |
| blast | the 6x4 for four mixers, the 6x3 of cost 170 | the 4x3 with its own pyratite (two kinds of maker) |
| pyratite | the cheaper 4x3 of cost 169 | three and more are class 3: wait for its design |
| multi | the 5x3 for one crucible, up to 5.33/s | the 3x4 and two crucibles: their outlets are too tight |
| plast | - | finish two compressors, it is at the last steps |
| metaglass, phase, surge | nothing left in class 1 | four weavers miss the sums; five and six kilns, three weavers, three surge smelters are class 3: wait |
| graphite, pulver | - | **go on**: three presses and three pulverizers are the two smallest prints of class 3, and their proofs show what its certificate must hold |

## Tested

`check.py`: 38 prints, 16 runs of 9000 ticks each, both timings, random orders and lumps with pauses: every invariant held.
It fails, as it should, with demand over the makers' rate, with outlet entries counted too cheaply, and with the level for "full" set too low.
Not tested: that `sim.py` runs like `GenBlocks`, print by print. It is `explore/auto/sim.py` with the recipe as data.

## The prints

sums: for each item by how many steps of work a full line stands above a starved maker (over 0 is needed), and for each outlet the ticks its entries take
in the time of one craft. "Proved by hand" is what the session says about its own branch; I didn't check those verdicts.

| print | makers | class | why, and what is missing | sums | proved by hand |
| --- | ---: | --- | --- | --- | --- |
| graphite/k1-3x2 | 1 | 1 | - | coal 259; outlet 15/90 | PressFirst.one_press |
| graphite/k2-5x2 | 2 | 1 | - | coal 170; outlet 30/90 | PressFirst2.two_presses |
| graphite/k3-8x2 | 3 | 3 | coal reaches 2 of 3; unloader draws goal and supply | - | - |
| graphite/k4-5x4 | 4 | 2 | coal through 3 blocks; coal parts on its way; supply through router; goal and supply share router@2,3, router@2,2; stock of coal says too little (-20) | - | - |
| graphite/k5-6x4 | 5 | 3 | coal reaches 3 of 5; unloader draws goal and supply | - | - |
| graphite/k6-5x6 | 6 | 2 | coal through 3 blocks; coal parts on its way; supply through junction, router; goal and supply share router@2,1, junction@2,2; stock of coal says too little (-210) | - | - |
| fluids/coal-k1-4x2 | 1 | 1 +4 | - | outlet 15/30 | FluidPodFirst |
| fluids/coal-k2-4x3 | 2 | 1* +4 | outlet conveyor@1,2: 40 ticks needed, 30 there | outlet 40/30 | - |
| fluids/coal-k2-6x2 | 2 | 1* +4 | outlet conveyor@2,1: no time to spare, and a craft can be a tick shorter | outlet 30/30 | FluidTwinFirst |
| fluids/coal-k3-6x3 | 3 | 1* +4 | outlet conveyor@4,2: 40 ticks needed, 30 there | outlet 40/30; outlet 15/30 | - |
| fluids/coal-k4-6x4 | 4 | 1* +4 | outlet conveyor@5,2: 40 ticks needed, 30 there; outlet conveyor@0,2: 40 ticks needed, 30 there | outlet 40/30; outlet 40/30 | - |
| fluids/coal-k4-8x3 | 4 | 1* +4 | outlet conveyor@6,2: 40 ticks needed, 30 there; outlet conveyor@1,2: 40 ticks needed, 30 there | outlet 40/30; outlet 40/30 | - |
| fluids/coal-k5-6x5 | 5 | 1* +4 | outlet conveyor@5,3: 40 ticks needed, 30 there; outlet conveyor@0,2: no time to spare, and a craft can be a tick shorter; outlet conveyor@4,0: 40 ticks needed, 30 there | outlet 40/30; outlet 30/30; outlet 40/30 | - |
| fluids/coal-k6-7x5 | 6 | 1* +4 | outlet conveyor@4,4: no time to spare, and a craft can be a tick shorter; outlet conveyor@0,2: no time to spare, and a craft can be a tick shorter; outlet conveyor@4,0: no time to spare, and a craft can be a tick shorter | outlet 30/30; outlet 30/30; outlet 30/30 | - |
| fluids/cryofluid-k1-4x2 | 1 | 1+ +4 +out | titanium through 2 blocks; goal is a liquid | titanium 949 | FluidFirst |
| fluids/cryofluid-k2-5x3 | 2 | 1+ +4 +out | titanium through 4 blocks; titanium parts on its way; supply through router; goal is a liquid | titanium 830 | - |
| fluids/cryofluid-k3-6x4 | 3 | 3 +4 +out | titanium reaches 2 of 3; titanium through 4 blocks; supply through router; unloader draws supply; goal is a liquid | - | - |
| fluids/cryofluid-k3-8x3 | 3 | 3 +4 +out | titanium reaches 1 of 3; unloader draws supply; goal is a liquid | - | - |
| fluids/cryofluid-k4-6x5 | 4 | 3 +4 +out | titanium reaches 2 of 4; titanium through 2 blocks; supply through router; unloader draws supply; goal is a liquid | - | - |
| fluids/oil-k1-4x2 | 1 | 1+ +out | spore-pod through 2 blocks; goal is a liquid | spore-pod 149 | FluidFirst |
| fluids/oil-k2-4x3 | 2 | 1+ +out | spore-pod through 2 blocks; supply through router; goal is a liquid | spore-pod 130 | - |
| fluids/oil-k2-6x2 | 2 | 1+ +out | spore-pod through 2 blocks; supply through router; goal is a liquid | spore-pod 130 | - |
| fluids/oil-k3-6x3 | 3 | 3 +out | spore-pod reaches 2 of 3; spore-pod through 2 blocks; supply through router; unloader draws supply; goal is a liquid | - | - |
| fluids/oil-k4-6x4 | 4 | 1+ +out | spore-pod through 4 blocks; spore-pod parts on its way; supply through router; goal is a liquid | spore-pod 108 | - |
| fluids/oil-k5-6x5 | 5 | 1+ +out | spore-pod through 4 blocks; spore-pod parts on its way; supply through router; goal is a liquid | spore-pod 85 | - |
| fluids/oil-k6-7x5 | 6 | 1+ +out | spore-pod through 4 blocks; spore-pod parts on its way; supply through router; goal is a liquid | spore-pod 62 | - |
| fluids/slag-k1-2x2 | 1 | 1 +out | goal is a liquid | scrap 75 | FluidFirst |
| fluids/slag-k1-4x1 | 1 | 1+ +out | scrap through 2 blocks; goal is a liquid | scrap 75 | - |
| fluids/slag-k2-3x2 | 2 | 1 +out | goal is a liquid | scrap 74 | - |
| fluids/slag-k3-4x2 | 3 | 3 +out | scrap reaches 2 of 3; unloader draws supply; goal is a liquid | - | - |
| fluids/slag-k4-4x3 | 4 | 3 +out | scrap reaches 3 of 4; unloader draws supply; goal is a liquid | - | - |
| fluids/slag-k4-6x2 | 4 | 3 +out | scrap reaches 3 of 4; unloader draws supply; goal is a liquid | - | - |
| fluids/slag-k5-7x2 | 5 | 3 +out | scrap reaches 3 of 5; unloader draws supply; goal is a liquid | - | - |
| fluids/spores-k1-4x2 | 1 | 1 +4 | - | outlet 15/100 | FluidPodFirst |
| fluids/spores-k2-4x3 | 2 | 1 +4 | - | outlet 40/100 | - |
| fluids/spores-k2-6x2 | 2 | 1 +4 | - | outlet 30/100 | FluidTwinFirst |
| fluids/spores-k3-6x3 | 3 | 1 +4 | - | outlet 40/100; outlet 15/100 | - |
| fluids/spores-k4-6x4 | 4 | 1 +4 | - | outlet 40/100; outlet 40/100 | - |
| fluids/spores-k4-8x3 | 4 | 1 +4 | - | outlet 40/100; outlet 40/100 | - |
| fluids/spores-k5-6x5 | 5 | 1 +4 | - | outlet 40/100; outlet 30/100; outlet 40/100 | - |
| fluids/spores-k6-7x5 | 6 | 1 +4 | - | outlet 30/100; outlet 30/100; outlet 30/100 | - |
| pyratite/k1-4x2 | 1 | 1 | - | coal 635; lead 235; sand 229; outlet 15/80 | PyraAny |
| pyratite/k2-4x3-proved | 2 | 1 | - | coal 550; lead 150; sand 150; outlet 30/80 | PyraPairAny |
| pyratite/k2-4x3 | 2 | 1 | - | coal 550; lead 150; sand 150; outlet 40/80 | - |
| pyratite/k3-6x3-cost298 | 3 | 3 | coal reaches 1 of 3; lead reaches 1 of 3; sand reaches 1 of 3; unloader draws supply | - | - |
| pyratite/k3-6x3 | 3 | 3 | lead reaches 2 of 3; sand reaches 2 of 3; coal reaches 2 of 3; goal passes conveyor@3,0; unloader draws supply | - | - |
| pyratite/k4-6x4 | 4 | 3 | lead reaches 2 of 4; sand reaches 2 of 4; coal reaches 2 of 4; goal passes conveyor@3,2; unloader draws supply | - | - |
| pyratite/k5-7x4 | 5 | 3 | lead reaches 2 of 5; sand reaches 2 of 5; coal reaches 2 of 5; unloader draws goal and supply | - | - |
| pyratite/k6-7x5 | 6 | 3 | lead reaches 3 of 6; sand reaches 3 of 6; coal reaches 2 of 6; goal passes junction@0,4; unloader draws goal and supply | - | - |
| phase/k1-4x2 | 1 | 1 | - | thorium 649; sand 115; outlet 15/120 | WeaverAny |
| phase/k2-4x3-proved | 2 | 1* | stock of sand says too little (-10) | thorium 530; sand -10; outlet 30/120 | WeaverPairAny |
| phase/k2-6x2 | 2 | 1* | stock of sand says too little (-10) | thorium 530; sand -10; outlet 30/120 | - |
| phase/k3-6x3 | 3 | 3 | thorium reaches 1 of 3; sand reaches 2 of 3; thorium through 2 blocks; sand through 2 blocks; supply through junction; goal passes junction@1,2; unloader draws goal and supply | - | - |
| phase/k4-6x4 | 4 | 1* | stock of sand says too little (-240) | thorium 280; sand -240; outlet 40/120; outlet 40/120 | - |
| phase/k5-7x4 | 5 | 3 | thorium reaches 2 of 5; sand reaches 3 of 5; unloader draws goal and supply | - | - |
| phase/k6-7x5 | 6 | 3 | thorium reaches 2 of 6; sand reaches 3 of 6; unloader draws goal and supply | - | - |
| metaglass/k1-4x2 | 1 | 1 | - | lead 229; sand 229; outlet 15/30 | KilnAny |
| metaglass/k2-2x6 | 2 | 1* | outlet conveyor@1,2: no time to spare, and a craft can be a tick shorter | lead 200; sand 200; outlet 30/30 | KilnPairAny |
| metaglass/k3-6x3-fast | 3 | 1 | - | lead 165; sand 165; outlet 25/30; outlet 15/30 | KilnTrioAny |
| metaglass/k3-6x3 | 3 | 1* | outlet conveyor@4,2: 40 ticks needed, 30 there | lead 165; sand 165; outlet 40/30; outlet 15/30 | - |
| metaglass/k4-6x4-fast | 4 | 1 | - | lead 130; sand 130; outlet 25/30; outlet 25/30 | KilnFourAny |
| metaglass/k4-6x4 | 4 | 1* | outlet conveyor@5,2: 40 ticks needed, 30 there; outlet conveyor@0,2: 40 ticks needed, 30 there | lead 130; sand 130; outlet 40/30; outlet 40/30 | - |
| metaglass/k5-7x4 | 5 | 3 | lead reaches 2 of 5; sand reaches 3 of 5; unloader draws goal and supply | - | - |
| metaglass/k6-7x5 | 6 | 3 | lead reaches 2 of 6; sand reaches 3 of 6; unloader draws goal and supply | - | - |
| pulver/k1-3x1 | 1 | 1 | - | scrap 315; outlet 15/40 | PulvFirst |
| pulver/k2-4x1 | 2 | 1 | - | scrap 270; outlet 30/40 | PulvFirst2 |
| pulver/k3-7x1 | 3 | 3 | scrap reaches 2 of 3; unloader draws supply | - | - |
| pulver/k4-4x2 | 4 | 1 | - | scrap 180; outlet 30/40; outlet 30/40 | PulvManyUp |
| pulver/k5-4x3 | 5 | 1 | - | scrap 135; outlet 30/40; outlet 40/40; outlet 40/40 | - |
| pulver/k6-4x3 | 6 | 3 | scrap reaches 3 of 6; unloader draws supply | - | - |
| pulver/k6-6x2 | 6 | 3 | scrap reaches 4 of 6; unloader draws supply | - | - |
| pulver/k7-7x2 | 7 | 3 | scrap reaches 4 of 7; unloader draws supply | - | - |
| pulver/k8-4x4 | 8 | 3 | scrap reaches 3 of 8; unloader draws supply | - | - |
| pulver/k9-6x3 | 9 | 3 | scrap reaches 5 of 9; unloader draws supply | - | - |
| pulver/k10-5x4 | 10 | 3 | scrap reaches 3 of 10; unloader draws supply | - | - |
| pulver/k11-7x3 | 11 | 3 | scrap reaches 4 of 11; unloader draws supply | - | - |
| pulver/k12-8x3 | 12 | 3 | scrap reaches 5 of 12; unloader draws supply | - | - |
| blast/chain1-4x3 | 2 | none | two kinds of maker | - | - |
| blast/chain1-6x2 | 2 | none | two kinds of maker | - | - |
| blast/k1-4x2 | 1 | 1 | - | pyratite 629; spore-pod 629; outlet 15/80 | BlastAny |
| blast/k2-2x6 | 2 | 1 | - | pyratite 550; spore-pod 550; outlet 30/80 | BlastPairAny |
| blast/k3-6x3-fast | 3 | 1 | - | pyratite 465; spore-pod 465; outlet 25/80; outlet 15/80 | BlastTrioAny |
| blast/k3-6x3 | 3 | 1 | - | pyratite 465; spore-pod 465; outlet 40/80; outlet 15/80 | - |
| blast/k4-6x4 | 4 | 1 | - | pyratite 468; spore-pod 380; outlet 40/80; outlet 40/80 | - |
| blast/k5-7x4 | 5 | 3 | spore-pod reaches 2 of 5; pyratite reaches 3 of 5; unloader draws goal and supply | - | - |
| blast/k6-7x5 | 6 | 3 | pyratite reaches 2 of 6; spore-pod reaches 3 of 6; unloader draws goal and supply | - | - |
| surge/k1-5x3 | 1 | 1 | - | copper 339; lead 214; titanium 589; silicon 339; outlet 15/75 | SurgeAny |
| surge/k2-6x4-cheap | 2 | 2 | lead through 2 blocks; titanium through 2 blocks; supply through router; goal and supply share router@2,3 | - | - |
| surge/k2-6x4 | 2 | 1 | - | copper 265; lead 140; titanium 515; silicon 265; outlet 30/75 | SurgePairAny |
| surge/k2-8x3 | 2 | 3 | copper reaches 1 of 2; lead reaches 1 of 2; titanium reaches 1 of 2; silicon reaches 1 of 2; copper through 2 blocks; lead through 2 blocks; titanium through 2 blocks; supply through junction; goal passes junction@7,0; unloader draws supply | - | - |
| surge/k3-6x6 | 3 | 3 | copper reaches 1 of 3; lead reaches 1 of 3; titanium reaches 1 of 3; silicon reaches 1 of 3; silicon through 2 blocks; supply through junction; goal passes junction@5,0; unloader draws goal and supply | - | - |
| plast/k1-2x4 | 1 | 1 +4 | - | titanium 169; outlet 15/60 | PlastFirst |
| plast/k2-4x3 | 2 | 1 +4 | - | titanium 110; outlet 30/60 | all ticks done |
| plast/k3-5x4 | 3 | 2 +4 | titanium through 5 blocks; titanium parts on its way; supply through router; goal and supply share router@3,2, bridge-conveyor@3,3, bridge-conveyor@0,3, router@4,2 | - | - |
| plast/k5-6x5 | 5 | 3 +4 | titanium reaches 3 of 5; titanium through 2 blocks; supply through junction; goal passes junction@5,2; unloader draws goal and supply | - | - |
| multi/crucible-k1-3x4 | 1 | 1* | outlet conveyor@-1,3: 120 ticks needed, 90 there | coal 490; sand 265; pyratite 2515; outlet 120/90 | MultiCruAny, up to 4 of 4.5 |
| multi/crucible-k1-5x3 | 1 | 1 | - | coal 484; sand 259; pyratite 2509; outlet 80/90 | - |
| multi/crucible-k2-6x4-one-out | 2 | 1* | outlet titanium-conveyor@2,3: 200 ticks needed, 90 there | coal 395; sand 170; pyratite 2420; outlet 200/90 | - |
| multi/crucible-k2-6x4-to-9.33 | 2 | 2 | coal through 2 blocks; sand through 2 blocks; pyratite through 2 blocks; supply through junction; two supplies share junction@5,0; goal and supply share junction@5,0; outlet conveyor@2,3: 320 ticks needed, 90 there | - | - |
| multi/crucible-k2-6x4 | 2 | 2 | coal through 2 blocks; sand through 2 blocks; pyratite through 2 blocks; supply through junction; two supplies share junction@5,0; goal and supply share junction@5,0; outlet conveyor@2,3: 320 ticks needed, 90 there; outlet conveyor@1,3: 120 ticks needed, 90 there | - | - |
| multi/crucible-k2-8x3 | 2 | 1+ | coal through 3 blocks; supply through junction; goal passes junction@3,0 | coal 395; sand 170; pyratite 2420; outlet 80/90 | - |
| multi/press-k1-3x4 | 1 | 1* +4 | outlet conveyor@-1,3: no time to spare, and a craft can be a tick shorter | coal 135; outlet 30/30 | MultiAny |
| random/disassembler-1-mixed-4x3 | 1 | none | makes items at random | - | - |
| random/disassembler-1-sorted-5x3 | 1 | none | makes items at random | - | - |
| random/disassembler-2-mixed-6x4 | 2 | none | makes items at random | - | - |
| random/disassembler-2-sorted-6x4 | 2 | none | makes items at random | - | - |
| random/separator-1-mixed-4x2 | 1 | none | makes items at random | - | own law |
| random/separator-1-sorted-4x2 | 1 | none | makes items at random | - | own law |
| random/separator-2-mixed-6x2 | 2 | none | makes items at random | - | own law |
| random/separator-2-sorted-4x3 | 2 | none | makes items at random | - | - |
| random/separator-3-mixed-6x3 | 3 | none | makes items at random | - | - |
| random/separator-3-sorted-7x3 | 3 | none | makes items at random | - | - |
| random/separator-3-sorted-10x2 | 3 | none | makes items at random | - | - |
| random/separator-4-mixed-6x4 | 4 | none | makes items at random | - | - |
| random/separator-5-mixed-6x5 | 5 | none | makes items at random | - | - |
| random/separator-6-mixed-7x5 | 6 | none | makes items at random | - | - |
| tricks/k2-2x6-cost127 | 2 | 1 | - | coal 270; sand 70; outlet 30/40 | AutoPrints |
| tricks/k2-4x3 | 2 | 1 | - | coal 270; sand 70; outlet 25/40 | - |
| tricks/k2-6x2 | 2 | 1 | - | coal 270; sand 70; outlet 20/40 | - |
| tricks/k3-6x3-cost185 | 3 | 1 | - | coal 225; sand 25; outlet 40/40; outlet 15/40 | AutoPrints |
| tricks/k3-6x3 | 3 | 1 | - | coal 225; sand 25; outlet 25/40; outlet 15/40 | AutoPrints |
| tricks/k3-9x2 | 3 | 3 | coal reaches 2 of 3; sand reaches 2 of 3; unloader draws goal and supply | - | - |
| tricks/k4-6x4-cost277 | 4 | 1 | - | coal 180; sand 8; outlet 40/40; outlet 40/40 | AutoPrints, quick check |
| tricks/k4-6x4 | 4 | 3 | coal reaches 2 of 4; sand reaches 3 of 4; sand through 3 blocks; unloader draws goal and supply | - | - |
| tricks/k5-7x4 | 5 | 3 | coal reaches 2 of 5; sand reaches 3 of 5; unloader draws goal and supply | - | - |
| tricks/k6-7x5 | 6 | 3 | coal reaches 3 of 6; sand reaches 4 of 6; sand through 2 blocks; supply through junction; goal passes junction@11,13; unloader draws goal and supply | - | - |
| tricks/k6-8x4-eight-top | 6 | 3 | coal reaches 2 of 6; sand reaches 2 of 6; unloader draws goal and supply | - | - |
| tricks/k6-8x4-eight | 6 | 3 | coal reaches 2 of 6; sand reaches 2 of 6; goal passes router@2,0; unloader draws goal and supply | - | - |
| tricks/k7-8x5 | 7 | 3 | coal reaches 3 of 7; sand reaches 3 of 7; unloader draws goal and supply | - | - |
| tricks/k8-9x5 | 8 | 3 | coal reaches 2 of 8; sand reaches 3 of 8; goal passes junction@10,11, router@9,11; unloader draws goal and supply | - | - |
| tricks/k9-10x5 | 9 | 3 | coal reaches 2 of 9; sand reaches 3 of 9; unloader draws goal and supply | - | - |
| tricks/k10-10x6-cost994 | 10 | 3 | coal reaches 2 of 10; sand reaches 3 of 10; sand through 2 blocks; supply through junction; two supplies share armored-conveyor@15,11; goal and supply share armored-conveyor@15,11; unloader draws goal and supply | - | - |
| tricks/k10-10x6 | 10 | 3 | coal reaches 2 of 10; sand reaches 3 of 10; goal passes router@11,14, titanium-conveyor@9,12; unloader draws goal and supply | - | - |
