# Cheaper prints for one and two smelters

A search and a simulator of model/Blocks.bend (`src/sim.rs`, every tick in 32-bit numbers as there), and the scripts that write two of the
Bend files. Nothing here is a proof.

- `cost K REST LO [orders] [turned]`: all designs of 8 (K = 1) or 12 tiles (K = 2) with K smelters, whose other blocks cost at most REST, at LO
  coal per 1200 ticks. `orders`: every order of the tiles; `turned`: the turned boxes. It drops designs in which coal or
  sand can't reach a smelter, then those that stop or leak in a flood, then those that a set of hostile arrivals breaks.
- `cost probe`: the print of cost 126 with coal at the gate, 240 hostile runs of 30,000 ticks for each rate, gate and timing,
  with other neighbor orders in all but the first eight.
- `cost edge over|under coal|sand N0 N1 D TRIES`: a short run after which that print never sells again. N0 / D and N1 / D items a
  tick are guaranteed on the conveyor and at the gate. The four runs used are in `edges/`; the search has threads, so it may find others.
- `edges.py` writes model/Edges.bend from `edges/`. `loads.py` writes the lists in model/Loads.bend.
- `adversary.txt`: the same print in `sim2 adversary` of claude/bend2-check 05d5781, made on its own from the game's code:
  `sim2 adversary --timing T --ask R --count 100 --stages 4`. The first word is the gate.
