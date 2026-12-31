# Packings of five pulverizers and more

`pack.py K W H` finds the cheapest packing of K pulverizers in a box with CP-SAT (`pip install ortools`). It has a rule for each kind of tile, not the
whole game. `try.py K FROM TO [DIR]` goes through the boxes by size and runs each packing in explore/sim2 until one stands. `tests.txt` is the
output of `../test.sh` (hostile supply, neighbour orders, building orders, lumps with pauses, the real game) for the prints.

For one to four machines it gives the same sizes and costs as the search over all designs (claude/bend2-finder).
"INFEASIBLE" for a box is computed, and only for the kinds of tile that pack.py knows: no routers, bridges, junctions, plastanium or distributors.
