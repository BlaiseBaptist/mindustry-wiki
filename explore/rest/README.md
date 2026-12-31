# What is left of Last: programs and results (computed, not proved)

- columns/: search's program with two stronger conditions: each smelter has an idle tile in a node's reach, and a plastanium conveyor takes only if it loads.
  `cargo build --release; target/release/columns A|B|C [up]`, a few seconds each. `up`: the other placement order of two trays. `one`: one coal and one sand inlet.
  `cross`: a crossed inlet (nothing is left). A tray that faces a smelter hands its silicon over. Results: results/dock?.txt
- runs/: tap2.rs, dump.rs, power.rs are earlier stages of it. cases.py runs Last.refuted (claude/bend2-last) on views, times.py finds the first fault with
  shuffled tiles, shapes.py groups what is left. They have scratch paths in them and need model/Last.bend beside the other model files.
- results/left.txt.gz: the 16,096 views the tap law leaves. near.txt.gz: the 1,636 with a node in reach, one of each mirrored pair.
- results/refuted.txt.gz: `cases.py` on near.txt, complete: 2,978 designs (each view with each choice of gates). First number, a sum: 1 starved, 2 a leaking end, 4 a run that
  faults; 0 would be a design that passes. There is none. Second number: which gates are underflow gates. One tile order each, so this is no proof.
- results/one_inlet.txt: what the tap law leaves with `one`: 336 views of B, 48 of C. runs/single.py picks them from another list.
- results/gates.txt: the 472 views with an underflow gate. times1.txt: ticks to the first fault for 40 of them, five starting positions each.
- gen/gen_tap.py wrote parts of model/Tap*.bend. The Bend files are the source now.
