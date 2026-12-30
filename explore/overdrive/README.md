# Overdriven machines and prints with generators

A simulator for Mindustry v160.9 with time scale, power graphs, generators and liquids, compared with the real game
after every tick, and a search for small prints on top of it. The rules are written down in
[model/POWER.md](../../model/POWER.md), the results in [RESULTS.md](RESULTS.md).

    cargo build --release
    target/release/overdrive fuzz 0 500 600 > cases.txt      # random prints 0..499, 600 ticks each
    sh game/run.sh cases.txt                                 # the same in the game, tick by tick
    target/release/overdrive search silicon:2+p 4x4 1 20     # one seed, 20 seconds; the print goes to found/
    python3 plain.py found/silicon-2-p-4x4.json > p.txt
    target/release/overdrive test p.txt 24 24000 each        # 24 hard tests of 24,000 ticks
    target/release/overdrive export 4 6000 p.txt > cases.txt # the first 4 of them, for the game

`vendor/server-release.jar` is the game's server file. `blocks.tsv` holds every number, written from the game by
`game/Blocks.java`.

**Specs.** `silicon:3+p`: 3 smelters and a projector; `+pp` with phase fabric, `+d` a dome, nothing for a plain print; also
`graphite`, `metaglass`, `pyratite` or a block's name. The rate asked for is all the machines can do, with the boost that
lasts (60 * boost + 1) / 61. `gen:NAME:N:FUEL`: generators for the grid at full load. `own:K:NAME:N`: silicon with its own generators.

**A hard test** has supply that never falls behind its rate but comes in lumps of up to 12 and stops in between, or
1.03, 1.3 or 3 times as much; a random order of neighbors, a random order of building; projectors that start at another
moment; one to three belts outside. A print passes if in the second half no more than a dozen items are missing, nothing
foreign comes out, and nothing is short of power (generators at full load: no more missing than a dozen items' power).
Known prints get the marks they had: the proved and tested ones pass, `k10-10x6` and `k6-8x4-eight-top` fail.

**The search** anneals over the whole layout: first it counts what can reach what, and only when everything can does it
simulate. Finding nothing in a box says nothing about the box. `jobs.py` runs lists of boxes, smallest first.

An inlet of over 11/s has to be a phase conveyor (30/s). Prints have one small power node. A large one never helped:
every print here is within 6 tiles and 10 links of a small node, which is 3 tiles smaller.
