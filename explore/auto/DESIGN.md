# One law for many prints

`ok(p, cert)` is computed by the kernel. If it is true, `p` keeps up at every rate up to 1.5 silicon a
second for each of its k smelters. `check.py` tests every invariant below on runs of prints.

## The class

Blocks: smelters, belts, sorters and gates, at most one phase conveyor per item (an inlet block without a
link; the outside phase conveyor links to it), power nodes, sinks. No junction, router, bridge chain, unloader
or plastanium conveyor. A power node is an inert block here, so a large node would change nothing in the
proof; Blocks has no large node yet, so today `ok` says no more than Blocks can state. A print whose blocks
need power has to have a node of its own.

- Head of an item: the belt its feed fills, or the outside phase conveyor and its end. Every item it gives
  away can only land in a smelter, and it reaches **every** smelter (through at most two gates).
- Outlet: a belt in front of a sink. Every silicon a smelter gives away can only land on outlets.
- Whatever else a list of ends (`Moves.outs`) names refuses for ever: a belt met head-on, an armored belt
  from the side, a phase end, a smelter that is offered silicon.

Such prints: 4x2, 2x6, 6x3 (cost 185 and 192), 6x4 (cost 277). From 7x4 on the prints have unloaders.

## Units

Recipe: n_x items of x a craft, T = 40 steps, so an item of x is q_x = T / n_x steps (coal 40, sand 20).
A tick asks `owed`; a smelter's step pays m. The only fact about the rate is owed <= m k. Capacity C = 10.

## Supply, for each item

    S = m (q W - D) + g

W: items of x on the head and in smelters, D: steps done of the crafts under way, all smelters together,
g: the credit, covered by what waits outside and by the inlet's debt. S grows by owed a tick and falls by m a step.

rho: upper bound of the updates until the head's last item is through (`Drift.Due`). z: an item with at most z to go
leaves room behind it. tau = max(0, rho - z). For the phase conveyor tau <= 3 is the updates until it has room.

Invariant: g + owed tau <= 5 m q.

- Feed: n items go on. Each raises tau to at most max(1 + j - z, tau + c), and k max(c, 1 + j - z) <= q.
  If the head still refuses, tau >= 1 and the credit is what is left. If not, the credit is below one item.
- Update of the head: tau falls by one, or the head is jammed: all smelters refuse, so W >= C k + (its items).
  Then g is cut to what the invariant allows. After the rest of the tick S >= full.
- A smelter that starves at its turn: W <= C (k - 1) + n_x - 1 + (what a head holds), so S <= starved.
- `ok` needs starved < full, where line is what a full head holds:

        full    = q (C k + line) - T k - (loss) + 5 q,     starved = q (C (k-1) + n_x - 1 + line) + 5 q

This gives `Behind.Line` and `Behind.Reason`, hence the count of work.

## Silicon, for each outlet b

phi: ticks until the next one that is a multiple of 5 (after which smelters offer what waits). i_b: a number with
rho_b <= z_b + phi + 5 i_b, i.e. from then on the outlet lets every smelter in. z_b counts room from behind if all its
smelters have a way in from behind, else room at the side. An entry of smelter s raises i_b by at most g_s (3 from behind or 5
if others need the side).

    Z_b = sum over s at b of 5 g_s (40 made_s + steps_s) + 40 (phi + 5 i_b)

If the sum of 5 g_s is at most 40, Z_b never passes max(Z_b before, 1720): a tick takes 40 off the last term, or at a
fire tick with i_b = 0 somebody hands silicon over (which pays for its entry) or nothing waits. So
made_s <= 1720 / (200 g_s) < 10, and no smelter stands still for a full buffer.

## Order

Nothing above depends on the order of updates. Used is only: each smelter, each phase conveyor and each belt that is
awake is updated once a tick; a belt that sleeps is empty.

## Certificate

For each item its head; for each outlet z_b and the g_s. Both can be computed from the plant, so a certificate only
spares the kernel a search.

In Bend an inlet's first block is a `Pl.Lip`: `Onto{fast}` is a belt, `Thru{far}` the outside phase conveyor whose
link ends at the block far. The spots of that pair are `Sp.Link{.., far}` and `Sp.Tail{.., from}`; the ghost numbers
sit at the end: r is a bound on the updates until the link has room (tau above), h the credit, and
h + r owed <= 5 m q. `Sp.Ties` says that the two know each other and that r is large enough (`Sp.lag`). In the first
tick there is no power yet: `Sc.Lit`.
