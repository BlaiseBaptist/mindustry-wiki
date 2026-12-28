# window: lower bounds on print area by a transfer matrix

A print of width w (its short side) is read west to east one column at a
time. Each cut between two columns is summarised by a finite state, so the
set of all prints of width w is a finite automaton. From it we get

- `window exact w maxlen`: the exact minimum length for each smelter count
  k (k < 64) among layouts that satisfy the conditions below, with a witness;
- `window density w --cert FILE`: the best density bound over all lengths,
  as a potential certificate;
- `window check FILE`: rechecks a certificate from scratch;
- `window compare w len maxfree`: cross-checks the automaton against an
  independent brute force over whole boxes (`src/brute.rs`);
- `window table leak|noleak [kmax]`: combines everything into a lower bound
  on area for each k, over all widths 2..128.

Build with `cargo build --release`. No dependencies.

## What a layout must satisfy (necessary conditions only)

Cells are empty, smelter tiles (2x2) or belts with a direction. Conveyor and
titanium conveyor are not told apart, and power nodes are empty cells, so
these are relaxations. Every condition is implied by a working print under
the port rules P1-P7 (with k running smelters):

1. Footprints don't overlap and lie in the box (the box is the tight box).
2. Every belt has one exit: the tile it faces. Following exits, a belt ends
   at a smelter (feed belt), out of the box (silicon belt: only silicon may
   leave, P4), or nowhere (dead: a cycle, an empty tile, a head-on belt).
3. Feed: the belts ending at a running smelter form its private forest
   (nothing splits items, P6). Coal and sand reach a smelter only from
   inlets, which are belts on the edge, fed across an edge that is not their
   front (P2), and an inlet carries one item (P3). So the forest holds a coal
   inlet and a sand inlet, neither upstream of the other. Dropping belts with
   no inlet upstream, this is: **every leaf of the forest is an inlet and
   the forest has at least two leaves.**
4. Silicon: a running smelter makes silicon for ever and holds 10, a smelter
   never takes silicon, so some adjacent belt not facing it must end out of
   the box (an outlet) through belts only.
5. Power: at least ceil((k+1)/14) empty cells (nodes). A 1x1 node touches at
   most 4 smelters and has at most 10 links, one of them the grid's (P5).
   Laser range is ignored.
6. Optional **no-leak rule** (`--noleak`): a feed belt (that carries
   anything) never has a running smelter at its back or side. P6 says the
   smelter offers silicon to every adjacent belt that accepts it. A feed belt
   fed at the design's rate, below its belt speed, has room at some offer, and
   one silicon on a feed belt jams it for ever (a smelter refuses silicon).
   This is argued, not proved from the tick model; results without it are
   unconditional (given 1-5).

Results are therefore **lower bounds**: a working print satisfies 1-5 (and 6),
so its area is at least what we report. Witness layouts are not claimed to
work (no timing, no power range, no rates were checked).

## The automaton

A cut token per row says what cell (x, r) means for (x+1, r): nothing; left
half of a smelter; right half of smelter g (the next cell touches it); a
silicon or feed belt pointing east into the next cell; a silicon or feed belt
not pointing east (the next cell may point west into it; a feed belt with no
input yet *must* get one); a closed feed belt (no-leak only: no smelter may
stand there). Components carry: per open smelter, how many forest leaves it
still needs (0..2) and whether it still needs a silicon belt; per open feed
chain, its leaves so far (cap 2); per silicon chain, whether it already
reaches an outlet. Union-find over each column catches cycles. A smelter that
no cut refers to any more must be satisfied. See `src/model.rs`.

## Certificates

`window density` finds rationals with no negative cycle in the automaton of
middle columns under the integer edge cost

    c = m*w - lam*(empty cells in the column) - rho*(new smelters)

and writes shortest-path potentials. File format (text, one state per line):

    window-certificate v1
    w <w> noleak <0|1> m <m> lam <lam> rho <rho>
    states <n>
    <potential> <state>     live state
    dead <state>            state from which no last column is reachable

`<state>` is `tokens|components`, comma separated, canonical: tokens `e`
(nothing), `b` (closed), `l<g>`/`L<g>` (left half, bottom/top), `R<g>` (right
half), `O<g>`/`o<g>` (silicon east / not east), `F<g>` (feed east), `f<g>`/
`Q<g>` (feed not east, input optional / required); components `s<d><o|->`
(smelter: leaves needed, silicon still needed), `p<c>` (feed chain with c
leaves), `q` (open silicon chain), `r` (silicon chain at an outlet).

The checker regenerates every column from every listed state and checks:
every successor is listed; a dead state has no last column and only dead
successors; for live s -> t, c >= pot(t) - pot(s). With alpha the least
(c - pot) over first columns and beta the least (pot + c) over last columns,
every strip of width w with k >= 1 smelters and E >= (k+1)/14 empty cells has

    m*area >= (rho + lam/14)*k + lam/14 + alpha + beta     (0 <= lam <= m)

A proof checker needs the column generator (`step` in `src/model.rs`) plus
the state list; the state counts are 86 / 791 / 9291 / ~101k for w = 2..5.

## Newer parts (whole Distribution set, rules P9 to P12)

- `bound/`: linear program for tiles per smelter with exact certificates and an independent checker, see `bound/BOUND.md`.
- `dense/`: search for dense prints, judged by `explore/sim2`; `check.sh PRINT` runs the real game (needs `vendor/`)
  and random orders. Commands are listed at the top of `dense/src/main.rs`.
- `prints/`: prints that passed. `candidates/`: larger ones that do NOT pass every neighbor order.
